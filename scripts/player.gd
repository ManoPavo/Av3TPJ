extends CharacterBody3D

const SPEED = 5.0
const SPRINT_SPEED = 8.0
const JUMP_VELOCITY = 4.5
const MOUSE_SENSITIVITY = 0.001

@onready var camera = $camera
@onready var raycast = $camera/RayCast3D

var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	setup_crosshair()

func setup_crosshair():
	
	var canvas = CanvasLayer.new()
	add_child(canvas)
	
	var center = Control.new()
	center.set_anchors_preset(Control.PRESET_CENTER)
	canvas.add_child(center)
	
	var h_line = ColorRect.new()
	h_line.custom_minimum_size = Vector2(20, 2)
	h_line.position = Vector2(-10, -1)
	h_line.color = Color.GREEN
	center.add_child(h_line)
	var v_line = ColorRect.new()
	v_line.custom_minimum_size = Vector2(2, 20)
	v_line.position = Vector2(-1, -10)
	v_line.color = Color.GREEN
	center.add_child(v_line)

func _input(event):
	if event is InputEventMouseMotion:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		$camera.rotation.y += -event.relative.x * MOUSE_SENSITIVITY
		$camera.rotation.x += -event.relative.y * MOUSE_SENSITIVITY
		$camera.rotation.x = clamp($camera.rotation.x, deg_to_rad(-30), deg_to_rad(60))
		print(event)
func _physics_process(delta: float) -> void:
	var direcao = Input.get_vector("esquerda", "direita", "cima", "baixo") * SPEED
	velocity = Vector3(direcao.x, velocity.y, direcao.y).rotated(Vector3.UP, $camera.rotation.y)
	move_and_slide()
	if Input.is_action_just_pressed("click"):
		shoot()
	
func shoot():
	if raycast.is_colliding():
		var collider = raycast.get_collider()
		var point = raycast.get_collision_point()
		var normal = raycast.get_collision_normal()
		
		if collider.has_method("dano"):
			collider.dano(25)
		else:
			spawn_decal(point, normal)
			spawn_impact(point, normal)

func spawn_decal(pos, normal):
	var decal = Decal.new()
	
	var texture = GradientTexture2D.new()
	var gradient = Gradient.new()
	
	gradient.add_point(0.0, Color(0, 0, 0, 0))   # centro vazio
	gradient.add_point(0.5, Color(0, 0, 0, 0.8)) # anel
	gradient.add_point(1.0, Color(0, 0, 0, 0))   # borda some
	
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.width = 256
	texture.height = 256
	
	decal.texture_albedo = texture
	decal.size = Vector3(0.7, 0.7, 0.7)
	
	get_tree().root.add_child(decal)
	decal.global_position = pos
	
	if normal.is_equal_approx(Vector3.UP):
		decal.rotation_degrees = Vector3(-90, 0, 0)
	elif normal.is_equal_approx(Vector3.DOWN):
		decal.rotation_degrees = Vector3(90, 0, 0)
	else:
		decal.look_at(pos + normal, Vector3.UP)
	for i in range(6):
		var crack = MeshInstance3D.new()
		
		var mesh = CylinderMesh.new()
		mesh.top_radius = 0.005
		mesh.bottom_radius = 0.005
		mesh.height = randf_range(0.2, 0.5)
		
		crack.mesh = mesh
		
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(0, 0, 0)
		crack.material_override = mat
		
		get_tree().root.add_child(crack)
		crack.global_position = pos
		crack.rotate(Vector3.UP, randf() * TAU)
		crack.rotate(Vector3.RIGHT, deg_to_rad(90))
		
		crack.global_translate(Vector3(
			randf_range(-0.1, 0.1),
			0,
			randf_range(-0.1, 0.1)
		))
	
	get_tree().create_timer(10.0).timeout.connect(decal.queue_free)

func spawn_impact(pos, normal):
	
	var particles = GPUParticles3D.new()
	var material = ParticleProcessMaterial.new()
	material.direction = normal
	material.spread = 45.0
	material.initial_velocity_min = 2.0
	material.initial_velocity_max = 5.0
	material.gravity = Vector3(0, -9.8, 0)
	
	var mesh = SphereMesh.new()
	mesh.radius = 0.02
	mesh.height = 0.04
	
	particles.process_material = material
	particles.draw_pass_1 = mesh
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.amount = 8
	
	get_tree().root.add_child(particles)
	particles.global_position = pos
	particles.emitting = true
	
	get_tree().create_timer(1.0).timeout.connect(particles.queue_free)
