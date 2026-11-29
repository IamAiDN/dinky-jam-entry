shader_type canvas_item;

uniform vec4 wind_color : source_color = vec4(0.85, 0.96, 1.0, 0.75);
uniform float speed : hint_range(0.5, 10.0) = 4.0;
uniform float line_count : hint_range(2.0, 12.0) = 5.0;
uniform float line_length : hint_range(0.1, 0.9) = 0.45;
uniform float line_thickness : hint_range(0.05, 0.5) = 0.18;

varying vec2 local_pos;

void vertex() {
	local_pos = VERTEX;
}

void fragment() {
	// Distance along cone (0 at player mouth, ~100 at far end)
	float dist = max(local_pos.x, 1.0);
	
	// Funnel angle: squeezes lines inward toward the mouth
	float funnel = local_pos.y / (dist * 0.45);
	
	// Split cone into evenly spaced wind tracks
	float track_id = floor(funnel * line_count);
	float track_center = fract(funnel * line_count) - 0.5;
	
	// Random offset per track so lines don't move in a flat wall
	float offset = fract(sin(track_id * 12.9898) * 43758.5453);
	
	// Scroll inward toward the player (decreasing x)
	float scroll = fract((dist * 0.018) + (TIME * speed * 0.35) + offset);
	
	// Shape each streak so it tapers cleanly
	float along = smoothstep(0.0, 0.15, scroll) * smoothstep(line_length, line_length - 0.15, scroll);
	float width = smoothstep(line_thickness, 0.0, abs(track_center));
	
	// Fade out right at the mouth and far edge
	float edge_fade = smoothstep(4.0, 16.0, local_pos.x);
	
	float alpha = along * width * edge_fade;
	COLOR = vec4(wind_color.rgb, wind_color.a * alpha);
}
