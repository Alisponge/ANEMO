shader_type canvas_item;

uniform vec2 pixel_grid = vec2(192.0, 128.0);

uniform vec2 wind_velocity = vec2(0.05, 0.02);

void fragment() {
    vec2 snapped_uv = round(UV * pixel_grid) / pixel_grid;

    vec2 animated_uv = snapped_uv + (TIME * wind_velocity);

    float storm_intensity = texture(TEXTURE, animated_uv).r;

    vec4 final_color = vec4(0.0);

    if (storm_intensity > 0.7) {
        final_color = vec4(0.8, 0.1, 0.2, 0.8);
    } else if (storm_intensity > 0.5) {
        final_color = vec4(0.9, 0.8, 0.1, 0.7);
    } else if (storm_intensity > 0.35) {
        final_color = vec4(0.2, 0.5, 0.9, 0.5);
    }

    COLOR = final_color;
}