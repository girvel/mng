#!/usr/bin/env lua

os.execute("mkdir -p /tmp/persist.lua")
local TMP_FILE = "/tmp/persist.lua/prev_clipboard"

local prev_clipboard do
  local f = io.open(TMP_FILE, "r")
  if f then
    prev_clipboard = f:read("*a")
    f:close()
  end
end

local clipboard = io.read("*a")
if #clipboard == 0 then
  clipboard = prev_clipboard
  os.execute("wl-copy <"..TMP_FILE)
end

do
  local f = assert(io.open(TMP_FILE, "w"))
  f:write(clipboard)
  f:close()
end
