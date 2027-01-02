local ffi = require("ffi")
local raylib = {}

----------------------------------------------------------------------------------------------------
-- [SECTION] FFI
----------------------------------------------------------------------------------------------------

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

  typedef struct Vector3 {
    float x;
    float y;
    float z;
  } Vector3;

  typedef struct Vector4 {
    float x;
    float y;
    float z;
    float w;
  } Vector4;

  typedef Vector4 Quaternion;

  typedef struct Matrix {
    float m0, m4, m8, m12;
    float m1, m5, m9, m13;
    float m2, m6, m10, m14;
    float m3, m7, m11, m15;
  } Matrix;

  typedef Texture TextureCubemap;

  typedef struct RenderTexture {
    unsigned int id;
    Texture texture;
    Texture depth;
  } RenderTexture;

  typedef RenderTexture RenderTexture2D;

  typedef struct NPatchInfo {
    Rectangle source;
    int left;
    int top;
    int right;
    int bottom;
    int layout;
  } NPatchInfo;

  typedef struct Camera3D {
    Vector3 position;
    Vector3 target;
    Vector3 up;
    float fovy;
    int projection;
  } Camera3D;

  typedef Camera3D Camera;

  typedef struct Camera2D {
    Vector2 offset;
    Vector2 target;
    float rotation;
    float zoom;
  } Camera2D;

  typedef struct Mesh {
    int vertexCount;
    int triangleCount;
    float *vertices;
    float *texcoords;
    float *texcoords2;
    float *normals;
    float *tangents;
    unsigned char *colors;
    unsigned short *indices;
    float *animVertices;
    float *animNormals;
    unsigned char *boneIds;
    float *boneWeights;
    Matrix *boneMatrices;
    int boneCount;
    unsigned int vaoId;
    unsigned int *vboId;
  } Mesh;

  typedef struct Shader {
    unsigned int id;
    int *locs;
  } Shader;

  typedef struct MaterialMap {
    Texture2D texture;
    Color color;
    float value;
  } MaterialMap;

  typedef struct Material {
    Shader shader;
    MaterialMap *maps;
    float params[4];
  } Material;

  typedef struct Transform {
    Vector3 translation;
    Quaternion rotation;
    Vector3 scale;
  } Transform;

  typedef struct BoneInfo {
    char name[32];
    int parent;
  } BoneInfo;

  typedef struct Model {
    Matrix transform;
    int meshCount;
    int materialCount;
    Mesh *meshes;
    Material *materials;
    int *meshMaterial;
    int boneCount;
    BoneInfo *bones;
    Transform *bindPose;
  } Model;

  typedef struct ModelAnimation {
    int boneCount;
    int frameCount;
    BoneInfo *bones;
    Transform **framePoses;
    char name[32];
  } ModelAnimation;

  typedef struct Ray {
    Vector3 position;
    Vector3 direction;
  } Ray;

  typedef struct RayCollision {
    bool hit;
    float distance;
    Vector3 point;
    Vector3 normal;
  } RayCollision;

  typedef struct BoundingBox {
    Vector3 min;
    Vector3 max;
  } BoundingBox;

  typedef struct Wave {
    unsigned int frameCount;
    unsigned int sampleRate;
    unsigned int sampleSize;
    unsigned int channels;
    void *data;
  } Wave;

  typedef struct rAudioBuffer rAudioBuffer;
  typedef struct rAudioProcessor rAudioProcessor;

  typedef struct AudioStream {
    rAudioBuffer *buffer;
    rAudioProcessor *processor;
    unsigned int sampleRate;
    unsigned int sampleSize;
    unsigned int channels;
  } AudioStream;

  typedef struct Sound {
    AudioStream stream;
    unsigned int frameCount;
  } Sound;

  typedef struct Music {
    AudioStream stream;
    unsigned int frameCount;
    bool looping;
    int ctxType;
    void *ctxData;
  } Music;

  typedef struct VrDeviceInfo {
    int hResolution;
    int vResolution;
    float hScreenSize;
    float vScreenSize;
    float eyeToScreenDistance;
    float lensSeparationDistance;
    float interpupillaryDistance;
    float lensDistortionValues[4];
    float chromaAbCorrection[4];
  } VrDeviceInfo;

  typedef struct VrStereoConfig {
    Matrix projection[2];
    Matrix viewOffset[2];
    float leftLensCenter[2];
    float rightLensCenter[2];
    float leftScreenCenter[2];
    float rightScreenCenter[2];
    float scale[2];
    float scaleIn[2];
  } VrStereoConfig;

  typedef struct FilePathList {
    unsigned int capacity;
    unsigned int count;
    char **paths;
  } FilePathList;

  typedef struct AutomationEvent {
    unsigned int frame;
    unsigned int type;
    int params[4];
  } AutomationEvent;

  typedef struct AutomationEventList {
    unsigned int capacity;
    unsigned int count;
    AutomationEvent *events;
  } AutomationEventList;

  typedef enum {
    FONT_DEFAULT = 0,
    FONT_BITMAP,
    FONT_SDF
  } FontType;

  void InitWindow(int width, int height, const char *title);
  void CloseWindow(void);
  bool WindowShouldClose(void);
  bool IsWindowReady(void);
  bool IsWindowFullscreen(void);
  bool IsWindowHidden(void);
  bool IsWindowMinimized(void);
  bool IsWindowMaximized(void);
  bool IsWindowFocused(void);
  bool IsWindowResized(void);
  bool IsWindowState(unsigned int flag);
  void SetWindowState(unsigned int flags);
  void ClearWindowState(unsigned int flags);
  void ToggleFullscreen(void);
  void ToggleBorderlessWindowed(void);
  void MaximizeWindow(void);
  void MinimizeWindow(void);
  void RestoreWindow(void);
  void SetWindowIcon(Image image);
  void SetWindowIcons(Image *images, int count);
  void SetWindowTitle(const char *title);
  void SetWindowPosition(int x, int y);
  void SetWindowMonitor(int monitor);
  void SetWindowMinSize(int width, int height);
  void SetWindowMaxSize(int width, int height);
  void SetWindowSize(int width, int height);
  void SetWindowOpacity(float opacity);
  void SetWindowFocused(void);
  void *GetWindowHandle(void);
  int GetScreenWidth(void);
  int GetScreenHeight(void);
  int GetRenderWidth(void);
  int GetRenderHeight(void);
  int GetMonitorCount(void);
  int GetCurrentMonitor(void);
  Vector2 GetMonitorPosition(int monitor);
  int GetMonitorWidth(int monitor);
  int GetMonitorHeight(int monitor);
  int GetMonitorPhysicalWidth(int monitor);
  int GetMonitorPhysicalHeight(int monitor);
  int GetMonitorRefreshRate(int monitor);
  Vector2 GetWindowPosition(void);
  Vector2 GetWindowScaleDPI(void);
  const char *GetMonitorName(int monitor);
  void SetClipboardText(const char *text);
  const char *GetClipboardText(void);
  Image GetClipboardImage(void);
  void EnableEventWaiting(void);
  void DisableEventWaiting(void);

  void SetShapesTexture(Texture2D texture, Rectangle source);
  Texture2D GetShapesTexture(void);
  Rectangle GetShapesTextureRectangle(void);

  void DrawPixel(int posX, int posY, Color color);
  void DrawPixelV(Vector2 position, Color color);
  void DrawLine(int startPosX, int startPosY, int endPosX, int endPosY, Color color);
  void DrawLineV(Vector2 startPos, Vector2 endPos, Color color);
  void DrawLineEx(Vector2 startPos, Vector2 endPos, float thick, Color color);
  void DrawLineStrip(const Vector2 *points, int pointCount, Color color);
  void DrawLineBezier(Vector2 startPos, Vector2 endPos, float thick, Color color);
  void DrawCircle(int centerX, int centerY, float radius, Color color);
  void DrawCircleSector(Vector2 center, float radius, float startAngle, float endAngle, int segments, Color color);
  void DrawCircleSectorLines(Vector2 center, float radius, float startAngle, float endAngle, int segments, Color color);
  void DrawCircleGradient(int centerX, int centerY, float radius, Color inner, Color outer);
  void DrawCircleV(Vector2 center, float radius, Color color);
  void DrawCircleLines(int centerX, int centerY, float radius, Color color);
  void DrawCircleLinesV(Vector2 center, float radius, Color color);
  void DrawEllipse(int centerX, int centerY, float radiusH, float radiusV, Color color);
  void DrawEllipseLines(int centerX, int centerY, float radiusH, float radiusV, Color color);
  void DrawRing(Vector2 center, float innerRadius, float outerRadius, float startAngle, float endAngle, int segments, Color color);
  void DrawRingLines(Vector2 center, float innerRadius, float outerRadius, float startAngle, float endAngle, int segments, Color color);
  void DrawRectangle(int posX, int posY, int width, int height, Color color);
  void DrawRectangleV(Vector2 position, Vector2 size, Color color);
  void DrawRectangleRec(Rectangle rec, Color color);
  void DrawRectanglePro(Rectangle rec, Vector2 origin, float rotation, Color color);
  void DrawRectangleGradientV(int posX, int posY, int width, int height, Color top, Color bottom);
  void DrawRectangleGradientH(int posX, int posY, int width, int height, Color left, Color right);
  void DrawRectangleGradientEx(Rectangle rec, Color topLeft, Color bottomLeft, Color topRight, Color bottomRight);
  void DrawRectangleLines(int posX, int posY, int width, int height, Color color);
  void DrawRectangleLinesEx(Rectangle rec, float lineThick, Color color);
  void DrawRectangleRounded(Rectangle rec, float roundness, int segments, Color color);
  void DrawRectangleRoundedLines(Rectangle rec, float roundness, int segments, Color color);
  void DrawRectangleRoundedLinesEx(Rectangle rec, float roundness, int segments, float lineThick, Color color);
  void DrawTriangle(Vector2 v1, Vector2 v2, Vector2 v3, Color color);
  void DrawTriangleLines(Vector2 v1, Vector2 v2, Vector2 v3, Color color);
  void DrawTriangleFan(const Vector2 *points, int pointCount, Color color);
  void DrawTriangleStrip(const Vector2 *points, int pointCount, Color color);
  void DrawPoly(Vector2 center, int sides, float radius, float rotation, Color color);
  void DrawPolyLines(Vector2 center, int sides, float radius, float rotation, Color color);
  void DrawPolyLinesEx(Vector2 center, int sides, float radius, float rotation, float lineThick, Color color);

  void DrawSplineLinear(const Vector2 *points, int pointCount, float thick, Color color);
  void DrawSplineBasis(const Vector2 *points, int pointCount, float thick, Color color);
  void DrawSplineCatmullRom(const Vector2 *points, int pointCount, float thick, Color color);
  void DrawSplineBezierQuadratic(const Vector2 *points, int pointCount, float thick, Color color);
  void DrawSplineBezierCubic(const Vector2 *points, int pointCount, float thick, Color color);
  void DrawSplineSegmentLinear(Vector2 p1, Vector2 p2, float thick, Color color);
  void DrawSplineSegmentBasis(Vector2 p1, Vector2 p2, Vector2 p3, Vector2 p4, float thick, Color color);
  void DrawSplineSegmentCatmullRom(Vector2 p1, Vector2 p2, Vector2 p3, Vector2 p4, float thick, Color color);
  void DrawSplineSegmentBezierQuadratic(Vector2 p1, Vector2 c2, Vector2 p3, float thick, Color color);
  void DrawSplineSegmentBezierCubic(Vector2 p1, Vector2 c2, Vector2 c3, Vector2 p4, float thick, Color color);

  Vector2 GetSplinePointLinear(Vector2 startPos, Vector2 endPos, float t);
  Vector2 GetSplinePointBasis(Vector2 p1, Vector2 p2, Vector2 p3, Vector2 p4, float t);
  Vector2 GetSplinePointCatmullRom(Vector2 p1, Vector2 p2, Vector2 p3, Vector2 p4, float t);
  Vector2 GetSplinePointBezierQuad(Vector2 p1, Vector2 c2, Vector2 p3, float t);
  Vector2 GetSplinePointBezierCubic(Vector2 p1, Vector2 c2, Vector2 c3, Vector2 p4, float t);

  bool CheckCollisionRecs(Rectangle rec1, Rectangle rec2);
  bool CheckCollisionCircles(Vector2 center1, float radius1, Vector2 center2, float radius2);
  bool CheckCollisionCircleRec(Vector2 center, float radius, Rectangle rec);
  bool CheckCollisionCircleLine(Vector2 center, float radius, Vector2 p1, Vector2 p2);
  bool CheckCollisionPointRec(Vector2 point, Rectangle rec);
  bool CheckCollisionPointCircle(Vector2 point, Vector2 center, float radius);
  bool CheckCollisionPointTriangle(Vector2 point, Vector2 p1, Vector2 p2, Vector2 p3);
  bool CheckCollisionPointLine(Vector2 point, Vector2 p1, Vector2 p2, int threshold);
  bool CheckCollisionPointPoly(Vector2 point, const Vector2 *points, int pointCount);
  bool CheckCollisionLines(Vector2 startPos1, Vector2 endPos1, Vector2 startPos2, Vector2 endPos2, Vector2 *collisionPoint);
  Rectangle GetCollisionRec(Rectangle rec1, Rectangle rec2);

  void ClearBackground(Color color);
  void BeginDrawing(void);
  void EndDrawing(void);
  void BeginMode2D(Camera2D camera);
  void EndMode2D(void);
  void BeginMode3D(Camera3D camera);
  void EndMode3D(void);
  void BeginTextureMode(RenderTexture2D target);
  void EndTextureMode(void);
  void BeginShaderMode(Shader shader);
  void EndShaderMode(void);
  void BeginBlendMode(int mode);
  void EndBlendMode(void);
  void BeginScissorMode(int x, int y, int width, int height);
  void EndScissorMode(void);
  void BeginVrStereoMode(VrStereoConfig config);
  void EndVrStereoMode(void);

  VrStereoConfig LoadVrStereoConfig(VrDeviceInfo device);
  void UnloadVrStereoConfig(VrStereoConfig config);

  Shader LoadShader(const char *vsFileName, const char *fsFileName);
  Shader LoadShaderFromMemory(const char *vsCode, const char *fsCode);
  bool IsShaderValid(Shader shader);
  int GetShaderLocation(Shader shader, const char *uniformName);
  int GetShaderLocationAttrib(Shader shader, const char *attribName);
  void SetShaderValue(Shader shader, int locIndex, const void *value, int uniformType);
  void SetShaderValueV(Shader shader, int locIndex, const void *value, int uniformType, int count);
  void SetShaderValueMatrix(Shader shader, int locIndex, Matrix mat);
  void SetShaderValueTexture(Shader shader, int locIndex, Texture2D texture);
  void UnloadShader(Shader shader);

  Ray GetScreenToWorldRay(Vector2 position, Camera camera);
  Ray GetScreenToWorldRayEx(Vector2 position, Camera camera, int width, int height);
  Vector2 GetWorldToScreen(Vector3 position, Camera camera);
  Vector2 GetWorldToScreenEx(Vector3 position, Camera camera, int width, int height);
  Vector2 GetWorldToScreen2D(Vector2 position, Camera2D camera);
  Vector2 GetScreenToWorld2D(Vector2 position, Camera2D camera);
  Matrix GetCameraMatrix(Camera camera);
  Matrix GetCameraMatrix2D(Camera2D camera);

  void SetTargetFPS(int fps);
  float GetFrameTime(void);
  double GetTime(void);
  int GetFPS(void);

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

