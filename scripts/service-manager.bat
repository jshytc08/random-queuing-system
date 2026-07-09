@echo off
color 0B
setlocal EnableExtensions EnableDelayedExpansion

:: ==============================================================
:: Smart Queuing System - Windows Service/Menu Manager
:: Put this file inside: scripts\service-manager.bat
:: Repo detected root: parent folder of this scripts folder
:: App entrypoint: app.main:app
:: Repo port from SETUP.md: 8100
:: ==============================================================

:: Detect repository root even when this file is inside scripts\
set "SCRIPT_DIR=%~dp0"
pushd "%SCRIPT_DIR%\.." >nul 2>&1
set "ROOT_DIR=%CD%"
popd >nul 2>&1
cd /d "%ROOT_DIR%"

set "APP_NAME=Smart Queuing System"
set "SERVICE_NAME=RandomQueuingSystem"
set "APP_MODULE=app.main:app"
set "HOST=0.0.0.0"
set "PORT=8100"
set "VENV_DIR=venv"
set "PYTHON_EXE=%ROOT_DIR%\%VENV_DIR%\Scripts\python.exe"
set "PIP_EXE=%ROOT_DIR%\%VENV_DIR%\Scripts\pip.exe"
set "UVICORN_EXE=%ROOT_DIR%\%VENV_DIR%\Scripts\uvicorn.exe"
set "LOG_DIR=%ROOT_DIR%\logs"
set "OUT_LOG=%LOG_DIR%\uvicorn.log"
set "ERR_LOG=%LOG_DIR%\uvicorn-error.log"
set "LOCAL_URL=http://127.0.0.1:%PORT%"

call :DETECT_PORT
call :REFRESH_PATHS

if not exist "%LOG_DIR%" mkdir "%LOG_DIR%" >nul 2>&1

:MAIN_MENU
cls
echo ==============================================================
echo                 %APP_NAME%
echo                 Windows Menu Service Manager
echo ==============================================================
echo Script folder : %SCRIPT_DIR%
echo Project root  : %ROOT_DIR%
echo App module    : %APP_MODULE%
echo Port          : %PORT%
echo Local URL     : %LOCAL_URL%
echo Service name  : %SERVICE_NAME%
echo Virtual env   : %VENV_DIR%
echo ==============================================================
echo.
echo [1] Setup / install dependencies
echo [2] Run app normally ^(development console^)
echo [3] Run app for LAN access
echo [4] Open app pages
echo [5] Windows service manager ^(NSSM^)
echo [6] Troubleshooting and diagnostics
echo [7] Debug tools
echo [8] Maintenance / tweaks
echo [9] Show repo info
echo [0] Exit
echo.
set /p "choice=Choose an option: "
if "%choice%"=="1" goto SETUP_MENU
if "%choice%"=="2" goto RUN_DEV
if "%choice%"=="3" goto RUN_LAN
if "%choice%"=="4" goto OPEN_MENU
if "%choice%"=="5" goto SERVICE_MENU
if "%choice%"=="6" goto TROUBLE_MENU
if "%choice%"=="7" goto DEBUG_MENU
if "%choice%"=="8" goto MAINT_MENU
if "%choice%"=="9" goto REPO_INFO
if "%choice%"=="0" exit /b 0
echo Invalid choice.
pause
goto MAIN_MENU

:SETUP_MENU
cls
echo ==============================================================
echo Setup / Install Dependencies
echo ==============================================================
echo [1] Full setup ^(create venv + upgrade pip + install requirements^)
echo [2] Create virtual environment only
echo [3] Install requirements only
echo [4] Upgrade pip/setuptools/wheel
echo [5] Verify project files
echo [0] Back
echo.
set /p "choice=Choose an option: "
if "%choice%"=="1" goto FULL_SETUP
if "%choice%"=="2" goto CREATE_VENV
if "%choice%"=="3" goto INSTALL_REQS
if "%choice%"=="4" goto UPGRADE_PIP
if "%choice%"=="5" goto VERIFY_FILES
if "%choice%"=="0" goto MAIN_MENU
goto SETUP_MENU

:FULL_SETUP
call :CHECK_PYTHON || goto PAUSE_SETUP
call :CREATE_VENV_FUNC || goto PAUSE_SETUP
call :UPGRADE_PIP_FUNC
call :INSTALL_REQS_FUNC
call :VERIFY_FILES_FUNC
echo.
echo Full setup completed.
goto PAUSE_SETUP

