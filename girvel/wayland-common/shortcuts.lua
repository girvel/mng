#!/usr/bin/env luajit
local raylib = require("raylib")
local stringx = require("mng.lib.stringx")

local draw_centered = function(text, y, font_size, color)
  local text_w = raylib.MeasureText(text, font_size)
  local window_w = raylib.GetRenderWidth()
  raylib.DrawText(text, (window_w - text_w) / 2, y, font_size, color)
end

local offset

local display = function(w, h, f)
  raylib.InitWindow(w, h, "Shortcuts")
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
  draw_centered("Shortcuts", offset + 50, 44, raylib.RAYWHITE)
  local window_w = raylib.GetRenderWidth()
  raylib.DrawLine(20, offset + 100, window_w - 20, offset + 100, raylib.RAYWHITE)
  offset = offset + 150
end

local default_font_size = 20

local shortcut = function(hotkey, description)
  local dx = 0
  local PADDING_X = 4
  local PADDING_Y = 1

  local parts = stringx.split(hotkey, "+", true)
  for i, key in ipairs(parts) do
    local w = raylib.MeasureText(key, default_font_size)
    raylib.DrawText(key, 20 + dx, offset, default_font_size, raylib.RAYWHITE)

    local rect = raylib.Rectangle(
      20 + dx - PADDING_X, offset - PADDING_Y,
      w + 2*PADDING_X, default_font_size + 2*PADDING_Y
    )
    raylib.DrawRectangleLinesEx(rect, 1, raylib.RAYWHITE)

    if i < #parts then
      raylib.DrawText("+", 20 + dx + w + 8, offset, default_font_size, raylib.RAYWHITE)
    end

    dx = dx + w + 26
  end

  raylib.DrawText(description, 150, offset, default_font_size, raylib.RAYWHITE)
  offset = offset + 30
end

display(500, 500, function()
  header("Shortcuts")
  shortcut("Win+?", "Display help")
  shortcut("Win+Q", "Close window")
end)
