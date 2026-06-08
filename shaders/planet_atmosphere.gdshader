shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_front;

uniform vec3 sun_direction = vec3(-0.48, 0.22, 0.85);
uniform vec3 haze_color : source_color = vec3(0.10, 0.68, 1.00);
uniform vec3 rim_color : source_color = vec3(0.48, 0.83, 1.00);
uniform float opacity = 0.42;

varying vec3 v_normal;

void vertex() {
	v_normal = normalize(VERTEX);
}

void fragment() {
	float sun_side = smoothstep(-0.18, 0.35, dot(normalize(v_normal), normalize(sun_direction)));
	float fresnel = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 3.2);
	float horizon = pow(fresnel, 0.72);
	vec3 glow = mix(haze_color, rim_color, fresnel) * (0.20 + sun_side * 1.45);
	ALBEDO = glow;
	ALPHA = clamp((horizon * opacity + fresnel * 0.18) * (0.12 + sun_side), 0.0, 0.82);
}
