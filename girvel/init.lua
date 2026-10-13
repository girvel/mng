local mng = require("mng")


mng.start(...)
mng.xbps_mirror("https://repo-default.voidlinux.org/current")
mng.xbps_repo("void-repo-nonfree void-repo-multilib void-repo-multilib-nonfree")

mng.module("hardware", true)
mng.module("console")
mng.module("apps/jbmono")

local hostname = mng.hostname_get()

if hostname == "valholl" then
  mng.module("niri")
  mng.module("gui")
  mng.module("virt")
  mng.module("apps/remote")
  mng.module("apps/autoproxy")
  mng.module("apps/arduino-cli")
  mng.module("apps/iphone-usb")
  mng.module("apps/discord")
elseif hostname == "sovngard1" then
  mng.module("niri")
  mng.module("gui")
elseif hostname == "gjoll" then
  mng.module("sway")
  mng.module("apps/arduino-cli")
end

mng.finish()
