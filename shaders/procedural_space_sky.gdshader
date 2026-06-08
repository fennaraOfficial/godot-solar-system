shader_type sky;

uniform vec3 sun_direction = vec3(-0.48, 0.22, 0.85);
uniform vec3 zenith_color : source_color = vec3(0.0006, 0.0012, 0.0045);
uniform vec3 horizon_color : source_color = vec3(0.0025, 0.0060, 0.0140);
uniform vec3 star_color : source_color = vec3(0.72, 0.88, 1.00);
uniform float star_intensity = 1.35;

const int STAR_COUNT = 180;

float hash11(float n) {
	return fract(sin(n * 127.13 + 17.91) * 43758.5453123);
}

vec3 random_star_direction(float index) {
	float z = hash11(index * 5.173 + 13.19) * 2.0 - 1.0;
	float angle = hash11(index * 11.47 + 91.73) * 6.28318530718;
	float radius = sqrt(max(0.0, 1.0 - z * z));
	return normalize(vec3(cos(angle) * radius, z, sin(angle) * radius));
}

float angular_star(vec3 dir, vec3 star_dir, float size, float brightness) {
	float alignment = dot(dir, star_dir);
	float star = smoothstep(1.0 - size, 1.0, alignment);
	return star * star * brightness;
}

float star_field(vec3 dir) {
	float stars = 0.0;
	for (int i = 0; i < STAR_COUNT; i++) {
		float fi = float(i);
		vec3 sdir = random_star_direction(fi);
		float brightness = 0.28 + hash11(fi * 3.71 + 41.0) * 0.92;
		float size = mix(0.0000012, 0.0000048, hash11(fi * 7.13 + 83.0));
		stars += angular_star(dir, sdir, size, brightness);
	}
	return min(stars, 1.45);
}

void sky() {
	vec3 dir = normalize(EYEDIR);
	float vertical = abs(dir.y);
	vec3 space = mix(horizon_color, zenith_color, smoothstep(0.0, 0.85, vertical));

	float stars = star_field(dir);
	float sun_fade = smoothstep(0.04, 0.28, 1.0 - max(dot(dir, normalize(sun_direction)), 0.0));
	stars *= sun_fade;

	float sun_glow = pow(max(dot(dir, normalize(sun_direction)), 0.0), 260.0) * 2.0;
	COLOR = space + star_color * stars * star_intensity + vec3(1.0, 0.88, 0.62) * sun_glow;
}
