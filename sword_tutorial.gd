extends ColorRect
## Aviso da espada de fogo na horda dos gigantes, uma vez por partida, no começo ou no meio (usuário 28/12): pausa o jogo e mostra o modal. No OK o
## jogo volta e a espada mostra "Clique para acender" até ser acesa uma vez (sword_power.gd).

const Styles = preload("res://styles.gd")

var sword: Control   ## sword_power.gd

func _ready() -> void:
	color = Color(0, 0, 0, 0.85)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP   ## nada por baixo recebe clique
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
	var box := Control.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	add_child(box)
	_label(box, "ESPADA DE FOGO", 56, -150)
	_label(box, "Acenda para derrotar os gigantes.", 24, -50)
	var ok := Button.new()
	ok.text = "OK"
	ok.position = Vector2(-Styles.ICE_BUTTON.x / 2.0, 20)
	Styles.ice_button(ok)
	box.add_child(ok)
	ok.pressed.connect(func():
		sword.highlighted = true
		get_tree().paused = false
		queue_free())

func _label(parent: Node, text: String, font_size: int, y: float) -> void:
	var l := Label.new()
	l.text = text
	l.position = Vector2(-640, y)
	l.size = Vector2(1280, 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", Styles.SNOW)
	parent.add_child(l)
