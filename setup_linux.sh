#!/bin/bash

echo "========================================"
echo "YouTube Selenium Automation Setup"
echo "Linux Environment Setup Script"
echo "========================================"
echo

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

detect_distro() {
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        DISTRO=$ID
        VERSION=$VERSION_ID
    elif [ -f /etc/redhat-release ]; then
        DISTRO="rhel"
    elif [ -f /etc/debian_version ]; then
        DISTRO="debian"
    else
        DISTRO="unknown"
    fi
    echo "Detected distribution: $DISTRO"
}

update_packages() {
    echo "Updating package manager..."
    case $DISTRO in
        ubuntu|debian)
            sudo apt update && sudo apt upgrade -y
            ;;
        fedora)
            sudo dnf update -y
            ;;
        centos|rhel)
            sudo yum update -y
            ;;
        *)
            print_warning "Unknown distribution. Please update your package manager manually."
            ;;
    esac
}

install_python() {
    echo "Checking Python installation..."
    
    if command -v python3 &> /dev/null; then
        PYTHON_VERSION=$(python3 --version 2>&1)
        print_success "Python is already installed: $PYTHON_VERSION"
        
        if command -v pip3 &> /dev/null; then
            print_success "pip3 is available"
        else
            echo "Installing pip3..."
            case $DISTRO in
                ubuntu|debian)
                    sudo apt install python3-pip -y
                    ;;
                fedora)
                    sudo dnf install python3-pip -y
                    ;;
                centos|rhel)
                    sudo yum install python3-pip -y
                    ;;
            esac
        fi
    else
        echo "Installing Python 3..."
        case $DISTRO in
            ubuntu|debian)
                sudo apt install python3 python3-pip -y
                ;;
            fedora)
                sudo dnf install python3 python3-pip -y
                ;;
            centos|rhel)
                sudo yum install python3 python3-pip -y
                ;;
            *)
                print_error "Cannot install Python automatically. Please install Python 3 manually."
                exit 1
                ;;
        esac
    fi
}

install_chrome() {
    echo "Checking Google Chrome installation..."
    
    if command -v google-chrome &> /dev/null; then
        CHROME_VERSION=$(google-chrome --version 2>/dev/null)
        print_success "Google Chrome is already installed: $CHROME_VERSION"
        return 0
    fi
    
    echo "Installing Google Chrome..."
    case $DISTRO in
        ubuntu|debian)
            wget -q -O - https://dl.google.com/linux/linux_signing_key.pub | sudo apt-key add -
            echo "deb [arch=amd64] http://dl.google.com/linux/chrome/deb/ stable main" | sudo tee /etc/apt/sources.list.d/google-chrome.list
            sudo apt update
            sudo apt install google-chrome-stable -y
            ;;
        fedora)
            sudo tee /etc/yum.repos.d/google-chrome.repo <<EOF
[google-chrome]
name=google-chrome
baseurl=http://dl.google.com/linux/chrome/rpm/stable/x86_64
enabled=1
gpgcheck=1
gpgkey=https://dl.google.com/linux/linux_signing_key.pub
EOF
            sudo dnf install google-chrome-stable -y
            ;;
        centos|rhel)
            sudo tee /etc/yum.repos.d/google-chrome.repo <<EOF
[google-chrome]
name=google-chrome
baseurl=http://dl.google.com/linux/chrome/rpm/stable/x86_64
enabled=1
gpgcheck=1
gpgkey=https://dl.google.com/linux/linux_signing_key.pub
EOF
            sudo yum install google-chrome-stable -y
            ;;
        *)
            print_warning "Cannot install Chrome automatically for your distribution."
            print_warning "Please install Google Chrome manually from https://www.google.com/chrome/"
            return 1
            ;;
    esac
    
    if command -v google-chrome &> /dev/null; then
        CHROME_VERSION=$(google-chrome --version 2>/dev/null)
        print_success "Google Chrome installed successfully: $CHROME_VERSION"
    else
        print_error "Chrome installation failed"
        return 1
    fi
}

