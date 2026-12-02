extends Node

signal died #can be connected to the character linked to it for further actions
signal damaged(health : int, damage : int) #can be linked to a healthbar or a similar system
signal healed(health : int, amount : int)
signal revived(health : int)

var max_health : int = 50
var current_health : int = 0
var passive_healing : bool = false
var passive_heal_amount : int
var passive_heal_freq : float
var dead : bool = false

@onready var passive_heal_timer : Timer = Timer.new()

func _ready() -> void:
	add_child(passive_heal_timer)
	passive_heal_timer.one_shot = true
	passive_heal_timer.timeout.connect(_on_passive_heal_timer_timeout)
	

func change_max_health(new_max_hp : int, set_hp_to_max : bool = false) -> void:
	max_health = new_max_hp
	if set_hp_to_max: current_health = max_health

func heal(heal_amount : int) -> void:
	if dead:
		return
	current_health += heal_amount
	if current_health > max_health: current_health = max_health
	healed.emit(current_health, heal_amount)

func passive_healing_toggle(amount : int = 5, frequency : float = 1.0, enabled : bool = false if passive_healing else true) -> void:
	if enabled:
		passive_healing = true
		passive_heal_amount = amount
		passive_heal_freq = frequency
		passive_heal_timer.start(passive_heal_freq)
	else:
		passive_healing = false

func _on_passive_heal_timer_timeout() -> void:
	if not passive_healing:
		return
	passive_heal_timer.start(passive_heal_freq)
	if current_health == max_health or dead:
		return
	current_health += passive_heal_amount
	if current_health > max_health: current_health = max_health
	healed.emit(current_health, passive_heal_amount)

func damage(dmg : int) -> void:
	if dead:
		return
	current_health -= dmg
	if current_health <= 0: handle_death()
	damaged.emit(current_health, dmg)

func handle_death() -> void:
	dead = true
	current_health = 0
	died.emit()

func revive(hp : int = max_health) -> void:
	if not dead:
		return
	dead = false
	current_health = hp
	revived.emit(current_health)
