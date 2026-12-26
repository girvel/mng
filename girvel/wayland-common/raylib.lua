local ffi = require("ffi")
local raylib = {}

ffi.cdef [[
  typedef struct Vector2 {
    float x;
    float y;
  } Vector2;

  typedef struct Color {
    unsigned char r;
    unsigned char g;
    unsigned char b;
    unsigned char a;
  } Color;

  typedef struct Rectangle {
    float x;
    float y;
    float width;
    float height;
  } Rectangle;

  typedef struct Image {
    void *data;
    int width;
    int height;
    int mipmaps;
    int format;
  } Image;

  typedef struct Texture {
    unsigned int id;
    int width;
    int height;
    int mipmaps;
    int format;
  } Texture;

  typedef Texture Texture2D;

  typedef struct GlyphInfo {
    int value;
    int offsetX;
    int offsetY;
    int advanceX;
    Image image;
  } GlyphInfo;

  typedef struct Font {
    int baseSize;
    int glyphCount;
    int glyphPadding;
    Texture2D texture;
    Rectangle *recs;
    GlyphInfo *glyphs;
  } Font;

  typedef enum {
    FONT_DEFAULT = 0,
    FONT_BITMAP,
    FONT_SDF
  } FontType;

  void InitWindow(int width, int height, const char *title);
  void CloseWindow(void);
  bool WindowShouldClose(void);
  void ClearBackground(Color color);
  void BeginDrawing(void);
  void EndDrawing(void);

  Font GetFontDefault(void);
  Font LoadFont(const char *fileName);
  Font LoadFontEx(const char *fileName, int fontSize, int *codepoints, int codepointCount);
  Font LoadFontFromImage(Image image, Color key, int firstChar);
  Font LoadFontFromMemory(const char *fileType, const unsigned char *fileData, int dataSize, int fontSize, int *codepoints, int codepointCount);
  bool IsFontValid(Font font);
  GlyphInfo *LoadFontData(const unsigned char *fileData, int dataSize, int fontSize, int *codepoints, int codepointCount, int type);
  Image GenImageFontAtlas(const GlyphInfo *glyphs, Rectangle **glyphRecs, int glyphCount, int fontSize, int padding, int packMethod);
  void UnloadFontData(GlyphInfo *glyphs, int glyphCount);
  void UnloadFont(Font font);
  bool ExportFontAsCode(Font font, const char *fileName);

  void DrawFPS(int posX, int posY);
  void DrawText(const char *text, int posX, int posY, int fontSize, Color color);
  void DrawTextEx(Font font, const char *text, Vector2 position, float fontSize, float spacing, Color tint);
  void DrawTextPro(Font font, const char *text, Vector2 position, Vector2 origin, float rotation, float fontSize, float spacing, Color tint);
  void DrawTextCodepoint(Font font, int codepoint, Vector2 position, float fontSize, Color tint);
  void DrawTextCodepoints(Font font, const int *codepoints, int codepointCount, Vector2 position, float fontSize, float spacing, Color tint);

  void SetTextLineSpacing(int spacing);
  int MeasureText(const char *text, int fontSize);
  Vector2 MeasureTextEx(Font font, const char *text, float fontSize, float spacing);
  int GetGlyphIndex(Font font, int codepoint);
  GlyphInfo GetGlyphInfo(Font font, int codepoint);
  Rectangle GetGlyphAtlasRec(Font font, int codepoint);

  char *LoadUTF8(const int *codepoints, int length);
  void UnloadUTF8(char *text);
  int *LoadCodepoints(const char *text, int *count);
  void UnloadCodepoints(int *codepoints);
  int GetCodepointCount(const char *text);
  int GetCodepoint(const char *text, int *codepointSize);
  int GetCodepointNext(const char *text, int *codepointSize);
  int GetCodepointPrevious(const char *text, int *codepointSize);
  const char *CodepointToUTF8(int codepoint, int *utf8Size);
]]

local raylib_c = ffi.load("/usr/local/lib/raylib.lua/libraylib.so")

local out_int = ffi.new("int[1]")

--- @param codepoints? ffi.cdata*|integer[]
--- @param codepointCount? integer
--- @return ffi.cdata*?
--- @return integer
local resolve_codepoints = function(codepoints, codepointCount)
  if type(codepoints) == "table" then
    local count = codepointCount or #codepoints
    return ffi.new("int[?]", count, codepoints), count
  end
  return codepoints, codepointCount or 0
end

--- Vector2, 2 components
--- @class raylib.Vector2: ffi.cdata*
--- @field x number Vector x component
--- @field y number Vector y component

local Vector2Type = ffi.typeof("Vector2")
local Vector2 = Vector2Type --[[@as fun(x: number, y: number): raylib.Vector2]]

