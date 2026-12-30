shader_type canvas_item;

uniform vec4 tono : source_color;
uniform float pulso;

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	vec2 dx = vec2(TEXTURE_PIXEL_SIZE.x, 0.0);
	vec2 dy = vec2(0.0, TEXTURE_PIXEL_SIZE.y);
	float borde = max(max(texture(TEXTURE, UV + dx).a, texture(TEXTURE, UV - dx).a),
		max(texture(TEXTURE, UV + dy).a, texture(TEXTURE, UV - dy).a));
	vec3 luz = mix(base.rgb, tono.rgb, 0.08 + pulso * 0.17);
	COLOR = vec4(mix(tono.rgb, luz, base.a), max(base.a, borde * (0.65 + pulso * 0.35)));
}
