class_name Giant
extends "res://enemy_base.gd"

## Gigante de gelo (onda 3; substituiu o caveirão): osso gigante na mão. Lento, muita vida.

func _setup() -> void:
	spawn_cry = "giant_cry"   ## "Middle Ages War Cry 3" (Freesound 521831, CC0), mais grave
	death_cry = "giant_die"   ## "Giant or Monster death" (Freesound 748550, CC0)
	fall_scene = preload("res://giant_fall.gd")   ## urra, ajoelha e desaba no tempo do som (PixelLab, usuário 28/12)
	die_sound  = ""     ## o grito já traz o baque
	preload("res://giant_fall.gd").warm_up()
	max_hp       = 720.0   ## 420 → 720 (usuário: "aumente bastante a vida… que dê trabalho"); espada de fogo: 12 golpes
	hp           = 720.0
	melee_damage = 14.0    ## no Jon; com 16 ele morre duas vezes e a onda fica impossível (usuário 28/12: "maior")
	guard_mult     = 6.3   ## 88 nos guardiões: caem em 3 golpes, como no chefe (usuário 28/12)
	barricade_mult = 7.2   ## 101 na barricada: cai em 3 golpes (usuário 28/12)
	move_speed   = 20.0    ## "bem lentão" (esqueleto 49, lobo 90)
	lives_damage = 3     ## se um passar, fim de jogo (usuário 28/12)
	gold_reward  = 10     ## os 400 dos lobos já pagam a Obsidiana; 3 × 100 sobravam (usuário 28/12)
	char_folder  = "giant"
	sprite_px    = 98.0    ## 70% de 140 (usuário 23/12: personagens menores)
	walk_frame_time   = 0.24   ## passos pesados e pausados (padrão 0,12)
	attack_frame_time = 0.17   ## 8 quadros: mesmo ritmo de antes (4 × 0,34)
	attack_hit_frame  = 4
	crystal_resist    = 4.0    ## a Obsidiana mata o gigante como mata o chefe (era 0,6, usuário 28/12)
	tower_resist      = 0.4    ## torres dão 40% (era 12%: "muito baixo, aumente", usuário 28/12)