:CREATE_VENV
call :CHECK_PYTHON || goto PAUSE_SETUP
call :CREATE_VENV_FUNC
goto PAUSE_SETUP

:INSTALL_REQS
call :ENSURE_VENV || goto PAUSE_SETUP
call :INSTALL_REQS_FUNC
goto PAUSE_SETUP

:UPGRADE_PIP
call :ENSURE_VENV || goto PAUSE_SETUP
call :UPGRADE_PIP_FUNC
goto PAUSE_SETUP

:VERIFY_FILES
call :VERIFY_FILES_FUNC
goto PAUSE_SETUP

:PAUSE_SETUP
echo.
pause
goto SETUP_MENU

:RUN_DEV
cls
call :ENSURE_VENV || goto PAUSE_MAIN
call :VERIFY_FILES_FUNC || goto PAUSE_MAIN
echo Starting %APP_NAME% in development mode...
echo URL: %LOCAL_URL%
echo Stop with CTRL+C.
echo.
"%PYTHON_EXE%" -m uvicorn %APP_MODULE% --host 127.0.0.1 --port %PORT% --reload
goto PAUSE_MAIN

:RUN_LAN
cls
call :ENSURE_VENV || goto PAUSE_MAIN
call :VERIFY_FILES_FUNC || goto PAUSE_MAIN
echo Starting %APP_NAME% for LAN access...
echo Local URL : %LOCAL_URL%
echo LAN URL   : http://SERVER-IP:%PORT%
echo Stop with CTRL+C.
echo.
"%PYTHON_EXE%" -m uvicorn %APP_MODULE% --host %HOST% --port %PORT%
goto PAUSE_MAIN

:OPEN_MENU
cls
echo ==============================================================
echo Open App Pages
echo ==============================================================
echo [1] Home hub
echo [2] Kiosk
echo [3] Counter
echo [4] Monitor
echo [5] Queue management
echo [6] Appointment slip
echo [7] Analytics
echo [8] Announcer
echo [9] Settings
echo [F] Feedback
echo [A] API status endpoint
echo [D] API docs
echo [0] Back
echo.
set /p "choice=Choose an option: "
if /i "%choice%"=="1" start "" "%LOCAL_URL%/" & goto OPEN_MENU
if /i "%choice%"=="2" start "" "%LOCAL_URL%/kiosk" & goto OPEN_MENU
if /i "%choice%"=="3" start "" "%LOCAL_URL%/counter" & goto OPEN_MENU
if /i "%choice%"=="4" start "" "%LOCAL_URL%/monitor" & goto OPEN_MENU
if /i "%choice%"=="5" start "" "%LOCAL_URL%/queue" & goto OPEN_MENU
if /i "%choice%"=="6" start "" "%LOCAL_URL%/appointment_slip" & goto OPEN_MENU
if /i "%choice%"=="7" start "" "%LOCAL_URL%/analytics" & goto OPEN_MENU
if /i "%choice%"=="8" start "" "%LOCAL_URL%/announcer" & goto OPEN_MENU
if /i "%choice%"=="9" start "" "%LOCAL_URL%/settings" & goto OPEN_MENU
if /i "%choice%"=="F" start "" "%LOCAL_URL%/feedback" & goto OPEN_MENU
if /i "%choice%"=="A" start "" "%LOCAL_URL%/api/queue/status" & goto OPEN_MENU
if /i "%choice%"=="D" start "" "%LOCAL_URL%/docs" & goto OPEN_MENU
if "%choice%"=="0" goto MAIN_MENU
goto OPEN_MENU

:SERVICE_MENU
cls
echo ==============================================================
echo Windows Service Manager ^(NSSM^)
echo ==============================================================
echo [1] Install/update service
echo [2] Start service
echo [3] Stop service
echo [4] Restart service
echo [5] Service status
echo [6] Edit service in NSSM GUI
echo [7] Remove service
echo [8] Open logs folder
echo [0] Back
echo.
set /p "choice=Choose an option: "
if "%choice%"=="1" goto INSTALL_SERVICE
if "%choice%"=="2" goto START_SERVICE
if "%choice%"=="3" goto STOP_SERVICE
if "%choice%"=="4" goto RESTART_SERVICE
if "%choice%"=="5" goto SERVICE_STATUS
if "%choice%"=="6" goto EDIT_SERVICE
if "%choice%"=="7" goto REMOVE_SERVICE
if "%choice%"=="8" start "" "%LOG_DIR%" & goto SERVICE_MENU
if "%choice%"=="0" goto MAIN_MENU
goto SERVICE_MENU

