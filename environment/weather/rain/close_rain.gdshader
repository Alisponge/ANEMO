shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix;

uniform vec4 rain_color : source_color = vec4(0.7, 0.8, 0.95, 0.5);

void vertex() {
	// MODEL_MATRIX[1].xyz is already aligned to velocity via Align Y.
	vec3 up = normalize(MODEL_MATRIX[1].xyz);
	
	// Direction from particle center to the camera
	vec3 to_cam = normalize(CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz);
	
	// Construct right and forward axes locked around the velocity vector
	vec3 right = normalize(cross(up, to_cam));
	vec3 forward = cross(right, up);
	
	// Preserve the particle's original scale
	float sx = length(MODEL_MATRIX[0].xyz);
	float sy = length(MODEL_MATRIX[1].xyz);
	float sz = length(MODEL_MATRIX[2].xyz);
	
	mat4 billboard_mat = mat4(
		vec4(right * sx, 0.0),
		vec4(up * sy, 0.0),
		vec4(forward * sz, 0.0),
		MODEL_MATRIX[3]
	);
	
	MODELVIEW_MATRIX = VIEW_MATRIX * billboard_mat;
}

void fragment() {
	// Optional soft vertical fade so streak ends aren't harsh rectangles
	float edge_fade = sin(UV.y * 3.14159) * sin(UV.x * 3.14159);
	ALBEDO = rain_color.rgb * COLOR.rgb;
	ALPHA = rain_color.a * COLOR.a * edge_fade;
}
