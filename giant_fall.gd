extends Node2D
## Morte do gigante (PixelLab, 16 quadros de lado e 24 de frente), no tempo do som `giant_die` (usuário 28/12):
## urra e cambaleia até 2,2 s, cai de joelhos no silêncio e bate no chão junto com o baque (3,0 s).

const ROAR := 2.2       ## fim do rugido no som
const IMPACT := 3.0     ## baque no som
const AFTER := 0.1      ## s por quadro depois do baque
const STAY := 5.2       ## quando o corpo começa a sumir
const FADE := 0.8
const FOLDER := "res://characters/giant/death/%s/frame_%03d.png"
## por direção: quadro em que para de urrar, quadro em que o corpo já está no chão e total; de costas cai de frente (usuário 28/12)
const MARKS := {"south": [8, 16, 24], "east": [7, 8, 16], "west": [7, 10, 16]}
const _SoftFire = preload("res://soft_fire.gd")

static var _cache := {}

var _body: Sprite2D
var _frames: Array = []
var _kneel := 6
var _down := 10
var _t := 0.0
var _landed := false

## Carrega antes da luta, para não engasgar na hora da morte.
static func frames_for(dir: String) -> Array:
	if not _cache.has(dir):
		var list := []
		for i in MARKS[dir][2]:
			list.append(load(FOLDER % [dir, i]))
		_cache[dir] = list
	return _cache[dir]

static func warm_up() -> void:
	for dir in MARKS:
		frames_for(dir)

## sprite: o do animador (mesma escala e posição); dir: para onde o gigante olhava.
func setup(sprite: Sprite2D, dir: String) -> void:
	if not MARKS.has(dir):
		dir = "south"
	_frames = frames_for(dir)
	_kneel = MARKS[dir][0]
	_down = MARKS[dir][1]
	_body = Sprite2D.new()
	_body.texture = _frames[0]
	_body.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_body.scale = sprite.scale
	_body.position = sprite.position
	add_child(_body)

func _process(delta: float) -> void:
	_t += delta
	_body.texture = _frames[_frame_at(_t)]
	if _t >= IMPACT and not _landed:
		_landed = true
		_dust()
		_shake()
	if _t > STAY:
		_body.modulate.a = 1.0 - (_t - STAY) / FADE
		if _t >= STAY + FADE:
			queue_free()

func _frame_at(t: float) -> int:
	if t < ROAR:
		return int(t / ROAR * _kneel)
	if t < IMPACT:
		return _kneel + int((t - ROAR) / (IMPACT - ROAR) * (_down - _kneel))
	return mini(_down + int((t - IMPACT) / AFTER), _frames.size() - 1)

## Poeira de neve em volta do corpo caído.
func _dust() -> void:
	var p := CPUParticles2D.new()
	p.texture = _SoftFire.soft_tex()
	p.one_shot = true
	p.explosiveness = 0.95
	p.amount = 36
	p.lifetime = 1.1
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(48, 4)
	p.direction = Vector2(0, -1)
	p.spread = 75.0
	p.initial_velocity_min = 20.0
	p.initial_velocity_max = 70.0
	p.gravity = Vector2(0, 30)
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.2
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(0.9, 0.95, 1.0, 0.75), Color(0.8, 0.87, 0.95, 0.0)])
	p.color_ramp = g
	add_child(p)
	move_child(p, 0)   ## atrás do corpo
	p.emitting = true

func _shake() -> void:
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return
	var tw := cam.create_tween()
	for i in 6:
		var force := 6.0 * (1.0 - i / 6.0)
		tw.tween_property(cam, "offset", Vector2(randf_range(-0.4, 0.4), 1.0 if i % 2 == 0 else -1.0) * force, 0.045)
	tw.tween_property(cam, "offset", Vector2.ZERO, 0.05)
