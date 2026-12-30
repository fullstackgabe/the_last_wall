extends Node
## Autoload `Lang`: idioma do jogo. O padrão é português. Os textos no código e nas cenas são em inglês
## (chaves) e o português vem de `PT`. Texto fixo em Label/Button é traduzido sozinho pelo Godot; texto montado com % passa por tr().
## A escolha (botão na tela inicial) fica salva em user://language.cfg.

const SETTINGS := "user://language.cfg"

const PT := {
	"THE LAST WALL": "A ÚLTIMA MURALHA",
	"Winter is here. Hold the wall to the end.": "O inverno chegou. Segure a muralha até o fim.",
	"Play": "Jogar",
	"Language": "Idioma",
	"LANGUAGE": "IDIOMA",
	"Rotate your device\nto play in landscape": "Gire o aparelho\npara jogar deitado",
	"Sound on/off (M)": "Som ligado/desligado (M)",
	"Gold: %d": "Ouro: %d",
	"Lives: %d": "Vidas: %d",
	"Wave %d": "Onda %d",
	"Greetings. I hope you are ready for what lies ahead.": "Saudações. Espero que esteja pronto para o que vem pela frente.",
	"Arrow Tower": "Torre de Flecha",
	"Many attacks in less time": "Vários ataques em menos tempo",
	"Guardian Tower": "Torre de Guardiões",
	"Helps hold back the hordes": "Ajuda a segurar as hordas",
	"Greek Fire": "Fogo Grego",
	"Area damage that burns and slows": "Dano em área com queimação e lentidão",
	"Obsidian": "Obsidiana",
	"Continuous beam that grows stronger over time": "Raio contínuo com dano que aumenta com o tempo",
	"Sell\n+%d": "Vender\n+%d",
	"GAME PAUSED": "JOGO PAUSADO",
	"Resume game": "Continuar o jogo",
	"Back to menu": "Voltar ao menu",
	"Revive": "Ressuscitar",
	"Wait %ds": "Aguarde %ds",
	"Play again": "Jogar de novo",
	"THE WALL HAS FALLEN": "A MURALHA CAIU",
	"YOU WON": "VOCÊ VENCEU",
	"FIRE SWORD": "ESPADA DE FOGO",
	"Light it to defeat the giants.": "Acenda para derrotar os gigantes.",
	"Click to light it": "Clique para acender",
	"Tap to light it": "Toque para acender",
}

func _ready() -> void:
	var t := Translation.new()
	t.locale = "pt_BR"
	for key in PT:
		t.add_message(key, PT[key])
	TranslationServer.add_translation(t)
	var cfg := ConfigFile.new()
	var saved := "pt_BR"
	if cfg.load(SETTINGS) == OK:
		saved = str(cfg.get_value("language", "locale", "pt_BR"))
	TranslationServer.set_locale("pt_BR" if saved != "en" else "en")

func is_pt() -> bool:
	return TranslationServer.get_locale().begins_with("pt")

func set_pt(pt: bool) -> void:
	var locale := "pt_BR" if pt else "en"
	TranslationServer.set_locale(locale)
	var cfg := ConfigFile.new()
	cfg.set_value("language", "locale", locale)
	cfg.save(SETTINGS)
