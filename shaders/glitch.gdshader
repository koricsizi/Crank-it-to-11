shader_type canvas_item;

uniform float intensity : hint_range(0.0, 1.0) = 0.0;
uniform float time_scale : hint_range(0.0, 5.0) = 1.2;
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear_mipmap;

float hash(vec2 p){
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	float t = TIME * time_scale;
	float line = floor(uv.y * 180.0);
	float glitch_line = step(0.985 - intensity * 0.2, hash(vec2(line, floor(t * 18.0))));
	float wobble = (hash(vec2(line, floor(t * 30.0))) - 0.5) * 0.03 * intensity * glitch_line;
	float pulse = sin((uv.y + t * 0.6) * 90.0) * 0.0015 * intensity;

	vec2 uv_r = uv + vec2(0.008 * intensity + wobble + pulse, 0.0);
	vec2 uv_g = uv + vec2(wobble * 0.3, 0.0);
	vec2 uv_b = uv - vec2(0.008 * intensity - wobble + pulse, 0.0);

	float r = texture(screen_texture, uv_r).r;
	float g = texture(screen_texture, uv_g).g;
	float b = texture(screen_texture, uv_b).b;
	vec3 col = vec3(r, g, b);

	float scan = 0.92 + 0.08 * sin(uv.y * 900.0 + t * 40.0);
	float vign = smoothstep(0.95, 0.2, distance(uv, vec2(0.5)));
	float noise = (hash(uv * vec2(900.0, 500.0) + t) - 0.5) * 0.12 * intensity;
	col *= mix(1.0, scan, intensity * 0.7);
	col += noise;
	col = mix(col, vec3(1.0, 0.25, 0.35) * (col.r + col.g + col.b) * 0.55, intensity * 0.08);
	col *= mix(1.0, 0.72 + vign * 0.38, intensity * 0.35);

	COLOR = vec4(col, 1.0);
}
