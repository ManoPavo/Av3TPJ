extends StaticBody3D

var health = 100
@onready var bloco_instanciate = $bloco

func _ready():
	
	if bloco_instanciate.get_active_material(0) == null:
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color.RED
		bloco_instanciate.set_surface_override_material(0, mat)

func dano(amount):
	health -= amount
	var mat = bloco_instanciate.get_active_material(0)
	if mat:
		var tween = create_tween()
		tween.tween_property(mat, "albedo_color", Color.WHITE, 0.05)
		tween.tween_property(mat, "albedo_color", Color.RED, 0.05)
	
	if health <= 0:
		queue_free()
