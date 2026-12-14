local mng = require("mng")

mng.package("fuzzel")
mng.as_user("girvel", function()
  mng.binary("./power.lua")
  mng.binary("./persist.lua")
  mng.symlink("~/.config/fuzzel/fuzzel.ini", "./fuzzel.ini")
end)
