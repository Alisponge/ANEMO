shader_type canvas_item;

uniform vec2 tornado_uv; 
uniform sampler2D noise_tex : repeat_enable;
uniform float time_offset; 
uniform float aspect_ratio = 1.0; 

void fragment() {
    vec2 uv = UV;
    uv.x *= aspect_ratio;
    vec2 center = tornado_uv;
    center.x *= aspect_ratio;

    vec2 dir = uv - center;
    float dist = length(dir);

    float swirl_strength = 2.5;
    float angle = swirl_strength * exp(-dist * 3.5);
    float s = sin(angle);
    float c = cos(angle);
    mat2 rot = mat2(vec2(c, -s), vec2(s, c));
    vec2 swirled_dir = rot * dir;

    vec2 noise_coords = swirled_dir + vec2(time_offset * 0.05);
    float noise_val = texture(noise_tex, noise_coords).r;

    float base_shape = 1.0 - (dist * 2.8);
    float density = base_shape + (noise_val * 0.45);

    vec4 color = vec4(0.04, 0.07, 0.05, 1.0); 

    if (dist < 0.045) { 
        color = vec4(0.0, 0.0, 0.0, 1.0);       // Funnel / Absolute Core (Black)
    } else if (dist < 0.08 || density > 0.62) {
        color = vec4(0.45, 0.02, 0.02, 1.0);    // Core Wall / Debris (Dark Crimson)
    } else if (density > 0.45) {
        color = vec4(0.95, 0.15, 0.05, 1.0);    // Heavy Core (Red)
    } else if (density > 0.28) {
        color = vec4(0.98, 0.82, 0.08, 1.0);    // Intense Rain (Yellow)
    } else if (density > 0.08) {
        color = vec4(0.13, 0.75, 0.25, 1.0);    // Moderate Rain (Bright Green)
    } else if (noise_val > 0.45) {
        color = vec4(0.08, 0.35, 0.15, 0.85);   // Ambient Scattered Rain (Dark Green)
    }

    COLOR = color;
}