extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready():
	$Sprite2D.visible = false
	$LaserAim.visible = true
	$Area2D/CollisionPolygon2D.disabled = true



func _on_timer_timeout():
	$Sprite2D.visible = true
	$LaserAim.visible = false
	$Area2D/CollisionPolygon2D.disabled = false
	$LaserDuration.start()


func _on_laser_duration_timeout():
	queue_free()
