shader_type spatial;
render_mode depth_draw_opaque, cull_back;

uniform vec3 sun_direction = vec3(-1.0, 0.0, 0.0);
uniform vec3 dark_red : source_color = vec3(0.26, 0.09, 0.045);
uniform vec3 rust : source_color = vec3(0.67, 0.28, 0.11);
uniform vec3 dust : source_color = vec3(0.92, 0.58, 0.30);

varying vec3 v_normal;
varying float v_noise;
varying float v_poles;

float hash13(vec3 p) {
	p = fract(p * 0.3183099 + vec3(0.11, 0.17, 0.13));
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float value_noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	vec3 u = f * f * (3.0 - 2.0 * f);
	float a = hash13(i);
	float b = hash13(i + vec3(1.0, 0.0, 0.0));
	float c = hash13(i + vec3(0.0, 1.0, 0.0));
	float d = hash13(i + vec3(1.0, 1.0, 0.0));
	float e = hash13(i + vec3(0.0, 0.0, 1.0));
	float f1 = hash13(i + vec3(1.0, 0.0, 1.0));
	float g = hash13(i + vec3(0.0, 1.0, 1.0));
	float h = hash13(i + vec3(1.0, 1.0, 1.0));
	return mix(mix(mix(a, b, u.x), mix(c, d, u.x), u.y), mix(mix(e, f1, u.x), mix(g, h, u.x), u.y), u.z);
}

float fbm(vec3 p) {
	float sum = 0.0;
	float amp = 0.5;
	for (int i = 0; i < 4; i++) {
		sum += value_noise(p) * amp;
		p = p * 2.04 + vec3(6.1, 2.7, 8.4);
		amp *= 0.5;
	}
	return sum;
}

void vertex() {
	vec3 n = normalize(VERTEX);
	v_normal = n;
	v_noise = fbm(n * 10.0);
	v_poles = smoothstep(0.78, 0.96, abs(n.y));
	VERTEX += n * length(VERTEX) * (v_noise - 0.5) * 0.018;
}

void fragment() {
	float ndl = dot(normalize(v_normal), normalize(sun_direction));
	float light = smoothstep(-0.045, 0.135, ndl);
	vec3 base = mix(dark_red, rust, v_noise);
	base = mix(base, dust, smoothstep(0.58, 0.92, v_noise));
	base = mix(base, vec3(0.88, 0.82, 0.70), v_poles * 0.85);
	float diffuse = clamp(ndl * 0.78 + 0.22, 0.0, 1.0);
	ALBEDO = mix(base * 0.035, base * diffuse, light);
	ROUGHNESS = 0.92;
}
