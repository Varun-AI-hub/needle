@echo off
set VENV_DIR=.venv

rem ---------------------------------------------------------------------------
rem Prefer uv (https://docs.astral.sh/uv/) when available.
rem Install uv with:  winget install --id=astral-sh.uv
rem ---------------------------------------------------------------------------
where uv >nul 2>&1
if %errorlevel% == 0 (
    uv venv --allow-existing "%VENV_DIR%"
    call "%VENV_DIR%\Scripts\activate.bat"
    uv pip install -e . -q
    nvidia-smi >nul 2>&1
    if %errorlevel% == 0 (
        echo NVIDIA GPU detected; installing jax[cuda12]...
        uv pip install -U "jax[cuda12]" -q
    )
    goto done
)

rem ---------------------------------------------------------------------------
rem Fallback: plain venv + pip
rem ---------------------------------------------------------------------------
set PYTHON_CMD=
py -c "import sys; sys.exit(0 if sys.version_info >= (3, 9) else 1)" >nul 2>&1
if %errorlevel% == 0 (
    set PYTHON_CMD=py
) else (
    python -c "import sys; sys.exit(0 if sys.version_info >= (3, 9) else 1)" >nul 2>&1
    if %errorlevel% == 0 set PYTHON_CMD=python
)

if "%PYTHON_CMD%"=="" (
    echo Python ^>= 3.9 is required. Install it from https://www.python.org/
    exit /b 1
)

if not exist "%VENV_DIR%\Scripts\python.exe" %PYTHON_CMD% -m venv "%VENV_DIR%"
call "%VENV_DIR%\Scripts\activate.bat"

python -m pip install --upgrade pip -q
python -m pip install -e . -q

:done
needle --help
