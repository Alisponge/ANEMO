shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

uniform float color_depth : hint_range(1.0, 256.0) = 32.0;
uniform float dither_strength : hint_range(0.0, 1.0) = 0.5;

void fragment() {
    vec4 original_color = texture(screen_texture, SCREEN_UV);

    int x = int(FRAGCOORD.x) % 4;
    int y = int(FRAGCOORD.y) % 4;
    
    float dither_matrix[16] = float[16](
        0.0625, 0.5625, 0.1875, 0.6875,
        0.8125, 0.3125, 0.9375, 0.4375,
        0.2500, 0.7500, 0.1250, 0.6250,
        1.0000, 0.5000, 0.8750, 0.3750
    );
    
    int index = x + y * 4;
    float dither_value = dither_matrix[index] - 0.5; 
    
    vec3 dithered_color = original_color.rgb + (dither_value * dither_strength);
    
    dithered_color = round(dithered_color * color_depth) / color_depth;
    
    COLOR = vec4(dithered_color, original_color.a);
}