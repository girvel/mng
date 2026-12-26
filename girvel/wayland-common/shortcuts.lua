#!/usr/bin/env luajit
local raylib = require("raylib")

raylib.InitWindow(800, 600, "Shortcuts")
while not raylib.WindowShouldClose() do
  raylib.BeginDrawing()
  raylib.ClearBackground(raylib.DARKGRAY)
  raylib.DrawText("Hello world", 100, 100, 20)
  raylib.EndDrawing()
end
raylib.CloseWindow()
