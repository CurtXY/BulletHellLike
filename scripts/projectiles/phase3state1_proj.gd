extends Node2D

const BASIC_PROJ_SPEED :int = 150

var proj_speed: int = 150

@onready var spawn_point_ref = $SpawnPoint
@onready var timer = $Timer

var boss_proj : PackedScene = preload("res://scenes/projectiles/boss_proj.tscn")

# Called when the node enters the scene tree for the first time.
func _ready():
	proj_speed = BASIC_PROJ_SPEED


func _physics_process(delta):
	position += transform.y * proj_speed * delta
	
func split():
	var step = 2 * PI / 14
	for i in range(14):
		var spawn_point = Node2D.new()
		var pos = Vector2(1, 0).rotated(step * i)
		spawn_point.position = pos
		spawn_point.rotation = pos.angle() - deg_to_rad(90)
		$SpawnPoint.add_child(spawn_point)
	
	for i in range(2):
		var new_rotation = spawn_point_ref.rotation_degrees + 13 
		spawn_point_ref.rotation_degrees = fmod(new_rotation, 360)
		await wait(0.05)
		for s in $SpawnPoint.get_children():
			var bullet = boss_proj.instantiate()
			bullet.get_node("Sprite2D").texture = load("res://assets/proj_boule.png")
			bullet.scale = Vector2(3, 3)
			get_tree().root.add_child(bullet)
			bullet.proj_speed = 50 - 15 * i
			bullet.position = s.global_position
			bullet.rotation = s.global_rotation
	spawn_point_ref.rotation_degrees = 0
	queue_free()

func wait(time):
	$Delay.wait_time = time
	$Delay.start()
	await $Delay.timeout

func _on_timer_timeout():
	split()
