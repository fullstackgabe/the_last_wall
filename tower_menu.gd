extends Control

## Seletor de torre em anel (estilo Kingdom Rush), aberto em volta do slot clicado.
##  - Slot livre: um bloco de gelo por torre, com o desenho dela e o preço embaixo. Passar
##    o mouse mostra o nome e o que ela faz (`desc`). Sem
##    ouro o botão fica cinza; libera sozinho quando o ouro chega (GameState.gold_changed).
##  - Slot com torre: nome da torre em cima e botão "Vender +N" embaixo.
## O nó fica no mundo, na posição do slot, com scale = 1/zoom (main.gd) para manter o
## tamanho na tela. Fecha ao clicar fora do anel.

const Styles = preload("res://styles.gd")

signal tower_chosen(tower_type, pad)
signal cancelled

## locked = torre planejada, ainda não implementada (não aparece no menu).
## Preços do usuário (28/12), na ordem do roteiro: Flecha no início, Guardiões durante os esqueletos, Fogo
## Grego antes dos lobos; o dragão quebra as do meio e o ouro dos lobos paga a Obsidiana para o chefe.
const TOWER_DEFS := [
	{"type": "archer",      "label": "Torre de Flecha", "cost": 100,  "locked": false,
	 "desc": "Vários ataques em menos tempo",
	 "script": "res://archer_tower.gd"},
	{"type": "barracks",    "label": "Torre de Guardiões", "cost": 200, "locked": false,
	 "desc": "Ajuda a segurar as hordas",
	 "script": "res://guard_tower.gd"},
	{"type": "wildfire",    "label": "Fogo Grego", "cost": 300, "locked": false,
	 "desc": "Dano em área com queimação e lentidão",
	 "script": "res://wildfire_tower.gd"},
	{"type": "dragonglass", "label": "Obsidiana", "cost": 400, "locked": false,
	 "desc": "Raio contínuo com dano que aumenta com o tempo",
	 "script": "res://dragonglass_tower.gd"},
]

const SELL_REFUND := 0.5   ## vender devolve metade do preço (usuário)

const RING_R   := 102.0     ## raio do anel (em px de tela)
const BTN_D    := 58.0     ## lado dos botões de gelo
const CLOSE_R  := RING_R + BTN_D   ## clicar fora disso fecha

var _current_pad = null
var _buttons: Array = []        ## [Button, def, Label do preço]
var _stats: Dictionary = {}     ## type → {damage, range, rate, icon}
var _hover_range := 0.0         ## raio (mundo) do círculo de alcance mostrado no hover
var _info: PanelContainer
var _info_label: Label
var _sell_btn: Button
var _close_btn: Button   ## X embaixo do anel para fechar o menu de compra
var _title: Label

func _ready() -> void:
	visible = false
	## Por cima de tudo: barras de vida (z 50), botão da barricada (z 60), projéteis (z 20).
	z_index = 200
	z_as_relative = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_read_stats()
	_build_ui()
	GameState.gold_changed.connect(_on_gold_changed)

## Lê dano/alcance/cadência e o desenho direto dos scripts das torres (fonte única).
func _read_stats() -> void:
	for d in TOWER_DEFS:
		var t = load(d.script).new()
		_stats[d.type] = {
			"damage": t.DAMAGE, "range": t.RANGE_PX, "rate": t.FIRE_RATE,
			"icon": load(t.icon_path if ResourceLoader.exists(t.icon_path) else t.sprite_path),
		}
		t.free()

# ---------------------------------------------------------------------------

