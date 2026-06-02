#!/bin/bash
command_exists() {
    command -v "$1" &> /dev/null
}

if !command_exists "rokit"; then
    echo "[!] Rokit not found"
    exit 1
fi

if !command_exists "lune"; then
    echo "[!] Lune not found, installing..."
    rokit install

    if !command_exists "lune"; then
        echo "[!] Failed to install lune!"
        exit 1
    fi
fi

lune run build/Build.luau 2>&1

if [ $? -eq 0 ]; then
    echo "[!] Build with success, check \"dist\" folder"
else
    exit 1
fi