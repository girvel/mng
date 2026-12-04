local mng = require("mng")

mng.package("fuzzel")
mng.as_user("girvel", function()
  mng.symlink("~/.local/bin/power.lua", "./power.lua")
  mng.symlink("~/.config/fuzzel/fuzzel.ini", "./fuzzel.ini")
end)
