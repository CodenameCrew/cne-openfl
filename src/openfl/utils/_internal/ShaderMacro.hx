package openfl.utils._internal;

#if macro
import haxe.macro.Context;
import haxe.macro.Expr;

using haxe.macro.ExprTools;
using haxe.macro.Tools;
using haxe.macro.TypeTools;

@SuppressWarnings("checkstyle:FieldDocComment")
class ShaderMacro
{
	public static function build():Array<Field> {
		var fields = Context.getBuildFields();

		var fragmentPragmaOverrides = new Map<String, Bool>(), vertexPragmaOverrides = new Map<String, Bool>();
		var fragmentExtensionOverride = false, vertexExtensionOverride = false;

		var glFragmentPragmas:Map<String, String> = [], glVertexPragmas:Map<String, String> = [];
		function addPragma(pragmas:Map<String, String>, key:String, value:String) {
			if (pragmas.exists(key)) pragmas.set(key, value + '\n' + pragmas.get(key));
			else pragmas.set(key, value);
		}

		var glFragmentExtensions:Map<String, String> = [], glVertexExtensions:Map<String, String> = [];
		function addExtension(extensions:Map<String, String>, meta:MetadataEntry) {
			var name = meta.params[0].getValue();
			if (!extensions.exists(name)) {
				var v = meta.params[1].getValue();
				if (v is Bool) extensions.set(name, v == true ? "require" : "disable");
				else if (v is String) extensions.set(name, cast v);
			}
		}

		var glFragmentSource:String = null, glVertexSource:String = null, glVersion:String = null;
		var prefixFragment = "glFragment", prefixVertex = "glVertex", name:String;
		var fieldNames = new Map<String, Bool>();

		for (field in fields) {
			var isParam = false;
			for (meta in field.meta) {
				if (meta.name == "param") isParam = true;
				switch (name = meta.name.charAt(0) == ":" ? meta.name.substr(1) : meta.name) {
					case "glFragmentPragmaOverride": fragmentPragmaOverrides.set(meta.params[0].getValue(), true);
					case "glVertexPragmaOverride": vertexPragmaOverrides.set(meta.params[0].getValue(), true);
					case "glFragmentExtensionOverride": fragmentExtensionOverride = true;
					case "glVertexExtensionOverride": vertexExtensionOverride = true;

					case "glVersion":
						glVersion = meta.params[0].getValue();

					case "glFragmentExtension":
						addExtension(glFragmentExtensions, meta);

					case "glVertexExtension":
						addExtension(glVertexExtensions, meta);

					case "glFragmentSource":
						glFragmentSource = meta.params[0].getValue();

					case "glVertexSource":
						glVertexSource = meta.params[0].getValue();

					case "glExtension":
						addExtension(glFragmentExtensions, meta);
						addExtension(glVertexExtensions, meta);

					case "glFragmentPragma":
						addPragma(glFragmentPragmas, meta.params[0].getValue(), meta.params[1].getValue());

					case "glVertexPragma":
						addPragma(glVertexPragmas, meta.params[0].getValue(), meta.params[1].getValue());

					default:
						if (name.substr(0, prefixFragment.length) == prefixFragment)
							addPragma(glFragmentPragmas, name.substr(prefixFragment.length).toLowerCase(), meta.params[0].getValue());

						if (name.substr(0, prefixVertex.length) == prefixVertex)
							addPragma(glVertexPragmas, name.substr(prefixVertex.length).toLowerCase(), meta.params[0].getValue());
				}
			}

			fieldNames.set(field.name, isParam);
		}

		var nextFragmentPragmaOverrides = new Map<String, Bool>(), nextVertexPragmaOverrides = new Map<String, Bool>();
		var nextFragmentExtensionOverride = false, nextVertexExtensionOverride = false;

		var pos = Context.currentPos(), localClass = Context.getLocalClass().get();
		var superClass = localClass.superClass != null ? localClass.superClass.t.get() : null;
		var parent = superClass, parentFields;

		while (parent != null) {
			parentFields = [parent.constructor.get()].concat(parent.fields.get());
			for (field in parentFields) {
				var isParam = false;
				for (meta in field.meta.get()) {
					if (meta.name == "param") isParam = true;
					switch (name = meta.name.charAt(0) == ":" ? meta.name.substr(1) : meta.name) {
						case "glFragmentPragmaOverride": nextFragmentPragmaOverrides.set(meta.params[0].getValue(), true);
						case "glVertexPragmaOverride": nextVertexPragmaOverrides.set(meta.params[0].getValue(), true);
						case "glFragmentExtensionOverride": nextFragmentExtensionOverride = true;
						case "glVertexExtensionOverride": nextVertexExtensionOverride = true;

						case "glVersion":
							if (glVersion == null) glVersion = meta.params[0].getValue();

						case "glFragmentExtension":
							if (!fragmentExtensionOverride) addExtension(glFragmentExtensions, meta);

						case "glVertexExtension":
							if (!vertexExtensionOverride) addExtension(glVertexExtensions, meta);

						case "glExtension":
							if (!fragmentExtensionOverride) addExtension(glFragmentExtensions, meta);
							if (!vertexExtensionOverride) addExtension(glVertexExtensions, meta);

						case "glFragmentSource":
							if (glFragmentSource == null) glFragmentSource = meta.params[0].getValue();

						case "glVertexSource":
							if (glVertexSource == null) glVertexSource = meta.params[0].getValue();

						case "glFragmentPragma":
							var name = meta.params[0].getValue();
							if (!fragmentPragmaOverrides.get(name))
								addPragma(glFragmentPragmas, name, meta.params[1].getValue());

						case "glVertexPragma":
							var name = meta.params[0].getValue();
							if (!vertexPragmaOverrides.get(name))
								addPragma(glVertexPragmas, name, meta.params[1].getValue());

						default:
							if (name.substr(0, prefixFragment.length) == prefixFragment) {
								var name = name.substr(prefixFragment.length).toLowerCase();
								if (!fragmentPragmaOverrides.get(name)) addPragma(glFragmentPragmas, name, meta.params[0].getValue());
							}
							else if (name.substr(0, prefixVertex.length) == prefixVertex) {
								var name = name.substr(prefixVertex.length).toLowerCase();
								if (!vertexPragmaOverrides.get(name)) addPragma(glVertexPragmas, name, meta.params[0].getValue());
							}
					}
				}

				fieldNames.set(field.name, isParam);
			}

			nextFragmentExtensionOverride = nextFragmentExtensionOverride || fragmentExtensionOverride;
			nextVertexExtensionOverride = nextVertexExtensionOverride || vertexExtensionOverride;

			for (i => v in nextFragmentPragmaOverrides) fragmentPragmaOverrides.set(i, true);
			for (i => v in nextVertexPragmaOverrides) vertexPragmaOverrides.set(i, true);
			nextFragmentPragmaOverrides.clear();
			nextVertexPragmaOverrides.clear();

			parent = parent.superClass != null ? parent.superClass.t.get() : null;
		}

		if (glVertexSource != null || glFragmentSource != null) {
			var paramBlock:Array<Expr> = [];

			processFields(glVertexSource, "attribute", fieldNames, fields, paramBlock, pos);
			processFields(glVertexSource, "in", fieldNames, fields, paramBlock, pos); // For higher GLSL versions
			processFields(glVertexSource, "uniform", fieldNames, fields, paramBlock, pos);
			processFields(glFragmentSource, "uniform", fieldNames, fields, paramBlock, pos);

			var position, pragmaSource, regex = ~/#pragma\s+(\w+)\b/g, lastMatch = 0;
			while (regex.matchSub(glVertexSource, lastMatch)) {
				if ((pragmaSource = glVertexPragmas.get(regex.matched(1))) != null) {
					processFields(pragmaSource, "attribute", fieldNames, fields, paramBlock, pos);
					processFields(pragmaSource, "in", fieldNames, fields, paramBlock, pos); // For higher GLSL versions
					processFields(pragmaSource, "uniform", fieldNames, fields, paramBlock, pos);
				}

				position = regex.matchedPos();
				lastMatch = position.pos + position.len;
			}

			lastMatch = 0;
			while (regex.matchSub(glFragmentSource, lastMatch)) {
				if ((pragmaSource = glFragmentPragmas.get(regex.matched(1))) != null) {
					processFields(pragmaSource, "uniform", fieldNames, fields, paramBlock, pos);
				}

				position = regex.matchedPos();
				lastMatch = position.pos + position.len;
			}

			fields.push({
				name: "__instanceShaderFields",
				access: [APrivate, AStatic],
				kind: FVar(macro : Map<String, Bool>, macro $v{fieldNames}),
				pos: pos,
				meta: [
					{name: ":keep", pos: pos},
					{name: ":noCompletion", pos: pos}
				]
			});

			// TODO: juughh ughh dont override if class already have the named static variables

			var newBlock:Array<Expr>, hasGenerateSource:Bool = false;
			for (field in fields) {
				switch (field.name) {
					case "new":
						switch (field.kind) {
							case FFun(f):
								if (f.expr == null) continue;

								newBlock = switch (f.expr.expr) {
									case EBlock(e): e;
									default: null;
								}
							default:
						}
					case "__generateSource":
						hasGenerateSource = true;
				}
			}

			if (newBlock == null) {
				fields.push({
					name: "new",
					access: [],
					kind: FFun({args: [], expr: {pos: pos, expr: EBlock(newBlock = [macro super()])}}),
					pos: pos
				});
			}

			for (e in paramBlock) newBlock.unshift(e);
			newBlock.unshift(macro if (__data == null) __data = cast new openfl.display.ShaderData(null));

			fields.push({
				name: "classProgramId",
				access: [APublic, AStatic],
				kind: FVar(macro :Null<String>, macro $v{localClass.pack.join(".") + "." + localClass.name}),
				pos: pos
			});

			fields.push({
				name: "classGLVersion",
				access: [APublic, AStatic],
				kind: FVar(macro :Null<String>, macro $v{glVersion}),
				pos: pos
			});

			fields.push({
				name: "classGLFragmentSource",
				access: [APublic, AStatic],
				kind: FVar(macro :Null<String>, macro $v{glFragmentSource}),
				pos: pos
			});

			fields.push({
				name: "classGLVertexSource",
				access: [APublic, AStatic],
				kind: FVar(macro :Null<String>, macro $v{glVertexSource}),
				pos: pos
			});

			fields.push({
				name: "classGLFragmentExtensions",
				access: [APublic, AStatic],
				kind: FVar(macro :Map<String, String>, macro $v{glFragmentExtensions}),
				pos: pos
			});

			fields.push({
				name: "classGLVertexExtensions",
				access: [APublic, AStatic],
				kind: FVar(macro :Map<String, String>, macro $v{glVertexExtensions}),
				pos: pos
			});

			fields.push({
				name: "classGLFragmentPragmas",
				access: [APublic, AStatic],
				kind: FVar(macro :Map<String, String>, macro $v{glFragmentPragmas}),
				pos: pos
			});

			fields.push({
				name: "classGLVertexPragmas",
				access: [APublic, AStatic],
				kind: FVar(macro :Map<String, String>, macro $v{glVertexPragmas}),
				pos: pos
			});

			if (!hasGenerateSource) {
				fields.push({
					name: "__generateSource",
					access: [APrivate, AOverride],
					kind: FFun({args: [], expr: macro {
						__isGenerated = true;
						__cacheProgramId = classProgramId;
						__glVersion = classGLVersion;
						__glFragmentSourceRaw = classGLFragmentSource;
						__glVertexSourceRaw = classGLVertexSource;
						__glFragmentExtensions = classGLFragmentExtensions;
						__glVertexExtensions = classGLVertexExtensions;
						__glFragmentPragmas = classGLFragmentPragmas;
						__glVertexPragmas = classGLVertexPragmas;
					}}),
					pos: pos
				});
			}
		}

		return fields;
	}

