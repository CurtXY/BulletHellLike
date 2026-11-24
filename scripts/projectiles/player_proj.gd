extends Node2D

const PROJ_SPEED :int = 1400

var proj_speed: int 

# Called when the node enters the scene tree for the first time.
func _ready():
	proj_speed = PROJ_SPEED

func _physics_process(delta):
	global_position -= transform.y * proj_speed * delta
	