:INSTALL_SERVICE
call :REQUIRE_ADMIN || goto PAUSE_SERVICE
call :ENSURE_NSSM || goto PAUSE_SERVICE
call :ENSURE_VENV || goto PAUSE_SERVICE
call :VERIFY_FILES_FUNC || goto PAUSE_SERVICE
nssm status "%SERVICE_NAME%" >nul 2>&1
if errorlevel 1 (
    echo Installing service %SERVICE_NAME%...
    nssm install "%SERVICE_NAME%" "%PYTHON_EXE%" -m uvicorn %APP_MODULE% --host %HOST% --port %PORT%
) else (
    echo Service exists. Updating settings...
)
nssm set "%SERVICE_NAME%" AppDirectory "%ROOT_DIR%"
nssm set "%SERVICE_NAME%" AppParameters -m uvicorn %APP_MODULE% --host %HOST% --port %PORT%
nssm set "%SERVICE_NAME%" AppStdout "%OUT_LOG%"
nssm set "%SERVICE_NAME%" AppStderr "%ERR_LOG%"
nssm set "%SERVICE_NAME%" AppRotateFiles 1
nssm set "%SERVICE_NAME%" AppRotateOnline 1
nssm set "%SERVICE_NAME%" AppRotateSeconds 86400
nssm set "%SERVICE_NAME%" AppRotateBytes 1048576
nssm set "%SERVICE_NAME%" Start SERVICE_AUTO_START
nssm set "%SERVICE_NAME%" AppRestartDelay 5000
echo.
echo Service installed/updated for port %PORT%.
goto PAUSE_SERVICE

:START_SERVICE
call :REQUIRE_ADMIN || goto PAUSE_SERVICE
call :ENSURE_NSSM || goto PAUSE_SERVICE
nssm start "%SERVICE_NAME%"
goto PAUSE_SERVICE

:STOP_SERVICE
call :REQUIRE_ADMIN || goto PAUSE_SERVICE
call :ENSURE_NSSM || goto PAUSE_SERVICE
nssm stop "%SERVICE_NAME%"
goto PAUSE_SERVICE

:RESTART_SERVICE
call :REQUIRE_ADMIN || goto PAUSE_SERVICE
call :ENSURE_NSSM || goto PAUSE_SERVICE
nssm restart "%SERVICE_NAME%"
goto PAUSE_SERVICE

:SERVICE_STATUS
call :ENSURE_NSSM || goto PAUSE_SERVICE
nssm status "%SERVICE_NAME%"
sc query "%SERVICE_NAME%"
goto PAUSE_SERVICE

:EDIT_SERVICE
call :REQUIRE_ADMIN || goto PAUSE_SERVICE
call :ENSURE_NSSM || goto PAUSE_SERVICE
nssm edit "%SERVICE_NAME%"
goto PAUSE_SERVICE

:REMOVE_SERVICE
call :REQUIRE_ADMIN || goto PAUSE_SERVICE
call :ENSURE_NSSM || goto PAUSE_SERVICE
set /p "confirm=Type REMOVE to remove the service: "
if /i "%confirm%"=="REMOVE" nssm remove "%SERVICE_NAME%" confirm
goto PAUSE_SERVICE

:PAUSE_SERVICE
echo.
pause
goto SERVICE_MENU

:TROUBLE_MENU
cls
echo ==============================================================
echo Troubleshooting and Diagnostics
echo ==============================================================
echo [1] Run full health check
echo [2] Check Python and package versions
echo [3] Check if port %PORT% is in use
echo [4] Test local API status
echo [5] Show IP addresses for LAN access
echo [6] Add Windows Firewall rule for port %PORT%
echo [7] View latest app logs
echo [8] Kill process using port %PORT% ^(careful^)
echo [9] Check frontend required files
echo [0] Back
echo.
set /p "choice=Choose an option: "
if "%choice%"=="1" goto FULL_HEALTH
if "%choice%"=="2" goto CHECK_VERSIONS
if "%choice%"=="3" goto CHECK_PORT
if "%choice%"=="4" goto TEST_API
if "%choice%"=="5" goto SHOW_IPS
if "%choice%"=="6" goto FIREWALL_RULE
if "%choice%"=="7" goto VIEW_LOGS
if "%choice%"=="8" goto KILL_PORT
if "%choice%"=="9" goto CHECK_FRONTEND
if "%choice%"=="0" goto MAIN_MENU
goto TROUBLE_MENU

