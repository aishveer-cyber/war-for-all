extends CharacterBody3D

signal died
signal hp_changed(hp)
signal ammo_changed(ammo, reserve)

const SPEED := 6.0
const MAG := 30

var hp := 100
var ammo := MAG
var reserve := 90
var dead := false
var reloading := false
var cooldown := 0.0
var cam: Camera3D
var move_input := Vector2.ZERO   # x = right, y = back (negative = forward)
var look_delta := Vector2.ZERO
var fire_held := false

func _ready():
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.4
	cap.height = 1.8
	col.shape = cap
	col.position.y = 0.9
	add_child(col)
	cam = Camera3D.new()
	cam.position.y = 1.6
	cam.fov = 75.0
	add_child(cam)

func _physics_process(delta):
	if dead:
		return
	rotate_y(-look_delta.x * 0.004)
	cam.rotation.x = clampf(cam.rotation.x - look_delta.y * 0.004, -1.4, 1.4)
	look_delta = Vector2.ZERO

	var inp := move_input
	if Input.is_key_pressed(KEY_W): inp.y -= 1.0
	if Input.is_key_pressed(KEY_S): inp.y += 1.0
	if Input.is_key_pressed(KEY_A): inp.x -= 1.0
	if Input.is_key_pressed(KEY_D): inp.x += 1.0
	inp = inp.limit_length(1.0)
	var dir: Vector3 = transform.basis * Vector3(inp.x, 0, inp.y)
	velocity.x = dir.x * SPEED
	velocity.z = dir.z * SPEED
	if not is_on_floor():
		velocity.y -= 20.0 * delta
	elif Input.is_key_pressed(KEY_SPACE):
		velocity.y = 7.0
	else:
		velocity.y = 0.0
	move_and_slide()

	cooldown -= delta
	if fire_held and cooldown <= 0.0 and not reloading:
		_shoot()

func _shoot():
	if ammo <= 0:
		reload()
		return
	ammo -= 1
	ammo_changed.emit(ammo, reserve)
	cooldown = 0.11
	var from := cam.global_position
	var b := cam.global_transform.basis
	var dir: Vector3 = (-b.z + b.x * randf_range(-0.012, 0.012) + b.y * randf_range(-0.012, 0.012)).normalized()
	var q := PhysicsRayQueryParameters3D.create(from, from + dir * 100.0)
	q.exclude = [get_rid()]
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	if r:
		var c = r.collider
		if c.has_method("take_damage"):
			c.take_damage(25.0)
		elif c is RigidBody3D:
			c.apply_impulse(dir * 6.0, r.position - c.global_position)
		_spark(r.position)
	cam.rotation.x = minf(cam.rotation.x + 0.012, 1.4)

func _spark(pos: Vector3):
	var s := MeshInstance3D.new()
	var m := SphereMesh.new()
	m.radius = 0.06
	m.height = 0.12
	s.mesh = m
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1, 0.8, 0.3)
	mat.emission_enabled = true
	mat.emission = Color(1, 0.7, 0.2)
	s.material_override = mat
	get_parent().add_child(s)
	s.global_position = pos
	get_tree().create_timer(0.12).timeout.connect(s.queue_free)

func reload():
	if reloading or dead or ammo == MAG or reserve <= 0:
		return
	reloading = true
	await get_tree().create_timer(1.4).timeout
	if dead:
		return
	var take := mini(MAG - ammo, reserve)
	ammo += take
	reserve -= take
	reloading = false
	ammo_changed.emit(ammo, reserve)

func add_ammo(n: int):
	reserve += n
	ammo_changed.emit(ammo, reserve)

func take_damage(d: float):
	if dead:
		return
	hp -= int(d)
	hp_changed.emit(maxi(hp, 0))
	if hp <= 0:
		dead = true
		died.emit()
