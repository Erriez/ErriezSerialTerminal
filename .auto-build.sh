#!/usr/bin/env bash

# Automatic build script
#
# To run locally, execute:
# sudo apt install doxygen graphviz texlive-latex-base texlive-latex-recommended texlive-pictures texlive-latex-extra

# Exit immediately if a command exits with a non-zero status.
set -e

echo "Starting auto-build script..."


function setup()
{
    echo "Setting up platformio..."

    # Check if of python3-venv exists
    if ! python3 -m venv --help >/dev/null 2>&1; then
        echo "ERROR: python3-venv is niet installed."
        echo "Manually execute: sudo apt install python3-venv"
        exit 1
    fi

    # Create virtualenv
    python3 -m venv .venv

    # Activate
    # shellcheck disable=SC1091
    source .venv/bin/activate

    # Install requirements.txt
    if [ -f requirements.txt ]; then
        pip3 install -r requirements.txt
    else
        echo "requirements.txt not found, skip."
        exit 1
    fi
}

function autobuild()
{
    # Set environment variables
    BOARDS_AVR="--board uno --board micro --board miniatmega328 --board nanoatmega328new --board pro16MHzatmega328 --board pro8MHzatmega328 --board megaatmega2560 --board leonardo"
    BOARDS_ARM="--board due"
    BOARDS_ESP="--board d1_mini --board nodemcuv2 --board lolin_d32"
    BOARDS_SAMD="--board sparkfun_samd21_mini_usb"
    BOARDS_STM32="--board blackpill_f103c8"

    echo "Building examples..."
    platformio ci --lib="." ${BOARDS_AVR} ${BOARDS_ARM} ${BOARDS_ESP} ${BOARDS_SAMD} ${BOARDS_STM32} examples/ErriezSerialTerminal/ErriezSerialTerminal.ino
    platformio ci --lib="." ${BOARDS_AVR} ${BOARDS_ARM} ${BOARDS_ESP} ${BOARDS_SAMD} ${BOARDS_STM32} examples/ErriezSerialTerminal_EchoAndCallback/ErriezSerialTerminal_EchoAndCallback.ino
}

function generate_doxygen()
{
    echo "Generate Doxygen HTML..."

    DOXYGEN_PDF="ErriezSerialTerminal.pdf"

    # Cleanup
    rm -rf html latex

    # Generate Doxygen HTML and Latex
    doxygen Doxyfile

    # Allow filenames starting with an underscore    
    echo "" > html/.nojekyll

    # Generate PDF when script is not running on Travis-CI
    if [[ -z ${TRAVIS_BUILD_DIR} ]]; then
        # Generate Doxygen PDF
        make -C latex

        # Copy PDF to root directory
        cp latex/refman.pdf ./${DOXYGEN_PDF}
    fi
}

setup
autobuild
generate_doxygen
