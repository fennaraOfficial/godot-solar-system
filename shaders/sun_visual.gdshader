shader_type spatial;
render_mode unshaded, cull_back;

uniform vec3 core_color : source_color = vec3(1.0, 0.83, 0.28);
uniform vec3 hot_color : source_color = vec3(1.0, 0.36, 0.05);
uniform vec3 flare_color : source_color = vec3(1.0, 0.95, 0.72);

varying vec3 v_normal;
varying float v_granules;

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
	float amp = 0.55;
	for (int i = 0; i < 4; i++) {
		sum += value_noise(p) * amp;
		p = p * 2.17 + vec3(2.0, 5.0, 9.0);
		amp *= 0.5;
	}
	return sum;
}

void vertex() {
	vec3 n = normalize(VERTEX);
	v_normal = n;
	v_granules = fbm(n * 42.0 + vec3(0.0, TIME * 0.04, 0.0));
	VERTEX += n * length(VERTEX) * (v_granules - 0.5) * 0.012;
}

void fragment() {
	float limb = pow(1.0 - abs(dot(normalize(v_normal), normalize(VIEW))), 1.8);
	float cells = smoothstep(0.22, 0.88, v_granules);
	vec3 plasma = mix(hot_color, core_color, cells);
	plasma = mix(plasma, flare_color, smoothstep(0.68, 0.98, v_granules));
	ALBEDO = plasma + flare_color * limb * 0.7;
	EMISSION = plasma * 2.4 + flare_color * limb * 1.5;
}
