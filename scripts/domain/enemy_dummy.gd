class_name EnemyDummy
extends Node
## Enemy dummy for combat testing — stationary target with health and armour.
##
## AC1: Initializes with 100 HP and AR 12
## AC6: Tracks health, death state, and reset

var health: int = 100:
	set(value):
		health = clampi(value, 0, 100)
		if health == 0:
			is_dead = true
			is_alive = false
		else:
			is_dead = false
			is_alive = true

var armour_rating: int = 12:
	set(value):
		armour_rating = clampi(value, 0, 100)

var is_dead: bool = false
var is_alive: bool = true

func _init() -> void:
	health = 100
	armour_rating = 12
	is_dead = false
	is_alive = true

func take_damage(amount: int) -> void:
	if amount < 0:
		return  # Negative damage doesn't increase health
	health -= amount

func reset() -> void:
	health = 100
	is_dead = false
	is_alive = true