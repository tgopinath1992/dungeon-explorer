shader_type canvas_item;
// Darkness with one round of lantern light in it.
uniform vec2 size = vec2(720.0, 700.0);
uniform vec2 at = vec2(200.0, 500.0);
uniform float reach = 420.0;
uniform float dark = 0.86;
uniform float flicker = 1.0;
uniform vec3 glow : source_color = vec3(1.0, 0.72, 0.35);

void fragment() {
	vec2 p = UV * size - at;
	float wave = 1.0 + flicker * (0.018 * sin(TIME * 9.0) + 0.012 * sin(TIME * 23.0 + 1.7));
	float d = length(p * vec2(1.0, 1.15)) / (reach * wave);
	float shade = smoothstep(0.25, 1.15, d) * dark;
	float warm = (1.0 - smoothstep(0.0, 0.9, d)) * 0.17;
	COLOR = vec4(mix(glow, vec3(0.02, 0.025, 0.07), clamp(shade * 1.6, 0.0, 1.0)), max(shade, warm));
}
