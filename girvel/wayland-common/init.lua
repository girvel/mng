local mng = require("mng")

mng.package("fuzzel")

mng.luajit_library("./lib/json.lua")
mng.luajit_library("./lib/raylib.lua")
mng.symlink("/usr/local/lib/raylib.lua/libraylib.so", "./lib/libraylib.so")

mng.as_user("girvel", function()
  mng.binary("./power.lua")
  mng.binary("./shutdown.lua")
  mng.symlink("~/.config/fuzzel/fuzzel.ini", "./fuzzel.ini")
end)
