@echo off
chcp 65001 >nul 2>&1
cls

echo =======================================
echo           YTMP3 Downloader
echo =======================================
echo.

set "CALE=%~dp0"
set "SETUP_DONE=%CALE%.setup_done"

if exist "%SETUP_DONE%" goto :ruleaza

echo Prima rulare - configurare complet automata...
echo.

:: --- 1. Cautam Python sau il instalam de la zero ---
set "PY_EXE="
set "PYW_EXE="

py --version >nul 2>&1
if not errorlevel 1 (
    set "PY_EXE=py"
    set "PYW_EXE=pyw"
    goto :py_gasit
)

set "LOCAL_PY=%LOCALAPPDATA%\Programs\Python\Python312\python.exe"
set "LOCAL_PYW=%LOCALAPPDATA%\Programs\Python\Python312\pythonw.exe"

if exist "%LOCAL_PY%" (
    set "PY_EXE=%LOCAL_PY%"
    set "PYW_EXE=%LOCAL_PYW%"
    goto :py_gasit
)

echo [1/5] Python nu a fost gasit. Il descarc si il instalez automat...
curl -L -o "%TEMP%\python_installer.exe" "https://www.python.org/ftp/python/3.12.4/python-3.12.4-amd64.exe" --silent
"%TEMP%\python_installer.exe" /quiet InstallAllUsers=0 PrependPath=1 Include_pip=1 Include_test=0
del /q "%TEMP%\python_installer.exe" >nul 2>&1

set "PY_EXE=%LOCALAPPDATA%\Programs\Python\Python312\python.exe"
set "PYW_EXE=%LOCALAPPDATA%\Programs\Python\Python312\pythonw.exe"

if not exist "%PY_EXE%" (
    echo [EROARE] Instalarea Python a esuat! Verifica conexiunea la internet sau antivirusul.
    pause
    exit /b 1
)

:py_gasit
echo [1/5] Python configurat OK!

:: --- 2. Instalare Biblioteci ---
echo [2/5] Instalez dependintele yt-dlp si PySide6...
"%PY_EXE%" -m pip install --upgrade pip yt-dlp PySide6 -q --no-warn-script-location
if errorlevel 1 goto :err_pyside

:: --- 3. Descarcare Automata FFmpeg ---
:verifica_ffmpeg
if not exist "%CALE%ffmpeg.exe" (
    echo [3/5] FFmpeg lipseste. Il descarc din sursa oficiala...
    curl -L -o "%TEMP%\ffmpeg.zip" "https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-win64-gpl.zip" --silent
    powershell -Command "Expand-Archive -Force -Path '%TEMP%\ffmpeg.zip' -DestinationPath '%TEMP%\ffmpeg_ext'; Copy-Item -Path '%TEMP%\ffmpeg_ext\*\bin\ffmpeg.exe' -Destination '%CALE%ffmpeg.exe'"
    rmdir /s /q "%TEMP%\ffmpeg_ext" >nul 2>&1
    del /q "%TEMP%\ffmpeg.zip" >nul 2>&1
) else (
    echo [3/5] FFmpeg local gasit OK!
)

:: --- 4. Pregatire Iconite ---
echo [4/5] Pregatesc iconitele grafice...

:: a) Generam SVG-ul mov pentru designul din interiorul aplicatiei
if not exist "%CALE%icon.svg" (
    echo ^<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256"^>^<rect width="256" height="256" rx="64" fill="#a81cff"/^>^<path d="M96 72 L196 128 L96 184 Z" fill="white"/^>^</svg^> > "%CALE%icon.svg"
)

:: b) Descarcam iconita oficiala YouTube (.ico) direct de pe site-ul lor pentru Desktop!
if not exist "%CALE%icon.ico" (
    curl -L -o "%CALE%icon.ico" "https://www.youtube.com/favicon.ico" --silent
)

:: --- 5. Crearea Scurtaturii pe Desktop ---
echo [5/5] Creez scurtatura pe Desktop...
set "SC=%TEMP%\ytmp3_setup.vbs"
set "APP=%CALE%app.py"
set "ICO_DESKTOP=%CALE%icon.ico"

echo Dim fso, oShell, sDesktop, oSC > "%SC%"
echo Set fso = CreateObject("Scripting.FileSystemObject") >> "%SC%"
echo Set oShell = CreateObject("WScript.Shell") >> "%SC%"

echo sDesktop = oShell.SpecialFolders("Desktop") >> "%SC%"
echo Set oSC = oShell.CreateShortcut(sDesktop ^& "\YTMP3.lnk") >> "%SC%"
echo oSC.TargetPath = "%PYW_EXE%" >> "%SC%"
echo oSC.Arguments = Chr(34) ^& "%APP%" ^& Chr(34) >> "%SC%"
echo oSC.WorkingDirectory = "%CALE%" >> "%SC%"

echo If fso.FileExists("%ICO_DESKTOP%") Then >> "%SC%"
echo     oSC.IconLocation = "%ICO_DESKTOP%, 0" >> "%SC%"
echo End If >> "%SC%"

echo oSC.Save >> "%SC%"

cscript //nologo "%SC%"
del "%SC%" >nul 2>&1

echo: > "%SETUP_DONE%"
echo.
echo =======================================
echo Setup complet! Pornesc aplicatia...
echo =======================================
echo.

:ruleaza
set "PYW_EXE=pyw"
if exist "%LOCALAPPDATA%\Programs\Python\Python312\pythonw.exe" (
    set "PYW_EXE=%LOCALAPPDATA%\Programs\Python\Python312\pythonw.exe"
)

start "" "%PYW_EXE%" "%CALE%app.py"
exit /b 0

:err_pyside
echo [EROARE] Descarcarea pachetelor a esuat! Verifica internetul.
pause
exit /b 1