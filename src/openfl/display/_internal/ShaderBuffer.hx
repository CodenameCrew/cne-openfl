package openfl.display._internal;

import lime.graphics.opengl.GLBuffer;
import lime.utils.Float32Array;
import openfl.display.BitmapData;
import openfl.display.GraphicsShader;
import openfl.display.ShaderInput;
import openfl.display.ShaderParameter;
import openfl.display3D.Context3DBlendTarget;
import openfl.display3D.Context3DMipFilter;
import openfl.display3D.Context3DTextureFilter;
import openfl.display3D.Context3DWrapMode;

@:access(openfl.display.Shader)
@SuppressWarnings("checkstyle:FieldDocComment")
class ShaderBuffer
{
	public var inputCount:Int;
	public var inputRefs:Array<ShaderInput<BitmapData>>;
	public var inputFilter:Array<Context3DTextureFilter>;
	public var inputMipFilter:Array<Context3DMipFilter>;
	public var inputs:Array<BitmapData>;
	public var inputWrap:Array<Context3DWrapMode>;
	public var overrideBoolCount:Int;
	public var overrideBoolNames:Array<String>;
	public var overrideBoolValues:Array<Array<Bool>>;
	// public var overrideCount:Int;
	public var overrideFloatCount:Int;
	public var overrideFloatNames:Array<String>;
	public var overrideFloatValues:Array<Array<Float>>;
	public var overrideIntCount:Int;
	public var overrideIntNames:Array<String>;
	@SuppressWarnings("checkstyle:Dynamic") public var overrideIntValues:Array<Array<Dynamic>>;
	public var overrideBoolMap:Array<Int>;
	public var overrideFloatMap:Array<Int>;
	public var overrideIntMap:Array<Int>;
	public var overrideHasUnresolved:Bool;
	// public var overrideNames:Array<String>;
	// public var overrideValues:Array<Array<Dynamic>>;
	public var paramBoolCount:Int;
	public var paramCount:Int;
	public var paramData:Float32Array;
	public var paramDataBuffer:GLBuffer;
	public var paramDataLength:Int;
	public var paramFloatCount:Int;
	public var paramIntCount:Int;
	public var paramLengths:Array<Int>;
	public var paramPositions:Array<Int>;
	public var paramRefs_Bool:Array<ShaderParameter<Bool>>;
	public var paramRefs_Float:Array<ShaderParameter<Float>>;
	public var paramRefs_Int:Array<ShaderParameter<Int>>;
	public var paramTypes:Array<Int>;
	public var shader:GraphicsShader;
	// Should this become an array?
	public var blendTarget:Context3DBlendTarget;

	public function new()
	{
		inputRefs = [];
		inputFilter = [];
		inputMipFilter = [];
		inputs = [];
		inputWrap = [];
		// overrideNames = [];
		// overrideValues = [];
		overrideIntNames = [];
		overrideIntValues = [];
		overrideFloatNames = [];
		overrideFloatValues = [];
		overrideBoolNames = [];
		overrideBoolValues = [];
		overrideBoolMap = [];
		overrideFloatMap = [];
		overrideIntMap = [];
		paramLengths = [];
		paramPositions = [];
		paramRefs_Bool = [];
		paramRefs_Float = [];
		paramRefs_Int = [];
		paramTypes = [];
	}

	private inline function resolveParamIndex(name:String, count:Int):Int
	{
		if (shader == null) return -1;

		final index = shader.__getParamIndex(name);
		return (index >= 0 && index < count) ? index : -1;
	}

	private inline function addOverrideSlot(map:Array<Int>, index:Int, slot:Int):Void
	{
		if (index < 0 || index >= map.length)
		{
			overrideHasUnresolved = true;
			return;
		}

		if (map[index] == -1)
		{
			map[index] = slot;
		}
	}

	public function addBoolOverride(name:String, values:Array<Bool>):Void
	{
		addOverrideSlot(overrideBoolMap, resolveParamIndex(name, paramCount), overrideBoolCount);

		overrideBoolNames[overrideBoolCount] = name;
		overrideBoolValues[overrideBoolCount] = values;
		overrideBoolCount++;
	}

	public function addFloatOverride(name:String, values:Array<Float>):Void
	{
		addOverrideSlot(overrideFloatMap, resolveParamIndex(name, paramCount), overrideFloatCount);

		overrideFloatNames[overrideFloatCount] = name;
		overrideFloatValues[overrideFloatCount] = values;
		overrideFloatCount++;
	}

	public function addIntOverride(name:String, values:Array<Int>):Void
	{
		addOverrideSlot(overrideIntMap, resolveParamIndex(name, paramCount), overrideIntCount);

		overrideIntNames[overrideIntCount] = name;
		overrideIntValues[overrideIntCount] = values;
		overrideIntCount++;
	}

