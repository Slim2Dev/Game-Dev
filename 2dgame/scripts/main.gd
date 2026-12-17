extends Node2D

@onready var hud: CanvasLayer = $HUD

var level: int = 1
var current_level_root: Node = null
var saved_location: Vector2
var is_returning: bool = false
var exit_locked: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	current_level_root = get_node("LevelRoot")
	_load_level(level)
# ----------------------
#	LEVEL MANAGEMENT
# ----------------------


func _load_level(level_number: int) -> void:
	if current_level_root:
		current_level_root.queue_free()
		
	# Change level 
	var level_path = "res://scenes/levels/level_%s.tscn" % level_number
	current_level_root = load(level_path).instantiate()
	add_child(current_level_root)
	if(is_returning == true):
		current_level_root.get_node("Player").set_global_position(saved_location)
		exit_locked = true
		is_returning = false
	current_level_root.name = "LevelRoot"
	_setup_level(current_level_root)

func _setup_level(level_root: Node) -> void: 
	
	# Connect Player
	var player = level_root.get_node("Player")
	$HUD.set_player(player)
	player.died.connect(_on_player_died)
	
	# Connect Exit 
		
	var exit = level_root.get_node_or_null("Exit")
	if exit:
		exit.body_entered.connect(_on_exit_body_entered)
		
	if exit: 
		exit.body_exited.connect(_on_exit_body_exited)
		
	# Connect Return Exit 
	
	var return_exit = level_root.get_node_or_null("Return_Exit")
	if return_exit: 
		return_exit.body_entered.connect(_on_return_exit_body_entered)
# ----------------------
#	Signal Handlers
# ----------------------

func _on_exit_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		if(exit_locked == false):
			saved_location = body.get_global_position()
			level += 1 
			call_deferred("_load_level", level)
			
func _on_exit_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		exit_locked = false
		
func _on_return_exit_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		level -= 1
		is_returning = true
		call_deferred("_load_level", level)
		

func _on_player_died() -> void:
	# Pause for 1 second before resetting everything
	await get_tree().create_timer(1.0).timeout
	await hud.fade(1.0)
	level = 1
	PlayerStats.reset()
	_load_level(level)
	await hud.fade(0.0)
