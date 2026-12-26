local ffi = require("ffi")
local raylib = {}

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

local raylib_c = ffi.load("/usr/local/lib/raylib.lua/libraylib.so")

--- Initialize window and OpenGL context
--- @param width integer
--- @param height integer
--- @param title string
raylib.InitWindow = function(width, height, title)
  return raylib_c.InitWindow(width, height, title)
end

--- Color, 4 components, R8G8B8A8 (32bit)
--- @class raylib.Color: ffi.ctype*
--- @field r integer Color red value
--- @field g integer Color green value
--- @field b integer Color blue value
--- @field a integer Color alpha value

local Color = ffi.typeof("Color")
local ConstColor = ffi.typeof("const Color")

ffi.metatype("Color", {
  __eq = function(a, b)
    return a.r == b.r and a.g == b.g and a.b == b.b and a.a == b.a
  end,
  __tostring = function(c)
    return ("Color(%d, %d, %d, %d)"):format(c.r, c.g, c.b, c.a)
  end,
})

--- @param r integer Color red value
--- @param g integer Color green value
--- @param b integer Color blue value
--- @param a? integer Color alpha value
--- @return raylib.Color
raylib.Color = function(r, g, b, a)
  return Color(r, g, b, a or 255)
end

raylib.RED = ConstColor(230, 41, 55, 255)

return raylib
