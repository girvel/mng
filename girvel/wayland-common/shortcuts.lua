#!/usr/bin/env luajit
local ffi = require("ffi")

-- NEXT raylib-default.so
-- NEXT raylib-default.lua
ffi.cdef [[
  typedef struct Color {
    unsigned char r;
    unsigned char g;
    unsigned char b;
    unsigned char a;
  } Color;

  void InitWindow(int width, int height, const char *title);
  void CloseWindow(void);
  bool WindowShouldClose(void);
  void ClearBackground(Color color);
  void BeginDrawing(void);
  void EndDrawing(void);
]]

local rl = ffi.load("./libraylib.so")
local Color = ffi.typeof("Color")
local RED = Color(230, 41, 55, 255)

rl.InitWindow(800, 600, "Shortcuts")
while not rl.WindowShouldClose() do
  rl.BeginDrawing()
  rl.ClearBackground(RED)
  rl.EndDrawing()
end
rl.CloseWindow()
