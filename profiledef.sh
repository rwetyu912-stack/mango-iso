#!/usr/bin/env bash
# archiso profile definition for mango-desktop
# Build: sudo mkarchiso -v -w /tmp/archiso-build -o ~/out ./

iso_name="archlinux-mango"
iso_label="ARCHLINUX_MANGO"
iso_publisher="MangoWC Desktop <https://github.com/rwetyu912-stack/mango-dotfiles>"
iso_application="Arch Linux MangoWC Live/Install"
iso_version=$(date +%Y.%m.%d)
install_dir="arch"
bootmodes=('uefi.systemd-boot')
arch="x86_64"
pacman_conf="pacman.conf"
airootfs_image_type="erofs"
airootfs_image_tool_options=(-zlz4hc,12)
# file_permissions sengaja kosong: mkarchiso yang atur sendiri.
# Entry lama (/root, /etc/shadow, /etc/gshadow) cuma bikin warning
# "file does not exist" karena dibuat belakangan sama pacman.