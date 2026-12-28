extends Node2D
## Menu animado (14/12/2026, usuário: "menu legal com tela inicial se mexendo que lembre GoT",
## "com uma música também"). Clima de inverno no norte, sem nomes, brasões, fonte nem música da série.
## Fundo: camadas de 480×200 desenhadas por tools/title_layers.py (emendam sozinhas) rolando para a
## esquerda em parallax, como o título do Rise of Imhotep. Por cima: estrelas piscando, aurora
## pulsando, neve caindo em 2 profundidades, névoa, corvos de vez em quando.

const BG_SCALE := 3.6
## [arquivo, velocidade em px da arte por segundo]
const LAYERS := [
	["title_sky", 0.0],
	["title_aurora", 1.0],
	["title_mountains", 1.6],
	["title_wall", 2.6],
	["title_forest_far", 4.5],
	["title_forest_near", 7.5],
	["title_ground", 12.0],
]

var _bg: Node2D              # tudo que é cenário; cresce com a tela (_fit)
var _w := 1280.0             # largura do cenário, com a altura sempre valendo 720
var _snow: Array = []
var _fog: TextureRect
var _layers: Array = []      # [Sprite2D, velocidade]
var _aurora: Sprite2D
var _stars: Node2D
var _star_pts: Array = []    # [pos, fase, velocidade]
var _crows: Node2D
var _crow_list: Array = []   # [pos, vel, fase]
var _crow_cd := 3.0
var _help: Control
var _meteor := {}          # estrela cadente: pos, vel, vida
var _meteor_cd := 5.0
var _t := 0.0

func _ready() -> void:
	get_tree().paused = false
	Sfx.stop_wind()
	Sfx.play_music("music_title")   ## "Night of the Streets [Horror/Suspense]" (OpenGameArt, CC0), escolha do usuário 14/12
	_bg = Node2D.new()
	add_child(_bg)
	_add_background()
	_add_stars()
	_add_snow(140, 1.0, Vector2(1.0, 2.0), 60.0, 0.55)    # neve ao longe: pequena e lenta
	_add_crows()
	_add_fog()
	_add_snow(60, 2.4, Vector2(2.0, 3.5), 120.0, 0.9)     # neve perto: maior e rápida
	_fit()
	get_viewport().size_changed.connect(_fit)
	_add_ui()

func _exit_tree() -> void:
	get_viewport().size_changed.disconnect(_fit)

## Preenche a tela toda (aspect expand): mais larga mostra mais cenário; mais alta amplia.
func _fit() -> void:
	var view := get_viewport_rect().size
	var k := view.y / 720.0
	_w = view.x / k
	_bg.scale = Vector2(k, k)
	for l in _layers:
		var s: Sprite2D = l[0]
		if float(l[1]) == 0.0:   ## céu parado: amplia em vez de repetir (senão aparecem duas luas)
			var sk := maxf(BG_SCALE, _w / s.texture.get_width())
			s.scale = Vector2(sk, sk)
			s.region_rect.size.x = s.texture.get_width()
		else:
			s.region_rect.size.x = ceilf(_w / BG_SCALE) + 1.0
	for p in _snow:
		p.emission_rect_extents = Vector2(_w / 2.0 + 120.0, 4)
		p.position = Vector2(_w / 2.0 - 80.0, -10)
	_fog.size.x = _w

func _process(delta: float) -> void:
	_t += delta
	for l in _layers:
		var s: Sprite2D = l[0]
		var off := fmod(_t * float(l[1]), float(s.texture.get_width()))
		var whole := floorf(off)
		s.region_rect.position.x = whole
		s.position.x = -roundf((off - whole) * BG_SCALE)   ## rolagem suave (sub-pixel em px de tela)
	if _aurora:
		_aurora.modulate.a = 0.65 + 0.35 * sin(_t * 0.7)
	_update_meteor(delta)
	_stars.queue_redraw()
	_update_crows(delta)

