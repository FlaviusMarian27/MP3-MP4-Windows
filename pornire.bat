@echo off
chcp 65001 >nul 2>&1
cls

echo =======================================
echo           YTMP3 Downloader
echo =======================================
echo.

set "CALE=%~dp0"
set "SETUP_DONE=%CALE%.setup_done"
set "PY=py"

if exist "%SETUP_DONE%" goto :ruleaza

echo Prima rulare - instalare dependinte...
echo.

echo [1/3] Actualizez pip...
%PY% -m pip install --upgrade pip -q --no-warn-script-location

echo [2/3] Instalez yt-dlp...
%PY% -m pip install --upgrade yt-dlp -q --no-warn-script-location

echo [3/3] Instalez PySide6...
echo       Te rog asteapta 1-2 minute, chiar daca pare ca sta pe loc...
%PY% -m pip install PySide6 -q --no-warn-script-location
if errorlevel 1 goto :err_pyside

:verifica_ffmpeg
if not exist "%CALE%ffmpeg.exe" (
    echo.
    echo [ATENTIE] ffmpeg.exe nu este in folder! 
    echo Nu uita sa il descarci si sa il pui langa aplicatie.
    echo.
)

:shortcut
echo Creez iconita si scurtatura...

set "SC=%TEMP%\ytmp3_setup.vbs"
set "APP=%CALE%app.py"
set "ICO=%CALE%icon.svg"

:: Folosim ^& pentru a nu bloca consola CMD a Windows-ului
echo Dim fso, oShell, sDesktop, oSC > "%SC%"
echo Set fso = CreateObject("Scripting.FileSystemObject") >> "%SC%"
echo Set oShell = CreateObject("WScript.Shell") >> "%SC%"

echo Dim svgPath >> "%SC%"
echo svgPath = "%CALE%icon.svg" >> "%SC%"
echo If Not fso.FileExists(svgPath) Then >> "%SC%"
echo     Dim svgContent >> "%SC%"
echo     svgContent = "<svg xmlns=" ^& Chr(34) ^& "http://www.w3.org/2000/svg" ^& Chr(34) ^& " viewBox=" ^& Chr(34) ^& "0 0 256 256" ^& Chr(34) ^& "><rect width=" ^& Chr(34) ^& "256" ^& Chr(34) ^& " height=" ^& Chr(34) ^& "256" ^& Chr(34) ^& " rx=" ^& Chr(34) ^& "64" ^& Chr(34) ^& " fill=" ^& Chr(34) ^& "#a81cff" ^& Chr(34) ^& "/><path d=" ^& Chr(34) ^& "M96 72 L196 128 L96 184 Z" ^& Chr(34) ^& " fill=" ^& Chr(34) ^& "white" ^& Chr(34) ^& "/></svg>" >> "%SC%"
echo     Dim f : Set f = fso.CreateTextFile(svgPath, True) >> "%SC%"
echo     f.Write svgContent >> "%SC%"
echo     f.Close >> "%SC%"
echo End If >> "%SC%"

echo sDesktop = oShell.SpecialFolders("Desktop") >> "%SC%"
echo Set oSC = oShell.CreateShortcut(sDesktop ^& "\YTMP3 Downloader.lnk") >> "%SC%"
echo oSC.TargetPath = "pyw.exe" >> "%SC%"
echo oSC.Arguments = Chr(34) ^& "%APP%" ^& Chr(34) >> "%SC%"
echo oSC.WorkingDirectory = "%CALE%" >> "%SC%"
echo oSC.IconLocation = "%ICO%" >> "%SC%"
echo oSC.Save >> "%SC%"

cscript //nologo "%SC%"
del "%SC%" >nul 2>&1

echo: > "%SETUP_DONE%"
echo.
echo Setup complet! Pornesc aplicatia...
echo.

:ruleaza
:: Folosim start "" pyw ca fereastra neagra de terminal sa se inchida definitiv dupa pornire
start "" pyw "%CALE%app.py"
exit /b 0

:err_pyside
echo [EROARE] PySide6 nu s-a instalat! Verifica internetul.
pause
exit /b 1