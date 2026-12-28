class_name Wolf
extends "res://enemy_base.gd"

## Lobo-gigante zumbi: inimigo da onda 2. Mais rápido e mais forte que o esqueleto.

func _setup() -> void:
	die_sound = "wolf_die"   ## "Dog death cry" (Freesound 724927, CC0), escolha do usuário 14/12
	max_hp       = 72.0   ## 55 → 72 ("tá muito fácil com as 3 torres", usuário 28/12); com 80, sem o Jon não seguram
	hp           = 72.0
	melee_damage = 9.0    ## 7 → 9 (usuário 28/12)
	attack_frame_time = 0.08   ## 8 quadros → mordida em ~0,65 s (antes 2,2 s: "mordida muito lenta")
	attack_hit_frame  = 3
	move_speed   = 90.0   ## 72 → 90 (pedido do usuário: mais rápido)
	min_gap      = 50.0   ## não andam um em cima do outro (usuário 28/12)
	lives_damage = 1
	gold_reward  = 8      ## 50 lobos × 8 = 400 (usuário 28/12)
	char_folder  = "wolf"
	fire_weakness = 1.7   ## 2,4 era "muito roubado", 1,1 não segurava: as três torres juntas têm que aguentar (usuário 28/12)
	sprite_px    = 80.0    ## 58,8 → 80 (usuário 28/12: "tá muito pequeno")
