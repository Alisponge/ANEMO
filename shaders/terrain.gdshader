shader_type spatial;

uniform sampler2DArray terrain_textures : source_color, filter_nearest, repeat_enable;

varying float my_texture_id;

void vertex() {
    my_texture_id = CUSTOM0.r;
}

void fragment() {
    vec4 tex_color = texture(terrain_textures, vec3(UV.x, UV.y, my_texture_id));

    ALBEDO = tex_color.rgb * COLOR.rgb;
}