// Flat shapes for ShapeBatch (roadmap 7.2): one draw call for many circles, squares, diamonds
// and rings. INSTANCE_CUSTOM.x = shape (0 circle, 1 square, 2 diamond, 3 star), .y = ring width
// (0 = filled, else fraction of the radius). Edges are anti-aliased with fwidth.
shader_type canvas_item;

const float STAR_INNER = 0.45;

varying float v_shape;
varying float v_ring;

void vertex() {
	v_shape = INSTANCE_CUSTOM.x;
	v_ring = INSTANCE_CUSTOM.y;
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float d;
	if (v_shape < 0.5) {
		d = length(p);
	} else if (v_shape < 1.5) {
		d = max(abs(p.x), abs(p.y));
	} else if (v_shape < 2.5) {
		d = abs(p.x) + abs(p.y);
	} else {
		// Five-point star, one point up: the edge radius swings between STAR_INNER and 1.
		float a = atan(p.y, p.x) + PI * 0.5;
		float k = mix(STAR_INNER, 1.0, pow(abs(cos(2.5 * a)), 3.0));
		d = length(p) / k;
	}
	float aa = max(fwidth(d), 0.0001);
	float a = 1.0 - smoothstep(1.0 - aa, 1.0, d);
	if (v_ring > 0.0) {
		a *= smoothstep(1.0 - v_ring - aa, 1.0 - v_ring, d);
	}
	COLOR = vec4(COLOR.rgb, COLOR.a * a);
}
