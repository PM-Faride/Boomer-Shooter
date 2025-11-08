shader_type canvas_item;

uniform float filled_percent : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	//above filled percent will be transparent which seems no color
	COLOR.a *= step(1.0 - filled_percent, UV.y * 1.18 - 0.1 );

}
