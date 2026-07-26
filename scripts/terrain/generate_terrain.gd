@tool # Defines the script as a "tool" script, where it can be ran outside of the debug window
extends MeshInstance3D # This script will be attached to a MeshInstance3D (the terrain)

@export var map_size: int = 64
@export var spacing: float = 1.0 # Distance between the verticies
@export var height_scale: float = 12.0 # Maximum height of the tallest points
@export var noise: FastNoiseLite = FastNoiseLite.new() # Randomness for the terrain

@export var generate: bool:
	set(value):
		generate_terrain()

func generate_terrain() -> void:
	# Initialise SurfaceTool
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	
	# Randomise the noise every generation
	noise.seed = randi()
	
	# Generate the verticies and UV coordinates
	for z in range(map_size + 1):
		for x in range(map_size + 1):
			var vx = x * spacing
			var vz = z * spacing
			
			var vy = noise.get_noise_2d(vx, vz) * height_scale
			
			var u = float(x) / map_size
			var v = float(z) / map_size
			st.set_uv(Vector2(u, v))
			
			st.add_vertex(Vector3(vx, vy, vz))
	
	# Create the triangles
	for z in range(map_size):
		for x in range(map_size):
			var tl = z * (map_size + 1) + x
			var tr = tl + 1
			var bl = (z + 1) * (map_size + 1) + x
			var br = bl + 1
			
			st.add_index(tl)
			st.add_index(tr)
			st.add_index(bl)
			
			st.add_index(tr)
			st.add_index(br)
			st.add_index(bl)
	
	# Generate normals and tangents for the lighting
	st.generate_normals()
	st.generate_tangents()
	
	# Commit the generated mesh into the MeshInstance3D
	mesh = st.commit()
