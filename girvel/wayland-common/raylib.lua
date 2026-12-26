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
