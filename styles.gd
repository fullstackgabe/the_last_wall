class_name Styles

# Paleta temática Wall Defense (Game of Thrones)
const NIGHT  := Color(0.039, 0.086, 0.157)  # #0A1628 — fundo de UI, tela de título
const ICE    := Color(0.722, 0.831, 0.910)  # #B8D4E8 — tiles da Muralha, fundos claros
const BLOOD  := Color(0.545, 0.000, 0.000)  # #8B0000 — dano, game over
const SNOW   := Color(0.910, 0.937, 0.961)  # #E8EFF5 — texto principal

## Textos repetidos na interface: sempre a mesma frase (usuário 28/12)
const TO_MENU := "Back to menu"

static func flat(color: Color, radius := 6, padding := 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_content_margin_all(padding)
	s.corner_radius_top_left     = radius
	s.corner_radius_top_right    = radius
	s.corner_radius_bottom_left  = radius
	s.corner_radius_bottom_right = radius
	return s

static func bordered(bg: Color, border: Color, radius := 8, border_px := 3) -> StyleBoxFlat:
	var s := flat(bg, radius)
	s.border_color        = border
	s.border_width_top    = border_px
	s.border_width_bottom = border_px
	s.border_width_left   = border_px
	s.border_width_right  = border_px
	return s

## Botão de gelo com neve em cima (`tools/ice_button.py`), 252×72. `text_size` = tamanho da letra;
## `dark` = azul escuro com letra clara, para a ação secundária (sair para o menu).
const ICE_BUTTON := Vector2(252, 72)
static func ice_button(btn: Button, text_size := 22, dark := false) -> void:
	btn.custom_minimum_size = ICE_BUTTON
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_font_size_override("font_size", text_size)
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:   ## escolhido no teclado = clareia, como com o mouse em cima (usuário 28/12)
		var box := StyleBoxTexture.new()
		var lit: bool = state in ["hover", "pressed", "focus"]
		if dark:
			box.texture = preload("res://ui/ice_button_dark_hover.png") if lit else preload("res://ui/ice_button_dark.png")
		else:
			box.texture = preload("res://ui/ice_button_hover.png") if lit else preload("res://ui/ice_button.png")
		box.content_margin_top = 12.0   ## a neve ocupa o alto: o texto fica no meio do bloco
		if state == "disabled":
			box.modulate_color = Color(0.5, 0.56, 0.64)
		btn.add_theme_stylebox_override(state, box)
	## um botão aceso por vez: o mouse em cima deste apaga o que foi escolhido no teclado
	if not btn.has_meta("ice"):   ## repintar o mesmo botão não liga o sinal de novo
		btn.set_meta("ice", true)
		btn.mouse_entered.connect(_drop_other_focus.bind(btn))
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color", "font_disabled_color"]:
		btn.add_theme_color_override(state, SNOW if dark else NIGHT)

static func _drop_other_focus(btn: Button) -> void:
	var chosen := btn.get_viewport().gui_get_focus_owner()
	if chosen and chosen != btn:
		chosen.release_focus()

## Bloco de gelo que estica (`tools/ice_button.py`), para painéis e o menu das torres: "ice_panel", "ice_slot"
## (mais "_hover" e "ice_slot_off"). A neve passa 12 px acima do retângulo.
const GOLD_LIGHT := Color("ffdc8a")   ## ouro legível sobre o painel azul
static func ice_box(kind: String, pad_x := 12.0, pad_y := 8.0) -> StyleBoxTexture:
	var box := StyleBoxTexture.new()
	box.texture = load("res://ui/%s.png" % kind)
	box.set_texture_margin_all(18.0)
	box.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	box.texture_margin_top = 21.0
	box.expand_margin_top = 12.0
	box.content_margin_left = pad_x
	box.content_margin_right = pad_x
	box.content_margin_top = pad_y
	box.content_margin_bottom = pad_y
	return box

## Telas desenhadas em 1280×720 ficam centralizadas quando a janela é mais larga/alta (aspect expand);
## `bg` (fundo escuro) estica até as bordas. `center_y` false = mantém a altura (botões do topo).
static func fit_canvas(canvas: CanvasLayer, bg: Control = null, center_y := true) -> void:
	var vp := canvas.get_viewport()
	var fit := func() -> void:
		var view := vp.get_visible_rect().size
		var off := ((view - Vector2(1280, 720)) / 2.0).round()
		if not center_y:
			off.y = 0.0
		canvas.offset = off
		if bg:
			bg.position = -off
			bg.size = view
	vp.size_changed.connect(fit)
	canvas.tree_exiting.connect(func() -> void: vp.size_changed.disconnect(fit))
	fit.call()