func _build_ui() -> void:
	var unlocked := TOWER_DEFS.filter(func(d): return not d.locked)
	var n := unlocked.size()
	for i in n:
		var d: Dictionary = unlocked[i]
		## Espalha os botões no arco de cima do anel, 60° entre um e outro.
		var ang := deg_to_rad(-90.0 + (i - (n - 1) / 2.0) * 60.0)
		var center := Vector2(cos(ang), sin(ang)) * RING_R
		var btn := _round_button(center)
		## Desenho da torre ocupando o botão (recortado na parte desenhada do PNG).
		var tex: Texture2D = _stats[d.type].icon
		var used := tex.get_image().get_used_rect()
		var atlas := AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = Rect2(used)
		var icon := TextureRect.new()
		icon.texture = atlas
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.position = Vector2(8, 6)
		icon.size = Vector2(BTN_D - 16, BTN_D - 14)
		btn.add_child(icon)
		var type_copy: String = d.type
		btn.pressed.connect(_on_tower_btn.bind(type_copy))
		btn.mouse_entered.connect(_on_hover.bind(d))
		btn.mouse_exited.connect(_on_unhover)
		var price := _price_badge(d.cost, center + Vector2(0, BTN_D / 2.0 - 4))
		_buttons.append([btn, d, price])

	_title = Label.new()
	_title.add_theme_font_size_override("font_size", 14)
	_title.add_theme_color_override("font_color", Styles.SNOW)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_stylebox_override("normal", Styles.ice_box("ice_panel"))
	add_child(_title)

	_sell_btn = _round_button(Vector2(0, RING_R))
	_sell_btn.add_theme_font_size_override("font_size", 12)
	for st in ["normal", "hover", "pressed"]:
		_sell_btn.add_theme_stylebox_override(st, Styles.ice_box("ice_panel" if st == "normal" else "ice_panel_hover", 2.0, 2.0))
	_sell_btn.add_theme_color_override("font_hover_color", Styles.SNOW)
	_sell_btn.add_theme_color_override("font_color", Styles.SNOW)
	_sell_btn.pressed.connect(func(): _on_tower_btn("__remove__"))

	## X para cancelar a compra (embaixo do anel, menor que os botões de torre)
	_close_btn = Button.new()
	var cd := 42.0   ## múltiplo de 3: pixels inteiros
	_close_btn.custom_minimum_size = Vector2(cd, cd)
	_close_btn.size = Vector2(cd, cd)
	_close_btn.position = Vector2(0, RING_R) - Vector2(cd, cd) / 2.0
	_close_btn.text = "X"
	_close_btn.add_theme_font_size_override("font_size", 16)
	_close_btn.add_theme_color_override("font_color", Styles.SNOW)
	for st in ["normal", "hover", "pressed"]:
		_close_btn.add_theme_stylebox_override(st, Styles.ice_box("ice_panel" if st == "normal" else "ice_panel_hover", 0.0, 0.0))
	_close_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_close_btn.pressed.connect(hide_menu)
	add_child(_close_btn)
	_close_btn.size = Vector2(cd, cd)
	_close_btn.position = Vector2(0, RING_R) - Vector2(cd, cd) / 2.0

	_info = PanelContainer.new()
	_info.add_theme_stylebox_override("panel", Styles.ice_box("ice_panel"))
	_info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_info_label = Label.new()
	_info_label.add_theme_font_size_override("font_size", 12)
	_info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_info_label.add_theme_color_override("font_color", Styles.SNOW)
	_info.add_child(_info_label)
	_info.visible = false
	add_child(_info)

func _round_button(center: Vector2) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(BTN_D, BTN_D)
	btn.size = Vector2(BTN_D, BTN_D)
	btn.position = center - Vector2(BTN_D, BTN_D) / 2.0
	btn.add_theme_stylebox_override("normal",   Styles.ice_box("ice_slot"))
	btn.add_theme_stylebox_override("hover",    Styles.ice_box("ice_slot_hover"))
	btn.add_theme_stylebox_override("pressed",  Styles.ice_box("ice_slot_hover"))
	btn.add_theme_stylebox_override("disabled", Styles.ice_box("ice_slot_off"))
	btn.add_theme_stylebox_override("focus",    StyleBoxEmpty.new())
	add_child(btn)
	return btn

