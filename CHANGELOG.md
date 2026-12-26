## Queue

- [ ] Graceful shutdown
- [x] One zshrc, different profiles
- [x] Remap № to #
- [ ] Maybe the root should own the folder & the repo => sudoers being a symlink?
- [ ] Functionality
    - [ ] mng.fstab & maybe mng.fstab_symlink?
    - [ ] mng.group & mng.group_user
    - [ ] modules change directory
- [ ] Bugs !!!!
    - [ ] Clipboard does not work if the source window is closed
- [ ] Shortcuts for thunar, firefox
- [x] Grub fix -> mng
- [x] poweroff, reboot buttons
- [ ] Display manager (probably ly)
- [ ] nvim-ghostty.desktop
- [x] https://github.com/PolpOnline/gpu-usage-waybar
- [ ] Custom loading screen
- [ ] Normal multi-bg instead of paperd
- [x] nvim monokai theme is broken

## Later

- [ ] Wi-Fi GUI
- [ ] Allow double click/enter to select a file in a dialog
- [ ] Display load of the most used CPU core
- [ ] Mail app

## Done

- Apps:
    - [x] autoproxy
- [x] FIX VLC!!
- [x] Theme for Win+D launcher

## Before publishing

- [x] Write a README
- [x] Run the gnome example
- [x] Finish docs for mng.lua
- [x] Retest examples/gnome cleanly
- [x] Write sovngard1 configuration for girvel/
- [x] Retest the girvel example
- [x] Write the message
- [x] Fix the girvel example
- [ ] (Extra):
    - [x] solve chsh & omz issues
    - [ ] docs for other modules
    - [ ] Make API consistent: one order for (source, target) args, multi-component strings everywhere (or not?)
    - [ ] Review w/ AI
    - [ ] TODOs

## Old ones

- [x] --module to rebuild only a single module; incompatible with --clean
- [x] --heavy (or --light) -- client-side flag to further hide heavy computations
- [x] Load bg faster
- [x] Configure gedit to use a better theme
- [x] Set dark mode (thunar, gedit, bluetooth, ...)
- [x] different backgrounds for different workspaces
- [x] Modules
    A pluggable script; errors are isolated, assets are grouped into the same folder
- [x] Short flags
- [x] --no-update
- [x] move example.lua to example/ anyway, mess with package.path or something
- [x] blueman notifications are annoying af
- [x] it keeps reconnecting to my airpods infinitely and annoyingly
- [x] thunar
- [x] resize aether.png
- [x] set all packages listed in mng.package as manual when --clean
- [x] should fail or warn on invalid symlinks
- [x] fstab: connect disks
- [x] bluetooth icons
- [x] fix time
- [x] if manual installation came before the automatic one, --clean wants to remove it
- [x] qdirstat
- [x] background
- [x] Telegram
- [x] fix ghostty
- [x] caps lock remap is broken
- [x] screenshots
- [x] JB Mono nerd font
- [x] the cursor is ugly & unchanging
- [x] RU keyboard layout
- [x] set up audio
- [x] mng clean
- [x] niri
- [x] Real physical installation
- [x] Retest from scratch
- [x] right dock
  - [x] pinning apps
- [x] keyd
- [x] ldtk
- [x] audacity
- [x] OBS
- [x] kdenlive
- [x] screenshots
- [x] ghostty
- [x] Refactor: `local is_installed, install` + `mng.ensure_installed` -> `mng.install, mng.install_get, mng.install_ensure` (and for the others too)

## Never

- [ ] Optimize with a profiler
- [ ] Use execve instead of a shell
- [ ] bluetooth autostart (or autoenable or whatever) -> here
- [ ] utf8 for cli & string libs
