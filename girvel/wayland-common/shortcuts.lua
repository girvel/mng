#!/usr/bin/env luajit
local raylib = require("raylib")

local draw_centered = function(text, y, font_size)
  local text_w = raylib.MeasureText(text, font_size)
  local window_w = raylib.GetRenderWidth()
  raylib.DrawText(text, (window_w - text_w) / 2, y, font_size)
end

raylib.InitWindow(800, 600, "Shortcuts")
while not raylib.WindowShouldClose() do
  raylib.BeginDrawing()
  raylib.ClearBackground(raylib.DARKGRAY)
  draw_centered("Shortcuts", 50, 44)
  raylib.DrawText("Win+?          Display help", 100, 150, 20)
  raylib.EndDrawing()
end
raylib.CloseWindow()
