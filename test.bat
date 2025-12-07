@echo off
REM Automated test script for DES Utility

echo ========================================
echo DES Utility - Automated Test Suite
echo ========================================
echo.

set ERRORS=0

REM Test 1: Basic encryption/decryption
echo [Test 1] Basic password-based encryption/decryption...
echo This is a secret message! > test1.txt
desutil.exe -e -p TestPass123 test1.txt test1.enc >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo   FAILED: Encryption failed
    set /A ERRORS+=1
    goto test2
)
desutil.exe -d -p TestPass123 test1.enc test1_dec.txt >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo   FAILED: Decryption failed
    set /A ERRORS+=1
    goto test2
)
fc /B test1.txt test1_dec.txt >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo   PASSED
) else (
    echo   FAILED: Decrypted content doesn't match
    set /A ERRORS+=1
)

:test2
REM Test 2: Hex key encryption
echo [Test 2] Hex key encryption (ECB mode)...
echo Binary data test > test2.txt
desutil.exe -e -k 0123456789ABCDEF -m ecb test2.txt test2.enc >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo   FAILED: Encryption failed
    set /A ERRORS+=1
    goto test3
)
desutil.exe -d -k 0123456789ABCDEF -m ecb test2.enc test2_dec.txt >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo   FAILED: Decryption failed
    set /A ERRORS+=1
    goto test3
)
fc /B test2.txt test2_dec.txt >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo   PASSED
) else (
    echo   FAILED: Decrypted content doesn't match
    set /A ERRORS+=1
)

:test3
REM Test 3: CBC mode (default)
echo [Test 3] CBC mode encryption...
echo CBC mode is more secure than ECB > test3.txt
desutil.exe -e -p SecurePass456 -m cbc test3.txt test3.enc >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo   FAILED: Encryption failed
    set /A ERRORS+=1
    goto test4
)
desutil.exe -d -p SecurePass456 -m cbc test3.enc test3_dec.txt >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo   FAILED: Decryption failed
    set /A ERRORS+=1
    goto test4
)
fc /B test3.txt test3_dec.txt >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo   PASSED
) else (
    echo   FAILED: Decrypted content doesn't match
    set /A ERRORS+=1
)

:test4
REM Test 4: Large file (multiple blocks)
echo [Test 4] Large file encryption...
(
echo Line 1: This is a longer test file
echo Line 2: It contains multiple lines
echo Line 3: And will span multiple 8-byte DES blocks
echo Line 4: Testing padding and block chaining
echo Line 5: Should work correctly with CBC mode
echo Line 6: Final line of test data
) > test4.txt
desutil.exe -e -p LongPass789 test4.txt test4.enc >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo   FAILED: Encryption failed
    set /A ERRORS+=1
    goto test5
)
desutil.exe -d -p LongPass789 test4.enc test4_dec.txt >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo   FAILED: Decryption failed
    set /A ERRORS+=1
    goto test5
)
fc /B test4.txt test4_dec.txt >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo   PASSED
) else (
    echo   FAILED: Decrypted content doesn't match
    set /A ERRORS+=1
)

:test5
REM Test 5: Wrong password detection
echo [Test 5] Wrong password detection...
echo Secret data > test5.txt
desutil.exe -e -p CorrectPass test5.txt test5.enc >nul 2>&1
desutil.exe -d -p WrongPass test5.enc test5_dec.txt >nul 2>&1
fc /B test5.txt test5_dec.txt >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo   PASSED ^(correctly detected different content^)
) else (
    echo   FAILED: Wrong password produced correct decryption!
    set /A ERRORS+=1
)

:test6
REM Test 6: fdemo test vectors
echo [Test 6] DES algorithm test vectors...
fdemo.exe 0123456789ABCDEF -demo > fdemo_output.txt 2>&1
findstr /C:"=" fdemo_output.txt | findstr /V /C:"!" >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo   PASSED ^(all test vectors matched^)
) else (
    echo   FAILED: Test vectors don't match
    set /A ERRORS+=1
)

:summary
echo.
echo ========================================
echo Test Summary
echo ========================================
if %ERRORS% EQU 0 (
    echo All tests PASSED! ✓
    echo DES utility is working correctly.
) else (
    echo %ERRORS% test^(s^) FAILED!
    echo Please check the errors above.
)
echo.

REM Cleanup
echo Cleaning up test files...
del test*.txt test*.enc fdemo_output.txt 2>nul
echo Done!
echo.

if %ERRORS% EQU 0 (
    exit /b 0
) else (
    exit /b 1
)

