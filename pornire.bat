@echo off
chcp 65001 >nul 2>&1
cls

echo =======================================
echo          YTMP3 Downloader
echo =======================================
echo.

:: Retinem calea folderului curent
set "CALE=%~dp0"
set "SETUP_DONE=%CALE%.setup_done"

:: Daca setup e gata, porneste direct
if exist "%SETUP_DONE%" (
    echo Pornesc aplicatia...
    python "%CALE%app.py"
    if %errorlevel% neq 0 (
        echo.
        echo [EROARE] Aplicatia s-a inchis cu eroare. Se reia setup-ul la urmatoarea rulare.
        del "%SETUP_DONE%" >nul 2>&1
        pause
    )
    exit /b 0
)

echo Prima rulare - instalare dependinte...
echo.

:: ── 1. Python ───────────────────────────────────────────────
echo [1/5] Verific Python...
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo       Python nu e gasit. Deschid pagina de download...
    echo.
    echo       INSTALEAZA Python de la: https://www.python.org/downloads/
    echo       IMPORTANT: Bifeaza "Add Python to PATH" la instalare!
    echo       Dupa instalare, inchide aceasta fereastra si ruleaza din nou pornire.bat
    echo.
    start https://www.python.org/downloads/
    pause
    exit /b 1
)
python --version

:: ── 2. pip ──────────────────────────────────────────────────
echo [2/5] Actualizez pip...
python -m pip install --upgrade pip -q
echo       pip OK

:: ── 3. yt-dlp ───────────────────────────────────────────────
echo [3/5] Instalez yt-dlp...
python -m pip install --upgrade yt-dlp
echo       yt-dlp OK

:: ── 4. PySide6 ──────────────────────────────────────────────
echo [4/5] Instalez PySide6 (interfata grafica)...
echo       Aceasta poate dura 2-5 minute, te rog asteapta...
python -m pip install PySide6
if %errorlevel% neq 0 (
    echo.
    echo [EROARE] PySide6 nu s-a instalat!
    echo Incearca sa rulezi din nou pornire.bat
    pause
    exit /b 1
)
echo       PySide6 OK

:: ── 5. Iconita ───────────────────────────────────────────────
echo [5/5] Generez iconita...
if not exist "%CALE%icon.svg" (
    python -c "open(r'%CALE%icon.svg','w').write('<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 256 256\"><rect width=\"256\" height=\"256\" rx=\"64\" fill=\"#a81cff\"/><path d=\"M96 72 L196 128 L96 184 Z\" fill=\"white\"/></svg>')"
)
echo       Iconita OK

:: ── Shortcut Desktop ─────────────────────────────────────────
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
    sc.save()
    print('      Scurtatura pe Desktop creata')
except Exception as e:
    print('      Scurtatura nu s-a creat:', e)
" 2>nul

:: ── Gata ─────────────────────────────────────────────────────
echo: > "%SETUP_DONE%"
echo.
echo =======================================
echo   Setup complet! Pornesc aplicatia...
echo =======================================
echo.

python "%CALE%app.py"
if %errorlevel% neq 0 (
    echo.
    echo [EROARE] Aplicatia s-a inchis cu eroare.
    del "%SETUP_DONE%" >nul 2>&1
    pause
)