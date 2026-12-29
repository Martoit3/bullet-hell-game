shader_type canvas_item;

uniform float pitch : hint_range(-1.0, 1.0) = 0.0;
uniform float max_angle = 30.0;
uniform float camera_distance = 1.5;

void vertex() {
	VERTEX *= 1.5; // extra room so the near end doesn't get cut off
}

void fragment() {
	float a = -pitch * radians(max_angle);
	float d = camera_distance;
	vec2 p = (UV - 0.5) * 1.5;
	float v = p.y * d / (d * cos(a) - p.y * sin(a));
	float u = p.x * (d + v * sin(a)) / d;
	vec2 uv = vec2(u, v) + 0.5;
	COLOR = texture(TEXTURE, uv);
	if (any(lessThan(uv, vec2(0.0))) || any(greaterThan(uv, vec2(1.0)))) {
		COLOR.a = 0.0;
	}
}