----------------------------------------------------------------------------------------------------
-- [SECTION] Structures Definition
----------------------------------------------------------------------------------------------------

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

--- Vector3, 3 components
--- @class raylib.Vector3: ffi.cdata*
--- @field x number Vector x component
--- @field y number Vector y component
--- @field z number Vector z component

local Vector3Type = ffi.typeof("Vector3")
local Vector3 = Vector3Type --[[@as fun(x: number, y: number, z: number): raylib.Vector3]]

ffi.metatype("Vector3", {
  __eq = function(a, b)
    return ffi.istype(Vector3Type, a) and ffi.istype(Vector3Type, b)
      and a.x == b.x and a.y == b.y and a.z == b.z
  end,
  __tostring = function(v)
    return ("Vector3(%g, %g, %g)"):format(v.x, v.y, v.z)
  end,
})

--- @param x? number Vector x component (defaults to 0)
--- @param y? number Vector y component (defaults to 0)
--- @param z? number Vector z component (defaults to 0)
--- @return raylib.Vector3
--- @nodiscard
raylib.Vector3 = function(x, y, z)
  return Vector3(x or 0, y or 0, z or 0)
end

--- Vector4, 4 components
--- @class raylib.Vector4: ffi.cdata*
--- @field x number Vector x component
--- @field y number Vector y component
--- @field z number Vector z component
--- @field w number Vector w component

local Vector4Type = ffi.typeof("Vector4")
local Vector4 = Vector4Type --[[@as fun(x: number, y: number, z: number, w: number): raylib.Vector4]]

ffi.metatype("Vector4", {
  __eq = function(a, b)
    return ffi.istype(Vector4Type, a) and ffi.istype(Vector4Type, b)
      and a.x == b.x and a.y == b.y and a.z == b.z and a.w == b.w
  end,
  __tostring = function(v)
    return ("Vector4(%g, %g, %g, %g)"):format(v.x, v.y, v.z, v.w)
  end,
})

--- @param x? number Vector x component (defaults to 0)
--- @param y? number Vector y component (defaults to 0)
--- @param z? number Vector z component (defaults to 0)
--- @param w? number Vector w component (defaults to 0)
--- @return raylib.Vector4
--- @nodiscard
raylib.Vector4 = function(x, y, z, w)
  return Vector4(x or 0, y or 0, z or 0, w or 0)
end

--- Quaternion, 4 components (Vector4 alias)
--- @alias raylib.Quaternion raylib.Vector4
raylib.Quaternion = raylib.Vector4

--- Matrix, 4x4 components, column major, OpenGL style, right-handed
--- @class raylib.Matrix: ffi.cdata*
--- @field m0 number
--- @field m1 number
--- @field m2 number
--- @field m3 number
--- @field m4 number
--- @field m5 number
--- @field m6 number
--- @field m7 number
--- @field m8 number
--- @field m9 number
--- @field m10 number
--- @field m11 number
--- @field m12 number
--- @field m13 number
--- @field m14 number
--- @field m15 number

local MatrixType = ffi.typeof("Matrix")
local Matrix = MatrixType --[[@as fun(m0: number, m4: number, m8: number, m12: number, m1: number, m5: number, m9: number, m13: number, m2: number, m6: number, m10: number, m14: number, m3: number, m7: number, m11: number, m15: number): raylib.Matrix]]

ffi.metatype("Matrix", {
  __eq = function(a, b)
    return ffi.istype(MatrixType, a) and ffi.istype(MatrixType, b)
      and a.m0 == b.m0 and a.m4 == b.m4 and a.m8 == b.m8 and a.m12 == b.m12
      and a.m1 == b.m1 and a.m5 == b.m5 and a.m9 == b.m9 and a.m13 == b.m13
      and a.m2 == b.m2 and a.m6 == b.m6 and a.m10 == b.m10 and a.m14 == b.m14
      and a.m3 == b.m3 and a.m7 == b.m7 and a.m11 == b.m11 and a.m15 == b.m15
  end,
  __tostring = function(m)
    return ("Matrix([%g, %g, %g, %g], [%g, %g, %g, %g], [%g, %g, %g, %g], [%g, %g, %g, %g])"):format(
      m.m0, m.m4, m.m8, m.m12,
      m.m1, m.m5, m.m9, m.m13,
      m.m2, m.m6, m.m10, m.m14,
      m.m3, m.m7, m.m11, m.m15
    )
  end,
})

--- Defaults to identity matrix if omitted
--- @param m0 number
--- @param m4 number
--- @param m8 number
--- @param m12 number
--- @param m1 number
--- @param m5 number
--- @param m9 number
--- @param m13 number
--- @param m2 number
--- @param m6 number
--- @param m10 number
--- @param m14 number
--- @param m3 number
--- @param m7 number
--- @param m11 number
--- @param m15 number
--- @return raylib.Matrix
--- @nodiscard
raylib.Matrix = function(m0, m4, m8, m12, m1, m5, m9, m13, m2, m6, m10, m14, m3, m7, m11, m15)
  return Matrix(
    m0, m4, m8, m12,
    m1, m5, m9, m13,
    m2, m6, m10, m14,
    m3, m7, m11, m15
  )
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
--- TextureCubemap, same as Texture
--- @alias raylib.TextureCubemap raylib.Texture

--- RenderTexture, fbo for texture rendering
--- @class raylib.RenderTexture: ffi.cdata*
--- @field id integer OpenGL framebuffer object id
--- @field texture raylib.Texture Color buffer attachment texture
--- @field depth raylib.Texture Depth buffer attachment texture

--- RenderTexture2D, same as RenderTexture
--- @alias raylib.RenderTexture2D raylib.RenderTexture

--- NPatchInfo, n-patch layout info
--- @class raylib.NPatchInfo: ffi.cdata*
--- @field source raylib.Rectangle Texture source rectangle
--- @field left integer Left border offset
--- @field top integer Top border offset
--- @field right integer Right border offset
--- @field bottom integer Bottom border offset
--- @field layout integer Layout of the n-patch: 3x3, 1x3 or 3x1

local NPatchInfoType = ffi.typeof("NPatchInfo")
local NPatchInfo = NPatchInfoType --[[@as fun(source: raylib.Rectangle, left: integer, top: integer, right: integer, bottom: integer, layout: integer): raylib.NPatchInfo]]

ffi.metatype("NPatchInfo", {
  __eq = function(a, b)
    return ffi.istype(NPatchInfoType, a) and ffi.istype(NPatchInfoType, b)
      and a.source == b.source and a.left == b.left and a.top == b.top
      and a.right == b.right and a.bottom == b.bottom and a.layout == b.layout
  end,
})

--- @param source raylib.Rectangle Texture source rectangle
--- @param left integer Left border offset
--- @param top integer Top border offset
--- @param right integer Right border offset
--- @param bottom integer Bottom border offset
--- @param layout? integer NPatchLayout (defaults to 0 / NPATCH_NINE_PATCH)
--- @return raylib.NPatchInfo
--- @nodiscard
raylib.NPatchInfo = function(source, left, top, right, bottom, layout)
  return NPatchInfo(source, left, top, right, bottom, layout or 0)
end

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

--- Camera, defines position/orientation in 3d space
--- @class raylib.Camera3D: ffi.cdata*
--- @field position raylib.Vector3 Camera position
--- @field target raylib.Vector3 Camera target it looks-at
--- @field up raylib.Vector3 Camera up vector (rotation over its axis)
--- @field fovy number Camera field-of-view aperture in Y (degrees) in perspective, used as near plane width in orthographic
--- @field projection integer Camera projection: CAMERA_PERSPECTIVE or CAMERA_ORTHOGRAPHIC

local Camera3DType = ffi.typeof("Camera3D")
local Camera3D = Camera3DType --[[@as fun(position: raylib.Vector3, target: raylib.Vector3, up: raylib.Vector3, fovy: number, projection: integer): raylib.Camera3D]]

ffi.metatype("Camera3D", {
  __eq = function(a, b)
    return ffi.istype(Camera3DType, a) and ffi.istype(Camera3DType, b)
      and a.position == b.position and a.target == b.target and a.up == b.up
      and a.fovy == b.fovy and a.projection == b.projection
  end,
})

--- @param position raylib.Vector3 Camera position
--- @param target raylib.Vector3 Camera target it looks-at
--- @param up raylib.Vector3 Camera up vector (rotation over its axis)
--- @param fovy number Camera field-of-view aperture in Y (degrees) in perspective, used as near plane width in orthographic
--- @param projection? integer CameraProjection (defaults to 0 / CAMERA_PERSPECTIVE)
--- @return raylib.Camera3D
--- @nodiscard
raylib.Camera3D = function(position, target, up, fovy, projection)
  return Camera3D(position, target, up, fovy, projection or 0)
end

--- Camera type fallback, defaults to Camera3D
--- @alias raylib.Camera raylib.Camera3D
raylib.Camera = raylib.Camera3D

--- Camera2D, defines position/orientation in 2d space
--- @class raylib.Camera2D: ffi.cdata*
--- @field offset raylib.Vector2 Camera offset (displacement from target)
--- @field target raylib.Vector2 Camera target (rotation and zoom origin)
--- @field rotation number Camera rotation in degrees
--- @field zoom number Camera zoom (scaling), should be 1.0f by default

local Camera2DType = ffi.typeof("Camera2D")
local Camera2D = Camera2DType --[[@as fun(offset: raylib.Vector2, target: raylib.Vector2, rotation: number, zoom: number): raylib.Camera2D]]

ffi.metatype("Camera2D", {
  __eq = function(a, b)
    return ffi.istype(Camera2DType, a) and ffi.istype(Camera2DType, b)
      and a.offset == b.offset and a.target == b.target
      and a.rotation == b.rotation and a.zoom == b.zoom
  end,
})

--- @param offset? raylib.Vector2 Camera offset (defaults to Vector2(0, 0))
--- @param target? raylib.Vector2 Camera target (defaults to Vector2(0, 0))
--- @param rotation? number Camera rotation in degrees (defaults to 0)
--- @param zoom? number Camera zoom (defaults to 1)
--- @return raylib.Camera2D
--- @nodiscard
raylib.Camera2D = function(offset, target, rotation, zoom)
  return Camera2D(offset or raylib.Vector2(), target or raylib.Vector2(), rotation or 0, zoom or 1)
end

--- Mesh, vertex data and vao/vbo
--- @class raylib.Mesh: ffi.cdata*
--- @field vertexCount integer Number of vertices stored in arrays
--- @field triangleCount integer Number of triangles stored (indexed or not)
--- @field vertices ffi.cdata* Vertex position (XYZ - 3 components per vertex)
--- @field texcoords ffi.cdata* Vertex texture coordinates (UV - 2 components per vertex)
--- @field texcoords2 ffi.cdata* Vertex texture second coordinates (UV - 2 components per vertex)
--- @field normals ffi.cdata* Vertex normals (XYZ - 3 components per vertex)
--- @field tangents ffi.cdata* Vertex tangents (XYZW - 4 components per vertex)
--- @field colors ffi.cdata* Vertex colors (RGBA - 4 components per vertex)
--- @field indices ffi.cdata* Vertex indices (in case vertex data comes indexed)
--- @field animVertices ffi.cdata* Animated vertex positions (after bones transformations)
--- @field animNormals ffi.cdata* Animated normals (after bones transformations)
--- @field boneIds ffi.cdata* Vertex bone ids, max 255 bone ids, up to 4 bones influence by vertex
--- @field boneWeights ffi.cdata* Vertex bone weight, up to 4 bones influence by vertex
--- @field boneMatrices ffi.cdata* Bones animated transformation matrices
--- @field boneCount integer Number of bones
--- @field vaoId integer OpenGL Vertex Array Object id
--- @field vboId ffi.cdata* OpenGL Vertex Buffer Objects id (default vertex data)

