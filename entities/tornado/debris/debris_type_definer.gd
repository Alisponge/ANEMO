extends Resource
class_name DebrisType

@export var name: String = "Unnamed Debris"
@export var mass: int = 10
@export var debris_class: String # h = heavy, l = light
@export var chance: float = 0.0 #
@export var scene: PackedScene
@export_range(0.5, 1.5) var area_mult: float = 1.0
