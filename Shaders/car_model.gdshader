shader_type canvas_item;

uniform vec4 global_tint : source_color = vec4(0.8, 0.3, 0.9, 1.0);

void fragment() {
    vec4 tex = texture(TEXTURE, UV);
    tex.rgb *= global_tint.rgb;
    COLOR = tex;
}