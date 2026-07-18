@echo off
:: Set UTF-8 code page for correct text display
chcp 65001 > nul
setlocal enabledelayedexpansion

echo ====================================================
echo   Ren'Py Auto-Unpacker and Decompiler (rpa2rpy)
echo ====================================================
echo.

:: 1. Check Python
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Python not found! Install Python 3 and add it to PATH during installation.
    goto end
)

:: 2. Automatically install unrpa
echo [1/5] Checking and installing the unrpa library...
pip install unrpa --quiet
echo Done.
echo.

:: 3. Automatically download the latest decompiler (unrpyc)
set "SCRIPT_DIR=%~dp0"
set "UNRPYC_DIR=%SCRIPT_DIR%unrpyc_master"
set "UNRPYC_PATH=%UNRPYC_DIR%\unrpyc.py"

if not exist "!UNRPYC_PATH!" (
    echo [2/5] Decompiler not found. Downloading the latest version from GitHub...

    :: Use Windows' built-in curl to download the repository zip archive
    curl -L -s -o "%SCRIPT_DIR%unrpyc.zip" "https://github.com/CensoredUsername/unrpyc/archive/refs/heads/master.zip"

    if %errorlevel% neq 0 (
        echo [ERROR] Failed to download the decompiler. Check your internet connection.
        goto end
    )

    :: Extract the archive using PowerShell
    powershell -NoProfile -Command "Expand-Archive -Path '%SCRIPT_DIR%unrpyc.zip' -DestinationPath '%SCRIPT_DIR%temp_unrpyc' -Force"

    :: Move the contents to the correct folder and clean up temp files
    move "%SCRIPT_DIR%temp_unrpyc\unrpyc-master" "!UNRPYC_DIR!" > nul
    rmdir /s /q "%SCRIPT_DIR%temp_unrpyc"
    del /q "%SCRIPT_DIR%unrpyc.zip"

    echo Done. The decompiler has been successfully installed in the program folder.
    echo.
) else (
    echo [2/5] The decompiler is already up to date.
    echo.
)

:: 4. Ask the user for paths
set /p "RPA_PATH=Step 3: Drag and drop the .rpa file into this window (or type the path): "
set "RPA_PATH=%RPA_PATH:"=%"

if not exist "!RPA_PATH!" (
    echo [ERROR] Archive file not found at the specified path: "!RPA_PATH!"
    goto end
)

set /p "OUT_DIR=Step 4: Enter the path to the folder for extracted resources: "
set "OUT_DIR=%OUT_DIR:"=%"

echo.
echo ====================================================
echo Starting processing... This may take some time.
echo ====================================================

:: 5. Extract the .rpa archive
echo [3/5] Extracting the .rpa archive to the target folder...
unrpa -mp "!OUT_DIR!" "!RPA_PATH!"
if %errorlevel% neq 0 (
    echo [ERROR] Failed to extract the archive.
    goto end
)

:: 6. Recursively decompile .rpyc files via PowerShell
echo [4/5] Decompiling all .rpyc files in all subfolders...
powershell -NoProfile -Command "Get-ChildItem -Path '!OUT_DIR!' -Filter *.rpyc -Recurse | ForEach-Object { & python '!UNRPYC_PATH!' $_.FullName }"

:: 7. Clean up temporary .rpyc files
echo [5/5] Cleaning up: removing .rpyc files...
del /s /q /f "!OUT_DIR!\*.rpyc" > nul

echo.
echo ====================================================
echo [SUCCESS] All steps completed successfully!
echo Source code (.rpy) and resources are located in:
echo "!OUT_DIR!"
echo ====================================================

:end
echo.
pause
