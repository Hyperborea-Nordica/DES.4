@echo off
REM Quick build script for DES Utility on Windows
REM Attempts to use available compiler (GCC or MSVC)

echo ========================================
echo DES Utility - Quick Build Script
echo ========================================
echo.

REM Try GCC first
where gcc >nul 2>nul
if %ERRORLEVEL% EQU 0 (
    echo Using GCC compiler...
    gcc -O3 -Wall -o desutil.exe desutil.c fastdes.c
    if %ERRORLEVEL% EQU 0 (
        echo.
        echo Build successful with GCC!
        echo Executable: desutil.exe
        goto :success
    ) else (
        echo GCC compilation failed!
        goto :error
    )
)

REM Try MinGW
where mingw32-make >nul 2>nul
if %ERRORLEVEL% EQU 0 (
    echo Using MinGW...
    mingw32-make -f Makefile.win
    if %ERRORLEVEL% EQU 0 (
        echo.
        echo Build successful with MinGW!
        goto :success
    ) else (
        echo MinGW build failed!
        goto :error
    )
)

REM Try MSVC
where cl >nul 2>nul
if %ERRORLEVEL% EQU 0 (
    echo Using Microsoft Visual C++...
    cl /O2 /W3 /D_CRT_SECURE_NO_WARNINGS /Fedesutil.exe desutil.c fastdes.c
    if %ERRORLEVEL% EQU 0 (
        echo.
        echo Build successful with MSVC!
        echo Cleaning up intermediate files...
        del *.obj 2>nul
        goto :success
    ) else (
        echo MSVC compilation failed!
        goto :error
    )
)

echo.
echo ERROR: No suitable compiler found!
echo.
echo Please install one of the following:
echo   - MinGW (recommended): https://www.mingw-w64.org/
echo   - GCC (via MSYS2): https://www.msys2.org/
echo   - Visual Studio (with C++ tools): https://visualstudio.microsoft.com/
echo.
goto :end

:success
echo.
echo To test the utility, run:
echo   desutil.exe -h
echo.
echo Quick test:
echo   echo Hello World ^> test.txt
echo   desutil.exe -e -p password test.txt encrypted.bin
echo   desutil.exe -d -p password encrypted.bin result.txt
echo   type result.txt
echo.
goto :end

:error
echo.
echo Build failed! Check error messages above.
echo.
goto :end

:end
pause

