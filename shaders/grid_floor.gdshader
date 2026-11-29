shader_type spatial;
// Pavimento a griglia in coordinate mondo: aiuta a percepire velocità e distanze.

uniform vec3 base_color : source_color = vec3(0.075, 0.065, 0.08);
uniform vec3 line_color : source_color = vec3(0.32, 0.1, 0.13);
uniform vec3 major_line_color : source_color = vec3(0.55, 0.14, 0.18);
uniform float cell_size = 1.0;
uniform int major_every = 5;
uniform float line_width = 0.025;

varying vec3 world_pos;

float grid_line(vec2 p, float cell, float width) {
	vec2 g = abs(fract(p / cell - 0.5) - 0.5) * cell;
	float d = min(g.x, g.y);
	float aa = fwidth(d) * 1.5;
	return 1.0 - smoothstep(width, width + aa, d);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float minor = grid_line(world_pos.xz, cell_size, line_width);
	float major = grid_line(world_pos.xz, cell_size * float(major_every), line_width * 1.6);
	vec3 col = mix(base_color, line_color, minor);
	col = mix(col, major_line_color, major);
	ALBEDO = col;
	ROUGHNESS = 0.85;
	METALLIC = 0.0;
}
