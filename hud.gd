class_name Hud
extends CanvasLayer

## Painel fixo no canto superior esquerdo com ouro e vidas.
## Atualiza sozinho pelos sinais do GameState.

var _gold_label:  Label
var _lives_label: Label

var sword_power: Control   ## sword_power.gd

# ---------------------------------------------------------------------------

func _ready() -> void:
	_build_ui()
	GameState.gold_changed.connect(_on_gold_changed)
	GameState.lives_changed.connect(_on_lives_changed)
	_on_gold_changed(GameState.gold)
	_on_lives_changed(GameState.lives)

func _build_ui() -> void:
	var panel := PanelContainer.new()
	panel.position = Vector2(12, 16)
	panel.add_theme_stylebox_override("panel",
		Styles.ice_box("ice_panel", 14.0))
	add_child(panel)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 20)
	panel.add_child(hbox)

	_gold_label  = _make_label(Styles.GOLD_LIGHT)
	_lives_label = _make_label(Styles.SNOW)
	hbox.add_child(_gold_label)
	hbox.add_child(_lives_label)

	## Poder: espada de fogo do Jon (canto inferior direito), carrega matando inimigos
	sword_power = preload("res://sword_power.gd").new()
	add_child(sword_power)
	add_child(preload("res://pause_button.gd").new())   ## pausa / sair para o menu

## "Onda N" no alto da tela, só o texto com contorno escuro (usuário 28/12): aparece pouco antes de a
## onda começar (`in_s` = s até ela) e some sozinho.
const WAVE_TEXT_LEAD := 3.5
func announce_wave(n: int, in_s: float) -> void:
	var lbl := _make_label(Styles.SNOW)
	lbl.text = "Onda %d" % n
	lbl.add_theme_font_size_override("font_size", 22)
	lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.05, 0.1))
	lbl.add_theme_constant_override("outline_size", 8)
	lbl.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	lbl.grow_horizontal = Control.GROW_DIRECTION_BOTH
	lbl.offset_top = 20.0
	lbl.modulate.a = 0.0
	add_child(lbl)
	var tw := lbl.create_tween()
	tw.tween_interval(maxf(in_s - WAVE_TEXT_LEAD, 0.0))
	tw.tween_property(lbl, "modulate:a", 1.0, 0.4)
	tw.tween_interval(2.2)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.6)
	tw.tween_callback(lbl.queue_free)

## Aviso do 1º gigante.
func show_sword_tutorial() -> void:
	var t := preload("res://sword_tutorial.gd").new()
	t.sword = sword_power
	add_child(t)

func _make_label(color: Color) -> Label:
	var lbl := Label.new()
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_font_size_override("font_size", 16)
	return lbl

# ---------------------------------------------------------------------------

func _on_gold_changed(value: int) -> void:
	_gold_label.text = "Ouro: %d" % value


func _on_lives_changed(value: int) -> void:
	_lives_label.text = "Vidas: %d" % value
	_lives_label.add_theme_color_override("font_color", Color("ffb3a8") if value <= 1 else Styles.SNOW)   ## avisa na última
