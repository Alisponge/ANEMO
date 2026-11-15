extends StaticBody3D

var is_uprooted: bool = false

func detach_from_terrain() -> void:
	if is_uprooted:
		return
		
	is_uprooted = true
	
	# stuff here later