## Estrela cadente de vez em quando, desenhada junto com as estrelas (atrás da muralha).
func _update_meteor(delta: float) -> void:
	_meteor_cd -= delta
	if _meteor.is_empty() and _meteor_cd <= 0.0:
		_meteor_cd = randf_range(6.0, 12.0)
		_meteor = {"pos": Vector2(randf_range(200, _w - 80.0), randf_range(20, 120)), "vel": Vector2(-520, 190), "life": 0.9}
	if not _meteor.is_empty():
		_meteor.pos += _meteor.vel * delta
		_meteor.life -= delta
		if _meteor.life <= 0.0:
			_meteor = {}

# --- fundo ------------------------------------------------------------------------------

func _add_background() -> void:
	for d in LAYERS:
		var tex := load("res://backgrounds/%s.png" % d[0]) as Texture2D
		if tex == null:
			continue
		var s := Sprite2D.new()
		s.texture        = tex
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		s.scale          = Vector2(BG_SCALE, BG_SCALE)
		s.centered       = false
		s.region_enabled = true
		s.region_rect    = Rect2(0, 0, ceilf(1280.0 / BG_SCALE) + 1.0, tex.get_height())
		_bg.add_child(s)
		_layers.append([s, d[1]])
		if d[0] == "title_aurora":
			_aurora = s
		if d[0] == "title_aurora":
			_stars = Node2D.new()          ## estrelas que piscam ficam logo depois da aurora
			_bg.add_child(_stars)

func _add_stars() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 7
	for i in 20:   ## x de 0 a 1, vezes a largura da tela
		_star_pts.append([Vector2(r.randf(), r.randf_range(0, 300)), r.randf() * TAU, r.randf_range(1.5, 4.0)])
	_stars.draw.connect(func():
		for s in _star_pts:
			var a := 0.5 + 0.5 * sin(_t * float(s[2]) + float(s[1]))
			if a > 0.3:
				_stars.draw_rect(Rect2(s[0] * Vector2(_w, 1), Vector2(3.6, 3.6)), Color(0.85, 0.95, 1.0, a))
		if not _meteor.is_empty():
			var a2: float = clampf(_meteor.life / 0.9, 0.0, 1.0)
			var p: Vector2 = _meteor.pos
			var tail: Vector2 = -_meteor.vel.normalized() * 90.0
			for i in 6:
				var f := float(i) / 6.0
				_stars.draw_rect(Rect2(p + tail * f, Vector2(4, 4) * (1.0 - f * 0.6)), Color(0.9, 0.97, 1.0, a2 * (1.0 - f))))

func _add_snow(amount: int, size: float, speed_range: Vector2, speed: float, alpha: float) -> void:
	var p := CPUParticles2D.new()
	p.amount = amount
	p.lifetime = 720.0 / speed * 1.3
	p.preprocess = p.lifetime
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.direction = Vector2(-0.35, 1)
	p.spread = 12.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = speed * 0.7
	p.initial_velocity_max = speed * 1.2
	p.scale_amount_min = size * speed_range.x / 2.0
	p.scale_amount_max = size * speed_range.y / 2.0
	p.color = Color(0.95, 0.98, 1.0, alpha)
	var img := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	img.fill(Color.WHITE)
	p.texture = ImageTexture.create_from_image(img)
	p.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_bg.add_child(p)
	_snow.append(p)

func _add_fog() -> void:
	var g := Gradient.new()
	g.set_color(0, Color(0.75, 0.85, 0.95, 0.0))
	g.set_color(1, Color(0.75, 0.85, 0.95, 0.28))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0, 1)
	gt.width = 8
	gt.height = 64
	var fog := TextureRect.new()
	fog.texture = gt
	fog.stretch_mode = TextureRect.STRETCH_SCALE
	fog.position = Vector2(0, 470)
	fog.size = Vector2(1280, 250)
	fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg.add_child(fog)
	_fog = fog

