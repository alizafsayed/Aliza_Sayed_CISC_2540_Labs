shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back;

uniform vec4 core_color : source_color = vec4(0.35, 0.06, 0.0, 0.18);
uniform vec4 rim_color : source_color = vec4(1.0, 0.35, 0.05, 0.85);
uniform float rim_power : hint_range(0.5, 6.0) = 2.4;

void fragment() {
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), rim_power);
	vec4 final_color = mix(core_color, rim_color, fresnel);
	ALBEDO = final_color.rgb;
	ALPHA = final_color.a;
}