@echo off
echo ========================================
echo YouTube Selenium Automation Setup
echo Windows Environment Setup Script
echo ========================================
echo.

REM Check if Python is installed
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Python is not installed or not in PATH
    echo Please install Python from https://www.python.org/downloads/
    echo Make sure to check "Add Python to PATH" during installation
    pause
    exit /b 1
)

echo ✓ Python is installed
python --version

REM Check if pip is available
pip --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: pip is not available
    echo Please reinstall Python with pip included
    pause
    exit /b 1
)

echo ✓ pip is available
pip --version

REM Upgrade pip to latest version
echo.
echo Upgrading pip to latest version...
python -m pip install --upgrade pip

REM Install required Python packages
echo.
echo Installing required Python packages...
pip install selenium webdriver-manager

if %errorlevel% neq 0 (
    echo ERROR: Failed to install Python packages
    pause
    exit /b 1
)

echo ✓ Python packages installed successfully

REM Check if Chrome is installed
echo.
echo Checking for Google Chrome installation...
set "chrome_path="
if exist "C:\Program Files\Google\Chrome\Application\chrome.exe" (
    set "chrome_path=C:\Program Files\Google\Chrome\Application\chrome.exe"
) else if exist "C:\Program Files (x86)\Google\Chrome\Application\chrome.exe" (
    set "chrome_path=C:\Program Files (x86)\Google\Chrome\Application\chrome.exe"
) else (
    echo WARNING: Google Chrome not found in standard locations
    echo Please install Google Chrome from https://www.google.com/chrome/
    echo.
    echo You can continue with the setup, but you'll need to install Chrome manually
    echo Press any key to continue or Ctrl+C to exit...
    pause >nul
    goto :skip_chrome_check
)

echo ✓ Google Chrome found at: %chrome_path%

REM Get Chrome version
for /f "tokens=*" %%i in ('"%chrome_path%" --version 2^>nul') do set chrome_version=%%i
echo Chrome version: %chrome_version%

:skip_chrome_check

REM Create a test script to verify ChromeDriver setup
echo.
echo Creating ChromeDriver test script...
echo import sys > test_chromedriver.py
echo from selenium import webdriver >> test_chromedriver.py
echo from selenium.webdriver.chrome.options import Options >> test_chromedriver.py
echo from webdriver_manager.chrome import ChromeDriverManager >> test_chromedriver.py
echo from selenium.webdriver.chrome.service import Service >> test_chromedriver.py
echo. >> test_chromedriver.py
echo try: >> test_chromedriver.py
echo     chrome_options = Options() >> test_chromedriver.py
echo     chrome_options.add_argument("--headless") >> test_chromedriver.py
echo     chrome_options.add_argument("--no-sandbox") >> test_chromedriver.py
echo     chrome_options.add_argument("--disable-dev-shm-usage") >> test_chromedriver.py
echo     service = Service(ChromeDriverManager().install()) >> test_chromedriver.py
echo     driver = webdriver.Chrome(service=service, options=chrome_options) >> test_chromedriver.py
echo     driver.get("https://www.google.com") >> test_chromedriver.py
echo     print("✓ ChromeDriver setup successful!") >> test_chromedriver.py
echo     driver.quit() >> test_chromedriver.py
echo except Exception as e: >> test_chromedriver.py
echo     print(f"✗ ChromeDriver setup failed: {e}") >> test_chromedriver.py
echo     sys.exit(1) >> test_chromedriver.py

REM Test ChromeDriver setup
echo.
echo Testing ChromeDriver setup...
python test_chromedriver.py

if %errorlevel% neq 0 (
    echo.
    echo ERROR: ChromeDriver test failed
    echo This might be due to:
    echo 1. Chrome not installed
    echo 2. Network connectivity issues
    echo 3. Antivirus blocking ChromeDriver
    echo.
    echo Please check the error message above and try again
    del test_chromedriver.py >nul 2>&1
    pause
    exit /b 1
)

REM Clean up test script
del test_chromedriver.py >nul 2>&1

echo.
echo ========================================
echo ✓ Setup completed successfully!
echo ========================================
echo.
echo You can now run the YouTube Selenium scripts:
echo.
echo For headless mode (background):
echo   python youtube_selenium_script_headless.py
echo.
echo For visible browser mode:
echo   python youtube_selenium_script.py
echo.
echo If you encounter any issues, check the README.md file
echo for detailed troubleshooting instructions.
echo.
pause
