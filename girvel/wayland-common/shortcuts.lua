#!/usr/bin/env luajit
local raylib = require("raylib")

local draw_centered = function(text, y, font_size)
  local text_w = raylib.MeasureText(text, font_size)
  local window_w = raylib.GetRenderWidth()
  raylib.DrawText(text, (window_w - text_w) / 2, y, font_size)
end

local offset

local display = function(f)
  raylib.InitWindow(800, 600, "Shortcuts")
  while not raylib.WindowShouldClose() do
    raylib.BeginDrawing()
    raylib.ClearBackground(raylib.DARKGRAY)
    offset = 0
    f()
    raylib.EndDrawing()
  end
  raylib.CloseWindow()
end

local header = function(text)
  draw_centered("Shortcuts", offset + 50, 44)
  local window_w = raylib.GetRenderWidth()
  raylib.DrawLine(20, offset + 100, window_w - 20, offset + 100)
  offset = offset + 150
end

local shortcut = function(hotkey, description)
  raylib.DrawText(hotkey.."          "..description, 100, offset, 20)
  offset = offset + 30
end

display(function()
  header("Shortcuts")
  shortcut("Win+?", "Display help")
  shortcut("Win+Q", "Close window")
end)
