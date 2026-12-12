float _proximity_fade(float fade_dst, sampler2D depth_texture, vec2 screen_uv, mat4 inv_proj, vec3 vertex) {
	float dt = texture(depth_texture, screen_uv).r;
	vec4 dw = inv_proj * vec4(screen_uv * 2.0 - 1.0, dt, 1.0);
	dw.xyz /= dw.w;
	return clamp(1.0 - smoothstep(dw.z + 2.0, dw.z, vertex.z), 0.0, 1.0);
}