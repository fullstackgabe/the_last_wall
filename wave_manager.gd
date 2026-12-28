class_name WaveManager
extends Node

## Ondas fechadas (01/12/2026, pedido do usuário):
##   1 — só esqueletos;
##   2 — lobos-gigantes zumbis;
##   3 — o dragão cruza o mapa e destrói as torres do meio; quando ele sai, 3 gigantes, um em cada
##       estrada (o Jon mata com a espada de fogo; se um passar, fim de jogo);
##   4 — final: Rei do Gelo sozinho. Matar o Rei do Gelo = vitória.
## Entre as ondas há uma pausa (BREAK_TIME) para construir.

const _Skeleton  = preload("res://skeleton.gd")
const _Wolf      = preload("res://wolf.gd")
const _Giant     = preload("res://giant.gd")
const _NightKing = preload("res://night_king.gd")
const _Dragon    = preload("res://dragon.gd")

const WAVES := [
	{"kind": "skeleton", "sends": 15, "interval": 2.7},   ## só a Flecha não segura: precisa dos Guardiões (usuário 28/12)   ## 30 esqueletos = 500 de ouro exatos: Guardiões (200) + Fogo Grego (300)
	{"kind": "wolf",     "sends": 14, "interval": 2.4},   ## 14 levas × 3 + 8 extras = 50 lobos
	{"kind": "giant",    "sends": 1,  "interval": 9.0},   ## 3 gigantes juntos: um em cada estrada (usuário 28/12)
	{"kind": "boss"},
]
## Ouro de cada esqueleto, em ciclo: 20 × 17 + 10 × 16 = 500, sem sobra (usuário 28/12)
const SKELETON_GOLD := [17, 17, 16]
const WOLF_STAGGER := 0.7   ## s entre lobos da mesma leva no mesmo lado (nasciam um em cima do outro)
const BREAK_TIME := 8.0
const BOSS_BREAK := 12.0   ## antes do chefe: tempo de comprar a Obsidiana
const FIRST_DELAY := 3.6   ## antes da 1ª horda, para construir

signal wave_break(next_wave: int, seconds: float)
signal victory
signal boss_spawned   ## o chefe entrou e está falando (legenda no HUD)
signal enemy_killed(enemy)     ## carrega o poder da espada de fogo

var wave: int = 0                     ## 0 = antes da onda 1
var _map: Node2D
var _spawn_parent: Node2D
var _sends_left := 0
var _skeletons := 0
var _wolves_due: Array = []   ## [segundos que faltam, lado]
var _cooldown := 0.0
var _break := 0.0
var _boss = null
var _dragon_flying := false
var _boss_spawned := false
var _finished := false
var _giant = null               ## gigante do meio, o 1º a chegar (o aviso da espada espera por ele)

func setup(map: Node2D, spawn_parent: Node2D) -> void:
	_map          = map
	_spawn_parent = spawn_parent
	_break = FIRST_DELAY

func _process(delta: float) -> void:
	if _finished or GameState.state == GameState.State.GAME_OVER:
		return
	if _break > 0.0:
		_break -= delta
		if _break <= 0.0:
			_start_wave(wave + 1)
		return
	var w: Dictionary = WAVES[wave - 1]
	if w.kind == "boss":
		return
	if _dragon_flying:
		return   ## os gigantes esperam o dragão ir embora
	_tick_wolves(delta)
	if _sends_left > 0:
		_cooldown -= delta
		if _cooldown <= 0.0:
			_cooldown += w.interval
			_sends_left -= 1
			if w.kind == "giant":
				## três de uma vez, um em cada estrada; se um passar, fim de jogo (usuário 28/12)
				_spawn_one(_Giant, "A")
				_spawn_one(_Giant, "B")
				_giant = _spawn_one(_Giant, "C")
			elif w.kind == "wolf":
				## alcateia: 3 lobos por leva (1 por lado + 1 num lado sorteado) + 1 extra em levas alternadas
				## (usuário: "só uma torre de fogo já deu conta das hordas de lobo")
				var lanes := ["A", "B", "A" if randi() % 2 == 0 else "B"]
				if _sends_left % 2 == 0 or _sends_left == 1:   ## 8 extras → 50 lobos
					lanes.append("A" if randi() % 2 == 0 else "B")
				for i in lanes.size():
					_wolves_due.append([lanes.slice(0, i).count(lanes[i]) * WOLF_STAGGER, lanes[i]])
			else:
				_spawn_skeleton("A")
				_spawn_skeleton("B")
	elif _wolves_due.is_empty() and get_tree().get_nodes_in_group("enemies").is_empty():
		_break = BOSS_BREAK if WAVES[wave].kind == "boss" else BREAK_TIME
		wave_break.emit(wave + 1, _break)

func _start_wave(n: int) -> void:
	wave = n
	var w: Dictionary = WAVES[wave - 1]
	if w.kind == "boss":
		_spawn_boss()
		return
	_sends_left = w.sends
	_cooldown = 0.0
	if w.kind == "giant":
		_dragon_flying = true
		var d = _Dragon.new()
		_spawn_parent.get_parent().add_child(d)
		d.pick_targets(_map.get_pads())
		d.gone.connect(func(): _dragon_flying = false)

func _spawn_skeleton(lane: String) -> void:
	_spawn_one(_Skeleton, lane).gold_reward = SKELETON_GOLD[_skeletons % SKELETON_GOLD.size()]
	_skeletons += 1

func _tick_wolves(delta: float) -> void:
	for due in _wolves_due.duplicate():
		due[0] -= delta
		if due[0] <= 0.0:
			_wolves_due.erase(due)
			_spawn_one(_Wolf, due[1])

func _spawn_boss() -> void:
	if _boss_spawned:
		return
	_boss_spawned = true
	_boss = _spawn_one(_NightKing, "C")
	boss_spawned.emit()
	_boss.died.connect(func(_e, _r):
		_finished = true
		## a cena da morte (boss_fall.gd) roda antes do aviso de vitória
		var tw := create_tween()
		tw.tween_interval(BossFall.TOTAL)
		tw.tween_callback(victory.emit))

func _spawn_one(kind, lane: String):
	var enemy = kind.new()
	_spawn_parent.add_child(enemy)
	enemy.start_path(_map.get_full_path(lane))
	enemy.died.connect(_on_enemy_died)
	enemy.escaped.connect(_on_enemy_escaped)
	return enemy

func _on_enemy_died(_enemy, reward: int) -> void:
	GameState.add_gold(reward)
	enemy_killed.emit(_enemy)

func _on_enemy_escaped(_enemy, damage: int) -> void:
	GameState.lose_lives(damage)
