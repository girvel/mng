local mng = require("mng")

mng.package("fuzzel")

mng.luajit_library("./raylib.lua")
mng.symlink("/usr/local/lib/raylib.lua/libraylib.so", "./libraylib.so")

mng.as_user("girvel", function()
  mng.symlink("~/.local/bin/power.lua", "./power.lua")
  mng.symlink("~/.config/fuzzel/fuzzel.ini", "./fuzzel.ini")
end)
