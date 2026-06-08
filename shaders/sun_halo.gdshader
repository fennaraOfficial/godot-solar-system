shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;

uniform vec3 glow_color : source_color = vec3(1.0, 0.86, 0.50);
uniform vec3 hot_core_color : source_color = vec3(1.0, 0.96, 0.78);
uniform float glow_strength = 1.65;
uniform float rim_power = 2.15;
uniform float core_fill = 0.18;
uniform float pulse_strength = 0.055;
uniform float pulse_speed = 0.45;

float hash(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.17);
	return fract(p.x * p.y);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

void fragment() {
	float facing = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float rim = pow(1.0 - facing, rim_power);
	float soft_disc = pow(1.0 - facing * 0.62, 3.0) * core_fill;
	float corona_noise = value_noise(UV * 12.0 + vec2(TIME * 0.05, TIME * 0.03));
	float pulse = 1.0 + sin(TIME * pulse_speed + corona_noise * 6.2831) * pulse_strength;
	float alpha = clamp((rim * 0.72 + soft_disc) * glow_strength * pulse, 0.0, 0.86);
	vec3 color = mix(glow_color, hot_core_color, clamp(soft_disc * 2.5 + rim * 0.25, 0.0, 1.0));
	ALBEDO = color;
	EMISSION = color * (2.25 + rim * 2.0);
	ALPHA = alpha;
}