# --- corvos: um bando pequeno cruza o céu de vez em quando --------------------------------

func _add_crows() -> void:
	_crows = Node2D.new()
	_bg.add_child(_crows)
	_crows.draw.connect(func():
		for c in _crow_list:
			var p: Vector2 = c[0]
			var flap := sin(_t * 9.0 + float(c[2]))
			var wing := Vector2(9, -5.0 * flap)
			var col := Color(0.03, 0.03, 0.06)
			_crows.draw_line(p, p + Vector2(-wing.x, wing.y), col, 3.0)
			_crows.draw_line(p, p + wing, col, 3.0)
			_crows.draw_rect(Rect2(p - Vector2(2, 1), Vector2(5, 3)), col))

func _update_crows(delta: float) -> void:
	_crow_cd -= delta
	if _crow_cd <= 0.0 and _crow_list.is_empty():
		_crow_cd = randf_range(9.0, 16.0)
		var y := randf_range(110, 260)
		for i in randi_range(3, 5):
			_crow_list.append([Vector2(_w + 50 + i * randf_range(28, 46), y + randf_range(-30, 30)),
				Vector2(-randf_range(95, 120), randf_range(-6, 6)), randf() * TAU])
	for c in _crow_list:
		c[0] += c[1] * delta
	_crow_list = _crow_list.filter(func(c): return c[0].x > -60)
	_crows.queue_redraw()

# --- interface ----------------------------------------------------------------------------

func _add_ui() -> void:
	var ui := CanvasLayer.new()
	ui.layer = 5
	add_child(ui)
	_help = _build_help()
	Styles.fit_canvas(ui, _help.get_child(0))

	var title := Label.new()
	title.text = "A ÚLTIMA MURALHA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.size = Vector2(1280, 90)
	title.position = Vector2(0, 150)
	title.add_theme_font_size_override("font_size", 68)
	title.add_theme_color_override("font_color", Styles.SNOW)
	title.add_theme_color_override("font_shadow_color", Color(0.02, 0.04, 0.1, 0.95))
	title.add_theme_constant_override("shadow_offset_x", 4)
	title.add_theme_constant_override("shadow_offset_y", 4)
	title.add_theme_color_override("font_outline_color", Styles.NIGHT)
	title.add_theme_constant_override("outline_size", 10)
	ui.add_child(title)

	var sub := Label.new()
	sub.text = "O inverno chegou. Segure a muralha até o fim."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.size = Vector2(1280, 30)
	sub.position = Vector2(0, 240)
	sub.add_theme_font_size_override("font_size", 24)
	sub.add_theme_color_override("font_color", Color.WHITE)
	sub.add_theme_color_override("font_outline_color", Styles.NIGHT)
	sub.add_theme_constant_override("outline_size", 12)
	ui.add_child(sub)
	# respiração suave do título
	var tw := create_tween().set_loops()
	tw.tween_property(title, "modulate", Color(0.8, 0.92, 1.0), 2.2).set_trans(Tween.TRANS_SINE)
	tw.tween_property(title, "modulate", Color.WHITE, 2.2).set_trans(Tween.TRANS_SINE)

	var play := _button("Jogar", 322)
	play.pressed.connect(func():
		GameState.reset()
		get_tree().change_scene_to_file("res://main.tscn"))
	ui.add_child(play)
	var how := _button("Tutorial", 396, true)
	how.pressed.connect(func():
		_help.visible = true)
	ui.add_child(how)
	## sem foco automático (usuário 14/12): o botão só acende ao tocar/clicar

	ui.add_child(_help)
	## o texto fica no meio da tela: título e botões somem enquanto a ajuda está aberta
	_help.visibility_changed.connect(func():
		for c in [title, sub, play, how]:
			c.visible = not _help.visible)

