shader_type canvas_item;

uniform float speed : hint_range(0.0, 2.0) = 0.25;
uniform float swirl_strength : hint_range(0.0, 5.0) = 1.5;
uniform float density : hint_range(10.0, 100.0) = 35.0;
uniform float flake_size : hint_range(0.05, 0.5) = 0.18;
uniform int layers : hint_range(1, 5) = 3;
uniform vec4 snow_color : source_color = vec4(1.0, 1.0, 1.0, 0.85);

vec2 hash22(vec2 p) {
	p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)));
	return fract(sin(p) * 43758.5453);
}

void fragment() {
	float total_snow = 0.0;
	
	for (int i = 0; i < layers; i++) {
		float layer_depth = float(i + 1) / float(layers);
		float scale = density * (1.2 - layer_depth * 0.5);
		float t = TIME * speed * (0.6 + layer_depth * 0.6);
		
		// Base downward fall + layered sine waves for swirling motion
		vec2 pixel_uv = floor(UV * vec2(320.0, 180.0)) / vec2(320.0, 180.0);
		vec2 uv = pixel_uv * scale;
		uv.y -= t * 4.0;
		uv.x += sin(t * 1.7 + uv.y * 0.25 + float(i) * 2.0) * swirl_strength;
		uv.y += cos(t * 1.3 + uv.x * 0.25 + float(i)) * (swirl_strength * 0.5);
		
		vec2 grid_id = floor(uv);
		vec2 grid_uv = fract(uv) - 0.5;
		
		// Randomize flake position and individual swirl offset inside each grid cell
		vec2 rand = hash22(grid_id + float(i) * 19.3);
		vec2 offset = (rand - 0.5) * 0.55;
		offset.x += sin(TIME * 2.5 + rand.x * 6.28) * 0.15;
		offset.y += cos(TIME * 2.0 + rand.y * 6.28) * 0.15;
		
		float dist = length(grid_uv - offset);
		float size = flake_size * (0.5 + rand.y * 0.5) * (0.7 + layer_depth * 0.4);
		float flake = step(dist, size * 0.6);
		
		// Fade distant layers slightly for depth
		total_snow += flake * (0.4 + layer_depth * 0.6);
	}
	
	COLOR = vec4(snow_color.rgb, clamp(total_snow, 0.0, 1.0) * snow_color.a);
}
