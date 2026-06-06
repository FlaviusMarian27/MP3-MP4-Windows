@echo off
chcp 65001 >nul
cls

echo ╔══════════════════════════════════════╗
echo ║         YTMP3 Downloader             ║
echo ║    YouTube → MP3/MP4 · Rapid · Local ║
echo ╚══════════════════════════════════════╝
echo.

set "CALE=%~dp0"
set "SETUP_DONE=%CALE%.setup_done"

:: ── Daca setup e gata, porneste direct ──────────────────────
if exist "%SETUP_DONE%" (
    echo ^>  Pornesc aplicatia...
    python "%CALE%app.py"
    if %errorlevel% neq 0 (
        echo.
        echo [EROARE] Aplicatia s-a inchis cu eroare.
        pause
    )
    exit /b 0
)

echo ^⚙  Prima rulare - se instaleaza tot ce e necesar...
echo    ^(data viitoare va porni instant^)
echo.

set ERORI=0

:: ── 1. Python ───────────────────────────────────────────────
echo   [*] Verific Python...
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo   [*] Python nu e instalat. Descarc automat...
    
    :: Incearca winget intai (Windows 10/11 modern)
    winget install Python.Python.3.11 --silent --accept-package-agreements --accept-source-agreements >nul 2>&1
    
    :: Verifica din nou
    python --version >nul 2>&1
    if %errorlevel% neq 0 (
        echo   [!] Nu am putut instala Python automat.
        echo.
        echo       Instaleaza manual de la:
        echo       https://www.python.org/downloads/
        echo.
        echo       IMPORTANT: Bifeaza "Add Python to PATH"
        echo.
        start https://www.python.org/downloads/
        pause
        exit /b 1
    )
)
for /f "tokens=2" %%v in ('python --version 2^>^&1') do echo   [OK] Python %%v

:: ── 2. pip ──────────────────────────────────────────────────
python -m pip --version >nul 2>&1
if %errorlevel% neq 0 (
    echo   [*] Instalez pip...
    python -m ensurepip --upgrade >nul 2>&1
)
python -m pip install --upgrade pip -q >nul 2>&1
echo   [OK] pip OK

:: ── 3. ffmpeg ───────────────────────────────────────────────
echo   [*] Verific ffmpeg...
ffmpeg -version >nul 2>&1
if %errorlevel% neq 0 (
    echo   [*] Instalez ffmpeg prin winget...
    winget install Gyan.FFmpeg --silent --accept-package-agreements --accept-source-agreements >nul 2>&1
    
    :: Refresham PATH pentru sesiunea curenta
    for /f "tokens=*" %%p in ('where ffmpeg 2^>nul') do set "FFMPEG_PATH=%%p"
    
    ffmpeg -version >nul 2>&1
    if %errorlevel% neq 0 (
        echo   [*] winget nu a mers, incerc prin pip...
        python -m pip install ffmpeg-downloader -q >nul 2>&1
        python -c "import ffmpeg_downloader as ffd; ffd.download()" >nul 2>&1
    )
)
echo   [OK] ffmpeg OK

:: ── 4. yt-dlp ───────────────────────────────────────────────
echo   [*] Instalez/actualizez yt-dlp...
python -c "import yt_dlp" >nul 2>&1
if %errorlevel% neq 0 (
    python -m pip install yt-dlp -q
)
python -m pip install --upgrade yt-dlp -q >nul 2>&1
echo   [OK] yt-dlp OK

:: ── 5. PySide6 ──────────────────────────────────────────────
echo   [*] Verific PySide6 ^(interfata grafica^)...
python -c "import PySide6" >nul 2>&1
if %errorlevel% neq 0 (
    echo   [*] Instalez PySide6 ^(poate dura 1-2 minute^)...
    python -m pip install PySide6 -q
    if %errorlevel% neq 0 (
        echo   [X] PySide6 nu s-a putut instala.
        set /a ERORI+=1
    )
)
echo   [OK] PySide6 OK

:: ── 6. Iconita SVG ──────────────────────────────────────────
if not exist "%CALE%icon.svg" (
    echo   [*] Generez iconita...
    (
        echo ^<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256"^>
        echo   ^<rect width="256" height="256" rx="64" fill="#a81cff"/^>
        echo   ^<path d="M96 72 L196 128 L96 184 Z" fill="white"/^>
        echo ^</svg^>
    ) > "%CALE%icon.svg"
)
echo   [OK] Iconita OK

:: ── 7. Scurtatura pe Desktop ────────────────────────────────
echo   [*] Creez scurtatura pe Desktop...
python -c "
import os, sys
try:
    from win32com.client import Dispatch
    shell = Dispatch('WScript.Shell')
    desktop = shell.SpecialFolders('Desktop')
    sc = shell.CreateShortCut(os.path.join(desktop, 'YTMP3 Downloader.lnk'))
    sc.Targetpath = sys.executable
    sc.Arguments = '\"' + r'%CALE%app.py' + '\"'
    sc.WorkingDirectory = r'%CALE%'
    sc.Description = 'YTMP3 - Descarca muzica de pe YouTube'
    sc.save()
    print('ok')
except Exception as e:
    print('skip:', e)
" 2>nul

:: Daca win32com nu e disponibil, instalam si incercam din nou
python -c "from win32com.client import Dispatch" >nul 2>&1
if %errorlevel% neq 0 (
    python -m pip install pywin32 -q >nul 2>&1
    python -c "
import os, sys
try:
    from win32com.client import Dispatch
    shell = Dispatch('WScript.Shell')
    desktop = shell.SpecialFolders('Desktop')
    sc = shell.CreateShortCut(os.path.join(desktop, 'YTMP3 Downloader.lnk'))
    sc.Targetpath = sys.executable
    sc.Arguments = '\"' + r'%CALE%app.py' + '\"'
    sc.WorkingDirectory = r'%CALE%'
    sc.Description = 'YTMP3 - Descarca muzica de pe YouTube'
    sc.save()
except Exception:
    pass
" 2>nul
)
echo   [OK] Scurtatura pe Desktop creata

:: ── Verificare finala ────────────────────────────────────────
echo.
if %ERORI% gtr 0 (
    echo   ⚠  Setup terminat cu %ERORI% erori.
    echo      Aplicatia poate sa nu functioneze corect.
    echo.
    set /p CONTINUA="   Vrei sa incerc sa pornesc oricum? (y/n): "
    if /i not "%CONTINUA%"=="y" exit /b 1
) else (
    echo: > "%SETUP_DONE%"
    echo ╔══════════════════════════════════════╗
    echo ║   Setup complet! Totul e pregatit.   ║
    echo ║   Data viitoare porneste instant.    ║
    echo ╚══════════════════════════════════════╝
)

echo.
echo ^>  Pornesc aplicatia...
echo.

python "%CALE%app.py"
if %errorlevel% neq 0 (
    echo.
    echo [EROARE] Aplicatia s-a inchis cu o eroare.
    del "%SETUP_DONE%" >nul 2>&1
    pause
)