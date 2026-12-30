#!/usr/bin/env bash
cd "${BASH_SOURCE%/*}" || exit 1

is_installed() {
    dpkg -s "$1" &>/dev/null
    return $?
}

names=()
urls=()
nonurls=()
load_config() {
    while read -r name url; do
        [ "$name" == '' ] && continue
        is_installed "$name" && continue

        if [ "$url" == '' ]; then
            nonurls+=("$name")
        else
            names+=("$name")
            urls+=("$url")
        fi
    done < ../config/apt.txt
}

install_apt_packages() {
    [ "${#nonurls[@]}" -eq 0 ] && return

    echo "Installing basic applications via package manager..."
    sudo apt install "${nonurls[@]}" -y || exit 1
}

failed_web_packages=()
success_web_packages=()
install_web_packages() {
    [ "${#urls[@]}" -eq 0 ] && return

    echo "Downloading extra applications from the web..."

    for i in "${#urls[@]}"; do
        [ "${urls[$i]}" == '' ] && continue

        if ! wget "${urls[$i]}" -O "./${names[$i]}.deb"; then
            failed_web_packages+=("${urls[$i]}")
        else
            success_web_packages+=("./${names[$i]}.deb")
        fi
    done

    [ "${#success_web_packages[@]}" -gt 0 ] && sudo apt install "${success_web_packages[@]}" -y

    rm -f "${success_web_packages[@]}"

    if [ "${#failed_web_packages[@]}" -gt 0 ]; then
        echo -e "\033[0;31mERROR: The following web packages could not be downloaded, and thus were not installed:\033[0m"
        for i in "${failed_web_packages[@]}"; do
            echo "    $i"
        done
    fi
}

install_snap_packages() {
    if ! is_installed snap; then
        echo "ERROR: Snap is not installed. Skipping snap installs."
        return 1
    fi

    for i in $(cat ../config/snap.txt); do
        sudo snap install "$i" --classic
    done
}

install_flatpak_packages() {
    if ! is_installed flatpak; then
        echo "ERROR: Flatpak is not installed. Skipping flatpak installs."
        return 1
    fi

    sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

    for i in $(cat ../config/flatpak.txt); do
        sudo flatpak install "$i" -y
    done
}

# First update apt and upgrade any packages
sudo apt update
sudo apt upgrade -y

# Run simple installs
load_config
install_apt_packages
install_web_packages
install_snap_packages

# Install applications that are more manual
rustup default stable
./install/mongodb.sh
./install/mullvad.sh
./install/noisetorch.sh

# Remove unneeded packages
sudo apt autoremove -y
