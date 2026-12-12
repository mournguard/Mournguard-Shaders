float goodatan(in float y, in float x) {
	float s = float((abs(x) > abs(y)));
	fwidthCoarse(s*1e6) > 1.0 ? s = 0.0 : s;
	return mix(atan(y, x), PI/2.0 - atan(x, y), s);
}

vec2 vortex(vec2 coord, float zoom) {
	vec2 u = coord;
	float r = length(u);
	float z = log(r) - TIME * zoom;
	float a = goodatan(u.y, u.x) / PI;
    vec2 uv = vec2(z, a - z * 1.5 - TIME * zoom / 4.0);
    return uv;
}