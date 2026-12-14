extends CanvasLayer

var player
var main
var canvas: Control
var hp_label: Label
var ammo_label: Label
var score_label: Label
var over_label: Label
var move_touch := -1
var look_touch := -1
var fire_touch := -1
var move_origin := Vector2.ZERO
var move_pos := Vector2.ZERO
var dead := false

func _size() -> Vector2:
	return get_viewport().get_visible_rect().size

func _fire_c() -> Vector2:
	return _size() - Vector2(120, 130)

func _reload_c() -> Vector2:
	return _size() - Vector2(270, 90)

func _label(pos: Vector2) -> Label:
	var l := Label.new()
	l.position = pos
	l.add_theme_font_size_override("font_size", 30)
	canvas.add_child(l)
	return l

func setup(p, m):
	player = p
	main = m
	canvas = Control.new()
	canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(canvas)
	canvas.draw.connect(_draw_ui)
	hp_label = _label(Vector2(30, 20))
	score_label = _label(Vector2(30, 60))
	ammo_label = _label(Vector2(_size().x - 260, 20))
	over_label = _label(Vector2(_size().x / 2 - 150, _size().y / 2 - 90))
	over_label.add_theme_font_size_override("font_size", 44)
	over_label.visible = false
	player.hp_changed.connect(_on_hp)
	player.ammo_changed.connect(_on_ammo)
	player.died.connect(_on_died)
	_on_hp(player.hp)
	_on_ammo(player.ammo, player.reserve)
	set_score(0)

func _on_hp(v):
	hp_label.text = "HP: %d" % v

func _on_ammo(a, r):
	ammo_label.text = "Ammo: %d / %d" % [a, r]

func set_score(s):
	score_label.text = "Kills: %d" % s

func _on_died():
	dead = true
	over_label.text = "GAME OVER\nKills: %d\nTap to restart" % main.score
	over_label.visible = true
	player.fire_held = false

func _input(event):
	if dead:
		if event is InputEventScreenTouch and event.pressed:
			get_tree().reload_current_scene()
		return
	if event is InputEventScreenTouch:
		var p: Vector2 = event.position
		if event.pressed:
			if p.distance_to(_fire_c()) < 80.0:
				fire_touch = event.index
				player.fire_held = true
			elif p.distance_to(_reload_c()) < 55.0:
				player.reload()
			elif p.x < _size().x * 0.4 and move_touch == -1:
				move_touch = event.index
				move_origin = p
				move_pos = p
			elif look_touch == -1:
				look_touch = event.index
		else:
			if event.index == move_touch:
				move_touch = -1
				player.move_input = Vector2.ZERO
			elif event.index == look_touch:
				look_touch = -1
			elif event.index == fire_touch:
				fire_touch = -1
				player.fire_held = false
	elif event is InputEventScreenDrag:
		if event.index == move_touch:
			move_pos = event.position
			player.move_input = ((move_pos - move_origin) / 80.0).limit_length(1.0)
		elif event.index == look_touch:
			player.look_delta += event.relative
	canvas.queue_redraw()

func _draw_ui():
	var s := _size()
	var c := s / 2.0
	canvas.draw_line(c + Vector2(-12, 0), c + Vector2(-4, 0), Color.WHITE, 2)
	canvas.draw_line(c + Vector2(4, 0), c + Vector2(12, 0), Color.WHITE, 2)
	canvas.draw_line(c + Vector2(0, -12), c + Vector2(0, -4), Color.WHITE, 2)
	canvas.draw_line(c + Vector2(0, 4), c + Vector2(0, 12), Color.WHITE, 2)
	canvas.draw_circle(_fire_c(), 70.0, Color(1, 0.2, 0.2, 0.35))
	canvas.draw_circle(_reload_c(), 45.0, Color(1, 1, 1, 0.25))
	if move_touch != -1:
		canvas.draw_circle(move_origin, 70.0, Color(1, 1, 1, 0.15))
		canvas.draw_circle(move_origin + (move_pos - move_origin).limit_length(70.0), 30.0, Color(1, 1, 1, 0.4))
