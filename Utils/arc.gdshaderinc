float arc(vec2 p_coord, float p_size, float p_angle, float p_rotation, float p_thickness, float p_smoothness) {
	float dist = length(p_coord);
	float base = p_size;
	float circle = smoothstep(base - p_thickness, base - p_thickness + p_smoothness, dist) -
	                smoothstep(base - p_smoothness, base, dist);
	float a = atan(p_coord.y, p_coord.x);
	float half_angle = p_angle / 2.0;
	float angle_offset = 0.003;
	if (a < p_rotation - p_angle) a += TAU;
	float blur = 0.006;
	float mask = smoothstep(p_rotation - half_angle - angle_offset - blur, p_rotation - half_angle - angle_offset + blur, a)
				* smoothstep(a - blur, a + blur, p_rotation + half_angle + angle_offset);
	return circle * mask;
}