:FULL_HEALTH
call :CHECK_PYTHON
call :ENSURE_VENV
call :VERIFY_FILES_FUNC
call :CHECK_PORT_FUNC
call :SHOW_IPS_FUNC
call :TEST_API_FUNC
goto PAUSE_TROUBLE

:CHECK_VERSIONS
call :CHECK_PYTHON
if exist "%PYTHON_EXE%" (
    "%PYTHON_EXE%" --version
    "%PYTHON_EXE%" -m pip --version
    "%PYTHON_EXE%" -m pip show fastapi uvicorn
) else (
    echo Virtual environment not found. Run setup first.
)
goto PAUSE_TROUBLE

:CHECK_PORT
call :CHECK_PORT_FUNC
goto PAUSE_TROUBLE

:TEST_API
call :TEST_API_FUNC
goto PAUSE_TROUBLE

:SHOW_IPS
call :SHOW_IPS_FUNC
goto PAUSE_TROUBLE

:FIREWALL_RULE
call :REQUIRE_ADMIN || goto PAUSE_TROUBLE
netsh advfirewall firewall add rule name="%SERVICE_NAME% Port %PORT%" dir=in action=allow protocol=TCP localport=%PORT%
goto PAUSE_TROUBLE

:VIEW_LOGS
if exist "%OUT_LOG%" (
    echo --- %OUT_LOG% ---
    powershell -NoProfile -Command "Get-Content -Path '%OUT_LOG%' -Tail 80"
) else (
    echo No stdout log found yet: %OUT_LOG%
)
echo.
if exist "%ERR_LOG%" (
    echo --- %ERR_LOG% ---
    powershell -NoProfile -Command "Get-Content -Path '%ERR_LOG%' -Tail 80"
) else (
    echo No error log found yet: %ERR_LOG%
)
goto PAUSE_TROUBLE

:KILL_PORT
call :CHECK_PORT_FUNC
echo.
set /p "pid=Enter PID to kill, or leave blank to cancel: "
if "%pid%"=="" goto PAUSE_TROUBLE
taskkill /PID %pid% /F
goto PAUSE_TROUBLE

:CHECK_FRONTEND
call :CHECK_FRONTEND_FUNC
goto PAUSE_TROUBLE

:PAUSE_TROUBLE
echo.
pause
goto TROUBLE_MENU

:DEBUG_MENU
cls
echo ==============================================================
echo Debug Tools
echo ==============================================================
echo [1] Run Uvicorn with debug logging
echo [2] Import-test FastAPI app
echo [3] Show registered routes
echo [4] API test: queue status
echo [5] API test: create walk-in ticket
echo [6] API test: create appointment ticket
echo [7] API test: dispatch next ticket
echo [8] API test: complete counter ticket
echo [0] Back
echo.
set /p "choice=Choose an option: "
if "%choice%"=="1" goto RUN_DEBUG
if "%choice%"=="2" goto IMPORT_TEST
if "%choice%"=="3" goto SHOW_ROUTES
if "%choice%"=="4" goto API_STATUS
if "%choice%"=="5" goto API_WALKIN
if "%choice%"=="6" goto API_APPT
if "%choice%"=="7" goto API_NEXT
if "%choice%"=="8" goto API_COMPLETE
if "%choice%"=="0" goto MAIN_MENU
goto DEBUG_MENU

:RUN_DEBUG
call :ENSURE_VENV || goto PAUSE_DEBUG
echo Running with debug logs. Stop with CTRL+C.
"%PYTHON_EXE%" -m uvicorn %APP_MODULE% --host 127.0.0.1 --port %PORT% --reload --log-level debug
goto PAUSE_DEBUG

