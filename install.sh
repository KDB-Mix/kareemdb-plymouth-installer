#!/usr/bin/env bash

if [[ $(id -u) -ne 0 ]];then
    echo "Please run the script as sudo"
    exit 1
fi

echo "Installing dependecies"
tmpdir=$(mktemp -d)
cd $tmpdir

if command -v pacman >/dev/null 2>&1;then
    pacman -Sy --needed tar plymouth curl
elif command -v apt >/dev/null 2>&1;then
    apt update && apt install -y plymouth plymouth-themes tar curl
elif command -v dnf >/dev/null 2>&1;then
    dnf install -y plymouth plymouth-system-theme tar curl
else
    echo "Install tar, curl and plymouth if the script gave an error"
fi
