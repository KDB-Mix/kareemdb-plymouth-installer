#!/usr/bin/env bash

if [[ $(id -u) -ne 0 ]];then
    echo "Please run the script as sudo"
    exit 1
fi

tmpdir=$(mktemp -d)
cd $tmpdir
trap 'rm -rf "$tmpdir"' EXIT

echo ""
echo "Installing dependecies"
echo ""

if command -v pacman >/dev/null 2>&1;then
    pacman -Sy --needed tar plymouth curl
elif command -v apt >/dev/null 2>&1;then
    apt update && apt install -y plymouth plymouth-themes tar curl
elif command -v dnf >/dev/null 2>&1;then
    dnf install -y plymouth plymouth-system-theme tar curl
else
    echo "Install tar, curl and plymouth if the script gave an error"
    exit 1
fi

echo ""
echo "Downloading the theme from https://github.com/KDB-Mix/kareemdb-plymouth-installer/raw/refs/heads/master/kareemdb_plymouth.tar.gz"
echo ""

curl -fL -# -O "https://github.com/KDB-Mix/kareemdb-plymouth-installer/raw/refs/heads/master/kareemdb_plymouth.tar.gz"

if [[ ! -s "kareemdb_plymouth.tar.gz" ]]; then
    echo "Didn't download successfully"
    exit 1
fi

echo ""
echo "Extracting to /usr/share/plymouth/themes"
echo ""

mkdir -p /usr/share/plymouth/themes
tar -xf kareemdb_plymouth.tar.gz -C /usr/share/plymouth/themes/

if [[ ! -s "/usr/share/plymouth/themes/kareemdb_plymouth" ]]; then
    echo "Extract unsuccessful"
    exit 1
fi

if [[ ! -s "/usr/share/plymouth/themes/kareemdb_plymouth/kareemdb_plymouth.plymouth" ]]; then
    echo "Extract unsuccessful"
    exit 1
fi

echo ""
echo "Applying theme"
echo ""

plymouth-set-default-theme kareemdb_plymouth

echo ""
echo "Generating initramfs"
echo ""

if command -v mkinitcpio >/dev/null 2>&1;then
    mkinitcpio -P
elif command -v initramfs-tools >/dev/null 2>&1;then
    update-initramfs -u
elif command -v dracut >/dev/null 2>&1;then
    dracut --force --regenerate-all
else
    echo "Didn't find initramfs generator. Generate initramfs yourself then run sudo plymouth-set-default-theme -R kareemdb_plymouth"
    echo "Also add \"quite splash\" options to your bootloader"
    exit 1
fi

echo ""
echo "Don't forget to add \"quite splash\" options to your bootloader"
echo ""
echo "If any uncaught error happened, install manually, or forget it"
