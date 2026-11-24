extends CharacterBody2D

const HITS_ALLOWED : int = 3
const MOVE_SPEED :int = 400
const SHOOT_SPEED: float = 0.1

var can_shoot: bool = true
var hits_left : int
var bomb_uses: int = 3
var slow_move_speed = 150

var player_proj : PackedScene = preload("res://scenes/projectiles/player_proj.tscn")

# Called when the node enters the scene tree for the first time.
func _ready():
	hits_left = HITS_ALLOWED
	$Shoot.wait_time = SHOOT_SPEED

func _physics_process(_delta):
	
	if Input.is_action_pressed("shoot"):
		if can_shoot and !$"../Boss".invincible: 
			shoot()
			can_shoot = false
			$Shoot.start()
	
	if Input.is_action_just_pressed("bomb"):
		if bomb_uses > 0:
			var proj_array = get_tree().get_nodes_in_group("BossProj")
			for i in proj_array:
				i.queue_free()
			bomb_uses = max(0, bomb_uses - 1)
			
	
	if Input.is_action_pressed("slowmo"):
		$Area2D/ColorRect.visible = true
		get_input(slow_move_speed)
		move_and_slide()
	else:
		$Area2D/ColorRect.visible = false
		get_input(MOVE_SPEED)
		move_and_slide()

func get_input(speed):
	var direction_input = Input.get_vector("left", "right", "up", "down")
	velocity = direction_input * speed

func shoot():
	var proj = player_proj.instantiate()
	owner.add_child(proj)
	proj.transform = $Marker2D.global_transform
	

func _on_shoot_timeout():
	can_shoot = true


func _on_area_2d_area_entered(area):
	hits_left = max(0, hits_left - 1)
	area.owner.queue_free()
