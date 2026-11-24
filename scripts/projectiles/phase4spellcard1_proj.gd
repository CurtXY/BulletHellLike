extends Node2D

const BASIC_PROJ_SPEED :int = 150

var proj_speed: int = 150
var angle = deg_to_rad(20) # Angle de départ en radians
var radius = 10 # Rayon initial
var angle_speed = 0.2 # Vitesse de rotation (radians/s)
var radius_growth = 50 # Vitesse d'expansion du rayon (pixels/s)
var radius_center : Vector2
var boss : Node2D 
var spawn : Node2D

var radius_set : bool = false
var angle_set : bool = false
var clockwise : bool = true

var phase4state1_proj : PackedScene = preload("res://scenes/projectiles/phase4state1_proj.tscn")

# Called when the node enters the scene tree for the first time.
func _ready():
	proj_speed = BASIC_PROJ_SPEED


func _physics_process(delta):
	if !radius_set:
		radius = spawn.global_position.distance_to(boss.global_position)
		radius_set = true
	if !angle_set:
		angle = spawn.global_position.angle_to_point(boss.global_position)
		angle_set = true
	
	if clockwise:
		angle += angle_speed * delta
		radius += radius_growth * delta
	else:
		angle -= angle_speed * delta
		radius += radius_growth * delta
		$Sprite2D.rotation = -90
		$Area2D/CollisionShape2D.rotation = -90

	# Calcul des nouvelles coordonnées
	position = boss.global_position + Vector2(radius, 0).rotated(angle)
	
	look_at(boss.position)

func frag():
	for i in range(3):
		var bullet = phase4state1_proj.instantiate()
		get_tree().root.add_child(bullet)
		bullet.radius_set = true
		bullet.angle_set = true
		if !clockwise:
			bullet.clockwise = false
		bullet.boss = boss
		bullet.spawn = spawn
		bullet.radius = global_position.distance_to(boss.global_position)
		bullet.angle = global_position.angle_to_point(boss.global_position) - deg_to_rad(180)
		bullet.angle_speed = 0.3
		bullet.radius_growth += 100 * (i+1) 
		#bullet.position = global_position
		#bullet.rotation = global_rotation
	queue_free()

func _on_timer_timeout():
	frag()