func _price_badge(cost: int, center: Vector2) -> Label:
	var l := Label.new()
	l.text = str(cost)
	l.add_theme_font_size_override("font_size", 13)
	l.add_theme_color_override("font_color", Styles.GOLD_LIGHT)
	var tag := Styles.bordered(Styles.NIGHT, Color("4a6a94"), 0, 3)
	tag.set_content_margin_all(1.0)
	l.add_theme_stylebox_override("normal", tag)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.size = Vector2(44, 18)
	l.position = center - Vector2(22, 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l

# ---------------------------------------------------------------------------

func show_at_pad(pad) -> void:
	_current_pad = pad
	_hover_range = 0.0
	_info.visible = false
	var free: bool = pad.is_free()
	for b in _buttons:
		b[0].visible = free
		b[2].visible = free
	_sell_btn.visible = not free
	_close_btn.visible = free
	_title.visible = not free and not pad.tower is GuardTower   ## sem frase na de guardiões (usuário)
	_set_choosing(pad.tower if not free and pad.tower is GuardTower else null)
	if free:
		_refresh_buttons()
	else:
		_title.text = _get_tower_label(pad.tower)
		_title.reset_size()
		_title.position = Vector2(-_title.size.x / 2.0, -RING_R - 52)
		_sell_btn.text = "Vender\n+%d" % sell_value(pad.tower.tower_type)
	## torre de guardiões (usuário 22/12): "Vender" no alto e X no fundo, os dois dentro do círculo
	var sell_y := RING_R
	var close_y := RING_R
	if _guard_tower:
		var r := _guard_tower.RANGE_PX / scale.y   ## raio do círculo em px de tela
		sell_y = -r + BTN_D / 2.0 + 6.0
		## torre do pátio: o fundo do círculo passa da tela, o X sobe até aparecer
		var bottom := _world(Vector2(0.0, get_viewport_rect().size.y)).y
		close_y = minf(r - 26.0, (bottom - pad.global_position.y) / scale.y - 30.0)
	_sell_btn.position = Vector2(0, sell_y) - Vector2(BTN_D, BTN_D) / 2.0
	_close_btn.visible = free or _guard_tower != null
	_close_btn.position = Vector2(0, close_y) - _close_btn.size / 2.0
	position = pad.global_position
	visible = true
	queue_redraw()

var _guard_tower: GuardTower = null

func _set_choosing(t) -> void:
	if is_instance_valid(_guard_tower):
		_guard_tower.set_choosing(false)
	_guard_tower = t
	if t:
		t.set_choosing(true)

## Clique com a torre de guardiões selecionada: em lugar permitido manda os guardiões e ela continua
## selecionada; em lugar proibido não acontece nada (usuário 28/12). Só o botão X deseleciona.
## O herói não anda com esses cliques.
func _place_guards(p: Vector2) -> void:
	if _guard_tower.can_rally(p):
		_guard_tower.set_rally(p)
		queue_redraw()
	get_viewport().set_input_as_handled()

## Posição do evento (mouse ou toque) no mundo.
func _world(p: Vector2) -> Vector2:
	return get_canvas_transform().affine_inverse() * p

## A marca do posto acompanha o mouse; no toque ela fica parada no posto.
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and event.device != InputEvent.DEVICE_ID_EMULATION and is_instance_valid(_guard_tower):
		_guard_tower.aim = _world(event.position)
		queue_redraw()

func hide_menu() -> void:
	_set_choosing(null)
	visible = false
	_current_pad = null
	_hover_range = 0.0
	cancelled.emit()

func _on_gold_changed(_value: int) -> void:
	if visible:
		_refresh_buttons()

func _refresh_buttons() -> void:
	_title.visible = _current_pad != null and not _current_pad.is_free() and _guard_tower == null
	for b in _buttons:
		var can: bool = GameState.gold >= b[1].cost and not already_built(b[1].type, _current_pad)
		b[0].disabled = not can
		b[0].get_child(0).modulate = Color.WHITE if can else Color(0.6, 0.6, 0.68)   ## só a torre apaga; a neve fica igual
		b[2].modulate = Color.WHITE if can else Color(0.7, 0.7, 0.7)

func _on_hover(d: Dictionary) -> void:
	## Nome + o que a torre faz, sem números nem "forte/fraca contra" (usuário 28/12).
	var txt: String = "%s\n%s" % [d.label, d.desc]
	_info_label.text = txt
	_info.reset_size()
	var sz := _info.get_combined_minimum_size()
	_info.position = Vector2(-sz.x / 2.0, -RING_R - BTN_D / 2.0 - sz.y - 22)
	_info.visible = true

func _on_unhover() -> void:
	_info.visible = false
	_hover_range = 0.0
	queue_redraw()

func _draw() -> void:
	if _guard_tower:   ## sem anel: o alcance já aparece no chão
		if _guard_tower.aim_blocked():
			var c := (_guard_tower.aim - global_position) / scale
			for w in [[Color(0, 0, 0, 0.7), 9.0], [Color(1.0, 0.25, 0.2), 5.0]]:
				draw_line(c + Vector2(-11, -11), c + Vector2(11, 11), w[0], w[1])
				draw_line(c + Vector2(11, -11), c + Vector2(-11, 11), w[0], w[1])
		return
	## Anel em volta do slot.
	draw_arc(Vector2.ZERO, RING_R, 0.0, TAU, 64, Color(0.0, 0.0, 0.0, 0.35), 10.0)
	draw_arc(Vector2.ZERO, RING_R, 0.0, TAU, 64, Color(Styles.ICE, 0.7), 2.0)

# ---------------------------------------------------------------------------

func get_cost(tower_type: String) -> int:
	for t in TOWER_DEFS:
		if t.type == tower_type:
			return t.cost
	return 0

## Só uma torre de cada tipo no mapa (usuário 23/12); vendida, libera de novo.
func already_built(tower_type: String, pad) -> bool:
	if pad == null:
		return false
	return pad.get_parent().get_pads().any(func(p): return p.tower != null and p.tower.tower_type == tower_type)

func sell_value(tower_type: String) -> int:
	return int(get_cost(tower_type) * SELL_REFUND)

func _get_tower_label(tower: Node2D) -> String:
	if tower == null or not tower.get("tower_type"):
		return TOWER_DEFS[0].label
	for t in TOWER_DEFS:
		if t.type == tower.tower_type:
			return t.label
	return TOWER_DEFS[0].label

func _on_tower_btn(tower_type: String) -> void:
	if _current_pad == null:
		return
	var pad = _current_pad
	hide_menu()
	tower_chosen.emit(tower_type, pad)

func _unhandled_input(event: InputEvent) -> void:
	if visible and event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			if is_instance_valid(_guard_tower):
				_place_guards(_world(mb.position))
			elif get_local_mouse_position().length() > CLOSE_R:
				hide_menu()
