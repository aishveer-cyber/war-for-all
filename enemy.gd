extends CharacterBody3D

const SPEED := 3.5

var hp := 50.0
var target
var main
var shoot_cd := 1.5

func _ready():
	add_to_group("enemies")
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.4
	cap.height = 1.8
	col.shape = cap
	col.position.y = 0.9
	add_child(col)
	var body := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.4
	cm.height = 1.8
	body.mesh = cm
	body.position.y = 0.9
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.7, 0.15, 0.12)
	body.material_override = mat
	add_child(body)

func take_damage(d: float):
	hp -= d
	if hp <= 0.0:
		if main:
			main.add_score()
		queue_free()

func _physics_process(delta):
	if target == null or not is_instance_valid(target) or target.dead:
		return
	var to: Vector3 = target.global_position - global_position
	to.y = 0.0
	var dist := to.length()
	if dist > 0.5:
		look_at(Vector3(target.global_position.x, global_position.y, target.global_position.z), Vector3.UP)
	if dist > 10.0:
		var d := to.normalized()
		velocity.x = d.x * SPEED
		velocity.z = d.z * SPEED
	else:
		velocity.x = 0.0
		velocity.z = 0.0
	if not is_on_floor():
		velocity.y -= 20.0 * delta
	else:
		velocity.y = 0.0
	move_and_slide()

	shoot_cd -= delta
	if dist < 25.0 and shoot_cd <= 0.0:
		shoot_cd = randf_range(0.8, 1.6)
		var from := global_position + Vector3(0, 1.5, 0)
		var q := PhysicsRayQueryParameters3D.create(from, target.cam.global_position)
		q.exclude = [get_rid()]
		var r := get_world_3d().direct_space_state.intersect_ray(q)
		if r and r.collider == target and randf() < 0.5:
			target.take_damage(8.0)
