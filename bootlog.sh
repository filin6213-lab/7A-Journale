#!/bin/bash
# Подробный лог при загрузке
set -euo pipefail

sudo cp /etc/default/grub /etc/default/grub.bak
sudo sed -i 's/^GRUB_CMDLINE_LINUX_DEFAULT=.*/GRUB_CMDLINE_LINUX_DEFAULT="loglevel=7 systemd.show_status=true"/' /etc/default/grub
sudo grub-mkconfig -o /boot/grub/grub.cfg

echo "Готово. Перезагрузитесь: reboot"
