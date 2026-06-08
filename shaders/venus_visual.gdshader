shader_type spatial;
render_mode depth_draw_opaque, cull_back;

uniform vec3 sun_direction = vec3(-0.85, 0.25, 0.45);
uniform vec3 cloud_dark : source_color = vec3(0.55, 0.38, 0.18);
uniform vec3 cloud_mid : source_color = vec3(0.93, 0.70, 0.36);
uniform vec3 cloud_light : source_color = vec3(1.00, 0.86, 0.55);

varying vec3 v_normal;
varying float v_clouds;
varying float v_bands;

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
	for (int i = 0; i < 5; i++) {
		sum += value_noise(p) * amp;
		p = p * 2.02 + vec3(4.7, 1.3, 8.1);
		amp *= 0.5;
	}
	return sum;
}

void vertex() {
	vec3 n = normalize(VERTEX);
	v_normal = n;
	float latitude = n.y;
	float swirl = sin(latitude * 26.0 + fbm(n * 6.0) * 8.0) * 0.5 + 0.5;
	v_bands = swirl;
	v_clouds = fbm(n * 9.0 + vec3(swirl * 1.6, 0.0, 0.0));
}

void fragment() {
	float ndl = dot(normalize(v_normal), normalize(sun_direction));
	float light = smoothstep(-0.045, 0.135, ndl);
	float diffuse = clamp(ndl * 0.74 + 0.26, 0.0, 1.0);
	vec3 clouds = mix(cloud_dark, cloud_mid, v_clouds);
	clouds = mix(clouds, cloud_light, smoothstep(0.52, 0.92, v_bands * 0.7 + v_clouds * 0.3));
	ALBEDO = mix(clouds * 0.04, clouds * diffuse, light);
	ROUGHNESS = 0.78;
}
