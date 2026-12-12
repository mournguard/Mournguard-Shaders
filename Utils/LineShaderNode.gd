@tool
class_name LineShaderNode extends VisualShaderNodeCustom

func _get_category() -> String:
	return "Features/Utils"

func _get_global_code(_mode: Shader.Mode) -> String:
	return "
float line (vec2 p_coord, vec2 p_start, vec2 p_end, float p_thickness, float p_smoothness) {
	vec2 a = p_coord - p_start;
	vec2 b = p_end - p_start;
	float h = clamp(dot(a, b) / dot(b, b), 0.0, 1.0);
	vec2 closest = p_start + b * h;
	float d = length(p_coord - closest);
	float r0 = p_thickness - p_smoothness;
	float r1 = p_thickness + p_smoothness;
	return 1.0 - smoothstep(r0, r1, d);
}
	"

func _get_code(input_vars: Array[String], output_vars: Array[String], _mode: Shader.Mode, _type: VisualShader.Type) -> String:
	return "
{output} = line(UV, {p1}, {p2}, {thickness}, {smoothness});
	".format({"p1": input_vars[0], "p2": input_vars[1], "thickness": input_vars[2], "smoothness": input_vars[3], "output": output_vars[0]})

func _get_description() -> String:
	return "Draws a smoothed line from P1 to P2."

func _get_input_port_count() -> int: return 4

func _get_input_port_default_value(port: int) -> Variant:
	match port:
		0: return Vector2(0.0, 0.0)
		1: return Vector2(1.0, 1.0)
		2: return 0.1
		3: return 0.1
	return null

func _get_input_port_name(port: int) -> String:
	match port:
		0: return "P1"
		1: return "P2"
		2: return "Thickness"
		3: return "Smoothness"
	return ""

func _get_input_port_type(port: int) -> PortType:
	match port:
		0: return PORT_TYPE_VECTOR_2D
		1: return PORT_TYPE_VECTOR_2D
		2: return PORT_TYPE_SCALAR
		3: return PORT_TYPE_SCALAR
	return PORT_TYPE_SCALAR

func _get_name() -> String: return "Line"

func _get_output_port_count() -> int: return 1

func _get_output_port_name(port: int) -> String:
	match port:
		0: return "Output"
	return ""

func _get_output_port_type(port: int) -> PortType:
	match port:
		0: return PORT_TYPE_SCALAR
	return PORT_TYPE_SCALAR

func _is_available(mode: Shader.Mode, type: VisualShader.Type) -> bool:
	return mode == Shader.MODE_SPATIAL and type == VisualShader.TYPE_FRAGMENT
