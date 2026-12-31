#!/bin/bash
# Вход без пароля для LightDM, TTY и sudo
set -euo pipefail

U=Lenovo
id "$U" >/dev/null

# Проверяем правило sudo до установки, чтобы не сломать sudo
tmp=$(mktemp)
echo "$U ALL=(ALL:ALL) NOPASSWD: ALL" > "$tmp"
sudo visudo -cf "$tmp"
sudo install -m 440 "$tmp" /etc/sudoers.d/zz-nopasswd
rm -f "$tmp"

# LightDM
sudo groupadd -rf autologin
sudo gpasswd -a "$U" autologin
sudo mkdir -p /etc/lightdm/lightdm.conf.d
printf '[Seat:*]\nautologin-user=%s\nautologin-session=xfce\n' "$U" |
    sudo tee /etc/lightdm/lightdm.conf.d/autologin.conf >/dev/null

# TTY
sudo mkdir -p /etc/systemd/system/getty@.service.d
printf '[Service]\nExecStart=\nExecStart=-/usr/bin/agetty --autologin %s --noclear %%I $TERM\n' "$U" |
    sudo tee /etc/systemd/system/getty@.service.d/autologin.conf >/dev/null
sudo systemctl daemon-reload

# Блокировка экрана в Xfce (сработает, если запущено из графики)
if [ -n "${DISPLAY:-}" ] && command -v xfconf-query >/dev/null; then
    xfconf-query -c xfce4-screensaver -p /lock/enabled -n -t bool -s false || true
    xfconf-query -c xfce4-power-manager -p /xfce4-power-manager/lock-screen-suspend-hibernate -n -t bool -s false || true
fi

echo "Готово. Перезагрузитесь: reboot"