ffi.metatype("Vector2", {
  __eq = function(a, b)
    return ffi.istype(Vector2Type, a) and ffi.istype(Vector2Type, b)
      and a.x == b.x and a.y == b.y
  end,
  __tostring = function(v)
    return ("Vector2(%g, %g)"):format(v.x, v.y)
  end,
})

--- @param x? number Vector x component (defaults to 0)
--- @param y? number Vector y component (defaults to 0)
--- @return raylib.Vector2
--- @nodiscard
raylib.Vector2 = function(x, y)
  return Vector2(x or 0, y or 0)
end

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

--- Rectangle, 4 components
--- @class raylib.Rectangle: ffi.cdata*
--- @field x number Rectangle top-left corner position x
--- @field y number Rectangle top-left corner position y
--- @field width number Rectangle width
--- @field height number Rectangle height

local RectangleType = ffi.typeof("Rectangle")
local Rectangle = RectangleType --[[@as fun(x: number, y: number, width: number, height: number): raylib.Rectangle]]

ffi.metatype("Rectangle", {
  __eq = function(a, b)
    return ffi.istype(RectangleType, a) and ffi.istype(RectangleType, b)
      and a.x == b.x and a.y == b.y and a.width == b.width and a.height == b.height
  end,
  __tostring = function(r)
    return ("Rectangle(%g, %g, %g, %g)"):format(r.x, r.y, r.width, r.height)
  end,
})

--- @param x number Rectangle top-left corner position x
--- @param y number Rectangle top-left corner position y
--- @param width number Rectangle width
--- @param height number Rectangle height
--- @return raylib.Rectangle
--- @nodiscard
raylib.Rectangle = function(x, y, width, height)
  return Rectangle(x, y, width, height)
end

--- Image, pixel data stored in CPU memory (RAM)
--- @class raylib.Image: ffi.cdata*
--- @field data ffi.cdata* Image raw data
--- @field width integer Image base width
--- @field height integer Image base height
--- @field mipmaps integer Mipmap levels, 1 by default
--- @field format integer Data format (PixelFormat type)

--- Texture, tex data stored in GPU memory (VRAM)
--- @class raylib.Texture: ffi.cdata*
--- @field id integer OpenGL texture id
--- @field width integer Texture base width
--- @field height integer Texture base height
--- @field mipmaps integer Mipmap levels, 1 by default
--- @field format integer Data format (PixelFormat type)

--- @alias raylib.Texture2D raylib.Texture

--- GlyphInfo, font characters glyphs info
--- @class raylib.GlyphInfo: ffi.cdata*
--- @field value integer Character value (Unicode)
--- @field offsetX integer Character offset X when drawing
--- @field offsetY integer Character offset Y when drawing
--- @field advanceX integer Character advance position X
--- @field image raylib.Image Character image data

--- Font, font texture and GlyphInfo array data
--- @class raylib.Font: ffi.cdata*
--- @field baseSize integer Base size (default chars height)
--- @field glyphCount integer Number of glyph characters
--- @field glyphPadding integer Padding around the glyph characters
--- @field texture raylib.Texture2D Texture atlas containing the glyphs
--- @field recs ffi.cdata* Rectangles in texture for the glyphs
--- @field glyphs ffi.cdata* Glyphs info data

raylib.FONT_DEFAULT = 0
raylib.FONT_BITMAP = 1
raylib.FONT_SDF = 2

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

----------------------------------------------------------------------------------------------------
-- [SECTION] Font Loading and Text Drawing Functions (Module: text)
----------------------------------------------------------------------------------------------------

-- Font loading/unloading functions

--- Get the default Font
--- @return raylib.Font
--- @nodiscard
raylib.GetFontDefault = function()
  return raylib_c.GetFontDefault()
end

--- Load font from file into GPU memory (VRAM)
--- @param fileName string
--- @return raylib.Font
--- @nodiscard
raylib.LoadFont = function(fileName)
  return raylib_c.LoadFont(fileName)
end

--- Load font from file with extended parameters, omit codepoints/codepointCount to load the default character set
--- @param fileName string
--- @param fontSize integer
--- @param codepoints? ffi.cdata*|integer[]
--- @param codepointCount? integer
--- @return raylib.Font
--- @nodiscard
raylib.LoadFontEx = function(fileName, fontSize, codepoints, codepointCount)
  local cps, count = resolve_codepoints(codepoints, codepointCount)
  return raylib_c.LoadFontEx(fileName, fontSize, cps, count)
end

--- Load font from Image (XNA style)
--- @param image raylib.Image
--- @param key raylib.Color
--- @param firstChar integer
--- @return raylib.Font
--- @nodiscard
raylib.LoadFontFromImage = function(image, key, firstChar)
  return raylib_c.LoadFontFromImage(image, key, firstChar)
end