--- Shader
--- @class raylib.Shader: ffi.cdata*
--- @field id integer Shader program id
--- @field locs ffi.cdata* Shader locations array (RL_MAX_SHADER_LOCATIONS)

--- MaterialMap
--- @class raylib.MaterialMap: ffi.cdata*
--- @field texture raylib.Texture2D Material map texture
--- @field color raylib.Color Material map color
--- @field value number Material map value

--- Material, includes shader and maps
--- @class raylib.Material: ffi.cdata*
--- @field shader raylib.Shader Material shader
--- @field maps ffi.cdata* Material maps array (MAX_MATERIAL_MAPS)
--- @field params ffi.cdata* Material generic parameters (if required)

--- Transform, vertex transformation data
--- @class raylib.Transform: ffi.cdata*
--- @field translation raylib.Vector3 Translation
--- @field rotation raylib.Quaternion Rotation
--- @field scale raylib.Vector3 Scale

--- Bone, skeletal animation bone
--- @class raylib.BoneInfo: ffi.cdata*
--- @field name ffi.cdata* Bone name
--- @field parent integer Bone parent

--- Model, meshes, materials and animation data
--- @class raylib.Model: ffi.cdata*
--- @field transform raylib.Matrix Local transform matrix
--- @field meshCount integer Number of meshes
--- @field materialCount integer Number of materials
--- @field meshes ffi.cdata* Meshes array
--- @field materials ffi.cdata* Materials array
--- @field meshMaterial ffi.cdata* Mesh material number
--- @field boneCount integer Number of bones
--- @field bones ffi.cdata* Bones information (skeleton)
--- @field bindPose ffi.cdata* Bones base transformation (pose)

--- ModelAnimation
--- @class raylib.ModelAnimation: ffi.cdata*
--- @field boneCount integer Number of bones
--- @field frameCount integer Number of animation frames
--- @field bones ffi.cdata* Bones information (skeleton)
--- @field framePoses ffi.cdata* Poses array by frame
--- @field name ffi.cdata* Animation name

--- Ray, ray for raycasting
--- @class raylib.Ray: ffi.cdata*
--- @field position raylib.Vector3 Ray position (origin)
--- @field direction raylib.Vector3 Ray direction (normalized)

local RayType = ffi.typeof("Ray")
local Ray = RayType --[[@as fun(position: raylib.Vector3, direction: raylib.Vector3): raylib.Ray]]

ffi.metatype("Ray", {
  __eq = function(a, b)
    return ffi.istype(RayType, a) and ffi.istype(RayType, b)
      and a.position == b.position and a.direction == b.direction
  end,
  __tostring = function(r)
    return ("Ray(%s, %s)"):format(tostring(r.position), tostring(r.direction))
  end,
})

--- @param position raylib.Vector3 Ray position (origin)
--- @param direction raylib.Vector3 Ray direction (normalized)
--- @return raylib.Ray
--- @nodiscard
raylib.Ray = function(position, direction)
  return Ray(position, direction)
end

--- RayCollision, ray hit information
--- @class raylib.RayCollision: ffi.cdata*
--- @field hit boolean Did the ray hit something?
--- @field distance number Distance to the nearest hit
--- @field point raylib.Vector3 Point of the nearest hit
--- @field normal raylib.Vector3 Surface normal of hit

--- BoundingBox
--- @class raylib.BoundingBox: ffi.cdata*
--- @field min raylib.Vector3 Minimum vertex box-corner
--- @field max raylib.Vector3 Maximum vertex box-corner

local BoundingBoxType = ffi.typeof("BoundingBox")
local BoundingBox = BoundingBoxType --[[@as fun(min: raylib.Vector3, max: raylib.Vector3): raylib.BoundingBox]]

ffi.metatype("BoundingBox", {
  __eq = function(a, b)
    return ffi.istype(BoundingBoxType, a) and ffi.istype(BoundingBoxType, b)
      and a.min == b.min and a.max == b.max
  end,
  __tostring = function(b)
    return ("BoundingBox(%s, %s)"):format(tostring(b.min), tostring(b.max))
  end,
})

--- @param min raylib.Vector3 Minimum vertex box-corner
--- @param max raylib.Vector3 Maximum vertex box-corner
--- @return raylib.BoundingBox
--- @nodiscard
raylib.BoundingBox = function(min, max)
  return BoundingBox(min, max)
end

--- Wave, audio wave data
--- @class raylib.Wave: ffi.cdata*
--- @field frameCount integer Total number of frames (considering channels)
--- @field sampleRate integer Frequency (samples per second)
--- @field sampleSize integer Bit depth (bits per sample): 8, 16, 32 (24 not supported)
--- @field channels integer Number of channels (1-mono, 2-stereo, ...)
--- @field data ffi.cdata* Buffer data pointer

--- AudioStream, custom audio stream
--- @class raylib.AudioStream: ffi.cdata*
--- @field buffer ffi.cdata* Pointer to internal data used by the audio system
--- @field processor ffi.cdata* Pointer to internal data processor, useful for audio effects
--- @field sampleRate integer Frequency (samples per second)
--- @field sampleSize integer Bit depth (bits per sample): 8, 16, 32 (24 not supported)
--- @field channels integer Number of channels (1-mono, 2-stereo, ...)

--- Sound
--- @class raylib.Sound: ffi.cdata*
--- @field stream raylib.AudioStream Audio stream
--- @field frameCount integer Total number of frames (considering channels)

--- Music, audio stream, anything longer than ~10 seconds should be streamed
--- @class raylib.Music: ffi.cdata*
--- @field stream raylib.AudioStream Audio stream
--- @field frameCount integer Total number of frames (considering channels)
--- @field looping boolean Music looping enable
--- @field ctxType integer Type of music context (audio filetype)
--- @field ctxData ffi.cdata* Audio context data, depends on type

--- VrDeviceInfo, Head-Mounted-Display device parameters
--- @class raylib.VrDeviceInfo: ffi.cdata*
--- @field hResolution integer Horizontal resolution in pixels
--- @field vResolution integer Vertical resolution in pixels
--- @field hScreenSize number Horizontal size in meters
--- @field vScreenSize number Vertical size in meters
--- @field eyeToScreenDistance number Distance between eye and display in meters
--- @field lensSeparationDistance number Lens separation distance in meters
--- @field interpupillaryDistance number IPD (distance between pupils) in meters
--- @field lensDistortionValues ffi.cdata* Lens distortion constant parameters
--- @field chromaAbCorrection ffi.cdata* Chromatic aberration correction parameters

--- VrStereoConfig, VR stereo rendering configuration for simulator
--- @class raylib.VrStereoConfig: ffi.cdata*
--- @field projection ffi.cdata* VR projection matrices (per eye)
--- @field viewOffset ffi.cdata* VR view offset matrices (per eye)
--- @field leftLensCenter ffi.cdata* VR left lens center
--- @field rightLensCenter ffi.cdata* VR right lens center
--- @field leftScreenCenter ffi.cdata* VR left screen center
--- @field rightScreenCenter ffi.cdata* VR right screen center
--- @field scale ffi.cdata* VR distortion scale
--- @field scaleIn ffi.cdata* VR distortion scale in

--- File path list
--- @class raylib.FilePathList: ffi.cdata*
--- @field capacity integer Filepaths max entries
--- @field count integer Filepaths entries count
--- @field paths ffi.cdata* Filepaths entries

--- Automation event
--- @class raylib.AutomationEvent: ffi.cdata*
--- @field frame integer Event frame
--- @field type integer Event type (AutomationEventType)
--- @field params ffi.cdata* Event parameters (if required)

--- Automation event list
--- @class raylib.AutomationEventList: ffi.cdata*
--- @field capacity integer Events max entries (MAX_AUTOMATION_EVENTS)
--- @field count integer Events entries count
--- @field events ffi.cdata* Events entries

----------------------------------------------------------------------------------------------------
-- [SECTION] Enumerators Definition
----------------------------------------------------------------------------------------------------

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

-- System/Window config flags
-- NOTE: Every bit registers one state (use it with bit masks)
-- By default all flags are set to 0

raylib.FLAG_VSYNC_HINT = 0x00000040 --- Set to try enabling V-Sync on GPU
raylib.FLAG_FULLSCREEN_MODE = 0x00000002 --- Set to run program in fullscreen
raylib.FLAG_WINDOW_RESIZABLE = 0x00000004 --- Set to allow resizable window
raylib.FLAG_WINDOW_UNDECORATED = 0x00000008 --- Set to disable window decoration (frame and buttons)
raylib.FLAG_WINDOW_HIDDEN = 0x00000080 --- Set to hide window
raylib.FLAG_WINDOW_MINIMIZED = 0x00000200 --- Set to minimize window (iconify)
raylib.FLAG_WINDOW_MAXIMIZED = 0x00000400 --- Set to maximize window (expanded to monitor)
raylib.FLAG_WINDOW_UNFOCUSED = 0x00000800 --- Set to window non focused
raylib.FLAG_WINDOW_TOPMOST = 0x00001000 --- Set to window always on top
raylib.FLAG_WINDOW_ALWAYS_RUN = 0x00000100 --- Set to allow windows running while minimized
raylib.FLAG_WINDOW_TRANSPARENT = 0x00000010 --- Set to allow transparent framebuffer
raylib.FLAG_WINDOW_HIGHDPI = 0x00002000 --- Set to support HighDPI
raylib.FLAG_WINDOW_MOUSE_PASSTHROUGH = 0x00004000 --- Set to support mouse passthrough, only supported when FLAG_WINDOW_UNDECORATED
raylib.FLAG_BORDERLESS_WINDOWED_MODE = 0x00008000 --- Set to run program in borderless windowed mode
raylib.FLAG_MSAA_4X_HINT = 0x00000020 --- Set to try enabling MSAA 4X
raylib.FLAG_INTERLACED_HINT = 0x00010000 --- Set to try enabling interlaced video format (for V3D)

-- Trace log level

raylib.LOG_ALL = 0 --- Display all logs
raylib.LOG_TRACE = 1 --- Trace logging, intended for internal use only
raylib.LOG_DEBUG = 2 --- Debug logging, used for internal debugging, it should be disabled on release builds
raylib.LOG_INFO = 3 --- Info logging, used for program execution info
raylib.LOG_WARNING = 4 --- Warning logging, used on recoverable failures
raylib.LOG_ERROR = 5 --- Error logging, used on unrecoverable failures
raylib.LOG_FATAL = 6 --- Fatal logging, used to abort program: exit(EXIT_FAILURE)
raylib.LOG_NONE = 7 --- Disable logging

-- Keyboard keys (US keyboard layout)

raylib.KEY_NULL = 0 --- Key: NULL, used for no key pressed

-- Alphanumeric keys

