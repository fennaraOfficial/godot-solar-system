shader_type spatial;
render_mode depth_draw_opaque, cull_back;

uniform vec3 sun_direction = vec3(-1.0, 0.0, 0.0);
uniform vec3 color_a : source_color = vec3(0.45, 0.28, 0.16);
uniform vec3 color_b : source_color = vec3(0.86, 0.62, 0.34);
uniform vec3 color_c : source_color = vec3(0.95, 0.82, 0.62);
uniform float band_count = 18.0;
uniform float storm_strength = 0.35;

varying vec3 v_normal;
varying float v_band;
varying float v_noise;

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
		p = p * 2.07 + vec3(3.0, 8.0, 5.0);
		amp *= 0.5;
	}
	return sum;
}

void vertex() {
	vec3 n = normalize(VERTEX);
	v_normal = n;
	float warped_latitude = n.y + fbm(n * 5.0) * 0.08;
	v_band = sin(warped_latitude * band_count) * 0.5 + 0.5;
	v_noise = fbm(vec3(n.x * 9.0, n.y * 26.0, n.z * 9.0));
}

void fragment() {
	float ndl = dot(normalize(v_normal), normalize(sun_direction));
	float light = smoothstep(-0.045, 0.135, ndl);
	vec3 base = mix(color_a, color_b, smoothstep(0.25, 0.82, v_band));
	base = mix(base, color_c, smoothstep(0.48, 0.95, v_noise));
	base *= 0.86 + v_noise * storm_strength;
	float diffuse = clamp(ndl * 0.72 + 0.26, 0.0, 1.0);
	ALBEDO = mix(base * 0.035, base * diffuse, light);
	ROUGHNESS = 0.72;
}