:IMPORT_TEST
call :ENSURE_VENV || goto PAUSE_DEBUG
"%PYTHON_EXE%" -c "from app.main import app; print('Import OK:', app.title)"
goto PAUSE_DEBUG

:SHOW_ROUTES
call :ENSURE_VENV || goto PAUSE_DEBUG
"%PYTHON_EXE%" -c "from app.main import app; [print(r.path, sorted(r.methods)) for r in app.routes if hasattr(r, 'methods')]"
goto PAUSE_DEBUG

:API_STATUS
call :CURL_GET "%LOCAL_URL%/api/queue/status"
goto PAUSE_DEBUG

:API_WALKIN
call :CURL_POST "%LOCAL_URL%/api/queue/checkin?name=Test%%20Walkin&service=General%%20Service&is_booked=false" "{}"
goto PAUSE_DEBUG

:API_APPT
call :CURL_POST "%LOCAL_URL%/api/queue/checkin?ref_num=APT-TEST-001&name=Test%%20Appointment&service=Appointment%%20Service&is_booked=true" "{}"
goto PAUSE_DEBUG

:API_NEXT
set /p "counter=Counter ID ^(example: Counter-1^): "
if "%counter%"=="" set "counter=Counter-1"
call :CURL_POST "%LOCAL_URL%/api/queue/next" "{\"counter_id\":\"%counter%\"}"
goto PAUSE_DEBUG

:API_COMPLETE
set /p "counter=Counter ID ^(example: Counter-1^): "
if "%counter%"=="" set "counter=Counter-1"
call :CURL_POST "%LOCAL_URL%/api/queue/complete" "{\"counter_id\":\"%counter%\"}"
goto PAUSE_DEBUG

:PAUSE_DEBUG
echo.
pause
goto DEBUG_MENU

:MAINT_MENU
cls
echo ==============================================================
echo Maintenance / Tweaks
echo ==============================================================
echo [1] Clean Python cache files
echo [2] Reinstall dependencies cleanly
echo [3] Freeze installed packages to installed-packages.txt
echo [4] Create/refresh logs folder
echo [5] Git status
echo [6] Pull latest changes from Git
echo [7] Reset local app state ^(memory clears on restart only^)
echo [0] Back
echo.
set /p "choice=Choose an option: "
if "%choice%"=="1" goto CLEAN_CACHE
if "%choice%"=="2" goto REINSTALL_DEPS
if "%choice%"=="3" goto FREEZE_PACKAGES
if "%choice%"=="4" goto REFRESH_LOGS
if "%choice%"=="5" goto GIT_STATUS
if "%choice%"=="6" goto GIT_PULL
if "%choice%"=="7" goto RESET_STATE_NOTE
if "%choice%"=="0" goto MAIN_MENU
goto MAINT_MENU

:CLEAN_CACHE
for /d /r "%ROOT_DIR%" %%D in (__pycache__) do @if exist "%%D" rd /s /q "%%D"
del /s /q "%ROOT_DIR%\*.pyc" >nul 2>&1
echo Python cache cleaned.
goto PAUSE_MAINT

:REINSTALL_DEPS
call :ENSURE_VENV || goto PAUSE_MAINT
"%PYTHON_EXE%" -m pip install --upgrade --force-reinstall -r requirements.txt
goto PAUSE_MAINT

:FREEZE_PACKAGES
call :ENSURE_VENV || goto PAUSE_MAINT
"%PYTHON_EXE%" -m pip freeze > installed-packages.txt
echo Saved installed packages to installed-packages.txt
goto PAUSE_MAINT

:REFRESH_LOGS
if not exist "%LOG_DIR%" mkdir "%LOG_DIR%"
type nul >> "%OUT_LOG%"
type nul >> "%ERR_LOG%"
echo Logs folder ready: %LOG_DIR%
goto PAUSE_MAINT

:GIT_STATUS
git status
goto PAUSE_MAINT

:GIT_PULL
git pull
goto PAUSE_MAINT

:RESET_STATE_NOTE
echo This app currently stores queue state in memory.
echo To reset tickets/serving state, restart Uvicorn or the Windows service.
goto PAUSE_MAINT

:PAUSE_MAINT
echo.
pause
goto MAINT_MENU

