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
# mkarchiso menyalin airootfs dengan --no-preserve=mode, jadi SEMUA file
# custom ke-reset ke 0644 kecuali yang didaftarkan di file_permissions ini.
# Executable (installer + script user di skel) wajib masuk sini, kalau tidak
# di sistem live/install kena "Permission denied".
file_permissions=(
  ["/usr/local/bin/mango-install"]="0:0:755"
  ["/etc/skel/.local/bin/clip-show"]="0:0:755"
  ["/etc/skel/.local/bin/papirus-orange"]="0:0:755"
  ["/etc/skel/.local/bin/powermenu"]="0:0:755"
  ["/etc/skel/.local/bin/rec-toggle"]="0:0:755"
  ["/etc/skel/.local/bin/shot"]="0:0:755"
  ["/etc/skel/.local/bin/vol-osd"]="0:0:755"
  ["/etc/skel/.local/bin/waybar-cpu"]="0:0:755"
  ["/etc/skel/.local/bin/waybar-focus"]="0:0:755"
  ["/etc/skel/.local/bin/waybar-notif"]="0:0:755"
  ["/etc/skel/.local/bin/waybar-window"]="0:0:755"
)