--- Load font from memory buffer, fileType refers to extension: i.e. '.ttf'
--- @param fileType string
--- @param fileData string|ffi.cdata*
--- @param dataSize integer
--- @param fontSize integer
--- @param codepoints? ffi.cdata*|integer[]
--- @param codepointCount? integer
--- @return raylib.Font
--- @nodiscard
raylib.LoadFontFromMemory = function(fileType, fileData, dataSize, fontSize, codepoints, codepointCount)
  local cps, count = resolve_codepoints(codepoints, codepointCount)
  return raylib_c.LoadFontFromMemory(fileType, fileData, dataSize, fontSize, cps, count)
end

--- Check if a font is valid (font data loaded, WARNING: GPU texture not checked)
--- @param font raylib.Font
--- @return boolean
--- @nodiscard
raylib.IsFontValid = function(font)
  return raylib_c.IsFontValid(font)
end

--- Load font data for further use
--- @param fileData string|ffi.cdata*
--- @param dataSize integer
--- @param fontSize integer
--- @param codepoints? ffi.cdata*|integer[]
--- @param codepointCount? integer
--- @param type? integer FontType (defaults to FONT_DEFAULT)
--- @return ffi.cdata*
--- @nodiscard
raylib.LoadFontData = function(fileData, dataSize, fontSize, codepoints, codepointCount, type)
  local cps, count = resolve_codepoints(codepoints, codepointCount)
  return raylib_c.LoadFontData(fileData, dataSize, fontSize, cps, count, type or raylib.FONT_DEFAULT)
end

--- Generate image font atlas using chars info
--- @param glyphs ffi.cdata*
--- @param glyphRecs ffi.cdata*
--- @param glyphCount integer
--- @param fontSize integer
--- @param padding integer
--- @param packMethod integer
--- @return raylib.Image
--- @nodiscard
raylib.GenImageFontAtlas = function(glyphs, glyphRecs, glyphCount, fontSize, padding, packMethod)
  return raylib_c.GenImageFontAtlas(glyphs, glyphRecs, glyphCount, fontSize, padding, packMethod)
end

--- Unload font chars info data (RAM)
--- @param glyphs ffi.cdata*
--- @param glyphCount integer
raylib.UnloadFontData = function(glyphs, glyphCount)
  raylib_c.UnloadFontData(glyphs, glyphCount)
end

--- Unload font from GPU memory (VRAM)
--- @param font raylib.Font
raylib.UnloadFont = function(font)
  raylib_c.UnloadFont(font)
end

--- Export font as code file, returns true on success
--- @param font raylib.Font
--- @param fileName string
--- @return boolean
raylib.ExportFontAsCode = function(font, fileName)
  return raylib_c.ExportFontAsCode(font, fileName)
end

-- Text drawing functions

--- Draw current FPS
--- @param posX integer
--- @param posY integer
raylib.DrawFPS = function(posX, posY)
  raylib_c.DrawFPS(posX, posY)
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

--- Draw text using font and additional parameters
--- @param font raylib.Font
--- @param text string|number
--- @param position raylib.Vector2
--- @param fontSize number
--- @param spacing number
--- @param tint? raylib.Color Defaults to WHITE
raylib.DrawTextEx = function(font, text, position, fontSize, spacing, tint)
  raylib_c.DrawTextEx(font, tostring(text), position, fontSize, spacing, tint or raylib.WHITE)
end

--- Draw text using Font and pro parameters (rotation)
--- @param font raylib.Font
--- @param text string|number
--- @param position raylib.Vector2
--- @param origin raylib.Vector2
--- @param rotation number
--- @param fontSize number
--- @param spacing number
--- @param tint? raylib.Color Defaults to WHITE
raylib.DrawTextPro = function(font, text, position, origin, rotation, fontSize, spacing, tint)
  raylib_c.DrawTextPro(font, tostring(text), position, origin, rotation, fontSize, spacing, tint or raylib.WHITE)
end

--- Draw one character (codepoint)
--- @param font raylib.Font
--- @param codepoint integer
--- @param position raylib.Vector2
--- @param fontSize number
--- @param tint? raylib.Color Defaults to WHITE
raylib.DrawTextCodepoint = function(font, codepoint, position, fontSize, tint)
  raylib_c.DrawTextCodepoint(font, codepoint, position, fontSize, tint or raylib.WHITE)
end

--- Draw multiple character (codepoint)
--- @param font raylib.Font
--- @param codepoints ffi.cdata*|integer[]
--- @param codepointCount? integer Defaults to #codepoints when codepoints is a table
--- @param position raylib.Vector2
--- @param fontSize number
--- @param spacing number
--- @param tint? raylib.Color Defaults to WHITE
raylib.DrawTextCodepoints = function(font, codepoints, codepointCount, position, fontSize, spacing, tint)
  local cps, count = resolve_codepoints(codepoints, codepointCount)
  raylib_c.DrawTextCodepoints(font, cps, count, position, fontSize, spacing, tint or raylib.WHITE)
