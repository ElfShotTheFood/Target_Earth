@echo off
setlocal enabledelayedexpansion
cls

:: ==========================================
:: USER SETTINGS
:: ==========================================
set PROJECT_NAME=target_earth
set PROJECT_EXE=%PROJECT_NAME%.prg
set DEBUG_FILE=%PROJECT_NAME%.dbg
set CONFIG_FILE=linker.cfg
set LABEL_FILE=vice_labels.lbl
set TOOLCHAIN_DIR=C:\Users\Brad\Downloads\cc65-snapshot-win32\bin

:: If VICE is not in your system PATH, replace "xpet" with the full path to your xpet.exe
:: e.g., set VICE_EMU="C:\Tools\VICE\xpet.exe"
set VICE_EMU=c:\Users\Brad\Downloads\GTK3VICE-3.10-win64\bin\xpet

:: ==========================================
:: 1. CLEAN CLEANUP
:: ==========================================
echo [1/4] Cleaning old build files...
if exist %PROJECT_EXE% del %PROJECT_EXE%
if exist %LABEL_FILE% del %LABEL_FILE%
if exist *.o del *.o
if exist *.lst del *.lst

:: ==========================================
:: 2. ASSEMBLY PHASE
:: ==========================================
echo [2/4] Assembling source files...

:: Loop through every .asm file in the directory automatically
for %%f in (*.asm) do (
    echo   - Assembling: %%f
    %TOOLCHAIN_DIR%\ca65 -g -l %%~nf.lst %%f -o %%~nf.o
    if !errorlevel! neq 0 (
        echo [ERROR] Assembly failed on file: %%f
        pause
        exit /b !errorlevel!
    )
)

:: ==========================================
:: 3. LINKING PHASE
:: ==========================================
echo [3/4] Linking object files into %PROJECT_EXE%...

:: Gather all generated .o files into a variable
set OBJECT_FILES=
for %%o in (*.o) do (
    set OBJECT_FILES=!OBJECT_FILES! %%o
)

:: Run the linker
%TOOLCHAIN_DIR%\ld65 -C %CONFIG_FILE% -Ln %LABEL_FILE% -m %PROJECT_NAME%.map --dbgfile %DEBUG_FILE% -o %PROJECT_EXE% %OBJECT_FILES%

if %errorlevel% neq 0 (
    echo [ERROR] Linking failed!
    pause
    exit /b %errorlevel%
)

echo [SUCCESS] Build completed flawlessly.
echo           Generated listing (.lst) files for all sources.
echo           Generated debug labels: %LABEL_FILE%
echo           Generated debug file: %DEBUG_FILE%

:: ==========================================
:: 4. EMULATION & DEBUGGING PHASE
:: ==========================================
:: echo [4/4] Launching VICE PET Emulator with debug symbols...

:: Launch xpet, automatically loading the program and mapping the label file
:: start "" %VICE_EMU% -moncommands %LABEL_FILE% %PROJECT_EXE%

endlocal
