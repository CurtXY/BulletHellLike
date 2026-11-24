extends Node2D

const BASIC_PROJ_SPEED :int = 150

var proj_speed: int = 150

var new_proj : PackedScene = preload("res://scenes/projectiles/boss_proj.tscn")
# Called when the node enters the scene tree for the first time.
func _ready():
	proj_speed = BASIC_PROJ_SPEED


func _physics_process(delta):
	position += transform.y * proj_speed * delta
	

func frag():
	$Timer.start()

func _on_timer_timeout():
	for i in range(3):
		var bullet = new_proj.instantiate()
		get_tree().root.add_child(bullet)
		bullet.scale = scale
		bullet.get_node("Sprite2D").texture = $Sprite2D.texture
		bullet.position = global_position
		bullet.rotation = global_rotation
		bullet.proj_speed += 50*(i+1)
	queue_free()
