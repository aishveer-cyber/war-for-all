extends Node3D

var player
var hud
var score := 0
var spawn_timer := 1.0
var alive_limit := 4

func _ready():
	randomize()
	_build_world()
	player = preload("res://player.gd").new()
	player.position = Vector3(0, 1, 0)
	add_child(player)
	hud = preload("res://hud.gd").new()
	add_child(hud)
	hud.setup(player, self)

func _build_world():
	var env := Environment.new()
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	sun.shadow_enabled = true
	add_child(sun)

	_box(Vector3(0, -0.5, 0), Vector3(80, 1, 80), Color(0.32, 0.34, 0.3))
	# boundary walls
	_box(Vector3(0, 3, -40), Vector3(80, 6, 1), Color(0.5, 0.5, 0.5))
	_box(Vector3(0, 3, 40), Vector3(80, 6, 1), Color(0.5, 0.5, 0.5))
	_box(Vector3(-40, 3, 0), Vector3(1, 6, 80), Color(0.5, 0.5, 0.5))
	_box(Vector3(40, 3, 0), Vector3(1, 6, 80), Color(0.5, 0.5, 0.5))
	# cover
	_box(Vector3(10, 1.5, -10), Vector3(6, 3, 1.5), Color(0.45, 0.4, 0.35))
	_box(Vector3(-12, 1.5, -14), Vector3(1.5, 3, 8), Color(0.45, 0.4, 0.35))
	_box(Vector3(-8, 1.5, 12), Vector3(7, 3, 1.5), Color(0.45, 0.4, 0.35))
	_box(Vector3(15, 2, 14), Vector3(4, 4, 4), Color(0.4, 0.42, 0.45))
	_box(Vector3(0, 1, -22), Vector3(10, 2, 1.5), Color(0.45, 0.4, 0.35))
	# physics crates (shoot them to push them around)
	for p in [Vector3(4, 0.5, 5), Vector3(5.1, 0.5, 5), Vector3(4.5, 1.5, 5), Vector3(-6, 0.5, -4), Vector3(-6, 1.5, -4), Vector3(20, 0.5, -5), Vector3(21.1, 0.5, -5)]:
		_crate(p)

func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.85
	return m

func _box(pos: Vector3, size: Vector3, color: Color):
	var b := StaticBody3D.new()
	b.position = pos
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = _mat(color)
	b.add_child(mi)
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	b.add_child(cs)
	add_child(b)

func _crate(pos: Vector3):
	var b := RigidBody3D.new()
	b.mass = 8.0
	b.position = pos
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1, 1, 1)
	mi.mesh = bm
	mi.material_override = _mat(Color(0.6, 0.42, 0.2))
	b.add_child(mi)
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(1, 1, 1)
	cs.shape = sh
	b.add_child(cs)
	add_child(b)

func _process(delta):
	spawn_timer -= delta
	if spawn_timer <= 0.0 and get_tree().get_nodes_in_group("enemies").size() < alive_limit:
		spawn_timer = 2.0
		_spawn_enemy()

func _spawn_enemy():
	var e = preload("res://enemy.gd").new()
	e.target = player
	e.main = self
	add_child(e)
	var a := randf() * TAU
	var pos: Vector3 = player.global_position + Vector3(cos(a), 0, sin(a)) * 28.0
	pos.x = clampf(pos.x, -36.0, 36.0)
	pos.z = clampf(pos.z, -36.0, 36.0)
	pos.y = 1.0
	e.global_position = pos

func add_score():
	score += 1
	hud.set_score(score)
	player.add_ammo(10)
	alive_limit = min(4 + int(score / 5.0), 12)