:REPO_INFO
cls
echo ==============================================================
echo Repo Info
echo ==============================================================
echo Name       : random-queuing-system / random-quieuing-system folder
echo Title      : Smart Queuing System / OSM Queuing System
echo Backend    : FastAPI + Uvicorn
echo Frontend   : Vanilla HTML/CSS/JS
echo Entrypoint : %APP_MODULE%
echo API Router : /api/queue
echo Port       : %PORT% ^(from SETUP.md, fallback 8100^)
echo Main pages : /, /kiosk, /counter, /monitor, /queue, /appointment_slip
echo.
echo From scripts folder, this manager uses parent folder as repo root:
echo   %ROOT_DIR%
echo.
goto PAUSE_MAIN

:PAUSE_MAIN
echo.
pause
goto MAIN_MENU

:: --------------------------------------------------------------
:: Shared functions
:: --------------------------------------------------------------
:DETECT_PORT
:: Default is 8100 because SETUP.md says to run Uvicorn with --port 8100.
set "PORT=8100"

:: Optional overrides, useful if you add config later.
if exist "%ROOT_DIR%\.env" call :READ_ENV_PORT "%ROOT_DIR%\.env"
if exist "%ROOT_DIR%\scripts\.env" call :READ_ENV_PORT "%ROOT_DIR%\scripts\.env"

:: Also detect the first "--port ####" from SETUP.md.
if exist "%ROOT_DIR%\SETUP.md" (
    for /f "tokens=2 delims=t" %%P in ('findstr /R /C:"--port [0-9][0-9][0-9][0-9]" "%ROOT_DIR%\SETUP.md"') do (
        for /f "tokens=1" %%N in ("%%P") do set "PORT=%%N"
    )
)
exit /b 0

:READ_ENV_PORT
for /f "usebackq tokens=1,2 delims==" %%A in ("%~1") do (
    if /i "%%A"=="PORT" set "PORT=%%B"
    if /i "%%A"=="APP_PORT" set "PORT=%%B"
    if /i "%%A"=="UVICORN_PORT" set "PORT=%%B"
)
exit /b 0

:REFRESH_PATHS
set "PYTHON_EXE=%ROOT_DIR%\%VENV_DIR%\Scripts\python.exe"
set "PIP_EXE=%ROOT_DIR%\%VENV_DIR%\Scripts\pip.exe"
set "UVICORN_EXE=%ROOT_DIR%\%VENV_DIR%\Scripts\uvicorn.exe"
set "LOG_DIR=%ROOT_DIR%\logs"
set "OUT_LOG=%LOG_DIR%\uvicorn.log"
set "ERR_LOG=%LOG_DIR%\uvicorn-error.log"
set "LOCAL_URL=http://127.0.0.1:%PORT%"
exit /b 0

:CHECK_PYTHON
python --version >nul 2>&1
if errorlevel 1 (
    py --version >nul 2>&1
    if errorlevel 1 (
        echo ERROR: Python was not found. Install Python and enable Add python.exe to PATH.
        exit /b 1
    )
)
python --version >nul 2>&1
if not errorlevel 1 (python --version) else (py --version)
exit /b 0

:CREATE_VENV_FUNC
if exist "%PYTHON_EXE%" (
    echo Virtual environment already exists: %VENV_DIR%
    exit /b 0
)
echo Creating virtual environment: %VENV_DIR%
python -m venv "%ROOT_DIR%\%VENV_DIR%" 2>nul
if errorlevel 1 py -m venv "%ROOT_DIR%\%VENV_DIR%"
if not exist "%PYTHON_EXE%" (
    echo ERROR: Failed to create virtual environment.
    exit /b 1
)
echo Virtual environment created.
exit /b 0

:ENSURE_VENV
if not exist "%PYTHON_EXE%" (
    echo Virtual environment not found. Creating it now...
    call :CHECK_PYTHON || exit /b 1
    call :CREATE_VENV_FUNC || exit /b 1
    call :UPGRADE_PIP_FUNC
    call :INSTALL_REQS_FUNC
)
exit /b 0

:UPGRADE_PIP_FUNC
if not exist "%PYTHON_EXE%" exit /b 1
echo Upgrading pip/setuptools/wheel...
"%PYTHON_EXE%" -m pip install --upgrade pip setuptools wheel
exit /b %errorlevel%

