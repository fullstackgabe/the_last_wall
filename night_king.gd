class_name NightKing
extends "res://enemy_base.gd"

func _setup() -> void:
	spawn_cry = "boss_cry"   ## "Demonic Roar" (Freesound 515856, CC0)
	death_cry = "boss_die"   ## "dyingBeast" (Freesound 734841, CC0)
	## Dobro do Jon Snow (MAX_HP 200, ATTACK_DAMAGE 11) — pedido do usuário, 26/10/2026.
	max_hp       = 1000.0  ## 450 → 1000: sem a Obsidiana ele chega ao fim (usuário 28/12)
	hp           = 1000.0
	move_speed   = 45.0
	lives_damage = 3      ## passou = perde 3 vidas (todas, no começo)
	gold_reward  = 50
	barricade_mult = 1.7  ## quebra a barricada mais rápido (300 ÷ 37 ≈ 8 golpes; antes 14)
	hero_mult    = 4.5    ## ~100 por golpe: Jon e guardiões caem em 3 (só a Obsidiana resolve, usuário 28/12)
	hero_resist  = 0.15   ## o Jon fere pouco o Night King (~2 por golpe); quem mata são as torres de vidro de dragão
	melee_damage = 22.0
	char_folder  = "night_king"
	sprite_px    = 78.4    ## 70% do PNG (usuário 23/12: personagens menores)
	attack_frame_time = 0.14   ## 8 quadros: mesmo ritmo de antes (4 × 0,28)
	attack_hit_frame  = 4
