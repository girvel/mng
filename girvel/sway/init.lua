local mng = require("mng")

mng.package [[
  dbus elogind polkit
  sway xwayland-satellite
  pipewire wireplumber alsa-utils pavucontrol
  fuzzel wl-clipboard
  ttf-ubuntu-font-family dejavu-fonts-ttf
  acpi alacritty grub usbmuxd transmission lua53 love xorg-fonts gcc mesa
]]

mng.service_on("dbus", "polkitd", "udevd", "usbmuxd", "elogind")

-- Fix keyd collision --
mng.file("/opt/keyd_fix/restart", "sv restart keyd", "770")
mng.file("/etc/sudoers.d/keyd_fix", "girvel ALL=(root) NOPASSWD: /opt/keyd_fix/restart")

mng.as_user("girvel", function()
  mng.symlink("~/.desktop", "./.desktop")
  mng.symlink("~/.zprofile", "./.zprofile")
  mng.symlink("~/.config/alacritty/alacritty.toml", "./alacritty.toml")
  mng.symlink("~/.config/sway/config", "./config")
  mng.symlink("~/Pictures/wallpapers", "./wallpapers")
  mng.binary("./bar_status")
end)