	public function clearOverride():Void
	{
		// overrideCount = 0;
		overrideIntCount = 0;
		overrideFloatCount = 0;
		overrideBoolCount = 0;
		overrideHasUnresolved = false;

		for (i in 0...overrideBoolMap.length)
		{
			overrideBoolMap[i] = -1;
			overrideFloatMap[i] = -1;
			overrideIntMap[i] = -1;
		}
	}

	public function update(shader:GraphicsShader):Void
	{
		inputCount = 0;
		// overrideCount = 0;
		overrideIntCount = 0;
		overrideFloatCount = 0;
		overrideBoolCount = 0;
		paramBoolCount = 0;
		paramCount = 0;
		paramDataLength = 0;
		paramFloatCount = 0;
		paramIntCount = 0;
		this.shader = null;

		if (shader == null) return;

		shader.__init();

		var blendInput = shader.__bitmap != null ? shader.__bitmap : shader.__texture;
		blendTarget = blendInput != null ? blendInput.blendTarget : null;

		inputCount = shader.__inputBitmapData.length;
		var input:ShaderInput<BitmapData>;

		for (i in 0...inputCount)
		{
			input = shader.__inputBitmapData[i];
			inputs[i] = input.input;
			inputFilter[i] = input.filter;
			inputMipFilter[i] = input.mipFilter;
			inputRefs[i] = input;
			inputWrap[i] = input.wrap;
		}

		var boolCount = shader.__paramBool.length;
		var floatCount = shader.__paramFloat.length;
		var intCount = shader.__paramInt.length;
		paramCount = boolCount + floatCount + intCount;
		paramBoolCount = boolCount;
		paramFloatCount = floatCount;
		paramIntCount = intCount;

		overrideHasUnresolved = false;

		if (overrideBoolMap.length != paramCount)
		{
			overrideBoolMap.resize(paramCount);
			overrideFloatMap.resize(paramCount);
			overrideIntMap.resize(paramCount);
		}

		for (i in 0...paramCount)
		{
			overrideBoolMap[i] = -1;
			overrideFloatMap[i] = -1;
			overrideIntMap[i] = -1;
		}

		var length = 0, p = 0;
		var param:ShaderParameter<Bool>;

		for (i in 0...boolCount)
		{
			param = shader.__paramBool[i];

			paramPositions[p] = paramDataLength;
			length = (param.value != null ? param.value.length : 0);
			paramLengths[p] = length;
			paramDataLength += length;
			paramTypes[p] = 0;

			paramRefs_Bool[i] = param;
			p++;
		}

		var param:ShaderParameter<Float>;

		for (i in 0...floatCount)
		{
			param = shader.__paramFloat[i];

			paramPositions[p] = paramDataLength;
			length = (param.value != null ? param.value.length : 0);
			paramLengths[p] = length;
			paramDataLength += length;
			paramTypes[p] = 1;

			paramRefs_Float[i] = param;
			p++;
		}

		var param:ShaderParameter<Int>;

		for (i in 0...intCount)
		{
			param = shader.__paramInt[i];

			paramPositions[p] = paramDataLength;
			length = (param.value != null ? param.value.length : 0);
			paramLengths[p] = length;
			paramDataLength += length;
			paramTypes[p] = 2;

			paramRefs_Int[i] = param;
			p++;
		}

		if (paramDataLength > 0)
		{
			if (paramData == null)
			{
				paramData = new Float32Array(paramDataLength);
			}
			else if (paramDataLength > paramData.length)
			{
				var data = new Float32Array(paramDataLength);
				data.set(paramData);
				paramData = data;
			}
		}

		var boolIndex = 0;
		var floatIndex = 0;
		var intIndex = 0;

		var paramPosition:Int = 0;
		var boolParam:ShaderParameter<Bool>;
		var floatParam:ShaderParameter<Float>;
		var intParam:ShaderParameter<Int>;
		var length:Int;

		for (i in 0...paramCount)
		{
			length = paramLengths[i];

			if (i < boolCount)
			{
				boolParam = paramRefs_Bool[boolIndex];
				boolIndex++;

				for (j in 0...length)
				{
					paramData[paramPosition] = boolParam.value[j] ? 1 : 0;
					paramPosition++;
				}
			}
			else if (i < boolCount + floatCount)
			{
				floatParam = paramRefs_Float[floatIndex];
				floatIndex++;

				for (j in 0...length)
				{
					paramData[paramPosition] = floatParam.value[j];
					paramPosition++;
				}
			}
			else
			{
				intParam = paramRefs_Int[intIndex];
				intIndex++;

				for (j in 0...length)
				{
					paramData[paramPosition] = intParam.value[j];
					paramPosition++;
				}
			}
		}

		this.shader = shader;
	}
}
