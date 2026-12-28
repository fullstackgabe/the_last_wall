class_name BossFall
extends Node2D
## Morte do Rei do Gelo (PixelLab, 24 quadros, usuário 28/12: "bem massa antes do aviso de fim"): a espada quebra
## e ele urra com rachaduras de luz (som `boss_die`), ajoelha e explode em gelo; sobra a coroa.
## A vitória só aparece depois de TOTAL s (wave_manager.gd). A câmera chega perto e fica na coroa.

const KNEEL := 1.7      ## começa a ajoelhar
const BOOM := 2.6       ## explode
const AFTER := 0.09     ## s por quadro depois da explosão
const TOTAL := 5.2
const FRAMES := 24
const FOLDER := "res://characters/night_king/death/%s/frame_%03d.png"
## por direção: quadro em que ajoelha e quadro do clarão (de costas usa o desenho de frente)
const MARKS := {"south": [8, 13], "east": [8, 14], "west": [8, 11]}
const ZOOM := 2.6       ## quanto a câmera aproxima
const VIEW := Vector2(1280, 720)
const WORLD := Rect2(0, 0, 1600, 896)
const _SoftFire = preload("res://soft_fire.gd")

static var _cache := {}

var _body: Sprite2D
var _frames: Array = []
var _kneel := 8
var _boom := 13
var _t := 0.0
var _exploded := false

static func frames_for(dir: String) -> Array:
	if not _cache.has(dir):
		var list := []
		for i in FRAMES:
			list.append(load(FOLDER % [dir, i]))
		_cache[dir] = list
	return _cache[dir]

static func warm_up() -> void:
	for dir in MARKS:
		frames_for(dir)

func setup(sprite: Sprite2D, dir: String) -> void:
	if not MARKS.has(dir):
		dir = "south"
	_frames = frames_for(dir)
	_kneel = MARKS[dir][0]
	_boom = MARKS[dir][1]
	z_index = 60   ## por cima de árvores, torres e barras: é a cena
	_body = Sprite2D.new()
	_body.texture = _frames[0]
	_body.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_body.scale = sprite.scale
	_body.position = sprite.position
	add_child(_body)
	_camera()

func _process(delta: float) -> void:
	_t += delta
	_body.texture = _frames[_frame_at(_t)]
	if _t < BOOM:
		## treme cada vez mais até explodir
		_body.offset.x = roundf(sin(_t * 75.0) * lerpf(0.0, 2.0, _t / BOOM))
	elif not _exploded:
		_exploded = true
		_body.offset.x = 0.0
		_explode()

func _frame_at(t: float) -> int:
	if t < KNEEL:
		return int(t / KNEEL * _kneel)
	if t < BOOM:
		return _kneel + int((t - KNEEL) / (BOOM - KNEEL) * (_boom - _kneel))
	return mini(_boom + int((t - BOOM) / AFTER), FRAMES - 1)

func _explode() -> void:
	Sfx.play("fire_explode", -6.0, 0.0)
	Sfx.play("ice_crack", -4.0, 0.0)
	_flash()
	_snow()
	## quem ainda estiver vivo quebra junto com ele
	for e in get_tree().get_nodes_in_group("enemies"):
		e.take_damage(INF, false, 1.0)

func _flash() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	var rect := ColorRect.new()
	rect.color = Color(0.8, 0.95, 1.0, 0.6)
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(rect)
	var tw := rect.create_tween()
	tw.tween_property(rect, "color:a", 0.0, 0.3)
	tw.tween_callback(layer.queue_free)

## Neve e pó de gelo espalhando para todos os lados.
func _snow() -> void:
	var p := CPUParticles2D.new()
	p.texture = _SoftFire.soft_tex()
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 70
	p.lifetime = 1.6
	p.position = _body.position
	p.spread = 180.0
	p.initial_velocity_min = 40.0
	p.initial_velocity_max = 190.0
	p.damping_min = 60.0
	p.damping_max = 110.0
	p.gravity = Vector2(0, 25)
	p.scale_amount_min = 0.2
	p.scale_amount_max = 0.8
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(0.85, 0.96, 1.0, 0.8), Color(0.6, 0.85, 1.0, 0.0)])
	p.color_ramp = g
	add_child(p)
	move_child(p, 0)   ## atrás dos estilhaços
	p.emitting = true

## Chega perto dele, treme na explosão e fica na coroa até a vitória.
func _camera() -> void:
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return
	var zoom := cam.zoom
	var half := VIEW / (zoom * ZOOM) / 2.0
	var target := (global_position + _body.position).clamp(WORLD.position + half, WORLD.end - half)
	var tw := cam.create_tween()
	tw.tween_property(cam, "zoom", zoom * ZOOM, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.parallel().tween_property(cam, "position", target, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_interval(BOOM - 0.9)
	for i in 10:
		var force := 9.0 * (1.0 - i / 10.0)
		tw.tween_property(cam, "offset", Vector2(randf_range(-1.0, 1.0), 1.0 if i % 2 == 0 else -1.0) * force, 0.045)
	tw.tween_property(cam, "offset", Vector2.ZERO, 0.05)
