local mng = require("mng")
local flatpak = require("mng.flatpak")

flatpak.on("girvel")
mng.as_user("girvel", function()
  flatpak.package("com.discordapp.Discord")
  mng.symlink("~/.config/startup.d/discord-rpc", "startup-discord-rpc.sh")
  if not mng.cli_args.light then
    mng.cmd("flatpak override --user --filesystem=host com.discordapp.Discord")
  end
end)