func _button(text: String, y: float, dark := false) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE   ## sem contorno de foco depois do clique
	b.position = Vector2((1280 - Styles.ICE_BUTTON.x) / 2.0, y)
	Styles.ice_button(b, 22, dark)
	return b

func _build_help() -> Control:
	var dim := Control.new()
	dim.size = Vector2(1280, 720)
	dim.visible = false
	var shade := ColorRect.new()   ## primeiro filho: `fit_canvas` estica até as bordas
	shade.color = Color(0, 0, 0, 0.8)
	dim.add_child(shade)
	var title := Label.new()
	title.text = "TUTORIAL"
	title.position = Vector2(0, 96)
	title.size = Vector2(1280, 0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 56)
	title.add_theme_color_override("font_color", Styles.SNOW)
	dim.add_child(title)
	## um cartão de gelo por dica: figura do jogo em cima, frase curta embaixo (usuário 28/12)
	var cards := HBoxContainer.new()
	cards.position = Vector2(0, 226)
	cards.size = Vector2(1280, 330)
	cards.alignment = BoxContainer.ALIGNMENT_CENTER
	cards.add_theme_constant_override("separation", 24)
	cards.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for tip in [["res://characters/archer_tower/icon.png", "Construa torres nos círculos de pedra."],
			["res://characters/jon_snow/stopped.png", Styles.tap_word() + " no mapa para mover o herói."],
			["res://ui/sword_icon.png", "Golpes juntam fogo. " + Styles.tap_word() + " na espada para acender."],
			["res://characters/skeleton/stopped.png", "Inimigo que passa tira vidas."]]:
		cards.add_child(_tip_card(tip[0], tip[1]))
	dim.add_child(cards)
	dim.add_child(_back_arrow(func(): dim.visible = false))
	return dim

func _tip_card(art_path: String, text: String) -> Control:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(264, 330)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_theme_stylebox_override("panel", Styles.ice_box("ice_panel", 20.0, 20.0))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	card.add_child(box)
	var art: Texture2D = load(art_path)
	var crop := AtlasTexture.new()   ## só a parte desenhada
	crop.atlas = art
	crop.region = Rect2(art.get_image().get_used_rect())
	var pic := TextureRect.new()
	pic.texture = crop
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var k := maxf(1.0, floorf(150.0 / crop.region.size.y))   ## aumento inteiro: pixels iguais
	pic.custom_minimum_size = crop.region.size * k
	pic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER | Control.SIZE_EXPAND
	box.add_child(pic)
	var txt := Label.new()
	txt.text = text
	txt.custom_minimum_size = Vector2(224, 104)
	txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	txt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	txt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	txt.add_theme_font_size_override("font_size", 22)
	txt.add_theme_color_override("font_color", Styles.SNOW)
	box.add_child(txt)
	return card

## Setinha de voltar sem moldura, igual à do Hordas do Deserto, em azul (usuário 28/12). A área de toque
## (64×64) é maior que o desenho; Esc faz o mesmo.
func _back_arrow(on_pressed: Callable) -> Button:
	const BLUE := Color("8cc3dd")
	var btn := Button.new()
	btn.size = Vector2(64, 64)
	btn.position = Vector2(70, 24)
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed"]:
		btn.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	var arrow := Polygon2D.new()
	arrow.polygon = PackedVector2Array([
		Vector2(20, 32), Vector2(32, 21), Vector2(32, 29), Vector2(46, 29),
		Vector2(46, 35), Vector2(32, 35), Vector2(32, 43)])
	arrow.color = BLUE
	btn.add_child(arrow)
	btn.mouse_entered.connect(func() -> void: arrow.color = BLUE.lightened(0.5))
	btn.mouse_exited.connect(func() -> void: arrow.color = BLUE)
	btn.pressed.connect(on_pressed)
	return btn

func _unhandled_input(event: InputEvent) -> void:
	if _help.visible and event.is_action_pressed("ui_cancel"):
		_help.visible = false
