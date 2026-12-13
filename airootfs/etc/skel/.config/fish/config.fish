if status is-interactive
    # Abbr essensial — trigger 1 karakter, sesingkat mungkin
    abbr -a i 'paru -S'             # install (repo + AUR)
    abbr -a r 'paru -Rns'           # hapus
    abbr -a u 'paru'                # update sistem + AUR
    abbr -a s 'paru -Ss'            # cari paket (repo + AUR)
    abbr -a o 'paru -c'             # bersihkan orphan
    abbr -a f fastfetch
    abbr -a c clear
    abbr -a l 'ls -la'
    abbr -a g git
    abbr -a m micro
    abbr -a pm 'sudo micro'
    abbr -a cm 'cmatrix -C yellow'
    abbr -a rb rmbg
    abbr -a oc 'opencode'
end

# opencode
fish_add_path /home/topi/.opencode/bin

# Terminal default
set -gx TERMINAL foot


# Added by Antigravity CLI installer
set -gx PATH "/home/topi/.local/bin" $PATH


# === Yazi wrapper: keluar dari yazi otomatis cd ke folder terakhir ===
function y
    set tmp (mktemp -t "yazi-cwd.XXXXXX")
    yazi $argv --cwd-file="$tmp"
    if set cwd (command cat -- "$tmp"); and [ -n "$cwd" ]; and [ "$cwd" != "$PWD" ]
        builtin cd -- "$cwd"
    end
    rm -f -- "$tmp"
end
