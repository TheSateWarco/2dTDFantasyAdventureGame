
shader_type canvas_item;
// Set every frame by torch_flicker.gd (0.0 = dim, 1.0 = bright).
uniform float flicker : hint_range(0.0, 1.0) = 0.5;
// How far the flame tip sways, as a fraction of the sprite's width.
uniform float sway_amount : hint_range(0.0, 0.2) = 0.04;
// How fast the flame sways back and forth.
uniform float sway_speed : hint_range(0.0, 20.0) = 6.0;
// How much brighter the flame gets at full flicker.
uniform float glow_boost : hint_range(0.0, 1.0) = 0.35;
void fragment() {
// UV.y is 0.0 at the top of the sprite and 1.0 at the bottom,
// so (1.0 - UV.y) makes the tip sway the most and the base not at all.
vec2 uv = UV;
uv.x += sin(TIME * sway_speed + UV.y * 4.0) * sway_amount * (1.0 - UV.y);
vec4 flame = texture(TEXTURE, uv);
// Brighten the flame's color as the flicker value rises.
flame.rgb *= 1.0 + glow_boost * flicker;
COLOR = flame;
}