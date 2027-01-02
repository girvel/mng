#!/usr/bin/luajit
local mng = require("mng")
local json = require("json")
local raylib = require("raylib")

local args = {...}
if #args ~= 1 then
  print("Expected one argument")
  os.exit(1)
end
local target = args[1]
if target ~= "poweroff" and target ~= "reboot" then
  print(('Expected target to be "poweroff" or "reboot"; got %q instead'):format(target))
  os.exit(1)
end

local draw_centered = function(text, y, font_size, color)
  local text_w = raylib.MeasureText(text, font_size)
  local window_w = raylib.GetRenderWidth()
  raylib.DrawText(text, (window_w - text_w) / 2, y, font_size, color)
end

local this_title = "Shutdown"
raylib.InitWindow(400, 600, this_title)
raylib.SetTargetFPS(30)

local did_start_closing = false
while not raylib.WindowShouldClose() do
  raylib.BeginDrawing()
  raylib.ClearBackground(raylib.DARKGRAY)

  local windows = json.decode(mng.cmd_read("niri msg --json windows"))

  if #windows == 0 then
    os.execute("loginctl "..target)
  end

  if not did_start_closing then
    did_start_closing = true
    for _, entry in ipairs(windows) do
      mng.cmd("niri msg action close-window --id "..entry.id)
    end
  end

  draw_centered("Shutting down...", 20, 40, raylib.RAYWHITE)

  local FONT_SIZE = 24
  raylib.DrawText("Waiting for:", 20, 100, FONT_SIZE, raylib.RAYWHITE)

  local offset = 0
  for _, entry in ipairs(windows) do
    if entry.title == this_title then goto continue end

    local entry_name = "- "..entry.title
    local MAX_LEN = 40
    if #entry_name > MAX_LEN then
      entry_name = entry_name:sub(1, MAX_LEN - 4).."..."
    end

    raylib.DrawText(entry_name, 20, 150 + offset, FONT_SIZE, raylib.RAYWHITE)
    offset = offset + FONT_SIZE * 1.25
    ::continue::
  end

  raylib.EndDrawing()
end
raylib.CloseWindow()
