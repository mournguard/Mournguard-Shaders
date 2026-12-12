float line (vec2 p_coord, vec2 p_start, vec2 p_end, float p_thickness, float p_smoothness) {
	p_thickness *= 0.5;
	vec2 a = p_coord - p_start;
	vec2 b = p_end - p_start;
	float h = clamp(dot(a, b) / dot(b, b), 0.0, 1.0);
	vec2 closest = p_start + b * h;
	float d = length(p_coord - closest);
	float r0 = p_thickness - p_smoothness;
	float r1 = p_thickness + p_smoothness;
	return 1.0 - smoothstep(r0, r1, d);
}