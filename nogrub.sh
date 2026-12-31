#!/bin/bash
# Скрыть меню GRUB
set -euo pipefail

f=/etc/default/grub
sudo cp "$f" "$f.menu.bak"

set_opt() {
    if grep -q "^#\?$1=" "$f"; then
        sudo sed -i "s/^#\?$1=.*/$1=$2/" "$f"
    else
        echo "$1=$2" | sudo tee -a "$f" >/dev/null
    fi
}

set_opt GRUB_TIMEOUT 0
set_opt GRUB_TIMEOUT_STYLE hidden

sudo grub-mkconfig -o /boot/grub/grub.cfg
echo "Готово. Перезагрузитесь: reboot"
