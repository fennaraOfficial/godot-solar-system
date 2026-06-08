shader_type spatial;
render_mode unshaded, depth_draw_opaque, cull_back;

uniform float planet_radius = 1500.0;
uniform float sea_level = 0.0;
uniform float terrain_height = 120.0;
uniform vec3 sun_direction = vec3(-0.48, 0.22, 0.85);
uniform vec3 ocean_deep : source_color = vec3(0.004, 0.12, 0.15);
uniform vec3 ocean_shallow : source_color = vec3(0.02, 0.42, 0.47);
uniform vec3 beach_color : source_color = vec3(0.83, 0.76, 0.56);
uniform vec3 grass_color : source_color = vec3(0.52, 0.68, 0.20);
uniform vec3 mountain_color : source_color = vec3(0.73, 0.64, 0.48);
uniform vec3 shadow_tint : source_color = vec3(0.13, 0.12, 0.28);

varying float v_height;
varying vec3 v_planet_normal;
varying float v_mountain;

float hash13(vec3 p) {
	p = fract(p * 0.3183099 + vec3(0.11, 0.17, 0.13));
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float value_noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	vec3 u = f * f * (3.0 - 2.0 * f);
	float n000 = hash13(i + vec3(0.0, 0.0, 0.0));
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
	float nxy0 = mix(nx00, nx10, u.y);
	float nxy1 = mix(nx01, nx11, u.y);
	return mix(nxy0, nxy1, u.z);
}

float fbm(vec3 p) {
	float sum = 0.0;
	float amp = 0.5;
	for (int i = 0; i < 5; i++) {
		sum += value_noise(p) * amp;
		p = p * 2.03 + vec3(3.7, 2.1, 5.3);
		amp *= 0.5;
	}
	return sum;
}

float ridged(vec3 p) {
	float sum = 0.0;
	float amp = 0.55;
	for (int i = 0; i < 4; i++) {
		float n = 1.0 - abs(value_noise(p) * 2.0 - 1.0);
		sum += n * n * amp;
		p = p * 2.2 + vec3(1.4, 7.2, 2.9);
		amp *= 0.5;
	}
	return sum;
}

void vertex() {
	vec3 n = normalize(VERTEX);
	float continents = smoothstep(0.44, 0.62, fbm(n * 2.05 + vec3(10.0, 0.0, 0.0)));
	float hills = fbm(n * 8.5 + vec3(0.0, 11.0, 0.0));
	float ranges = ridged(n * 13.0 + vec3(4.0, 2.0, 8.0));
	float detail = fbm(n * 48.0 + vec3(0.0, 0.0, 19.0));
	float mountain_mask = smoothstep(0.58, 0.92, ranges) * continents;
	float land_height = continents * (18.0 + hills * 42.0 + detail * 12.0) + mountain_mask * 72.0;
	float water_cut = (1.0 - continents) * -32.0;
	v_height = max(0.0, land_height + water_cut);
	v_mountain = mountain_mask;
	VERTEX = n * (planet_radius + v_height);
	NORMAL = n;
	v_planet_normal = n;
}

void fragment() {
	float coast = smoothstep(1.0, 18.0, v_height);
	float beach = 1.0 - smoothstep(8.0, 28.0, v_height);
	float mountain = smoothstep(58.0, 112.0, v_height) + v_mountain * 0.65;
	vec3 water = mix(ocean_deep, ocean_shallow, 1.0 - coast);
	vec3 land = mix(beach_color, grass_color, smoothstep(12.0, 50.0, v_height));
	land = mix(land, mountain_color, clamp(mountain, 0.0, 1.0));
	vec3 base = mix(water, land, coast);
	base = mix(base, beach_color, beach * coast * 0.85);
	float ndl = dot(normalize(v_planet_normal), normalize(sun_direction));
	float day = smoothstep(-0.025, 0.14, ndl);
	float diffuse = clamp(ndl * 0.84 + 0.22, 0.0, 1.0);
	vec3 day_color = base * diffuse + vec3(0.04, 0.07, 0.10) * max(ndl, 0.0);
	vec3 night_color = shadow_tint * 0.018;
	ALBEDO = mix(night_color, day_color, day);
	ROUGHNESS = 0.86;
}