:INSTALL_REQS_FUNC
if not exist "%ROOT_DIR%\requirements.txt" (
    echo ERROR: requirements.txt not found in %ROOT_DIR%.
    exit /b 1
)
echo Installing dependencies from requirements.txt...
"%PYTHON_EXE%" -m pip install -r "%ROOT_DIR%\requirements.txt"
exit /b %errorlevel%

:VERIFY_FILES_FUNC
set "ok=1"
if not exist "%ROOT_DIR%\requirements.txt" echo MISSING: requirements.txt & set "ok=0"
if not exist "%ROOT_DIR%\SETUP.md" echo MISSING: SETUP.md & set "ok=0"
if not exist "%ROOT_DIR%\app\main.py" echo MISSING: app\main.py & set "ok=0"
if not exist "%ROOT_DIR%\app\api\api.py" echo MISSING: app\api\api.py & set "ok=0"
if not exist "%ROOT_DIR%\app\route\route.py" echo MISSING: app\route\route.py & set "ok=0"
if not exist "%ROOT_DIR%\app\db\database.py" echo MISSING: app\db\database.py & set "ok=0"
if not exist "%ROOT_DIR%\frontend\template\index.html" echo MISSING: frontend\template\index.html & set "ok=0"
if not exist "%ROOT_DIR%\frontend\static" echo MISSING: frontend\static folder & set "ok=0"
if "%ok%"=="1" (
    echo Project file check: OK
    exit /b 0
)
echo Project file check: FAILED
exit /b 1

:CHECK_FRONTEND_FUNC
set "ok=1"
for %%F in (index.html kiosk.html counter.html monitor.html queue.html appointment_slip.html analytics.html announcer.html settings.html feedback.html) do (
    if exist "%ROOT_DIR%\frontend\template\%%F" (
        echo OK      frontend\template\%%F
    ) else (
        echo MISSING frontend\template\%%F
        set "ok=0"
    )
)
if exist "%ROOT_DIR%\frontend\static" (echo OK      frontend\static) else (echo MISSING frontend\static & set "ok=0")
if "%ok%"=="1" exit /b 0
exit /b 1

:REQUIRE_ADMIN
net session >nul 2>&1
if errorlevel 1 (
    echo ERROR: Administrator permission is required for this option.
    echo Right-click service-manager.bat and choose Run as administrator.
    exit /b 1
)
exit /b 0

:ENSURE_NSSM
where nssm >nul 2>&1
if not errorlevel 1 exit /b 0
if exist "%SCRIPT_DIR%nssm.exe" (
    set "PATH=%SCRIPT_DIR%;%PATH%"
    exit /b 0
)
if exist "%ROOT_DIR%\nssm.exe" (
    set "PATH=%ROOT_DIR%;%PATH%"
    exit /b 0
)
echo ERROR: NSSM was not found.
echo Add nssm.exe to PATH, put it beside this batch file in scripts\, or put it in the repo root.
exit /b 1

:CHECK_PORT_FUNC
echo Checking TCP port %PORT%...
netstat -ano | findstr /R /C:":%PORT% .*LISTENING"
if errorlevel 1 echo Port %PORT% does not appear to be listening.
exit /b 0

:SHOW_IPS_FUNC
echo LAN IPv4 addresses:
ipconfig | findstr /R /C:"IPv4 Address" /C:"IPv4"
echo.
echo Use: http://SERVER-IP:%PORT%
exit /b 0

:TEST_API_FUNC
echo Testing %LOCAL_URL%/api/queue/status ...
powershell -NoProfile -Command "try { Invoke-RestMethod -Uri '%LOCAL_URL%/api/queue/status' -TimeoutSec 5 | ConvertTo-Json -Depth 10 } catch { Write-Host 'FAILED:' $_.Exception.Message; exit 1 }"
exit /b 0

:CURL_GET
powershell -NoProfile -Command "try { Invoke-RestMethod -Uri '%~1' -Method Get -TimeoutSec 5 | ConvertTo-Json -Depth 10 } catch { Write-Host 'FAILED:' $_.Exception.Message; exit 1 }"
exit /b 0

:CURL_POST
powershell -NoProfile -Command "try { Invoke-RestMethod -Uri '%~1' -Method Post -Body '%~2' -ContentType 'application/json' -TimeoutSec 5 | ConvertTo-Json -Depth 10 } catch { Write-Host 'FAILED:' $_.Exception.Message; exit 1 }"
exit /b 0
