class_name Wolf
extends "res://enemy_base.gd"

## Lobo-gigante zumbi: inimigo da onda 2. Mais rápido e mais forte que o esqueleto.

func _setup() -> void:
	die_sound = "wolf_die"   ## "Dog death cry" (Freesound 724927, CC0), escolha do usuário 14/12
	max_hp       = 55.0   ## 80 → 55: um Fogo Grego perto do portão segura a onda sozinho (usuário 28/12)
	hp           = 55.0
	melee_damage = 7.0
	attack_frame_time = 0.08   ## 8 quadros → mordida em ~0,65 s (antes 2,2 s: "mordida muito lenta")
	attack_hit_frame  = 3
	move_speed   = 90.0   ## 72 → 90 (pedido do usuário: mais rápido)
	min_gap      = 50.0   ## não andam um em cima do outro (usuário 28/12)
	lives_damage = 1
	gold_reward  = 8      ## 50 lobos × 8 = 400 (usuário 28/12)
	char_folder  = "wolf"
	fire_weakness = 2.4   ## acerto direto (≈ 86) ou só pisar no fogo (≈ 58) matam: 55 de vida
	sprite_px    = 80.0    ## 58,8 → 80 (usuário 28/12: "tá muito pequeno")
