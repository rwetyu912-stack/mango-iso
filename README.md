# MangoWC Arch ISO

Arch Linux live ISO dengan **TUI installer** (`mango-install`) yang otomatis
memasang MangoWC + Waybar + tema flat orange. Tanpa ricing manual.

## Struktur

```
archiso-mango/
├── airootfs/
│   ├── etc/
│   │   ├── motd                  # hint: sudo mango-install
│   │   ├── pacman.conf
│   │   ├── pacman.d/mirrorlist
│   │   └── skel/                 # dotfiles user baru
│   │       ├── .config/{waybar,mango,foot,fuzzel,mako,gtk-3.0,gtk-4.0,fish,systemd/user}
│   │       ├── .local/bin/       # shot, papirus-orange, powermenu, dll.
│   │       ├── .local/share/applications/  # launcher disembunyikan
│   │       └── wallpaper/orange.png
│   └── usr/local/
│       ├── bin/mango-install     # ← TUI installer
│       └── share/mango-install/packages  # daftar paket sistem
├── packages.x86_64               # paket untuk ISO (termasuk libnewt)
├── pacman.conf
├── profiledef.sh
├── build.sh
└── wallpaper/orange.png
```

## Build ISO

```bash
sudo pacman -S archiso
cd ~/archiso-mango
sudo ./build.sh
# → ~/out/archiso-mango/archlinux-mango-YYYY.MM.DD-x86_64.iso
```

## Test di VM

### VirtualBox

- VM: **Type Linux / Arch Linux (64-bit)**, EFI **on**
- Graphics: **VMSVGA + 3D Acceleration ON** (wajib — kalau nggak, nggak ada
  `/dev/dri/card0` dan MangoWC nggak bisa start; installer sudah punya fallback
  `WLR_RENDERER=pixman`, tapi 3D tetap disaranin)
- RAM ≥ 3 GB, vCPU 2–4
- Pasang sistem seperti biasa. Sebelum reboot **lepas ISO-nya**:
  `Devices → Optical Drives → Remove disk from virtual drive`,
  kalau nggak bakal boot ke live installer lagi.

### QEMU (CLI, lebih ringan)

```bash
qemu-system-x86_64 \
  -enable-kvm -cpu host -m 3072 -smp 4 -machine q35 \
  -drive if=pflash,format=raw,readonly=on,file=/usr/share/edk2/x64/OVMF_CODE.4m.fd \
  -drive if=pflash,format=raw,file=$HOME/vm/OVMF_VARS.fd \
  -cdrom $HOME/out/archiso-mango/archlinux-mango-*.iso \
  -nic user,model=virtio-net-pci -display gtk
```

## Flash ke USB dengan `dd` (Linux)

> ⚠️ `dd` menimpa seluruh isi device tujuan. Pastikan device yang dipilih
> adalah USB flashdisk, **bukan** disk sistem lo.

1. Verifikasi checksum ISO dulu (file `.sha512` ada di halaman Release,
   taruh di folder yang sama dengan ISO):

   ```bash
   cd ~/Downloads   # sesuaikan dengan lokasi ISO lo
   sha512sum -c archlinux-mango-2026.12.14-x86_64.iso.sha512
   ```

2. Colok USB, lalu cari device-nya (perhatikan MODEL + SIZE biar nggak salah):

   ```bash
   lsblk -o NAME,MODEL,SIZE,TYPE,MOUNTPOINTS
   ```

3. Unmount semua partisi di USB itu (ganti `sdX` dengan device lo,
   misal `sdb`):

   ```bash
   sudo umount /dev/sdX* 2>/dev/null || true
   ```

4. Tulis ISO ke USB. `bs=4M` itu titik manis buat flashdisk (nggak terlalu
   kecil kayak default 512B, nggak buang memori kayak `bs=1G`),
   `oflag=sync` + `conv=fsync` mastiin data kelar ditulis sebelum proses
   dianggap selesai, dan `status=progress` ngasih progress bar:

   ```bash
   sudo dd if=~/Downloads/archlinux-mango-2026.12.14-x86_64.iso \
     of=/dev/sdX bs=4M status=progress oflag=sync conv=fsync
   ```

5. Setelah `dd` selesai, jalankan `sync` lalu cabut USB-nya dengan aman:

   ```bash
   sync
   ```

Tips: kalau mau lebih yakin nggak salah device, cek ulang pakai
`lsblk` sebelum langkah 4. Device USB bisa juga muncul sebagai
`/dev/nvme0n1` kalau pakai enclosure NVMe — yang penting `of=` menunjuk
ke **seluruh disk** (`sdX`), bukan partisi (`sdX1`).

## Instalasi

Boot ISO → login `root` (auto-login) → jalankan:

```bash
sudo mango-install
```

`mango-install` (whiptail, penuh TUI) akan:

1. Pilih disk + konfirmasi hapus total
2. Input hostname / username / timezone / password / swap
3. Partisi GPT: EFI 1G + swap + root ext4
4. `pacstrap` paket dari `usr/local/share/mango-install/packages`
5. Salin dotfiles dari `/etc/skel` (path otomatis disesuaikan dengan username)
6. Setup locale, user, sudo, NetworkManager, Bluetooth
7. Pasang systemd-boot
8. Pasang AUR `paru-bin` + `papirus-folders`
9. Opsi auto-login tty1 → `mango` langsung jalan

Log instalasi: `/tmp/mango-install.log`.

## Paket ( AMD / Intel — generik)

- GPU AMD (Oland, Vega iGPU, Radeon) → `mesa`, `vulkan-radeon`,
  `xf86-video-amdgpu`, firmware `linux-firmware-amdgpu`
- CPU AMD → `amd-ucode`; CPU Intel → `intel-ucode` (dua-duanya disertakan)
- WiFi → `linux-firmware-realtek` + `linux-firmware-intel` di live ISO;
  `linux-firmware` meta (semua firmware) di sistem hasil install
- Audio laptop Ryzen (Raven Ridge) → `sof-firmware`
- Tidak dipasang: driver Nvidia/Nouveau, SDDM/greetd, DMS/dux, GIMP,
  npm/python-pip, ufw, smartmontools, cups, playbook AUR berat
  (pcsx2, matugen, quickshell, dll. — pasang manual kalau mau)

### Kenapa ISO lebih ringan (<2 GiB)

Asset GitHub Release maksimal **2 GiB per file**. Supaya ISO bisa di-upload
utuh, beberapa paket sengaja **tidak masuk ISO** tapi tetap dipasang oleh
`mango-install` di sistem hasil install:

- `base-devel` (gcc/binutils ~300 MiB) — masih dipakai `makepkg` di target
- `librewolf`, `mpv`, `flatpak`, `imagemagick`, `zathura`, `xarchiver`,
  `gvfs`, `thunar-archive-plugin`
- `linux-firmware` meta → diganti `linux-firmware-amdgpu`, `-other`,
  `-realtek`, `-intel` saja
- `ttf-jetbrains-mono-nerd` (~232 MiB) → `ttf-hack-nerd` (~32 MiB)

Jadi live ISO fokus ke installer + desktop ringan; aplikasi lengkapnya
masuk setelah install.

## Customize

- `packages.x86_64` — paket di ISO
- `airootfs/usr/local/share/mango-install/packages` — paket hasil install
- `airootfs/usr/local/bin/mango-install` — alur installer
- `airootfs/etc/skel/` — dotfiles, script, wallpaper
