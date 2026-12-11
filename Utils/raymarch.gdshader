shader_type spatial;
render_mode depth_draw_always, skip_vertex_transform, cull_front, shadows_disabled, unshaded;

#define ZERO (min(int(TIME), 0))

varying vec3 origin;
varying vec3 position;

uniform vec4 color;
uniform float density;

group_uniforms raymarching;
uniform int marching_steps = 20;
uniform float max_distance = 50.0;
group_uniforms;

float sdSphere(vec3 p, float r)
{
	return abs(length(p) - r) + density;
}

group_uniforms turbulence;
uniform float turbulence_frequency = 1.0;
uniform float turbulence_frequency_multiplier = 1.6;
uniform float turbulence_wave_count = 4.0;
uniform float turbulence_wave_amp = 0.5;
uniform float turbulence_wave_speed = 1.0;
group_uniforms;
vec3 turbulence(vec3 p) {
	float freq = turbulence_frequency;
	for(float i = 0.0; i < turbulence_wave_count; i++) {
		float phase = freq * p.y + turbulence_wave_speed * TIME + i;
		p += turbulence_wave_amp * sin(phase) / freq;
		freq *= turbulence_frequency_multiplier;
	}
	return p;
}

float render(vec3 p) {
	// Move with object
	p -= position;
	
	// Wiggle
	//p.z += -tanh(depth / 1e3) + cos(TIME);
	
	// Turbulence
	//p = turbulence(p);
	//return 3.5 - 0.25*length(p.xy) + 0.5*dot(sin(p), cos(p*0.618).yzx);
	return sdSphere(p, 10.);
}

void vertex() {
	origin = (INV_VIEW_MATRIX * vec4(0, 0, 0, 1)).xyz;
	position = NODE_POSITION_WORLD;
	VERTEX = (MODELVIEW_MATRIX * vec4(VERTEX, 1.)).xyz;
}

vec3 surfaceNormal(vec3 p) {
	vec3 n = vec3(0.0);
    for(int i = ZERO; i < 4; i++) {
        vec3 e = 0.5773*vec3((2*ivec3((((i+3)>>1)&1),((i>>1)&1),(i&1))-1));
        n += e * render(p+0.0005*e);
    }
    return normalize(n);
}

struct raymarching {
	float r;
	float g;
	float b;
	float a;
	float z;
};
vec4 raycast(vec3 direction) {
	vec4 res = vec4(0.0);
	float depth = 0.0;
	vec3 pos = origin + depth * direction;
	
	for(int i = 0; i < marching_steps && depth < max_distance; i++) {
		float d = render(pos);
		
		vec4 c = vec4(mix(vec3(1.0,1.0,1.0), vec3(0.0, 0.0, 0.0), d), d);
		c.rgb *= c.a;
		res += c * (1.0 - res.a);
		/*float alpha = 1.0 / (1.0 + 100.0 * d);
		col = mix(col, color, (1.0 - col.a) * alpha);*/
		if (res.a > 0.998) break;
		
		depth += density * d;
		pos += density * d * direction;
	}
	return res;
}

void fragment() {
	//Shift back and animate
	//p.z += -tanh(depth / 1e3) + cos(TIME);
	//p.z -= NORMAL.z;
	
	//p *= tx;
	// Rotate
	// camera basis vec3 right = normalize(INV_VIEW_MATRIX[0].xyz); vec3 up = normalize(INV_VIEW_MATRIX[1].xyz); vec3 forward = normalize(INV_VIEW_MATRIX[2].xyz); mat3 R = mat3(right, up, forward); mat3 R_inv = transpose(R);
	
	//Turbulence loop (increase frequency)
	//for (float j = 2.0; j < 15.; j /= .6) {
		//Add a turbulence wave
	//	p += cos((p.yzx - vec3(TIME, TIME, 0.0) ) * j ) / j;
	//}
		
	//Sample approximate distance to hollow cone
	//d = .01 + abs(length(p.xz) + p.y * .3 - .5) / 7.;
	//d = 0.01 + length(p) / 7.0;
	
	//Glow / attenuation
	//output += (sin(z / 3. + vec3(7, 2, 3)) + 1.1) / d;
	
	//output /= 100.0;
	
	//Tanh tonemapping
	//https://www.shadertoy.com/view/ms3BD7
	//output = tanh(output / 1e3);
	
	vec3 direction = normalize((INV_VIEW_MATRIX * vec4(VERTEX, 1.)).xyz - origin);
	
	vec4 result = raycast(direction);
	
	//if (result.z >= max_distance) discard;
	
	vec3 surfacePoint = origin + direction * result.z;
	vec4 viewSpaceSurfacePoint = VIEW_MATRIX * vec4(surfacePoint, 1.);
	vec4 clipSpaceSurfacePoint = PROJECTION_MATRIX * viewSpaceSurfacePoint;
	
	//NORMAL = (VIEW_MATRIX * vec4(surfaceNormal(surfacePoint), 0.0)).xyz;
	DEPTH = clipSpaceSurfacePoint.z / clipSpaceSurfacePoint.w;
	
	vec3 n = surfaceNormal(surfacePoint);
	vec3 h = (vec3(0.2, 0.8, 0.0) - direction) / 2.;
	float s = pow(dot(n, h), 0.1) * 0.4;
	float ndl = max(dot(n, vec3(0.2, 0.8, 0.0)), 0);
	ALBEDO = vec3(1.0, 0.9, 1.0) * vec3(1.0, 0.0, 0.0) * ndl + s;
	
	ALBEDO = vec3(result.r, result.g, result.b);
	ALPHA = result.a;
}

void light() {
	//DIFFUSE_LIGHT = ALBEDO;
	DIFFUSE_LIGHT += dot(NORMAL, LIGHT) * ATTENUATION * ALBEDO;
}

