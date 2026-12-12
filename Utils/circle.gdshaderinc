float circle(vec2 p_coord, float p_size, float p_thickness, float p_smoothness) {
	float dist = length(p_coord);
	float base = p_size;
	float a = smoothstep(base - p_thickness - p_smoothness, base - p_thickness, dist);
	float b = smoothstep(base, base + p_smoothness, dist);
	float circle = a-b;
	//return 1.0 - b;
	return circle;
}