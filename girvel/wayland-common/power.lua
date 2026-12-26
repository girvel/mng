#!/usr/bin/env luajit
local stringx = require("mng.lib.stringx")

local read_run = function(command, ...)
  if select("#", ...) > 0 then
    command = string.format(command, ...)
  end

  local f = assert(io.popen(command, "r"))
  local result = f:read("*a")
  local _, _, code = f:close()
  if result:sub(-1, -1) == "\n" then
    result = result:sub(1, -2)
  end
  return result, code
end

local close_all_windows = function()
  local windows = read_run("niri msg --json windows | jq '.[].id'")
  for _, id in ipairs(stringx.split(windows, "\n")) do
    local n = tonumber(id)
    if n then
      os.execute("niri msg action close-window --id "..n)
    end
  end
  os.execute("sleep 1")
  return read_run("niri msg --json windows | jq '.[].id'") == ""
end

local ACTIONS = {
  {"   Cancel", function() end},
  {"󰍹  Power Off Monitors", function()
    os.execute("niri msg action power-off-monitors")
  end},
  {"⏻  Power Off", function()
    if close_all_windows() then
      os.execute("loginctl poweroff")
    end
  end,},
  {"  Reboot", function()
    if close_all_windows() then
      os.execute("loginctl reboot")
    end
  end},
  {"󰈆  Log Out", function()
    os.execute("loginctl terminate-session ''")
  end},
}

local response do
  local actions_repr = ""
  for i, tuple in ipairs(ACTIONS) do
    if i > 1 then actions_repr = actions_repr.."\n" end
    actions_repr = actions_repr..tuple[1]
  end
  local cmd = string.format(
    "printf '%s' | fuzzel --dmenu --lines %s",
    actions_repr, #ACTIONS
  )
  local f = assert(io.popen(cmd, "r"))
  response = stringx.strip(f:read("*a"))
  f:close()
end

for _, tuple in ipairs(ACTIONS) do
  if response == tuple[1] then
    if tuple[2] then tuple[2]() end
    return
  end
end
