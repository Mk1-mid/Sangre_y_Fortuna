shader_type canvas_item;

void fragment() {
	vec2 p = floor(FRAGCOORD.xy);
	float grain = fract(52.982 * fract(dot(p, vec2(0.06711, 0.00584))));
	COLOR = vec4(vec3(step(0.5, grain)), abs(grain - 0.5) * 0.105);
}
