package openfl.display;

import openfl.utils.ByteArray;

class GraphicsShader extends Shader
{
	@:glFragmentPragma("openfl_blend", "uniform sampler2D openfl_BlendBitmap;
uniform vec4 openfl_BlendBitmapTransform;
uniform sampler2D openfl_BlendBitmapMerge;
uniform vec4 openfl_BlendBitmapMergeTransform;
uniform int openfl_BlendMode;

const int OPENFL_BLEND_DARKEN = 3;
const int OPENFL_BLEND_DIFFERENCE = 4;
const int OPENFL_BLEND_HARDLIGHT = 6;
const int OPENFL_BLEND_LIGHTEN = 9;
const int OPENFL_BLEND_OVERLAY = 12;
const int OPENFL_BLEND_SUBTRACT = 15;
const int OPENFL_BLEND_COLORDODGE = 16;
const int OPENFL_BLEND_COLORBURN = 17;
const int OPENFL_BLEND_SOFTLIGHT = 18;
const int OPENFL_BLEND_EXCLUSION = 19;
const int OPENFL_BLEND_HUE = 20;
const int OPENFL_BLEND_SATURATION = 21;
const int OPENFL_BLEND_COLOR = 22;
const int OPENFL_BLEND_LUMINOSITY = 23;

#define openfl_minVec3(color) min(min(color.r, color.g), color.b)
#define openfl_maxVec3(color) max(max(color.r, color.g), color.b)
#define openfl_lum(color) dot(color, vec3(0.30, 0.59, 0.11))
#define openfl_sat(color) openfl_maxVec3(color) - openfl_minVec3(color)

#define openfl_difference(base, blend) abs(base-blend);

vec3 openfl_blend(int mode, vec3 base, vec3 blend) {
	if (mode == OPENFL_BLEND_DIFFERENCE) {
		return openfl_difference(base, blend);
	}
	else {
		return base;
	}
}

vec4 openfl_applyBlend(vec4 dst) {
	if (openfl_BlendMode == 0 || dst.a <= 0.0) return dst;

	vec4 bg = texture2D(openfl_BlendBitmap, gl_FragCoord.xy * openfl_BlendBitmapTransform.zw + openfl_BlendBitmapTransform.xy);

	// Merge them on the shader instead of a frame buffer... smart?
	if (openfl_BlendBitmapMergeTransform.x != 0.0) {
		vec4 layer = texture2D(openfl_BlendBitmapMerge, gl_FragCoord.xy * openfl_BlendBitmapMergeTransform.zw + openfl_BlendBitmapMergeTransform.xy);
		bg = vec4(bg.rgb + layer.rgb * (1.0 - bg.a), 1.0);
	}

	return vec4(openfl_blend(openfl_BlendMode, bg.rgb, dst.rgb / dst.a) * dst.a, dst.a);
}")

	@:glVertexHeader("attribute float openfl_Alpha;
attribute vec4 openfl_ColorMultiplier;
attribute vec4 openfl_ColorOffset;
attribute vec4 openfl_Position;
attribute vec2 openfl_TextureCoord;

varying float openfl_Alphav;
varying vec4 openfl_ColorMultiplierv;
varying vec4 openfl_ColorOffsetv;
varying vec2 openfl_TextureCoordv;

uniform mat4 openfl_Matrix;
uniform bool openfl_HasColorTransform;
uniform vec2 openfl_TextureSize;")

	@:glVertexBody("openfl_Alphav = openfl_Alpha;
openfl_TextureCoordv = openfl_TextureCoord;

if (openfl_HasColorTransform) {
	openfl_ColorMultiplierv = vec4(openfl_ColorMultiplier.rgb, 1.0);
	openfl_ColorOffsetv = openfl_ColorOffset / 255.0;
}

gl_Position = openfl_Matrix * openfl_Position;")

	@:glVertexSource("#pragma header
void main(void) {
	#pragma body
}")

	@:glFragmentHeader("varying float openfl_Alphav;
varying vec4 openfl_ColorMultiplierv;
varying vec4 openfl_ColorOffsetv;
varying vec2 openfl_TextureCoordv;

uniform bool openfl_HasColorTransform;
uniform vec2 openfl_TextureSize;
uniform sampler2D bitmap;

#pragma openfl_blend")

	@:glFragmentBody("vec4 color = texture2D(bitmap, openfl_TextureCoordv);

if (openfl_HasColorTransform && color.a > 0.0) {
	color.rgb /= color.a;

	color = clamp(color * openfl_ColorMultiplierv + openfl_ColorOffsetv, 0.0, 1.0);
	color.a *= openfl_Alphav;

	color.rgb *= color.a;
}
else {
	color *= openfl_Alphav;
}

gl_FragColor = openfl_applyBlend(color);")

	@:glFragmentSource("#pragma header
void main(void) {
	#pragma body
}")
	public function new(code:ByteArray = null)
	{
		super(code);
	}
}
