@echo off
:: Установка кодировки UTF-8 для корректного отображения текста
chcp 65001 > nul
setlocal enabledelayedexpansion

echo ====================================================
echo   Ren'Py Авто-Распаковщик и Декомпилятор (rpa2rpy)
echo ====================================================
echo.

:: 1. Проверка Python
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ОШИБКА] Python не найден! Установите Python 3 и добавьте его в PATH при установке.
    goto end
)

:: 2. Автоматическая установка unrpa
echo [1/5] Проверка и установка библиотеки unrpa...
pip install unrpa --quiet
echo Завершено.
echo.

:: 3. Автоматическое скачивание актуального декомпилятора (unrpyc)
set "SCRIPT_DIR=%~dp0"
set "UNRPYC_DIR=%SCRIPT_DIR%unrpyc_master"
set "UNRPYC_PATH=%UNRPYC_DIR%\unrpyc.py"

if not exist "!UNRPYC_PATH!" (
    echo [2/5] Декомпилятор не найден. Скачиваю последнюю версию с GitHub...

    :: Используем встроенный в Windows curl для скачивания zip-архива репозитория
    curl -L -s -o "%SCRIPT_DIR%unrpyc.zip" "https://github.com/CensoredUsername/unrpyc/archive/refs/heads/master.zip"

    if %errorlevel% neq 0 (
        echo [ОШИБКА] Не удалось скачать декомпилятор. Проверьте интернет-соединение.
        goto end
    )

    :: Распаковка архива средствами PowerShell
    powershell -NoProfile -Command "Expand-Archive -Path '%SCRIPT_DIR%unrpyc.zip' -DestinationPath '%SCRIPT_DIR%temp_unrpyc' -Force"

    :: Перенос содержимого в правильную папку и очистка временных файлов
    move "%SCRIPT_DIR%temp_unrpyc\unrpyc-master" "!UNRPYC_DIR!" > nul
    rmdir /s /q "%SCRIPT_DIR%temp_unrpyc"
    del /q "%SCRIPT_DIR%unrpyc.zip"

    echo Завершено. Декомпилятор успешно установлен в папку программы.
    echo.
) else (
    echo [2/5] Актуальная версия декомпилятора уже установлена.
    echo.
)

:: 4. Запрос путей у пользователя
set /p "RPA_PATH=Шаг 3: Перетащите .rpa файл в это окно (или введите путь): "
set "RPA_PATH=%RPA_PATH:"=%"

if not exist "!RPA_PATH!" (
    echo [ОШИБКА] Файл архива не найден по указанному пути: "!RPA_PATH!"
    goto end
)

set /p "OUT_DIR=Шаг 4: Введите путь к папке для распаковки ресурсов: "
set "OUT_DIR=%OUT_DIR:"=%"

echo.
echo ====================================================
echo Начинаем обработку... Это может занять некоторое время.
echo ====================================================

:: 5. Распаковка архива .rpa
echo [3/5] Распаковка .rpa архива в целевую папку...
unrpa -mp "!OUT_DIR!" "!RPA_PATH!"
if %errorlevel% neq 0 (
    echo [ОШИБКА] Не удалось распаковать архив.
    goto end
)

:: 6. Рекурсивная декомпиляция .rpyc файлов через PowerShell
echo [4/5] Декомпиляция всех .rpyc файлов во всех подпапках...
powershell -NoProfile -Command "Get-ChildItem -Path '!OUT_DIR!' -Filter *.rpyc -Recurse | ForEach-Object { & python '!UNRPYC_PATH!' $_.FullName }"

:: 7. Очистка от временных файлов .rpyc
echo [5/5] Очистка: удаление файлов .rpyc...[cite: 1]
del /s /q /f "!OUT_DIR!\*.rpyc" > nul[cite: 1]

echo.
echo ====================================================
echo [УСПЕХ] Все этапы успешно завершены![cite: 1]
echo Исходный код (.rpy) и ресурсы находятся в:[cite: 1]
echo "!OUT_DIR!"
echo ====================================================

:end
echo.
pause
