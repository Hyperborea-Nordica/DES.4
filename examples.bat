@echo off
REM Examples of using DES Utility
REM Make sure desutil.exe is built before running this script

echo ========================================
echo DES Utility - Example Demonstrations
echo ========================================
echo.

REM Check if desutil.exe exists
if not exist desutil.exe (
    echo ERROR: desutil.exe not found!
    echo Please build it first by running: build.bat
    echo.
    pause
    exit /b 1
)

echo === Example 1: Basic Encryption/Decryption ===
echo Creating test file...
echo This is a secret message that will be encrypted using DES! > example1.txt
echo Content: 
type example1.txt
echo.
echo Encrypting with password...
desutil.exe -e -p MySecretPassword -v example1.txt example1.enc
echo.
echo Decrypting...
desutil.exe -d -p MySecretPassword -v example1.enc example1_decrypted.txt
echo.
echo Decrypted content:
type example1_decrypted.txt
echo.
echo Press any key to continue to Example 2...
pause >nul

cls
echo.
echo === Example 2: Using Hex Key (ECB Mode) ===
echo Creating binary data...
echo Binary test data > example2.dat
echo.
echo Encrypting with hex key in ECB mode...
desutil.exe -e -k 133457799BBCDFF1 -m ecb -v example2.dat example2.enc
echo.
echo Decrypting...
desutil.exe -d -k 133457799BBCDFF1 -m ecb -v example2.enc example2_decrypted.dat
echo.
echo Comparing files...
fc /B example2.dat example2_decrypted.dat
if %ERRORLEVEL% EQU 0 (
    echo SUCCESS: Files match perfectly!
) else (
    echo WARNING: Files differ!
)
echo.
echo Press any key to continue to Example 3...
pause >nul

cls
echo.
echo === Example 3: CBC Mode (More Secure) ===
echo Creating confidential document...
echo CONFIDENTIAL DOCUMENT > example3.txt
echo ==================== >> example3.txt
echo Employee: John Doe >> example3.txt
echo Salary: $100,000 >> example3.txt
echo Start Date: 2025-01-01 >> example3.txt
type example3.txt
echo.
echo Encrypting with CBC mode (recommended for security)...
desutil.exe -e -p Company$ecret2025 -m cbc -v example3.txt example3.enc
echo.
echo File size comparison:
dir example3.txt example3.enc | find ".txt" | find ".enc"
echo.
echo Decrypting...
desutil.exe -d -p Company$ecret2025 -m cbc -v example3.enc example3_decrypted.txt
echo.
echo Decrypted content:
type example3_decrypted.txt
echo.
echo Press any key to continue to Example 4...
pause >nul

cls
echo.
echo === Example 4: Wrong Password Detection ===
echo Using encrypted file from Example 1...
echo.
echo Trying to decrypt with WRONG password...
desutil.exe -d -p WrongPassword example1.enc example_wrong.txt
echo.
echo Result (will be garbage):
type example_wrong.txt
echo.
echo This demonstrates why secure passwords are critical!
echo.
echo Press any key to continue to Example 5...
pause >nul

cls
echo.
echo === Example 5: Encrypting Multiple Files ===
echo Creating multiple test files...
echo Secret file 1 > multi1.txt
echo Secret file 2 > multi2.txt
echo Secret file 3 > multi3.txt
echo.
echo Encrypting all files with the same password...
set BATCH_PASSWORD=BatchTest123
for %%f in (multi*.txt) do (
    echo Encrypting %%f...
    desutil.exe -e -p %BATCH_PASSWORD% %%f %%f.enc
)
echo.
echo All files encrypted! Creating encrypted archive folder...
if not exist encrypted_archive mkdir encrypted_archive
move multi*.enc encrypted_archive\ >nul
echo.
echo Files moved to encrypted_archive\
dir encrypted_archive
echo.
echo Decrypting first file as demonstration...
desutil.exe -d -p %BATCH_PASSWORD% encrypted_archive\multi1.txt.enc multi1_restored.txt
echo Restored content:
type multi1_restored.txt
echo.
echo Press any key to continue to cleanup...
pause >nul

cls
echo.
echo === Cleanup ===
echo.
echo The following demonstration files were created:
echo   - example*.txt, example*.enc, example*_decrypted.*
echo   - multi*.txt, multi*_restored.txt
echo   - encrypted_archive\ folder
echo   - example_wrong.txt
echo.
choice /C YN /M "Do you want to delete all demonstration files"
if %ERRORLEVEL% EQU 1 (
    echo Cleaning up...
    del example*.txt example*.enc example*.dat 2>nul
    del multi*.txt 2>nul
    del example_wrong.txt 2>nul
    rmdir /S /Q encrypted_archive 2>nul
    echo Cleanup complete!
) else (
    echo Files kept for your review.
)

echo.
echo ========================================
echo Examples completed!
echo ========================================
echo.
echo Key takeaways:
echo   1. CBC mode is more secure than ECB
echo   2. Always use strong passwords
echo   3. Keep your keys/passwords safe
echo   4. DES is for educational purposes only
echo   5. Use AES for real-world applications
echo.
echo For more information, see README.md
echo.
pause

