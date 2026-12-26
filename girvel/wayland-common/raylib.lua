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
  void DrawText(const char *text, int posX, int posY, int fontSize, Color color);
]]

local raylib_c = ffi.load("/usr/local/lib/raylib.lua/libraylib.so")

--- Color, 4 components, R8G8B8A8 (32bit)
--- @class raylib.Color: ffi.cdata*
--- @field r integer Color red value
--- @field g integer Color green value
--- @field b integer Color blue value
--- @field a integer Color alpha value

local ColorType = ffi.typeof("Color")
local Color = ColorType --[[@as fun(r: integer, g: integer, b: integer, a: integer): raylib.Color]]
local ConstColor = ffi.typeof("const Color") --[[@as fun(r: integer, g: integer, b: integer, a: integer): raylib.Color]]

ffi.metatype("Color", {
  __eq = function(a, b)
    return ffi.istype(ColorType, a) and ffi.istype(ColorType, b)
      and a.r == b.r and a.g == b.g and a.b == b.b and a.a == b.a
  end,
  __tostring = function(c)
    return ("Color(%d, %d, %d, %d)"):format(c.r, c.g, c.b, c.a)
  end,
})

--- @param r integer Color red value
--- @param g integer Color green value
--- @param b integer Color blue value
--- @param a? integer Color alpha value (defaults to 255)
--- @return raylib.Color
--- @nodiscard
raylib.Color = function(r, g, b, a)
  return Color(r, g, b, a or 255)
end

raylib.LIGHTGRAY = ConstColor(200, 200, 200, 255)
raylib.GRAY = ConstColor(130, 130, 130, 255)
raylib.DARKGRAY = ConstColor(80, 80, 80, 255)
raylib.YELLOW = ConstColor(253, 249, 0, 255)
raylib.GOLD = ConstColor(255, 203, 0, 255)
raylib.ORANGE = ConstColor(255, 161, 0, 255)
raylib.PINK = ConstColor(255, 109, 194, 255)
raylib.RED = ConstColor(230, 41, 55, 255)
raylib.MAROON = ConstColor(190, 33, 55, 255)
raylib.GREEN = ConstColor(0, 228, 48, 255)
raylib.LIME = ConstColor(0, 158, 47, 255)
raylib.DARKGREEN = ConstColor(0, 117, 44, 255)
raylib.SKYBLUE = ConstColor(102, 191, 255, 255)
raylib.BLUE = ConstColor(0, 121, 241, 255)
raylib.DARKBLUE = ConstColor(0, 82, 172, 255)
raylib.PURPLE = ConstColor(200, 122, 255, 255)
raylib.VIOLET = ConstColor(135, 60, 190, 255)
raylib.DARKPURPLE = ConstColor(112, 31, 126, 255)
raylib.BEIGE = ConstColor(211, 176, 131, 255)
raylib.BROWN = ConstColor(127, 106, 79, 255)
raylib.DARKBROWN = ConstColor(76, 63, 47, 255)
raylib.WHITE = ConstColor(255, 255, 255, 255)
raylib.BLACK = ConstColor(0, 0, 0, 255)
raylib.BLANK = ConstColor(0, 0, 0, 0)
raylib.MAGENTA = ConstColor(255, 0, 255, 255)
raylib.RAYWHITE = ConstColor(245, 245, 245, 255)

--- Initialize window and OpenGL context
--- @param width integer
--- @param height integer
--- @param title string
raylib.InitWindow = function(width, height, title)
  raylib_c.InitWindow(width, height, title)
end

--- Close window and unload OpenGL context
raylib.CloseWindow = function()
  raylib_c.CloseWindow()
end

--- Check if application should close (KEY_ESCAPE pressed or windows close icon clicked)
--- @return boolean
--- @nodiscard
raylib.WindowShouldClose = function()
  return raylib_c.WindowShouldClose()
end

--- Set background color (framebuffer clear color)
--- @param color? raylib.Color Defaults to BLACK
raylib.ClearBackground = function(color)
  raylib_c.ClearBackground(color or raylib.BLACK)
end

--- Setup canvas (framebuffer) to start drawing
raylib.BeginDrawing = function()
  raylib_c.BeginDrawing()
end

--- End canvas drawing and swap buffers (double buffering)
raylib.EndDrawing = function()
  raylib_c.EndDrawing()
end

--- Draw text (using default font)
--- @param text string|number
--- @param posX integer
--- @param posY integer
--- @param fontSize integer
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawText = function(text, posX, posY, fontSize, color)
  raylib_c.DrawText(tostring(text), posX, posY, fontSize, color or raylib.WHITE)
end

return raylib
