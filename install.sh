#!/usr/bin/env bash
set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "[*] Instalando paquetes base del entorno..."
sudo apt update
sudo apt install -y \
    bspwm sxhkd polybar kitty rofi picom feh xclip \
    bat zsh zsh-autosuggestions zsh-syntax-highlighting \
    fonts-font-awesome git wget unzip wmname imagemagick net-tools

if command -v batcat >/dev/null 2>&1 && [ ! -e /usr/local/bin/bat ]; then
    sudo ln -sf "$(command -v batcat)" /usr/local/bin/bat
fi

VIRT_TYPE=$(systemd-detect-virt 2>/dev/null || echo "none")
echo "[*] Entorno detectado: $VIRT_TYPE"

case "$VIRT_TYPE" in
    vmware)
        echo "[*] Instalando herramientas de integración para VMware..."
        sudo apt install -y open-vm-tools-desktop
        ;;
    kvm|qemu)
        echo "[*] Instalando herramientas de integración para KVM/QEMU..."
        sudo apt install -y spice-vdagent qemu-guest-agent
        ;;
    oracle)
        echo "[*] Instalando herramientas de integración para VirtualBox..."
        sudo apt install -y virtualbox-guest-x11
        ;;
    *)
        echo "[*] Ejecución física o hipervisor no estándar; omitiendo guest-tools."
        ;;
esac

BACKUP_DIR="$HOME/.dotfiles_backup_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP_DIR" "$HOME/.config" "$HOME/Wallpapers"
for dir in bspwm sxhkd polybar kitty rofi picom bin; do
    [ -d "$HOME/.config/$dir" ] && mv "$HOME/.config/$dir" "$BACKUP_DIR/"
done
[ -f "$HOME/.zshrc" ] && cp "$HOME/.zshrc" "$BACKUP_DIR/"

echo "[*] Desplegando configuraciones, fondos y fuentes..."
cp -r "$REPO_DIR/config/"* "$HOME/.config/"
cp -rf "$REPO_DIR/wallpapers/." "$HOME/Wallpapers/" 2>/dev/null || true

sudo mkdir -p /usr/local/share/fonts
sudo cp -rf "$REPO_DIR/fonts/." /usr/local/share/fonts/ 2>/dev/null || true
sudo fc-cache -f

if [ ! -d "$HOME/powerlevel10k" ] && [ ! -d /usr/share/zsh-theme-powerlevel10k ]; then
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$HOME/powerlevel10k"
fi

[ -f "$REPO_DIR/zsh/zshrc" ] && cp "$REPO_DIR/zsh/zshrc" "$HOME/.zshrc"
[ -f "$REPO_DIR/zsh/p10k.zsh" ] && cp "$REPO_DIR/zsh/p10k.zsh" "$HOME/.p10k.zsh"

if [ -d "$HOME/powerlevel10k" ]; then
    sed -i 's|/usr/share/zsh-theme-powerlevel10k/powerlevel10k.zsh-theme|$HOME/powerlevel10k/powerlevel10k.zsh-theme|g' "$HOME/.zshrc"
fi

chmod +x "$HOME/.config/bspwm/bspwmrc"
chmod +x "$HOME/.config/polybar/launch.sh"
chmod +x "$HOME/.config/polybar/scripts/"* 2>/dev/null || true
chmod +x "$HOME/.config/bspwm/scripts/"* 2>/dev/null || true
chmod +x "$HOME/.config/rofi/launcher/"* 2>/dev/null || true

if [ "$SHELL" != "$(command -v zsh)" ]; then
    chsh -s "$(command -v zsh)"
fi

# Configurar Zsh y Powerlevel10k también para el usuario root (sudo su)
sudo chsh -s "$(command -v zsh)" root
sudo ln -sf "$HOME/.zshrc" /root/.zshrc
[ -f "$HOME/.p10k.zsh" ] && sudo ln -sf "$HOME/.p10k.zsh" /root/.p10k.zsh
[ -d "$HOME/powerlevel10k" ] && sudo ln -sfn "$HOME/powerlevel10k" /root/powerlevel10k

echo "[+] Instalación completada. Cierra sesión y selecciona 'bspwm' al iniciar."
