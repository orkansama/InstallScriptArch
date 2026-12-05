#!/bin/bash
set -e
ROOT=$(pwd)

# Enable [extra] repo
sudo sed -i '/^#\[extra\]/,/^#Include = \/etc\/pacman.d\/mirrorlist/ s/^#//' /etc/pacman.conf

# Install pacman packages
yay_dir_name="yay"
pacman_packages="./packages.txt"
sudo pacman -Sy --needed --noconfirm - < "$pacman_packages"

# Install yay per pacman
sudo pacman -S --needed --noconfirm base-devel git && git clone https://aur.archlinux.org/yay.git && cd $yay_dir_name && makepkg -si --noconfirm
cd $ROOT
rm -rf $yay_dir_name

# Install aur packages per yay
yay_packages="./aur-packages.txt"
yay -S --needed --noconfirm \
    --answerclean All \
    --answerdiff None \
    - < "$yay_packages"

# Clone dotfiles
projects_directory="$HOME/projects"
dotfiles_directory="$projects_directory/dotfiles"
cd $projects_directory
git clone https://github.com/orkansama/dotfiles
cd $dotfiles_directory
./automatic-symlink-creator.sh

chsh -s $(which zsh)
sudo ln -s "$dotfiles_directory/keyd" "/etc/keyd"

silent_theme_dir="/usr/share/sddm/themes/silent"

sudo cp "$ROOT/replacement_files/sddm/sddm.conf" /etc/sddm.conf
sudo cp "$ROOT/replacement_files/sddm/metadata.desktop" "$silent_theme_dir/metadata.desktop"

systemctl --user enable --now pipewire pipewire-pulse wireplumber
sudo systemctl enable keyd --now
sudo systemctl enable sddm.service
sudo systemctl enable bluetooth.service
sudo systemctl enable --now NetworkManager

printf "dont forget to change git auth to ssh!"
echo "Installation completed"
