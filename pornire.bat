@echo off
chcp 65001 >nul 2>&1
cls

echo =======================================
echo          YTMP3 Downloader
echo    YouTube - MP3/MP4 - Rapid - Local
echo =======================================
echo.

set "CALE=%~dp0"
set "SETUP_DONE=%CALE%.setup_done"

:: Daca setup e gata, porneste direct
if exist "%SETUP_DONE%" (
    echo Pornesc aplicatia...
    python "%CALE%app.py"
    if %errorlevel% neq 0 (
        echo.
        echo [EROARE] Aplicatia s-a inchis cu eroare.
        del "%SETUP_DONE%" >nul 2>&1
        pause
    )
    exit /b 0
)

echo Prima rulare - se instaleaza tot ce e necesar...
echo Data viitoare va porni instant.
echo.

set ERORI=0

:: ── 1. Python ───────────────────────────────────────────────
echo [*] Verific Python...
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [*] Python nu e instalat. Incerc prin winget...
    winget install Python.Python.3.11 --silent --accept-package-agreements --accept-source-agreements >nul 2>&1
    
    :: Refresham PATH
    call refreshenv >nul 2>&1
    set "PATH=%PATH%;%LOCALAPPDATA%\Programs\Python\Python311;%LOCALAPPDATA%\Programs\Python\Python311\Scripts"
    
    python --version >nul 2>&1
    if %errorlevel% neq 0 (
        echo [!] Nu am putut instala Python automat.
        echo.
        echo     Instaleaza manual de la: https://www.python.org/downloads/
        echo     IMPORTANT: Bifeaza "Add Python to PATH" la instalare!
        echo.
        start https://www.python.org/downloads/
        pause
        exit /b 1
    )
)
for /f "tokens=*" %%v in ('python --version 2^>^&1') do echo [OK] %%v

:: ── 2. pip upgrade ──────────────────────────────────────────
echo [*] Actualizez pip...
python -m pip install --upgrade pip -q >nul 2>&1
echo [OK] pip OK

:: ── 3. ffmpeg ───────────────────────────────────────────────
echo [*] Verific ffmpeg...
ffmpeg -version >nul 2>&1
if %errorlevel% neq 0 (
    echo [*] Instalez ffmpeg prin winget...
    winget install Gyan.FFmpeg --silent --accept-package-agreements --accept-source-agreements >nul 2>&1
    
    :: Adaugam ffmpeg in PATH pentru sesiunea curenta
    set "PATH=%PATH%;C:\ffmpeg\bin;%ProgramFiles%\ffmpeg\bin"
    
    ffmpeg -version >nul 2>&1
    if %errorlevel% neq 0 (
        echo [*] winget nu a mers, incerc ffmpeg-python...
        python -m pip install ffmpeg-python -q >nul 2>&1
    )
)
echo [OK] ffmpeg OK

:: ── 4. yt-dlp ───────────────────────────────────────────────
echo [*] Instalez yt-dlp...
python -m pip install --upgrade yt-dlp -q
if %errorlevel% neq 0 (
    echo [EROARE] yt-dlp nu s-a instalat!
    set /a ERORI+=1
) else (
    echo [OK] yt-dlp OK
)

:: ── 5. PySide6 ──────────────────────────────────────────────
echo [*] Instalez PySide6 - poate dura 2-3 minute...
python -m pip install PySide6 -q
if %errorlevel% neq 0 (
    echo [*] Prima incercare esuat, incerc din nou...
    python -m pip install PySide6 --no-cache-dir
    if %errorlevel% neq 0 (
        echo [EROARE] PySide6 nu s-a putut instala!
        set /a ERORI+=1
    ) else (
        echo [OK] PySide6 OK
    )
) else (
    echo [OK] PySide6 OK
)

:: Verificare explicita
python -c "import PySide6; print('[OK] PySide6 verificat:', PySide6.__version__)"
if %errorlevel% neq 0 (
    echo [EROARE] PySide6 nu functioneaza dupa instalare!
    set /a ERORI+=1
)

:: ── 6. Iconita ───────────────────────────────────────────────
echo [*] Generez iconita...
if not exist "%CALE%icon.svg" (
    python -c "
content = '''<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 256 256\">
  <rect width=\"256\" height=\"256\" rx=\"64\" fill=\"#a81cff\"/>
  <path d=\"M96 72 L196 128 L96 184 Z\" fill=\"white\"/>
</svg>'''
with open(r'%CALE%icon.svg', 'w') as f:
    f.write(content)
print('[OK] Iconita creata')
"
)
echo [OK] Iconita OK

:: ── 7. Shortcut pe Desktop ──────────────────────────────────
echo [*] Creez scurtatura pe Desktop...
python -m pip install pywin32 -q >nul 2>&1
python -c "
import os, sys
try:
    from win32com.client import Dispatch
    shell = Dispatch('WScript.Shell')
    desktop = shell.SpecialFolders('Desktop')
    sc = shell.CreateShortCut(os.path.join(desktop, 'YTMP3 Downloader.lnk'))
    sc.Targetpath = sys.executable
    sc.Arguments = r'\"' + r'%CALE%app.py' + r'\"'
    sc.WorkingDirectory = r'%CALE%'
    sc.Description = 'YTMP3 - Descarca muzica de pe YouTube'
    sc.save()
    print('[OK] Scurtatura pe Desktop creata')
except Exception as e:
    print('[!] Scurtatura nu s-a creat:', e)
"

:: ── Rezultat final ───────────────────────────────────────────
echo.
if %ERORI% gtr 0 (
    echo [!] Setup terminat cu %ERORI% erori.
    echo     Verifica mesajele de mai sus.
    echo.
    set /p CONTINUA="Vrei sa incerc sa pornesc oricum? (y/n): "
    if /i not "%CONTINUA%"=="y" (
        pause
        exit /b 1
    )
) else (
    echo: > "%SETUP_DONE%"
    echo =======================================
    echo    Setup complet! Totul e pregatit.
    echo    Data viitoare porneste instant.
    echo =======================================
)

echo.
echo Pornesc aplicatia...
echo.

python "%CALE%app.py"
if %errorlevel% neq 0 (
    echo.
    echo [EROARE] Aplicatia s-a inchis cu eroare.
    del "%SETUP_DONE%" >nul 2>&1
    pause
)