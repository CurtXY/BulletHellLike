extends Node2D

const BASIC_PROJ_SPEED :int = 150

var proj_speed: int = 150

@onready var spawn_point = $SpawnPoint
@onready var timer = $Timer

var boss_proj : PackedScene = preload("res://scenes/projectiles/boss_proj.tscn")

# Called when the node enters the scene tree for the first time.
func _ready():
	proj_speed = BASIC_PROJ_SPEED


func _physics_process(delta):
	pass
	
func split():
	var step = 2 * PI / 5
	for i in range(5):
		var spawn_point = Node2D.new()
		var pos = Vector2(1, 0).rotated(step * i)
		spawn_point.position = pos
		spawn_point.rotation = pos.angle() - deg_to_rad(90)
		$SpawnPoint.add_child(spawn_point)
	
	for s in $SpawnPoint.get_children():
		var bullet = boss_proj.instantiate()
		get_tree().root.add_child(bullet)
		bullet.position = s.global_position
		bullet.rotation = s.global_rotation
	
	queue_free()

func _on_timer_timeout():
	split()
