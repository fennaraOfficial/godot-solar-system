shader_type spatial;
render_mode depth_draw_opaque, cull_back;

uniform vec3 sun_direction = vec3(-0.85, 0.25, 0.45);
uniform vec3 rock_dark : source_color = vec3(0.18, 0.17, 0.16);
uniform vec3 rock_mid : source_color = vec3(0.43, 0.40, 0.36);
uniform vec3 rock_light : source_color = vec3(0.68, 0.63, 0.55);

varying vec3 v_normal;
varying float v_craters;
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
	float n000 = hash13(i);
	float n100 = hash13(i + vec3(1.0, 0.0, 0.0));
	float n010 = hash13(i + vec3(0.0, 1.0, 0.0));
	float n110 = hash13(i + vec3(1.0, 1.0, 0.0));
	float n001 = hash13(i + vec3(0.0, 0.0, 1.0));
	float n101 = hash13(i + vec3(1.0, 0.0, 1.0));
	float n011 = hash13(i + vec3(0.0, 1.0, 1.0));
	float n111 = hash13(i + vec3(1.0, 1.0, 1.0));
	float nx00 = mix(n000, n100, u.x);
	float nx10 = mix(n010, n110, u.x);
	float nx01 = mix(n001, n101, u.x);
	float nx11 = mix(n011, n111, u.x);
	return mix(mix(nx00, nx10, u.y), mix(nx01, nx11, u.y), u.z);
}

float fbm(vec3 p) {
	float sum = 0.0;
	float amp = 0.5;
	for (int i = 0; i < 4; i++) {
		sum += value_noise(p) * amp;
		p = p * 2.08 + vec3(3.1, 7.2, 1.4);
		amp *= 0.5;
	}
	return sum;
}

float crater_field(vec3 n) {
	float c1 = smoothstep(0.76, 0.95, fbm(n * 24.0));
	float c2 = smoothstep(0.82, 0.98, fbm(n * 54.0 + 8.0));
	return clamp(c1 + c2 * 0.55, 0.0, 1.0);
}

void vertex() {
	vec3 n = normalize(VERTEX);
	float terrain = fbm(n * 12.0) * 0.024 - crater_field(n) * 0.018;
	VERTEX += n * length(VERTEX) * terrain;
	NORMAL = n;
	v_normal = n;
	v_noise = fbm(n * 8.0);
	v_craters = crater_field(n);
}

void fragment() {
	float ndl = dot(normalize(v_normal), normalize(sun_direction));
	float light = smoothstep(-0.045, 0.135, ndl);
	vec3 rock = mix(rock_dark, rock_mid, v_noise);
	rock = mix(rock, rock_light, smoothstep(0.62, 0.92, v_noise));
	rock *= 1.0 - v_craters * 0.38;
	float diffuse = clamp(ndl * 0.78 + 0.22, 0.0, 1.0);
	ALBEDO = mix(rock * 0.035, rock * diffuse, light);
	ROUGHNESS = 0.96;
}