raylib.KEY_APOSTROPHE = 39 --- Key: '
raylib.KEY_COMMA = 44 --- Key: ,
raylib.KEY_MINUS = 45 --- Key: -
raylib.KEY_PERIOD = 46 --- Key: .
raylib.KEY_SLASH = 47 --- Key: /
raylib.KEY_ZERO = 48 --- Key: 0
raylib.KEY_ONE = 49 --- Key: 1
raylib.KEY_TWO = 50 --- Key: 2
raylib.KEY_THREE = 51 --- Key: 3
raylib.KEY_FOUR = 52 --- Key: 4
raylib.KEY_FIVE = 53 --- Key: 5
raylib.KEY_SIX = 54 --- Key: 6
raylib.KEY_SEVEN = 55 --- Key: 7
raylib.KEY_EIGHT = 56 --- Key: 8
raylib.KEY_NINE = 57 --- Key: 9
raylib.KEY_SEMICOLON = 59 --- Key: ;
raylib.KEY_EQUAL = 61 --- Key: =
raylib.KEY_A = 65 --- Key: A | a
raylib.KEY_B = 66 --- Key: B | b
raylib.KEY_C = 67 --- Key: C | c
raylib.KEY_D = 68 --- Key: D | d
raylib.KEY_E = 69 --- Key: E | e
raylib.KEY_F = 70 --- Key: F | f
raylib.KEY_G = 71 --- Key: G | g
raylib.KEY_H = 72 --- Key: H | h
raylib.KEY_I = 73 --- Key: I | i
raylib.KEY_J = 74 --- Key: J | j
raylib.KEY_K = 75 --- Key: K | k
raylib.KEY_L = 76 --- Key: L | l
raylib.KEY_M = 77 --- Key: M | m
raylib.KEY_N = 78 --- Key: N | n
raylib.KEY_O = 79 --- Key: O | o
raylib.KEY_P = 80 --- Key: P | p
raylib.KEY_Q = 81 --- Key: Q | q
raylib.KEY_R = 82 --- Key: R | r
raylib.KEY_S = 83 --- Key: S | s
raylib.KEY_T = 84 --- Key: T | t
raylib.KEY_U = 85 --- Key: U | u
raylib.KEY_V = 86 --- Key: V | v
raylib.KEY_W = 87 --- Key: W | w
raylib.KEY_X = 88 --- Key: X | x
raylib.KEY_Y = 89 --- Key: Y | y
raylib.KEY_Z = 90 --- Key: Z | z
raylib.KEY_LEFT_BRACKET = 91 --- Key: [
raylib.KEY_BACKSLASH = 92 --- Key: '\'
raylib.KEY_RIGHT_BRACKET = 93 --- Key: ]
raylib.KEY_GRAVE = 96 --- Key: `

-- Function keys

raylib.KEY_SPACE = 32 --- Key: Space
raylib.KEY_ESCAPE = 256 --- Key: Esc
raylib.KEY_ENTER = 257 --- Key: Enter
raylib.KEY_TAB = 258 --- Key: Tab
raylib.KEY_BACKSPACE = 259 --- Key: Backspace
raylib.KEY_INSERT = 260 --- Key: Ins
raylib.KEY_DELETE = 261 --- Key: Del
raylib.KEY_RIGHT = 262 --- Key: Cursor right
raylib.KEY_LEFT = 263 --- Key: Cursor left
raylib.KEY_DOWN = 264 --- Key: Cursor down
raylib.KEY_UP = 265 --- Key: Cursor up
raylib.KEY_PAGE_UP = 266 --- Key: Page up
raylib.KEY_PAGE_DOWN = 267 --- Key: Page down
raylib.KEY_HOME = 268 --- Key: Home
raylib.KEY_END = 269 --- Key: End
raylib.KEY_CAPS_LOCK = 280 --- Key: Caps lock
raylib.KEY_SCROLL_LOCK = 281 --- Key: Scroll down
raylib.KEY_NUM_LOCK = 282 --- Key: Num lock
raylib.KEY_PRINT_SCREEN = 283 --- Key: Print screen
raylib.KEY_PAUSE = 284 --- Key: Pause
raylib.KEY_F1 = 290 --- Key: F1
raylib.KEY_F2 = 291 --- Key: F2
raylib.KEY_F3 = 292 --- Key: F3
raylib.KEY_F4 = 293 --- Key: F4
raylib.KEY_F5 = 294 --- Key: F5
raylib.KEY_F6 = 295 --- Key: F6
raylib.KEY_F7 = 296 --- Key: F7
raylib.KEY_F8 = 297 --- Key: F8
raylib.KEY_F9 = 298 --- Key: F9
raylib.KEY_F10 = 299 --- Key: F10
raylib.KEY_F11 = 300 --- Key: F11
raylib.KEY_F12 = 301 --- Key: F12
raylib.KEY_LEFT_SHIFT = 340 --- Key: Shift left
raylib.KEY_LEFT_CONTROL = 341 --- Key: Control left
raylib.KEY_LEFT_ALT = 342 --- Key: Alt left
raylib.KEY_LEFT_SUPER = 343 --- Key: Super left
raylib.KEY_RIGHT_SHIFT = 344 --- Key: Shift right
raylib.KEY_RIGHT_CONTROL = 345 --- Key: Control right
raylib.KEY_RIGHT_ALT = 346 --- Key: Alt right
raylib.KEY_RIGHT_SUPER = 347 --- Key: Super right
raylib.KEY_KB_MENU = 348 --- Key: KB menu

-- Keypad keys

raylib.KEY_KP_0 = 320 --- Key: Keypad 0
raylib.KEY_KP_1 = 321 --- Key: Keypad 1
raylib.KEY_KP_2 = 322 --- Key: Keypad 2
raylib.KEY_KP_3 = 323 --- Key: Keypad 3
raylib.KEY_KP_4 = 324 --- Key: Keypad 4
raylib.KEY_KP_5 = 325 --- Key: Keypad 5
raylib.KEY_KP_6 = 326 --- Key: Keypad 6
raylib.KEY_KP_7 = 327 --- Key: Keypad 7
raylib.KEY_KP_8 = 328 --- Key: Keypad 8
raylib.KEY_KP_9 = 329 --- Key: Keypad 9
raylib.KEY_KP_DECIMAL = 330 --- Key: Keypad .
raylib.KEY_KP_DIVIDE = 331 --- Key: Keypad /
raylib.KEY_KP_MULTIPLY = 332 --- Key: Keypad *
raylib.KEY_KP_SUBTRACT = 333 --- Key: Keypad -
raylib.KEY_KP_ADD = 334 --- Key: Keypad +
raylib.KEY_KP_ENTER = 335 --- Key: Keypad Enter
raylib.KEY_KP_EQUAL = 336 --- Key: Keypad =

-- Android key buttons

raylib.KEY_BACK = 4 --- Key: Android back button
raylib.KEY_MENU = 5 --- Key: Android menu button
raylib.KEY_VOLUME_UP = 24 --- Key: Android volume up button
raylib.KEY_VOLUME_DOWN = 25 --- Key: Android volume down button

-- Mouse buttons

raylib.MOUSE_BUTTON_LEFT = 0 --- Mouse button left
raylib.MOUSE_BUTTON_RIGHT = 1 --- Mouse button right
raylib.MOUSE_BUTTON_MIDDLE = 2 --- Mouse button middle (pressed wheel)
raylib.MOUSE_BUTTON_SIDE = 3 --- Mouse button side (advanced mouse device)
raylib.MOUSE_BUTTON_EXTRA = 4 --- Mouse button extra (advanced mouse device)
raylib.MOUSE_BUTTON_FORWARD = 5 --- Mouse button forward (advanced mouse device)
raylib.MOUSE_BUTTON_BACK = 6 --- Mouse button back (advanced mouse device)

-- Mouse cursor

raylib.MOUSE_CURSOR_DEFAULT = 0 --- Default pointer shape
raylib.MOUSE_CURSOR_ARROW = 1 --- Arrow shape
raylib.MOUSE_CURSOR_IBEAM = 2 --- Text writing cursor shape
raylib.MOUSE_CURSOR_CROSSHAIR = 3 --- Cross shape
raylib.MOUSE_CURSOR_POINTING_HAND = 4 --- Pointing hand cursor
raylib.MOUSE_CURSOR_RESIZE_EW = 5 --- Horizontal resize/move arrow shape
raylib.MOUSE_CURSOR_RESIZE_NS = 6 --- Vertical resize/move arrow shape
raylib.MOUSE_CURSOR_RESIZE_NWSE = 7 --- Top-left to bottom-right diagonal resize/move arrow shape
raylib.MOUSE_CURSOR_RESIZE_NESW = 8 --- The top-right to bottom-left diagonal resize/move arrow shape
raylib.MOUSE_CURSOR_RESIZE_ALL = 9 --- The omnidirectional resize/move cursor shape
raylib.MOUSE_CURSOR_NOT_ALLOWED = 10 --- The operation-not-allowed shape

-- Gamepad buttons

raylib.GAMEPAD_BUTTON_UNKNOWN = 0 --- Unknown button, just for error checking
raylib.GAMEPAD_BUTTON_LEFT_FACE_UP = 1 --- Gamepad left DPAD up button
raylib.GAMEPAD_BUTTON_LEFT_FACE_RIGHT = 2 --- Gamepad left DPAD right button
raylib.GAMEPAD_BUTTON_LEFT_FACE_DOWN = 3 --- Gamepad left DPAD down button
raylib.GAMEPAD_BUTTON_LEFT_FACE_LEFT = 4 --- Gamepad left DPAD left button
raylib.GAMEPAD_BUTTON_RIGHT_FACE_UP = 5 --- Gamepad right button up (i.e. PS3: Triangle, Xbox: Y)
raylib.GAMEPAD_BUTTON_RIGHT_FACE_RIGHT = 6 --- Gamepad right button right (i.e. PS3: Circle, Xbox: B)
raylib.GAMEPAD_BUTTON_RIGHT_FACE_DOWN = 7 --- Gamepad right button down (i.e. PS3: Cross, Xbox: A)
raylib.GAMEPAD_BUTTON_RIGHT_FACE_LEFT = 8 --- Gamepad right button left (i.e. PS3: Square, Xbox: X)
raylib.GAMEPAD_BUTTON_LEFT_TRIGGER_1 = 9 --- Gamepad top/back trigger left (first), it could be a trailing button
raylib.GAMEPAD_BUTTON_LEFT_TRIGGER_2 = 10 --- Gamepad top/back trigger left (second), it could be a trailing button
raylib.GAMEPAD_BUTTON_RIGHT_TRIGGER_1 = 11 --- Gamepad top/back trigger right (first), it could be a trailing button
raylib.GAMEPAD_BUTTON_RIGHT_TRIGGER_2 = 12 --- Gamepad top/back trigger right (second), it could be a trailing button
raylib.GAMEPAD_BUTTON_MIDDLE_LEFT = 13 --- Gamepad center buttons, left one (i.e. PS3: Select)
raylib.GAMEPAD_BUTTON_MIDDLE = 14 --- Gamepad center buttons, middle one (i.e. PS3: PS, Xbox: XBOX)
raylib.GAMEPAD_BUTTON_MIDDLE_RIGHT = 15 --- Gamepad center buttons, right one (i.e. PS3: Start)
raylib.GAMEPAD_BUTTON_LEFT_THUMB = 16 --- Gamepad joystick pressed button left
raylib.GAMEPAD_BUTTON_RIGHT_THUMB = 17 --- Gamepad joystick pressed button right

-- Gamepad axis

raylib.GAMEPAD_AXIS_LEFT_X = 0 --- Gamepad left stick X axis
raylib.GAMEPAD_AXIS_LEFT_Y = 1 --- Gamepad left stick Y axis
raylib.GAMEPAD_AXIS_RIGHT_X = 2 --- Gamepad right stick X axis
raylib.GAMEPAD_AXIS_RIGHT_Y = 3 --- Gamepad right stick Y axis
raylib.GAMEPAD_AXIS_LEFT_TRIGGER = 4 --- Gamepad back trigger left, pressure level: [1..-1]
raylib.GAMEPAD_AXIS_RIGHT_TRIGGER = 5 --- Gamepad back trigger right, pressure level: [1..-1]

-- Material map index

raylib.MATERIAL_MAP_ALBEDO = 0 --- Albedo material (same as: MATERIAL_MAP_DIFFUSE)
raylib.MATERIAL_MAP_METALNESS = 1 --- Metalness material (same as: MATERIAL_MAP_SPECULAR)
raylib.MATERIAL_MAP_NORMAL = 2 --- Normal material
raylib.MATERIAL_MAP_ROUGHNESS = 3 --- Roughness material
raylib.MATERIAL_MAP_OCCLUSION = 4 --- Ambient occlusion material
raylib.MATERIAL_MAP_EMISSION = 5 --- Emission material
raylib.MATERIAL_MAP_HEIGHT = 6 --- Heightmap material
raylib.MATERIAL_MAP_CUBEMAP = 7 --- Cubemap material (NOTE: Uses GL_TEXTURE_CUBE_MAP)
raylib.MATERIAL_MAP_IRRADIANCE = 8 --- Irradiance material (NOTE: Uses GL_TEXTURE_CUBE_MAP)
raylib.MATERIAL_MAP_PREFILTER = 9 --- Prefilter material (NOTE: Uses GL_TEXTURE_CUBE_MAP)
raylib.MATERIAL_MAP_BRDF = 10 --- Brdf material
raylib.MATERIAL_MAP_DIFFUSE = raylib.MATERIAL_MAP_ALBEDO
raylib.MATERIAL_MAP_SPECULAR = raylib.MATERIAL_MAP_METALNESS

-- Shader location index

raylib.SHADER_LOC_VERTEX_POSITION = 0 --- Shader location: vertex attribute: position
raylib.SHADER_LOC_VERTEX_TEXCOORD01 = 1 --- Shader location: vertex attribute: texcoord01
raylib.SHADER_LOC_VERTEX_TEXCOORD02 = 2 --- Shader location: vertex attribute: texcoord02
raylib.SHADER_LOC_VERTEX_NORMAL = 3 --- Shader location: vertex attribute: normal
raylib.SHADER_LOC_VERTEX_TANGENT = 4 --- Shader location: vertex attribute: tangent
raylib.SHADER_LOC_VERTEX_COLOR = 5 --- Shader location: vertex attribute: color
raylib.SHADER_LOC_MATRIX_MVP = 6 --- Shader location: matrix uniform: model-view-projection
raylib.SHADER_LOC_MATRIX_VIEW = 7 --- Shader location: matrix uniform: view (camera transform)
raylib.SHADER_LOC_MATRIX_PROJECTION = 8 --- Shader location: matrix uniform: projection
raylib.SHADER_LOC_MATRIX_MODEL = 9 --- Shader location: matrix uniform: model (transform)
raylib.SHADER_LOC_MATRIX_NORMAL = 10 --- Shader location: matrix uniform: normal
raylib.SHADER_LOC_VECTOR_VIEW = 11 --- Shader location: vector uniform: view
raylib.SHADER_LOC_COLOR_DIFFUSE = 12 --- Shader location: vector uniform: diffuse color
raylib.SHADER_LOC_COLOR_SPECULAR = 13 --- Shader location: vector uniform: specular color
raylib.SHADER_LOC_COLOR_AMBIENT = 14 --- Shader location: vector uniform: ambient color
raylib.SHADER_LOC_MAP_ALBEDO = 15 --- Shader location: sampler2d texture: albedo (same as: SHADER_LOC_MAP_DIFFUSE)
raylib.SHADER_LOC_MAP_METALNESS = 16 --- Shader location: sampler2d texture: metalness (same as: SHADER_LOC_MAP_SPECULAR)
raylib.SHADER_LOC_MAP_NORMAL = 17 --- Shader location: sampler2d texture: normal
raylib.SHADER_LOC_MAP_ROUGHNESS = 18 --- Shader location: sampler2d texture: roughness
raylib.SHADER_LOC_MAP_OCCLUSION = 19 --- Shader location: sampler2d texture: occlusion
raylib.SHADER_LOC_MAP_EMISSION = 20 --- Shader location: sampler2d texture: emission
raylib.SHADER_LOC_MAP_HEIGHT = 21 --- Shader location: sampler2d texture: height
raylib.SHADER_LOC_MAP_CUBEMAP = 22 --- Shader location: samplerCube texture: cubemap
raylib.SHADER_LOC_MAP_IRRADIANCE = 23 --- Shader location: samplerCube texture: irradiance
raylib.SHADER_LOC_MAP_PREFILTER = 24 --- Shader location: samplerCube texture: prefilter
raylib.SHADER_LOC_MAP_BRDF = 25 --- Shader location: sampler2d texture: brdf
raylib.SHADER_LOC_VERTEX_BONEIDS = 26 --- Shader location: vertex attribute: boneIds
raylib.SHADER_LOC_VERTEX_BONEWEIGHTS = 27 --- Shader location: vertex attribute: boneWeights
raylib.SHADER_LOC_BONE_MATRICES = 28 --- Shader location: array of matrices uniform: boneMatrices
raylib.SHADER_LOC_MAP_DIFFUSE = raylib.SHADER_LOC_MAP_ALBEDO
raylib.SHADER_LOC_MAP_SPECULAR = raylib.SHADER_LOC_MAP_METALNESS

-- Shader uniform data type

raylib.SHADER_UNIFORM_FLOAT = 0 --- Shader uniform type: float
raylib.SHADER_UNIFORM_VEC2 = 1 --- Shader uniform type: vec2 (2 float)
raylib.SHADER_UNIFORM_VEC3 = 2 --- Shader uniform type: vec3 (3 float)
raylib.SHADER_UNIFORM_VEC4 = 3 --- Shader uniform type: vec4 (4 float)
raylib.SHADER_UNIFORM_INT = 4 --- Shader uniform type: int
raylib.SHADER_UNIFORM_IVEC2 = 5 --- Shader uniform type: ivec2 (2 int)
raylib.SHADER_UNIFORM_IVEC3 = 6 --- Shader uniform type: ivec3 (3 int)
raylib.SHADER_UNIFORM_IVEC4 = 7 --- Shader uniform type: ivec4 (4 int)
raylib.SHADER_UNIFORM_SAMPLER2D = 8 --- Shader uniform type: sampler2d

-- Shader attribute data types

raylib.SHADER_ATTRIB_FLOAT = 0 --- Shader attribute type: float
raylib.SHADER_ATTRIB_VEC2 = 1 --- Shader attribute type: vec2 (2 float)
raylib.SHADER_ATTRIB_VEC3 = 2 --- Shader attribute type: vec3 (3 float)
raylib.SHADER_ATTRIB_VEC4 = 3 --- Shader attribute type: vec4 (4 float)

-- Pixel formats

raylib.PIXELFORMAT_UNCOMPRESSED_GRAYSCALE = 1 --- 8 bit per pixel (no alpha)
raylib.PIXELFORMAT_UNCOMPRESSED_GRAY_ALPHA = 2 --- 8*2 bpp (2 channels)
raylib.PIXELFORMAT_UNCOMPRESSED_R5G6B5 = 3 --- 16 bpp
raylib.PIXELFORMAT_UNCOMPRESSED_R8G8B8 = 4 --- 24 bpp
raylib.PIXELFORMAT_UNCOMPRESSED_R5G5B5A1 = 5 --- 16 bpp (1 bit alpha)
raylib.PIXELFORMAT_UNCOMPRESSED_R4G4B4A4 = 6 --- 16 bpp (4 bit alpha)
raylib.PIXELFORMAT_UNCOMPRESSED_R8G8B8A8 = 7 --- 32 bpp
raylib.PIXELFORMAT_UNCOMPRESSED_R32 = 8 --- 32 bpp (1 channel - float)
raylib.PIXELFORMAT_UNCOMPRESSED_R32G32B32 = 9 --- 32*3 bpp (3 channels - float)
raylib.PIXELFORMAT_UNCOMPRESSED_R32G32B32A32 = 10 --- 32*4 bpp (4 channels - float)
raylib.PIXELFORMAT_UNCOMPRESSED_R16 = 11 --- 16 bpp (1 channel - half float)
raylib.PIXELFORMAT_UNCOMPRESSED_R16G16B16 = 12 --- 16*3 bpp (3 channels - half float)
raylib.PIXELFORMAT_UNCOMPRESSED_R16G16B16A16 = 13 --- 16*4 bpp (4 channels - half float)
raylib.PIXELFORMAT_COMPRESSED_DXT1_RGB = 14 --- 4 bpp (no alpha)
raylib.PIXELFORMAT_COMPRESSED_DXT1_RGBA = 15 --- 4 bpp (1 bit alpha)
raylib.PIXELFORMAT_COMPRESSED_DXT3_RGBA = 16 --- 8 bpp
raylib.PIXELFORMAT_COMPRESSED_DXT5_RGBA = 17 --- 8 bpp
raylib.PIXELFORMAT_COMPRESSED_ETC1_RGB = 18 --- 4 bpp
raylib.PIXELFORMAT_COMPRESSED_ETC2_RGB = 19 --- 4 bpp
raylib.PIXELFORMAT_COMPRESSED_ETC2_EAC_RGBA = 20 --- 8 bpp
raylib.PIXELFORMAT_COMPRESSED_PVRT_RGB = 21 --- 4 bpp
raylib.PIXELFORMAT_COMPRESSED_PVRT_RGBA = 22 --- 4 bpp
raylib.PIXELFORMAT_COMPRESSED_ASTC_4x4_RGBA = 23 --- 8 bpp
raylib.PIXELFORMAT_COMPRESSED_ASTC_8x8_RGBA = 24 --- 2 bpp

-- Texture parameters: filter mode

raylib.TEXTURE_FILTER_POINT = 0 --- No filter, just pixel approximation
raylib.TEXTURE_FILTER_BILINEAR = 1 --- Linear filtering
raylib.TEXTURE_FILTER_TRILINEAR = 2 --- Trilinear filtering (linear with mipmaps)
raylib.TEXTURE_FILTER_ANISOTROPIC_4X = 3 --- Anisotropic filtering 4x
raylib.TEXTURE_FILTER_ANISOTROPIC_8X = 4 --- Anisotropic filtering 8x
raylib.TEXTURE_FILTER_ANISOTROPIC_16X = 5 --- Anisotropic filtering 16x

-- Texture parameters: wrap mode

raylib.TEXTURE_WRAP_REPEAT = 0 --- Repeats texture in tiled mode
raylib.TEXTURE_WRAP_CLAMP = 1 --- Clamps texture to edge pixel in tiled mode
raylib.TEXTURE_WRAP_MIRROR_REPEAT = 2 --- Mirrors and repeats the texture in tiled mode
raylib.TEXTURE_WRAP_MIRROR_CLAMP = 3 --- Mirrors and clamps to border the texture in tiled mode

-- Cubemap layouts

raylib.CUBEMAP_LAYOUT_AUTO_DETECT = 0 --- Automatically detect layout type
raylib.CUBEMAP_LAYOUT_LINE_VERTICAL = 1 --- Layout is defined by a vertical line with faces
raylib.CUBEMAP_LAYOUT_LINE_HORIZONTAL = 2 --- Layout is defined by a horizontal line with faces
raylib.CUBEMAP_LAYOUT_CROSS_THREE_BY_FOUR = 3 --- Layout is defined by a 3x4 cross with cubemap faces
raylib.CUBEMAP_LAYOUT_CROSS_FOUR_BY_THREE = 4 --- Layout is defined by a 4x3 cross with cubemap faces

-- Font type, defines generation method

raylib.FONT_DEFAULT = 0 --- Default font generation, anti-aliased
raylib.FONT_BITMAP = 1 --- Bitmap font generation, no anti-aliasing
raylib.FONT_SDF = 2 --- SDF font generation, requires external shader

-- Color blending modes (pre-defined)

raylib.BLEND_ALPHA = 0 --- Blend textures considering alpha (default)
raylib.BLEND_ADDITIVE = 1 --- Blend textures adding colors
raylib.BLEND_MULTIPLIED = 2 --- Blend textures multiplying colors
raylib.BLEND_ADD_COLORS = 3 --- Blend textures adding colors (alternative)
raylib.BLEND_SUBTRACT_COLORS = 4 --- Blend textures subtracting colors (alternative)
raylib.BLEND_ALPHA_PREMULTIPLY = 5 --- Blend premultiplied textures considering alpha
raylib.BLEND_CUSTOM = 6 --- Blend textures using custom src/dst factors (use rlSetBlendFactors())
raylib.BLEND_CUSTOM_SEPARATE = 7 --- Blend textures using custom rgb/alpha separate src/dst factors (use rlSetBlendFactorsSeparate())

-- Gesture
-- NOTE: Provided as bit-wise flags to enable only desired gestures

raylib.GESTURE_NONE = 0 --- No gesture
raylib.GESTURE_TAP = 1 --- Tap gesture
raylib.GESTURE_DOUBLETAP = 2 --- Double tap gesture
raylib.GESTURE_HOLD = 4 --- Hold gesture
raylib.GESTURE_DRAG = 8 --- Drag gesture
raylib.GESTURE_SWIPE_RIGHT = 16 --- Swipe right gesture
raylib.GESTURE_SWIPE_LEFT = 32 --- Swipe left gesture
raylib.GESTURE_SWIPE_UP = 64 --- Swipe up gesture
raylib.GESTURE_SWIPE_DOWN = 128 --- Swipe down gesture
raylib.GESTURE_PINCH_IN = 256 --- Pinch in gesture
raylib.GESTURE_PINCH_OUT = 512 --- Pinch out gesture

-- Camera system modes

raylib.CAMERA_CUSTOM = 0 --- Camera custom, controlled by user (UpdateCamera() does nothing)
raylib.CAMERA_FREE = 1 --- Camera free mode
raylib.CAMERA_ORBITAL = 2 --- Camera orbital, around target, zoom supported
raylib.CAMERA_FIRST_PERSON = 3 --- Camera first person
raylib.CAMERA_THIRD_PERSON = 4 --- Camera third person

-- Camera projection

raylib.CAMERA_PERSPECTIVE = 0 --- Perspective projection
raylib.CAMERA_ORTHOGRAPHIC = 1 --- Orthographic projection

-- N-patch layout

raylib.NPATCH_NINE_PATCH = 0 --- Npatch layout: 3x3 tiles
raylib.NPATCH_THREE_PATCH_VERTICAL = 1 --- Npatch layout: 1x3 tiles
raylib.NPATCH_THREE_PATCH_HORIZONTAL = 2 --- Npatch layout: 3x1 tiles

----------------------------------------------------------------------------------------------------
-- [SECTION] Window and Graphics Device Functions (Module: core)
----------------------------------------------------------------------------------------------------

-- Window-related functions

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

--- Check if window has been initialized successfully
--- @return boolean
--- @nodiscard
raylib.IsWindowReady = function()
  return raylib_c.IsWindowReady()
end

--- Check if window is currently fullscreen
--- @return boolean
--- @nodiscard
raylib.IsWindowFullscreen = function()
  return raylib_c.IsWindowFullscreen()
end

--- Check if window is currently hidden
--- @return boolean
--- @nodiscard
raylib.IsWindowHidden = function()
  return raylib_c.IsWindowHidden()
end

--- Check if window is currently minimized
--- @return boolean
--- @nodiscard
raylib.IsWindowMinimized = function()
  return raylib_c.IsWindowMinimized()
end

--- Check if window is currently maximized
--- @return boolean
--- @nodiscard
raylib.IsWindowMaximized = function()
  return raylib_c.IsWindowMaximized()
end

--- Check if window is currently focused
--- @return boolean
--- @nodiscard
raylib.IsWindowFocused = function()
  return raylib_c.IsWindowFocused()
end

--- Check if window has been resized last frame
--- @return boolean
--- @nodiscard
raylib.IsWindowResized = function()
  return raylib_c.IsWindowResized()
end

--- Check if one specific window flag is enabled
--- @param flag integer
--- @return boolean
--- @nodiscard
raylib.IsWindowState = function(flag)
  return raylib_c.IsWindowState(flag)
end

--- Set window configuration state using flags
--- @param flags integer
raylib.SetWindowState = function(flags)
  raylib_c.SetWindowState(flags)
end

--- Clear window configuration state flags
--- @param flags integer
raylib.ClearWindowState = function(flags)
  raylib_c.ClearWindowState(flags)
end

--- Toggle window state: fullscreen/windowed, resizes monitor to match window resolution
raylib.ToggleFullscreen = function()
  raylib_c.ToggleFullscreen()
end

--- Toggle window state: borderless windowed, resizes window to match monitor resolution
raylib.ToggleBorderlessWindowed = function()
  raylib_c.ToggleBorderlessWindowed()
end

--- Set window state: maximized, if resizable
raylib.MaximizeWindow = function()
  raylib_c.MaximizeWindow()
end

--- Set window state: minimized, if resizable
raylib.MinimizeWindow = function()
  raylib_c.MinimizeWindow()
end

--- Set window state: not minimized/maximized
raylib.RestoreWindow = function()
  raylib_c.RestoreWindow()
end

--- Set icon for window (single image, RGBA 32bit)
--- @param image raylib.Image
raylib.SetWindowIcon = function(image)
  raylib_c.SetWindowIcon(image)
end

--- Set icon for window (multiple images, RGBA 32bit)
--- @param images ffi.cdata*|raylib.Image[]
--- @param count? integer Defaults to #images when images is a table
raylib.SetWindowIcons = function(images, count)
  if type(images) == "table" then
    count = count or #images
    images = ffi.new("Image[?]", count, images)
  end
  raylib_c.SetWindowIcons(images, count)
end

--- Set title for window
--- @param title string
raylib.SetWindowTitle = function(title)
  raylib_c.SetWindowTitle(title)
end

--- Set window position on screen
--- @param x integer
--- @param y integer
raylib.SetWindowPosition = function(x, y)
  raylib_c.SetWindowPosition(x, y)
end

--- Set monitor for the current window
--- @param monitor integer
raylib.SetWindowMonitor = function(monitor)
  raylib_c.SetWindowMonitor(monitor)
end

--- Set window minimum dimensions (for FLAG_WINDOW_RESIZABLE)
--- @param width integer
--- @param height integer
raylib.SetWindowMinSize = function(width, height)
  raylib_c.SetWindowMinSize(width, height)
end

--- Set window maximum dimensions (for FLAG_WINDOW_RESIZABLE)
--- @param width integer
--- @param height integer
raylib.SetWindowMaxSize = function(width, height)
  raylib_c.SetWindowMaxSize(width, height)
end

--- Set window dimensions
--- @param width integer
--- @param height integer
raylib.SetWindowSize = function(width, height)
  raylib_c.SetWindowSize(width, height)
end

--- Set window opacity [0.0f..1.0f]
--- @param opacity number
raylib.SetWindowOpacity = function(opacity)
  raylib_c.SetWindowOpacity(opacity)
end

--- Set window focused
raylib.SetWindowFocused = function()
  raylib_c.SetWindowFocused()
end

--- Get native window handle
--- @return ffi.cdata*
--- @nodiscard
raylib.GetWindowHandle = function()
  return raylib_c.GetWindowHandle()
end

--- Get current screen width
--- @return integer
--- @nodiscard
raylib.GetScreenWidth = function()
  return raylib_c.GetScreenWidth()
end

--- Get current screen height
--- @return integer
--- @nodiscard
raylib.GetScreenHeight = function()
  return raylib_c.GetScreenHeight()
end

--- Get current render width (it considers HiDPI)
--- @return integer
--- @nodiscard
raylib.GetRenderWidth = function()
  return raylib_c.GetRenderWidth()
end

--- Get current render height (it considers HiDPI)
--- @return integer
--- @nodiscard
raylib.GetRenderHeight = function()
  return raylib_c.GetRenderHeight()
end

--- Get number of connected monitors
--- @return integer
--- @nodiscard
raylib.GetMonitorCount = function()
  return raylib_c.GetMonitorCount()
end

--- Get current monitor where window is placed
--- @return integer
--- @nodiscard
raylib.GetCurrentMonitor = function()
  return raylib_c.GetCurrentMonitor()
end

--- Get specified monitor position
--- @param monitor integer
--- @return raylib.Vector2
--- @nodiscard
raylib.GetMonitorPosition = function(monitor)
  return raylib_c.GetMonitorPosition(monitor)
end

--- Get specified monitor width (current video mode used by monitor)
--- @param monitor integer
--- @return integer
--- @nodiscard
raylib.GetMonitorWidth = function(monitor)
  return raylib_c.GetMonitorWidth(monitor)
end

--- Get specified monitor height (current video mode used by monitor)
--- @param monitor integer
--- @return integer
--- @nodiscard
raylib.GetMonitorHeight = function(monitor)
  return raylib_c.GetMonitorHeight(monitor)
end

--- Get specified monitor physical width in millimetres
--- @param monitor integer
--- @return integer
--- @nodiscard
raylib.GetMonitorPhysicalWidth = function(monitor)
  return raylib_c.GetMonitorPhysicalWidth(monitor)
end

--- Get specified monitor physical height in millimetres
--- @param monitor integer
--- @return integer
--- @nodiscard
raylib.GetMonitorPhysicalHeight = function(monitor)
  return raylib_c.GetMonitorPhysicalHeight(monitor)
end

--- Get specified monitor refresh rate
--- @param monitor integer
--- @return integer
--- @nodiscard
raylib.GetMonitorRefreshRate = function(monitor)
  return raylib_c.GetMonitorRefreshRate(monitor)
end

--- Get window position XY on monitor
--- @return raylib.Vector2
--- @nodiscard
raylib.GetWindowPosition = function()
  return raylib_c.GetWindowPosition()
end

--- Get window scale DPI factor
--- @return raylib.Vector2
--- @nodiscard
raylib.GetWindowScaleDPI = function()
  return raylib_c.GetWindowScaleDPI()
end

--- Get the human-readable, UTF-8 encoded name of the specified monitor
--- @param monitor integer
--- @return string?
--- @nodiscard
raylib.GetMonitorName = function(monitor)
  local raw = raylib_c.GetMonitorName(monitor)
  if raw == nil then return nil end
  return ffi.string(raw)
end

--- Set clipboard text content
--- @param text string
raylib.SetClipboardText = function(text)
  raylib_c.SetClipboardText(text)
end

--- Get clipboard text content
--- @return string?
--- @nodiscard
raylib.GetClipboardText = function()
  local raw = raylib_c.GetClipboardText()
  if raw == nil then return nil end
  return ffi.string(raw)
end

--- Get clipboard image content
--- @return raylib.Image
--- @nodiscard
raylib.GetClipboardImage = function()
  return raylib_c.GetClipboardImage()
end

--- Enable waiting for events on EndDrawing(), no automatic event polling
raylib.EnableEventWaiting = function()
  raylib_c.EnableEventWaiting()
end

--- Disable waiting for events on EndDrawing(), automatic events polling
raylib.DisableEventWaiting = function()
  raylib_c.DisableEventWaiting()
end

-- Drawing-related functions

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

--- Begin 2D mode with custom camera (2D)
--- @param camera raylib.Camera2D
raylib.BeginMode2D = function(camera)
  raylib_c.BeginMode2D(camera)
end

--- Ends 2D mode with custom camera
raylib.EndMode2D = function()
  raylib_c.EndMode2D()
end

--- Begin 3D mode with custom camera (3D)
--- @param camera raylib.Camera3D
raylib.BeginMode3D = function(camera)
  raylib_c.BeginMode3D(camera)
end

--- Ends 3D mode and returns to default 2D orthographic mode
raylib.EndMode3D = function()
  raylib_c.EndMode3D()
end

--- Begin drawing to render texture
--- @param target raylib.RenderTexture2D
raylib.BeginTextureMode = function(target)
  raylib_c.BeginTextureMode(target)
end

--- Ends drawing to render texture
raylib.EndTextureMode = function()
  raylib_c.EndTextureMode()
end

--- Begin custom shader drawing
--- @param shader raylib.Shader
raylib.BeginShaderMode = function(shader)
  raylib_c.BeginShaderMode(shader)
end

--- End custom shader drawing (use default shader)
raylib.EndShaderMode = function()
  raylib_c.EndShaderMode()
end

--- Begin blending mode (alpha, additive, multiplied, subtract, custom)
--- @param mode integer
raylib.BeginBlendMode = function(mode)
  raylib_c.BeginBlendMode(mode)
end

--- End blending mode (reset to default: alpha blending)
raylib.EndBlendMode = function()
  raylib_c.EndBlendMode()
end

--- Begin scissor mode (define screen area for following drawing)
--- @param x integer
--- @param y integer
--- @param width integer
--- @param height integer
raylib.BeginScissorMode = function(x, y, width, height)
  raylib_c.BeginScissorMode(x, y, width, height)
end

--- End scissor mode
raylib.EndScissorMode = function()
  raylib_c.EndScissorMode()
end

--- Begin stereo rendering (requires VR simulator)
--- @param config raylib.VrStereoConfig
raylib.BeginVrStereoMode = function(config)
  raylib_c.BeginVrStereoMode(config)
end

--- End stereo rendering (requires VR simulator)
raylib.EndVrStereoMode = function()
  raylib_c.EndVrStereoMode()
end

-- VR stereo config functions for VR simulator

--- Load VR stereo config for VR simulator device parameters
--- @param device raylib.VrDeviceInfo
--- @return raylib.VrStereoConfig
--- @nodiscard
raylib.LoadVrStereoConfig = function(device)
  return raylib_c.LoadVrStereoConfig(device)
end

--- Unload VR stereo config
--- @param config raylib.VrStereoConfig
raylib.UnloadVrStereoConfig = function(config)
  raylib_c.UnloadVrStereoConfig(config)
end

-- Shader management functions

--- Load shader from files and bind default locations
--- @param vsFileName? string Pass nil to use default vertex shader
--- @param fsFileName? string Pass nil to use default fragment shader
--- @return raylib.Shader
--- @nodiscard
raylib.LoadShader = function(vsFileName, fsFileName)
  return raylib_c.LoadShader(vsFileName, fsFileName)
end

--- Load shader from code strings and bind default locations
--- @param vsCode? string Pass nil to use default vertex shader
--- @param fsCode? string Pass nil to use default fragment shader
--- @return raylib.Shader
--- @nodiscard
raylib.LoadShaderFromMemory = function(vsCode, fsCode)
  return raylib_c.LoadShaderFromMemory(vsCode, fsCode)
end

--- Check if a shader is valid (loaded on GPU)
--- @param shader raylib.Shader
--- @return boolean
--- @nodiscard
raylib.IsShaderValid = function(shader)
  return raylib_c.IsShaderValid(shader)
end

--- Get shader uniform location
--- @param shader raylib.Shader
--- @param uniformName string
--- @return integer
--- @nodiscard
raylib.GetShaderLocation = function(shader, uniformName)
  return raylib_c.GetShaderLocation(shader, uniformName)
end

--- Get shader attribute location
--- @param shader raylib.Shader
--- @param attribName string
--- @return integer
--- @nodiscard
raylib.GetShaderLocationAttrib = function(shader, attribName)
  return raylib_c.GetShaderLocationAttrib(shader, attribName)
end

--- Set shader uniform value
--- @param shader raylib.Shader
--- @param locIndex integer
--- @param value ffi.cdata*
--- @param uniformType integer
raylib.SetShaderValue = function(shader, locIndex, value, uniformType)
  raylib_c.SetShaderValue(shader, locIndex, value, uniformType)
end

--- Set shader uniform value vector
--- @param shader raylib.Shader
--- @param locIndex integer
--- @param value ffi.cdata*
--- @param uniformType integer
--- @param count integer
raylib.SetShaderValueV = function(shader, locIndex, value, uniformType, count)
  raylib_c.SetShaderValueV(shader, locIndex, value, uniformType, count)
end

--- Set shader uniform value (matrix 4x4)
--- @param shader raylib.Shader
--- @param locIndex integer
--- @param mat raylib.Matrix
raylib.SetShaderValueMatrix = function(shader, locIndex, mat)
  raylib_c.SetShaderValueMatrix(shader, locIndex, mat)
end

--- Set shader uniform value for texture (sampler2d)
--- @param shader raylib.Shader
--- @param locIndex integer
--- @param texture raylib.Texture2D
raylib.SetShaderValueTexture = function(shader, locIndex, texture)
  raylib_c.SetShaderValueTexture(shader, locIndex, texture)
end

--- Unload shader from GPU memory (VRAM)
--- @param shader raylib.Shader
raylib.UnloadShader = function(shader)
  raylib_c.UnloadShader(shader)
end

-- Screen-space-related functions

--- Get a ray trace from screen position (i.e mouse)
--- @param position raylib.Vector2
--- @param camera raylib.Camera
--- @return raylib.Ray
--- @nodiscard
raylib.GetScreenToWorldRay = function(position, camera)
  return raylib_c.GetScreenToWorldRay(position, camera)
end

--- Get a ray trace from screen position (i.e mouse) in a viewport
--- @param position raylib.Vector2
--- @param camera raylib.Camera
--- @param width integer
--- @param height integer
--- @return raylib.Ray
--- @nodiscard
raylib.GetScreenToWorldRayEx = function(position, camera, width, height)
  return raylib_c.GetScreenToWorldRayEx(position, camera, width, height)
end

--- Get the screen space position for a 3d world space position
--- @param position raylib.Vector3
--- @param camera raylib.Camera
--- @return raylib.Vector2
--- @nodiscard
raylib.GetWorldToScreen = function(position, camera)
  return raylib_c.GetWorldToScreen(position, camera)
end

--- Get size position for a 3d world space position
--- @param position raylib.Vector3
--- @param camera raylib.Camera
--- @param width integer
--- @param height integer
--- @return raylib.Vector2
--- @nodiscard
raylib.GetWorldToScreenEx = function(position, camera, width, height)
  return raylib_c.GetWorldToScreenEx(position, camera, width, height)
end

--- Get the screen space position for a 2d camera world space position
--- @param position raylib.Vector2
--- @param camera raylib.Camera2D
--- @return raylib.Vector2
--- @nodiscard
raylib.GetWorldToScreen2D = function(position, camera)
  return raylib_c.GetWorldToScreen2D(position, camera)
end

--- Get the world space position for a 2d camera screen space position
--- @param position raylib.Vector2
--- @param camera raylib.Camera2D
--- @return raylib.Vector2
--- @nodiscard
raylib.GetScreenToWorld2D = function(position, camera)
  return raylib_c.GetScreenToWorld2D(position, camera)
end

--- Get camera transform matrix (view matrix)
--- @param camera raylib.Camera
--- @return raylib.Matrix
--- @nodiscard
raylib.GetCameraMatrix = function(camera)
  return raylib_c.GetCameraMatrix(camera)
end

--- Get camera 2d transform matrix
--- @param camera raylib.Camera2D
--- @return raylib.Matrix
--- @nodiscard
raylib.GetCameraMatrix2D = function(camera)
  return raylib_c.GetCameraMatrix2D(camera)
end

-- Timing-related functions

--- Set target FPS (maximum)
--- @param fps integer
raylib.SetTargetFPS = function(fps)
  raylib_c.SetTargetFPS(fps)
end

--- Get time in seconds for last frame drawn (delta time)
--- @return number
--- @nodiscard
raylib.GetFrameTime = function()
  return raylib_c.GetFrameTime()
end

--- Get elapsed time in seconds since InitWindow()
--- @return number
--- @nodiscard
raylib.GetTime = function()
  return raylib_c.GetTime()
end

--- Get current FPS
--- @return integer
--- @nodiscard
raylib.GetFPS = function()
  return raylib_c.GetFPS()
end

----------------------------------------------------------------------------------------------------
-- [SECTION] Font Loading and Text Drawing Functions (Module: text)
----------------------------------------------------------------------------------------------------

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
--- @param text string
--- @param posX integer
--- @param posY integer
--- @param fontSize integer
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawText = function(text, posX, posY, fontSize, color)
  raylib_c.DrawText(tostring(text), posX, posY, fontSize, color or raylib.WHITE)
end

--- Draw text using font and additional parameters
--- @param font raylib.Font
--- @param text string
--- @param position raylib.Vector2
--- @param fontSize number
--- @param spacing number
--- @param tint? raylib.Color Defaults to WHITE
raylib.DrawTextEx = function(font, text, position, fontSize, spacing, tint)
  raylib_c.DrawTextEx(font, tostring(text), position, fontSize, spacing, tint or raylib.WHITE)
end

--- Draw text using Font and pro parameters (rotation)
--- @param font raylib.Font
--- @param text string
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
--- @param text string
--- @param fontSize integer
--- @return integer
--- @nodiscard
raylib.MeasureText = function(text, fontSize)
  return raylib_c.MeasureText(tostring(text), fontSize)
end

--- Measure string size for Font
--- @param font raylib.Font
--- @param text string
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

----------------------------------------------------------------------------------------------------
-- [SECTION] Basic Shapes Drawing Functions (Module: shapes)
----------------------------------------------------------------------------------------------------

--- @param points ffi.cdata*|raylib.Vector2[]
--- @param pointCount? integer
--- @return ffi.cdata*
--- @return integer
local resolve_points = function(points, pointCount)
  if type(points) == "table" then
    local count = pointCount or #points
    return ffi.new("Vector2[?]", count, points), count
  end
  return points, pointCount or 0
end

--- Set texture and rectangle to be used on shapes drawing
--- @param texture raylib.Texture2D
--- @param source raylib.Rectangle
raylib.SetShapesTexture = function(texture, source)
  raylib_c.SetShapesTexture(texture, source)
end

--- Get texture that is used for shapes drawing
--- @return raylib.Texture2D
--- @nodiscard
raylib.GetShapesTexture = function()
  return raylib_c.GetShapesTexture()
end

--- Get texture source rectangle that is used for shapes drawing
--- @return raylib.Rectangle
--- @nodiscard
raylib.GetShapesTextureRectangle = function()
  return raylib_c.GetShapesTextureRectangle()
end

-- Basic shapes drawing functions

--- Draw a pixel using geometry [Can be slow, use with care]
--- @param posX integer
--- @param posY integer
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawPixel = function(posX, posY, color)
  raylib_c.DrawPixel(posX, posY, color or raylib.WHITE)
end

--- Draw a pixel using geometry (Vector version) [Can be slow, use with care]
--- @param position raylib.Vector2
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawPixelV = function(position, color)
  raylib_c.DrawPixelV(position, color or raylib.WHITE)
end

--- Draw a line
--- @param startPosX integer
--- @param startPosY integer
--- @param endPosX integer
--- @param endPosY integer
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawLine = function(startPosX, startPosY, endPosX, endPosY, color)
  raylib_c.DrawLine(startPosX, startPosY, endPosX, endPosY, color or raylib.WHITE)
end

--- Draw a line (using gl lines)
--- @param startPos raylib.Vector2
--- @param endPos raylib.Vector2
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawLineV = function(startPos, endPos, color)
  raylib_c.DrawLineV(startPos, endPos, color or raylib.WHITE)
end

--- Draw a line (using triangles/quads)
--- @param startPos raylib.Vector2
--- @param endPos raylib.Vector2
--- @param thick number
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawLineEx = function(startPos, endPos, thick, color)
  raylib_c.DrawLineEx(startPos, endPos, thick, color or raylib.WHITE)
end

--- Draw lines sequence (using gl lines)
--- @param points ffi.cdata*|raylib.Vector2[]
--- @param pointCount? integer Defaults to #points when points is a table
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawLineStrip = function(points, pointCount, color)
  local pts, count = resolve_points(points, pointCount)
  raylib_c.DrawLineStrip(pts, count, color or raylib.WHITE)
end

--- Draw line segment cubic-bezier in-out interpolation
--- @param startPos raylib.Vector2
--- @param endPos raylib.Vector2
--- @param thick number
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawLineBezier = function(startPos, endPos, thick, color)
  raylib_c.DrawLineBezier(startPos, endPos, thick, color or raylib.WHITE)
end

--- Draw a color-filled circle
--- @param centerX integer
--- @param centerY integer
--- @param radius number
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawCircle = function(centerX, centerY, radius, color)
  raylib_c.DrawCircle(centerX, centerY, radius, color or raylib.WHITE)
end

--- Draw a piece of a circle
--- @param center raylib.Vector2
--- @param radius number
--- @param startAngle number
--- @param endAngle number
--- @param segments integer
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawCircleSector = function(center, radius, startAngle, endAngle, segments, color)
  raylib_c.DrawCircleSector(center, radius, startAngle, endAngle, segments, color or raylib.WHITE)
end

--- Draw circle sector outline
--- @param center raylib.Vector2
--- @param radius number
--- @param startAngle number
--- @param endAngle number
--- @param segments integer
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawCircleSectorLines = function(center, radius, startAngle, endAngle, segments, color)
  raylib_c.DrawCircleSectorLines(center, radius, startAngle, endAngle, segments, color or raylib.WHITE)
end

--- Draw a gradient-filled circle
--- @param centerX integer
--- @param centerY integer
--- @param radius number
--- @param inner raylib.Color
--- @param outer raylib.Color
raylib.DrawCircleGradient = function(centerX, centerY, radius, inner, outer)
  raylib_c.DrawCircleGradient(centerX, centerY, radius, inner, outer)
end

--- Draw a color-filled circle (Vector version)
--- @param center raylib.Vector2
--- @param radius number
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawCircleV = function(center, radius, color)
  raylib_c.DrawCircleV(center, radius, color or raylib.WHITE)
end

--- Draw circle outline
--- @param centerX integer
--- @param centerY integer
--- @param radius number
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawCircleLines = function(centerX, centerY, radius, color)
  raylib_c.DrawCircleLines(centerX, centerY, radius, color or raylib.WHITE)
end

--- Draw circle outline (Vector version)
--- @param center raylib.Vector2
--- @param radius number
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawCircleLinesV = function(center, radius, color)
  raylib_c.DrawCircleLinesV(center, radius, color or raylib.WHITE)
end

--- Draw ellipse
--- @param centerX integer
--- @param centerY integer
--- @param radiusH number
--- @param radiusV number
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawEllipse = function(centerX, centerY, radiusH, radiusV, color)
  raylib_c.DrawEllipse(centerX, centerY, radiusH, radiusV, color or raylib.WHITE)
end

--- Draw ellipse outline
--- @param centerX integer
--- @param centerY integer
--- @param radiusH number
--- @param radiusV number
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawEllipseLines = function(centerX, centerY, radiusH, radiusV, color)
  raylib_c.DrawEllipseLines(centerX, centerY, radiusH, radiusV, color or raylib.WHITE)
end

--- Draw ring
--- @param center raylib.Vector2
--- @param innerRadius number
--- @param outerRadius number
--- @param startAngle number
--- @param endAngle number
--- @param segments integer
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawRing = function(center, innerRadius, outerRadius, startAngle, endAngle, segments, color)
  raylib_c.DrawRing(center, innerRadius, outerRadius, startAngle, endAngle, segments, color or raylib.WHITE)
end

--- Draw ring outline
--- @param center raylib.Vector2
--- @param innerRadius number
--- @param outerRadius number
--- @param startAngle number
--- @param endAngle number
--- @param segments integer
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawRingLines = function(center, innerRadius, outerRadius, startAngle, endAngle, segments, color)
  raylib_c.DrawRingLines(center, innerRadius, outerRadius, startAngle, endAngle, segments, color or raylib.WHITE)
end

--- Draw a color-filled rectangle
--- @param posX integer
--- @param posY integer
--- @param width integer
--- @param height integer
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawRectangle = function(posX, posY, width, height, color)
  raylib_c.DrawRectangle(posX, posY, width, height, color or raylib.WHITE)
end

--- Draw a color-filled rectangle (Vector version)
--- @param position raylib.Vector2
--- @param size raylib.Vector2
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawRectangleV = function(position, size, color)
  raylib_c.DrawRectangleV(position, size, color or raylib.WHITE)
end

--- Draw a color-filled rectangle
--- @param rec raylib.Rectangle
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawRectangleRec = function(rec, color)
  raylib_c.DrawRectangleRec(rec, color or raylib.WHITE)
end

--- Draw a color-filled rectangle with pro parameters
--- @param rec raylib.Rectangle
--- @param origin raylib.Vector2
--- @param rotation number
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawRectanglePro = function(rec, origin, rotation, color)
  raylib_c.DrawRectanglePro(rec, origin, rotation, color or raylib.WHITE)
end

--- Draw a vertical-gradient-filled rectangle
--- @param posX integer
--- @param posY integer
--- @param width integer
--- @param height integer
--- @param top raylib.Color
--- @param bottom raylib.Color
raylib.DrawRectangleGradientV = function(posX, posY, width, height, top, bottom)
  raylib_c.DrawRectangleGradientV(posX, posY, width, height, top, bottom)
end

--- Draw a horizontal-gradient-filled rectangle
--- @param posX integer
--- @param posY integer
--- @param width integer
--- @param height integer
--- @param left raylib.Color
--- @param right raylib.Color
raylib.DrawRectangleGradientH = function(posX, posY, width, height, left, right)
  raylib_c.DrawRectangleGradientH(posX, posY, width, height, left, right)
end

--- Draw a gradient-filled rectangle with custom vertex colors
--- @param rec raylib.Rectangle
--- @param topLeft raylib.Color
--- @param bottomLeft raylib.Color
--- @param topRight raylib.Color
--- @param bottomRight raylib.Color
raylib.DrawRectangleGradientEx = function(rec, topLeft, bottomLeft, topRight, bottomRight)
  raylib_c.DrawRectangleGradientEx(rec, topLeft, bottomLeft, topRight, bottomRight)
end

--- Draw rectangle outline
--- @param posX integer
--- @param posY integer
--- @param width integer
--- @param height integer
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawRectangleLines = function(posX, posY, width, height, color)
  raylib_c.DrawRectangleLines(posX, posY, width, height, color or raylib.WHITE)
end

--- Draw rectangle outline with extended parameters
--- @param rec raylib.Rectangle
--- @param lineThick number
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawRectangleLinesEx = function(rec, lineThick, color)
  raylib_c.DrawRectangleLinesEx(rec, lineThick, color or raylib.WHITE)
end

--- Draw rectangle with rounded edges
--- @param rec raylib.Rectangle
--- @param roundness number
--- @param segments integer
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawRectangleRounded = function(rec, roundness, segments, color)
  raylib_c.DrawRectangleRounded(rec, roundness, segments, color or raylib.WHITE)
end

--- Draw rectangle lines with rounded edges
--- @param rec raylib.Rectangle
--- @param roundness number
--- @param segments integer
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawRectangleRoundedLines = function(rec, roundness, segments, color)
  raylib_c.DrawRectangleRoundedLines(rec, roundness, segments, color or raylib.WHITE)
end

--- Draw rectangle with rounded edges outline
--- @param rec raylib.Rectangle
--- @param roundness number
--- @param segments integer
--- @param lineThick number
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawRectangleRoundedLinesEx = function(rec, roundness, segments, lineThick, color)
  raylib_c.DrawRectangleRoundedLinesEx(rec, roundness, segments, lineThick, color or raylib.WHITE)
end

--- Draw a color-filled triangle (vertex in counter-clockwise order!)
--- @param v1 raylib.Vector2
--- @param v2 raylib.Vector2
--- @param v3 raylib.Vector2
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawTriangle = function(v1, v2, v3, color)
  raylib_c.DrawTriangle(v1, v2, v3, color or raylib.WHITE)
end

--- Draw triangle outline (vertex in counter-clockwise order!)
--- @param v1 raylib.Vector2
--- @param v2 raylib.Vector2
--- @param v3 raylib.Vector2
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawTriangleLines = function(v1, v2, v3, color)
  raylib_c.DrawTriangleLines(v1, v2, v3, color or raylib.WHITE)
end

--- Draw a triangle fan defined by points (first vertex is the center)
--- @param points ffi.cdata*|raylib.Vector2[]
--- @param pointCount? integer Defaults to #points when points is a table
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawTriangleFan = function(points, pointCount, color)
  local pts, count = resolve_points(points, pointCount)
  raylib_c.DrawTriangleFan(pts, count, color or raylib.WHITE)
end

--- Draw a triangle strip defined by points
--- @param points ffi.cdata*|raylib.Vector2[]
--- @param pointCount? integer Defaults to #points when points is a table
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawTriangleStrip = function(points, pointCount, color)
  local pts, count = resolve_points(points, pointCount)
  raylib_c.DrawTriangleStrip(pts, count, color or raylib.WHITE)
end

--- Draw a regular polygon (Vector version)
--- @param center raylib.Vector2
--- @param sides integer
--- @param radius number
--- @param rotation number
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawPoly = function(center, sides, radius, rotation, color)
  raylib_c.DrawPoly(center, sides, radius, rotation, color or raylib.WHITE)
end

--- Draw a polygon outline of n sides
--- @param center raylib.Vector2
--- @param sides integer
--- @param radius number
--- @param rotation number
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawPolyLines = function(center, sides, radius, rotation, color)
  raylib_c.DrawPolyLines(center, sides, radius, rotation, color or raylib.WHITE)
end

--- Draw a polygon outline of n sides with extended parameters
--- @param center raylib.Vector2
--- @param sides integer
--- @param radius number
--- @param rotation number
--- @param lineThick number
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawPolyLinesEx = function(center, sides, radius, rotation, lineThick, color)
  raylib_c.DrawPolyLinesEx(center, sides, radius, rotation, lineThick, color or raylib.WHITE)
end

-- Splines drawing functions

--- Draw spline: Linear, minimum 2 points
--- @param points ffi.cdata*|raylib.Vector2[]
--- @param pointCount? integer Defaults to #points when points is a table
--- @param thick number
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawSplineLinear = function(points, pointCount, thick, color)
  local pts, count = resolve_points(points, pointCount)
  raylib_c.DrawSplineLinear(pts, count, thick, color or raylib.WHITE)
end

--- Draw spline: B-Spline, minimum 4 points
--- @param points ffi.cdata*|raylib.Vector2[]
--- @param pointCount? integer Defaults to #points when points is a table
--- @param thick number
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawSplineBasis = function(points, pointCount, thick, color)
  local pts, count = resolve_points(points, pointCount)
  raylib_c.DrawSplineBasis(pts, count, thick, color or raylib.WHITE)
end

--- Draw spline: Catmull-Rom, minimum 4 points
--- @param points ffi.cdata*|raylib.Vector2[]
--- @param pointCount? integer Defaults to #points when points is a table
--- @param thick number
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawSplineCatmullRom = function(points, pointCount, thick, color)
  local pts, count = resolve_points(points, pointCount)
  raylib_c.DrawSplineCatmullRom(pts, count, thick, color or raylib.WHITE)
end

--- Draw spline: Quadratic Bezier, minimum 3 points (1 control point): [p1, c2, p3, c4...]
--- @param points ffi.cdata*|raylib.Vector2[]
--- @param pointCount? integer Defaults to #points when points is a table
--- @param thick number
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawSplineBezierQuadratic = function(points, pointCount, thick, color)
  local pts, count = resolve_points(points, pointCount)
  raylib_c.DrawSplineBezierQuadratic(pts, count, thick, color or raylib.WHITE)
end

--- Draw spline: Cubic Bezier, minimum 4 points (2 control points): [p1, c2, c3, p4, c5, c6...]
--- @param points ffi.cdata*|raylib.Vector2[]
--- @param pointCount? integer Defaults to #points when points is a table
--- @param thick number
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawSplineBezierCubic = function(points, pointCount, thick, color)
  local pts, count = resolve_points(points, pointCount)
  raylib_c.DrawSplineBezierCubic(pts, count, thick, color or raylib.WHITE)
end

--- Draw spline segment: Linear, 2 points
--- @param p1 raylib.Vector2
--- @param p2 raylib.Vector2
--- @param thick number
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawSplineSegmentLinear = function(p1, p2, thick, color)
  raylib_c.DrawSplineSegmentLinear(p1, p2, thick, color or raylib.WHITE)
end

--- Draw spline segment: B-Spline, 4 points
--- @param p1 raylib.Vector2
--- @param p2 raylib.Vector2
--- @param p3 raylib.Vector2
--- @param p4 raylib.Vector2
--- @param thick number
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawSplineSegmentBasis = function(p1, p2, p3, p4, thick, color)
  raylib_c.DrawSplineSegmentBasis(p1, p2, p3, p4, thick, color or raylib.WHITE)
end

--- Draw spline segment: Catmull-Rom, 4 points
--- @param p1 raylib.Vector2
--- @param p2 raylib.Vector2
--- @param p3 raylib.Vector2
--- @param p4 raylib.Vector2
--- @param thick number
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawSplineSegmentCatmullRom = function(p1, p2, p3, p4, thick, color)
  raylib_c.DrawSplineSegmentCatmullRom(p1, p2, p3, p4, thick, color or raylib.WHITE)
end

--- Draw spline segment: Quadratic Bezier, 2 points, 1 control point
--- @param p1 raylib.Vector2
--- @param c2 raylib.Vector2
--- @param p3 raylib.Vector2
--- @param thick number
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawSplineSegmentBezierQuadratic = function(p1, c2, p3, thick, color)
  raylib_c.DrawSplineSegmentBezierQuadratic(p1, c2, p3, thick, color or raylib.WHITE)
end

--- Draw spline segment: Cubic Bezier, 2 points, 2 control points
--- @param p1 raylib.Vector2
--- @param c2 raylib.Vector2
--- @param c3 raylib.Vector2
--- @param p4 raylib.Vector2
--- @param thick number
--- @param color? raylib.Color Defaults to WHITE
raylib.DrawSplineSegmentBezierCubic = function(p1, c2, c3, p4, thick, color)
  raylib_c.DrawSplineSegmentBezierCubic(p1, c2, c3, p4, thick, color or raylib.WHITE)
end

-- Spline segment point evaluation functions, for a given t [0.0f .. 1.0f]

--- Get (evaluate) spline point: Linear
--- @param startPos raylib.Vector2
--- @param endPos raylib.Vector2
--- @param t number
--- @return raylib.Vector2
--- @nodiscard
raylib.GetSplinePointLinear = function(startPos, endPos, t)
  return raylib_c.GetSplinePointLinear(startPos, endPos, t)
end

--- Get (evaluate) spline point: B-Spline
--- @param p1 raylib.Vector2
--- @param p2 raylib.Vector2
--- @param p3 raylib.Vector2
--- @param p4 raylib.Vector2
--- @param t number
--- @return raylib.Vector2
--- @nodiscard
raylib.GetSplinePointBasis = function(p1, p2, p3, p4, t)
  return raylib_c.GetSplinePointBasis(p1, p2, p3, p4, t)
end

--- Get (evaluate) spline point: Catmull-Rom
--- @param p1 raylib.Vector2
--- @param p2 raylib.Vector2
--- @param p3 raylib.Vector2
--- @param p4 raylib.Vector2
--- @param t number
--- @return raylib.Vector2
--- @nodiscard
raylib.GetSplinePointCatmullRom = function(p1, p2, p3, p4, t)
  return raylib_c.GetSplinePointCatmullRom(p1, p2, p3, p4, t)
end

--- Get (evaluate) spline point: Quadratic Bezier
--- @param p1 raylib.Vector2
--- @param c2 raylib.Vector2
--- @param p3 raylib.Vector2
--- @param t number
--- @return raylib.Vector2
--- @nodiscard
raylib.GetSplinePointBezierQuad = function(p1, c2, p3, t)
  return raylib_c.GetSplinePointBezierQuad(p1, c2, p3, t)
end

--- Get (evaluate) spline point: Cubic Bezier
--- @param p1 raylib.Vector2
--- @param c2 raylib.Vector2
--- @param c3 raylib.Vector2
--- @param p4 raylib.Vector2
--- @param t number
--- @return raylib.Vector2
--- @nodiscard
raylib.GetSplinePointBezierCubic = function(p1, c2, c3, p4, t)
  return raylib_c.GetSplinePointBezierCubic(p1, c2, c3, p4, t)
end

-- Basic shapes collision detection functions

--- Check collision between two rectangles
--- @param rec1 raylib.Rectangle
--- @param rec2 raylib.Rectangle
--- @return boolean
--- @nodiscard
raylib.CheckCollisionRecs = function(rec1, rec2)
  return raylib_c.CheckCollisionRecs(rec1, rec2)
end

--- Check collision between two circles
--- @param center1 raylib.Vector2
--- @param radius1 number
--- @param center2 raylib.Vector2
--- @param radius2 number
--- @return boolean
--- @nodiscard
raylib.CheckCollisionCircles = function(center1, radius1, center2, radius2)
  return raylib_c.CheckCollisionCircles(center1, radius1, center2, radius2)
end

--- Check collision between circle and rectangle
--- @param center raylib.Vector2
--- @param radius number
--- @param rec raylib.Rectangle
--- @return boolean
--- @nodiscard
raylib.CheckCollisionCircleRec = function(center, radius, rec)
  return raylib_c.CheckCollisionCircleRec(center, radius, rec)
end

--- Check if circle collides with a line created between two points [p1] and [p2]
--- @param center raylib.Vector2
--- @param radius number
--- @param p1 raylib.Vector2
--- @param p2 raylib.Vector2
--- @return boolean
--- @nodiscard
raylib.CheckCollisionCircleLine = function(center, radius, p1, p2)
  return raylib_c.CheckCollisionCircleLine(center, radius, p1, p2)
end

--- Check if point is inside rectangle
--- @param point raylib.Vector2
--- @param rec raylib.Rectangle
--- @return boolean
--- @nodiscard
raylib.CheckCollisionPointRec = function(point, rec)
  return raylib_c.CheckCollisionPointRec(point, rec)
end

--- Check if point is inside circle
--- @param point raylib.Vector2
--- @param center raylib.Vector2
--- @param radius number
--- @return boolean
--- @nodiscard
raylib.CheckCollisionPointCircle = function(point, center, radius)
  return raylib_c.CheckCollisionPointCircle(point, center, radius)
end

--- Check if point is inside a triangle
--- @param point raylib.Vector2
--- @param p1 raylib.Vector2
--- @param p2 raylib.Vector2
--- @param p3 raylib.Vector2
--- @return boolean
--- @nodiscard
raylib.CheckCollisionPointTriangle = function(point, p1, p2, p3)
  return raylib_c.CheckCollisionPointTriangle(point, p1, p2, p3)
end

--- Check if point belongs to line created between two points [p1] and [p2] with defined margin in pixels [threshold]
--- @param point raylib.Vector2
--- @param p1 raylib.Vector2
--- @param p2 raylib.Vector2
--- @param threshold integer
--- @return boolean
--- @nodiscard
raylib.CheckCollisionPointLine = function(point, p1, p2, threshold)
  return raylib_c.CheckCollisionPointLine(point, p1, p2, threshold)
end

--- Check if point is within a polygon described by array of vertices
--- @param point raylib.Vector2
--- @param points ffi.cdata*|raylib.Vector2[]
--- @param pointCount? integer Defaults to #points when points is a table
--- @return boolean
--- @nodiscard
raylib.CheckCollisionPointPoly = function(point, points, pointCount)
  local pts, count = resolve_points(points, pointCount)
  return raylib_c.CheckCollisionPointPoly(point, pts, count)
end

local out_vector2 = ffi.new("Vector2[1]")

--- Check the collision between two lines defined by two points each
--- @param startPos1 raylib.Vector2
--- @param endPos1 raylib.Vector2
--- @param startPos2 raylib.Vector2
--- @param endPos2 raylib.Vector2
--- @return boolean hit
--- @return raylib.Vector2? collisionPoint
--- @nodiscard
raylib.CheckCollisionLines = function(startPos1, endPos1, startPos2, endPos2)
  if raylib_c.CheckCollisionLines(startPos1, endPos1, startPos2, endPos2, out_vector2) then
    return true, raylib.Vector2(out_vector2[0].x, out_vector2[0].y)
  end
  return false, nil
end

--- Get collision rectangle for two rectangles collision
--- @param rec1 raylib.Rectangle
--- @param rec2 raylib.Rectangle
--- @return raylib.Rectangle
--- @nodiscard
raylib.GetCollisionRec = function(rec1, rec2)
  return raylib_c.GetCollisionRec(rec1, rec2)
end

return raylib