end

-- Text font info functions

--- Set vertical line spacing when drawing with line-breaks
--- @param spacing integer
raylib.SetTextLineSpacing = function(spacing)
  raylib_c.SetTextLineSpacing(spacing)
end

--- Measure string width for default font
--- @param text string|number
--- @param fontSize integer
--- @return integer
--- @nodiscard
raylib.MeasureText = function(text, fontSize)
  return raylib_c.MeasureText(tostring(text), fontSize)
end

--- Measure string size for Font
--- @param font raylib.Font
--- @param text string|number
--- @param fontSize number
--- @param spacing number
--- @return raylib.Vector2
--- @nodiscard
raylib.MeasureTextEx = function(font, text, fontSize, spacing)
  return raylib_c.MeasureTextEx(font, tostring(text), fontSize, spacing)
end

--- Get glyph index position in font for a codepoint (unicode character), fallback to '?' if not found
--- @param font raylib.Font
--- @param codepoint integer
--- @return integer
--- @nodiscard
raylib.GetGlyphIndex = function(font, codepoint)
  return raylib_c.GetGlyphIndex(font, codepoint)
end

--- Get glyph font info data for a codepoint (unicode character), fallback to '?' if not found
--- @param font raylib.Font
--- @param codepoint integer
--- @return raylib.GlyphInfo
--- @nodiscard
raylib.GetGlyphInfo = function(font, codepoint)
  return raylib_c.GetGlyphInfo(font, codepoint)
end

--- Get glyph rectangle in font atlas for a codepoint (unicode character), fallback to '?' if not found
--- @param font raylib.Font
--- @param codepoint integer
--- @return raylib.Rectangle
--- @nodiscard
raylib.GetGlyphAtlasRec = function(font, codepoint)
  return raylib_c.GetGlyphAtlasRec(font, codepoint)
end

-- Text codepoints management functions (unicode characters)

--- Load UTF-8 text encoded from codepoints array
--- @param codepoints ffi.cdata*|integer[]
--- @param length? integer Defaults to #codepoints when codepoints is a table
--- @return string
--- @nodiscard
raylib.LoadUTF8 = function(codepoints, length)
  local cps, count = resolve_codepoints(codepoints, length)
  local raw = raylib_c.LoadUTF8(cps, count)
  if raw == nil then return "" end
  local result = ffi.string(raw)
  raylib_c.UnloadUTF8(raw)
  return result
end

--- Load all codepoints from a UTF-8 text string
--- @param text string
--- @return ffi.cdata* codepoints
--- @return integer count
--- @nodiscard
raylib.LoadCodepoints = function(text)
  local codepoints = raylib_c.LoadCodepoints(text, out_int)
  return codepoints, out_int[0]
end

--- Unload codepoints data from memory
--- @param codepoints ffi.cdata*
raylib.UnloadCodepoints = function(codepoints)
  raylib_c.UnloadCodepoints(codepoints)
end

--- Get total number of codepoints in a UTF-8 encoded string
--- @param text string
--- @return integer
--- @nodiscard
raylib.GetCodepointCount = function(text)
  return raylib_c.GetCodepointCount(text)
end

--- Get next codepoint in a UTF-8 encoded string, 0x3f('?') is returned on failure
--- @param text string|ffi.cdata*
--- @return integer codepoint
--- @return integer codepointSize
--- @nodiscard
raylib.GetCodepoint = function(text)
  local codepoint = raylib_c.GetCodepoint(text, out_int)
  return codepoint, out_int[0]
end

--- Get next codepoint in a UTF-8 encoded string, 0x3f('?') is returned on failure
--- @param text string|ffi.cdata*
--- @return integer codepoint
--- @return integer codepointSize
--- @nodiscard
raylib.GetCodepointNext = function(text)
  local codepoint = raylib_c.GetCodepointNext(text, out_int)
  return codepoint, out_int[0]
end

--- Get previous codepoint in a UTF-8 encoded string, 0x3f('?') is returned on failure
--- @param text ffi.cdata* Pointer positioned within a UTF-8 buffer
--- @return integer codepoint
--- @return integer codepointSize
--- @nodiscard
raylib.GetCodepointPrevious = function(text)
  local codepoint = raylib_c.GetCodepointPrevious(text, out_int)
  return codepoint, out_int[0]
end

--- Encode one codepoint into UTF-8 string
--- @param codepoint integer
--- @return string
--- @nodiscard
raylib.CodepointToUTF8 = function(codepoint)
  local raw = raylib_c.CodepointToUTF8(codepoint, out_int)
  return ffi.string(raw, out_int[0])
end

return raylib