	private static function processFields(source:String, storageType:String, fieldNames:Map<String, Bool>, fields:Array<Field>,
			paramBlock:Array<Expr>, pos:Position)
	{
		if (source == null) return;

		// Copy-pasted from Shader.processGLSLParameter & Shader.getParameterTypeFromGLSL
		var isUniform = storageType == "uniform", statement:EReg = switch (storageType)
		{
			case "uniform": ~/\buniform\s+((?:highp|mediump|lowp)\s+)?(\w+(?:\s*\[[^\]]*\])?)\s+([^;{}]+);/gu;
			case "in": ~/\bin\s+((?:highp|mediump|lowp)\s+)?(\w+(?:\s*\[[^\]]*\])?)\s+([^;{}]+);/gu;
			case "attribute": ~/\battribute\s+((?:highp|mediump|lowp)\s+)?(\w+(?:\s*\[[^\]]*\])?)\s+([^;{}]+);/gu;
			default: throw "Unknown storageType " + storageType;
		}

		var declarator:EReg = switch (isUniform)
		{
			case true: ~/\s*(\w+)\s*((?:\[[^\]]*\]\s*)*)(?:=\s*((?:[^,()]|\((?:[^()]|\([^()]*\))*\))+))?\s*(?:,|$)/gu;
			default: ~/\s*(\w+)\s*((?:\[[^\]]*\]\s*)*)\s*(?:,|$)/gu;
		}

		var typeName:String, declarations:String, spos:Int = 0, position;
		var array:String, dpos:Int;

		var type:openfl.display.ShaderParameterType, isSampler:Bool, name:String, arrayLength:Null<Int>, defaultAssign:Null<String>;
		var fieldType:ComplexType, field:Field, fieldAccess:Access, fieldMeta:Metadata, fieldType:ComplexType;

		while (statement.matchSub(source, spos))
		{
			if (isSampler = StringTools.startsWith(typeName = statement.matched(2), "sampler"))
			{
				fieldType = macro :openfl.display.ShaderInput<openfl.display.BitmapData>;
			}

			declarations = statement.matched(3);
			dpos = 0;

			while (declarator.matchSub(declarations, dpos))
			{
				if (fieldNames.exists(name = declarator.matched(1)) || StringTools.startsWith(name, "gl_"))
				{
					dpos = (position = declarator.matchedPos()).pos + position.len;
					continue;
				}

				if ((array = declarator.matched(2)) == "" || array == null) arrayLength = 0;
				else if ((arrayLength = Std.parseInt((array = StringTools.trim(array)).substr(1, array.length - 1))) == null) arrayLength = 1;

				if (!isSampler)
				{
					type = switch (typeName)
					{
						case "bool": arrayLength != 0 ? BOOLV : BOOL;
						case "double", "float": arrayLength != 0 ? FLOATV : FLOAT;
						case "int", "uint": arrayLength != 0 ? INTV : INT;
						case "bvec2": arrayLength != 0 ? BOOL2V : BOOL2;
						case "bvec3": arrayLength != 0 ? BOOL3V : BOOL3;
						case "bvec4": arrayLength != 0 ? BOOL4V : BOOL4;
						case "ivec2", "uvec2": arrayLength != 0 ? INT2V : INT2;
						case "ivec3", "uvec3": arrayLength != 0 ? INT3V : INT3;
						case "ivec4", "uvec4": arrayLength != 0 ? INT4V : INT4;
						case "vec2", "dvec2": arrayLength != 0 ? FLOAT2V : FLOAT2;
						case "vec3", "dvec3": arrayLength != 0 ? FLOAT3V : FLOAT3;
						case "vec4", "dvec4": arrayLength != 0 ? FLOAT4V : FLOAT4;
						case "mat2", "mat2x2": arrayLength != 0 ? MATRIX2X2V : MATRIX2X2;
						case "mat2x3": arrayLength != 0 ? MATRIX2X3V : MATRIX2X3;
						case "mat2x4": arrayLength != 0 ? MATRIX2X4V : MATRIX2X4;
						case "mat3x2": arrayLength != 0 ? MATRIX3X2V : MATRIX3X2;
						case "mat3", "mat3x3": arrayLength != 0 ? MATRIX3X3V : MATRIX3X3;
						case "mat3x4": arrayLength != 0 ? MATRIX3X4V : MATRIX3X4;
						case "mat4x2": arrayLength != 0 ? MATRIX4X2V : MATRIX4X2;
						case "mat4x3": arrayLength != 0 ? MATRIX4X3V : MATRIX4X3;
						case "mat4", "mat4x4": arrayLength != 0 ? MATRIX4X4V : MATRIX4X4;
						default: null;
					}

					switch (type)
					{
						case BOOL, BOOL2, BOOL3, BOOL4, BOOLV, BOOL2V, BOOL3V, BOOL4V:
							fieldType = macro :openfl.display.ShaderParameter<Bool>;

						case INT, INT2, INT3, INT4, INTV, INT2V, INT3V, INT4V:
							fieldType = macro :openfl.display.ShaderParameter<Int>;

						default:
							fieldType = macro :openfl.display.ShaderParameter<Float>;
					}
				}

				if (StringTools.startsWith(name, "openfl_"))
				{
					fieldMeta = [
						{name: ":keep", pos: pos},
						{name: ":dox", params: [macro hide], pos: pos},
						{name: ":noCompletion", pos: pos},
						{name: ":allow", params: [macro openfl.display._internal], pos: pos},
						{name: "param", pos: pos}
					];
					fieldAccess = APrivate;
				}
				else
				{
					fieldMeta = [{name: ":keep", pos: pos}, {name: "param", pos: pos}];
					fieldAccess = APublic;
				}

				field = {
					name: name,
					meta: fieldMeta,
					access: [fieldAccess],
					kind: FVar(fieldType),
					pos: pos
				};

				fields.push(field);
				fieldNames.set(name, true);

				if (arrayLength == 0) arrayLength = 1;
				if (isUniform && (defaultAssign = declarator.matched(3)) != null) {
					paramBlock.push(macro __registerParameter($v{name}, cast $v{type}, $v{isSampler}, $v{arrayLength}, null, $v{isUniform},
						__getParameterDefault($v{defaultAssign}, cast $v{type}, $v{isSampler})));
				}
				else {
					paramBlock.push(macro __registerParameter($v{name}, cast $v{type}, $v{isSampler}, $v{arrayLength}, null, $v{isUniform}, null));
				}

				position = declarator.matchedPos();
				dpos = position.pos + position.len;
			}

			position = statement.matchedPos();
			spos = position.pos + position.len;
		};
	}
}
#end