install_python_deps() {
    echo "Installing Python dependencies..."
    
    python3 -m pip install --upgrade pip --user
    
    python3 -m pip install selenium webdriver-manager --user
    
    if [ $? -eq 0 ]; then
        print_success "Python dependencies installed successfully"
    else
        print_error "Failed to install Python dependencies"
        exit 1
    fi
}

test_chromedriver() {
    echo "Testing ChromeDriver setup..."
    
    cat > test_chromedriver.py << 'EOF'
import sys
from selenium import webdriver
from selenium.webdriver.chrome.options import Options
from webdriver_manager.chrome import ChromeDriverManager
from selenium.webdriver.chrome.service import Service

try:
    chrome_options = Options()
    chrome_options.add_argument("--headless")
    chrome_options.add_argument("--no-sandbox")
    chrome_options.add_argument("--disable-dev-shm-usage")
    service = Service(ChromeDriverManager().install())
    driver = webdriver.Chrome(service=service, options=chrome_options)
    driver.get("https://www.google.com")
    print("✓ ChromeDriver setup successful!")
    driver.quit()
except Exception as e:
    print(f"✗ ChromeDriver setup failed: {e}")
    sys.exit(1)
EOF
    
    python3 test_chromedriver.py
    
    if [ $? -eq 0 ]; then
        print_success "ChromeDriver test passed"
        rm -f test_chromedriver.py
    else
        print_error "ChromeDriver test failed"
        rm -f test_chromedriver.py
        echo
        echo "This might be due to:"
        echo "1. Chrome not properly installed"
        echo "2. Network connectivity issues"
        echo "3. Missing system dependencies"
        echo
        echo "Try installing additional dependencies:"
        case $DISTRO in
            ubuntu|debian)
                echo "sudo apt install xvfb"
                ;;
            fedora)
                echo "sudo dnf install xorg-x11-server-Xvfb"
                ;;
            centos|rhel)
                echo "sudo yum install xorg-x11-server-Xvfb"
                ;;
        esac
        exit 1
    fi
}

setup_virtual_display() {
    echo "Checking if virtual display is needed..."
    
    if [ -z "$DISPLAY" ]; then
        print_warning "No display detected. Installing virtual display support..."
        case $DISTRO in
            ubuntu|debian)
                sudo apt install xvfb -y
                ;;
            fedora)
                sudo dnf install xorg-x11-server-Xvfb -y
                ;;
            centos|rhel)
                sudo yum install xorg-x11-server-Xvfb -y
                ;;
        esac
        
        if [ $? -eq 0 ]; then
            print_success "Virtual display support installed"
            echo "Note: You can run scripts with: xvfb-run -a python3 script_name.py"
        fi
    else
        print_success "Display is available"
    fi
}

main() {
    echo "Starting automated setup..."
    echo
    
    if [ "$EUID" -eq 0 ]; then
        print_warning "Running as root. Some operations might behave differently."
    fi
    
    detect_distro
    echo
    
    update_packages
    echo
    
    install_python
    echo
    
    install_chrome
    echo
    
    install_python_deps
    echo
    
    setup_virtual_display
    echo
    
    test_chromedriver
    echo
    
    echo "========================================"
    print_success "Setup completed successfully!"
    echo "========================================"
    echo
    echo "You can now run the YouTube Selenium scripts:"
    echo
    echo "For headless mode (background):"
    echo "  python3 youtube_selenium_script_headless.py"
    echo
    echo "For visible browser mode:"
    echo "  python3 youtube_selenium_script.py"
    echo
    echo "If you're on a headless system, use:"
    echo "  xvfb-run -a python3 youtube_selenium_script.py"
    echo
    echo "If you encounter any issues, check the README.md file"
    echo "for detailed troubleshooting instructions."
    echo
}

main
