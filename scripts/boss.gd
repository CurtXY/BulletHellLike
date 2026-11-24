extends Node2D

const BOSS_HEALTH :int = 5000

@onready var rotater = $Rotater
@onready var rotater_2 = $Rotater2
@onready var flower_rotater = $FlowerRotater
@onready var laser_rotater = $LaserRotater

var rotate_speed = 500
var attack_timer_wait_time = 0.2
var spawn_point_count = 4
var radius = 100

const BASE_DAMAGE : int = 30

const SPELLCARD_DAMAGE: int = 10

var invincible: bool = false

var laser_count : int = 0

var spellcard_activated: bool = false

var on_motion : bool = false

var finished: bool = true

var clockwise: bool = true

var current_boss_health : int 

var boss_proj : PackedScene = preload("res://scenes/projectiles/boss_proj.tscn")

var flower_proj: PackedScene = preload("res://scenes/projectiles/flower_proj.tscn")

var phase2spellcard_proj : PackedScene = preload("res://scenes/projectiles/phase2spellcard_proj.tscn")

var phase3state1_proj : PackedScene = preload("res://scenes/projectiles/phase3state1_proj.tscn")

var phase4state1_proj : PackedScene = preload("res://scenes/projectiles/phase4state1_proj.tscn")

var phase4spellcard1_proj : PackedScene = preload("res://scenes/projectiles/phase4spellcard1_proj.tscn")

var laser_proj : PackedScene = preload("res://scenes/projectiles/laser.tscn")

# Called when the node enters the scene tree for the first time.
func _ready():
	current_boss_health = BOSS_HEALTH
	# calcule le nombre d'endroit autour du cercle (?)
	#var step = 2 * PI / spawn_point_count
	
	


func shoot(player_node: CharacterBody2D):
	for i in range(5):
		var proj = boss_proj.instantiate()
		get_tree().root.add_child(proj)
		proj.position = global_position
		proj.proj_speed = proj.proj_speed * (1 + (0.2 * i))
		var player_pos = player_node.global_position
		proj.rotation = get_angle_to(player_pos) - deg_to_rad(90)
		
		
	
	
	
func set_spawn_points(num_spawn_points: int, radius: float, num_rotater: Node2D):
	for i in num_rotater.get_children():
		i.queue_free()
	
	var step = 2 * PI / num_spawn_points
	for i in range(num_spawn_points):
		var spawn_point = Node2D.new()
		var pos = Vector2(radius, 0).rotated(step * i)
		spawn_point.position = pos
		spawn_point.rotation = pos.angle() - deg_to_rad(90)
		num_rotater.add_child(spawn_point)

func set_spawn_points_in_cone(num_spawn_points: int, radius: float, num_rotater: Node2D):
	for i in num_rotater.get_children():
		i.queue_free()
	
	var step = (PI / 2) / num_spawn_points
	for i in range(num_spawn_points):
		var spawn_point = Node2D.new()
		var pos = Vector2(radius, 0).rotated(step * i)
		spawn_point.position = pos
		spawn_point.rotation = pos.angle() - deg_to_rad(90)
		num_rotater.add_child(spawn_point)

func global_attack():
	
	for s in rotater.get_children():
		var bullet = boss_proj.instantiate()
		get_tree().root.add_child(bullet)
		bullet.get_node("Sprite2D").texture = load("res://assets/projectiles/proj_boule.png")
		bullet.proj_speed = 200
		bullet.position = s.global_position
		bullet.rotation = s.global_rotation
	
	for s in rotater_2.get_children():
		var bullet = boss_proj.instantiate()
		get_tree().root.add_child(bullet)
		bullet.get_node("Sprite2D").texture = load("res://assets/projectiles/proj_boule.png")
		bullet.proj_speed = 200
		bullet.position = s.global_position
		bullet.rotation = s.global_rotation

func flower_attack():
	for s in flower_rotater.get_children():
		var bullet = flower_proj.instantiate()
		get_tree().root.add_child(bullet)
		bullet.position = s.global_position
		bullet.rotation = s.global_rotation
		

func phase_1_state_1():
	if !on_motion:
		for s in rotater.get_children():
			var bullet = boss_proj.instantiate()
			get_tree().root.add_child(bullet)
			bullet.proj_speed = 350
			bullet.position = s.global_position
			bullet.rotation = s.global_rotation
		
		for s in rotater.get_children():
			var bullet = boss_proj.instantiate()
			get_tree().root.add_child(bullet)
			bullet.proj_speed = 450
			bullet.position = s.global_position
			bullet.rotation = s.global_rotation

func phase_2_state_1():
	if finished :
		finished = false
		for i in range(12):
			if spellcard_activated:
				invincible = true
				return
			await wait(0.3)
			for s in rotater.get_children():
					var bullet = boss_proj.instantiate()
					bullet.get_node("Sprite2D").texture = load("res://assets/projectiles/proj_boule.png")
					get_tree().root.add_child(bullet)
					bullet.proj_speed = 400 - (i * 30)
					bullet.position = s.global_position
					bullet.rotation = s.global_rotation
			finished = true

func phase_2_spellcard():
	finished = false
	for i in range(6):
		set_spawn_points(20, 20 + (15 * i), flower_rotater)
		var new_rotation = flower_rotater.rotation_degrees + 9 
		flower_rotater.rotation_degrees = fmod(new_rotation, 360)
		if $"..".healthbar2_down:
			#invincible = true
			return
		await wait(0.35)
		for s in flower_rotater.get_children():
				var bullet = phase2spellcard_proj.instantiate()
				get_tree().root.add_child(bullet)
				bullet.position = s.global_position 
				bullet.rotation = s.global_rotation
				if (196 > bullet.position.x or bullet.position.x > 1000) or (60 > bullet.position.y or bullet.position.y > 890):
					bullet.queue_free()
	flower_rotater.rotation_degrees = 0

func phase_3_state_1():
	# bullet tirer au hasard (angle qui varie entre o et 180 deg)
	var bullet = phase3state1_proj.instantiate()
	get_tree().root.add_child(bullet)
	bullet.position = global_position 
	bullet.rotation = deg_to_rad(randi_range(-90, 90))

func phase_3_spellcard():
	var bullet = boss_proj.instantiate()
	get_tree().root.add_child(bullet)
	bullet.global_position.x = randf_range(192, 1000)
	bullet.global_position.y = 900
	bullet.rotation = bullet.rotation + deg_to_rad(180)

func phase_3_spellcard_2(player_node):
	var player_pos = player_node.global_position
	set_spawn_points_in_cone(3, 10, rotater)
	for i in range(15):
		rotater.rotation = get_angle_to(player_pos) - deg_to_rad(30)
		await wait(0.05)
		for s in rotater.get_children().size():  
			var proj = boss_proj.instantiate()
			if s == 0:
				proj.rotation = (get_angle_to(player_pos) - deg_to_rad(10)) - deg_to_rad(90)
			if s == 1:
				proj.rotation = get_angle_to(player_pos) - deg_to_rad(90)
			if s == 2:
				proj.rotation = (get_angle_to(player_pos) + deg_to_rad(10)) - deg_to_rad(90)
			proj.get_node("Sprite2D").texture = load("res://assets/proj_boule.png")
			proj.position = rotater.get_children()[s].global_position
			get_tree().root.add_child(proj)
			proj.proj_speed = 700 - 45*i

func phase_4_state_1():
		for s in range(rotater.get_children().size()):
			for i in range(3):
				var bullet = phase4state1_proj.instantiate()
				get_tree().root.add_child(bullet)
				if !clockwise:
					bullet.clockwise = false
				bullet.angle_speed += 0.005*i
				bullet.position = rotater.get_children()[s].global_position
				bullet.boss = self
				bullet.spawn = rotater.get_children()[s]
		clockwise = !clockwise

func phase_4_state_1_2():
	set_spawn_points(18, 20, rotater_2)
	var new_rotation = rotater_2.rotation_degrees + 9 
	rotater_2.rotation_degrees = fmod(new_rotation, 360)
	await wait(0.2)
	for s in rotater_2.get_children():
		var bullet = boss_proj.instantiate()
		get_tree().root.add_child(bullet)
		bullet.get_node("Sprite2D").texture = load("res://assets/proj_boule.png")
		bullet.proj_speed = 150
		bullet.position = s.global_position
		bullet.rotation = s.global_rotation

func phase_4_spellcard():
	# s'occupe des papillons qui se fragmentent en trainée, des bullets qui se fractionnent en trainée et des giga bullets
	await wait(1.5)
	#Partie 1 : papilons qui se frag en traine (+ léger mouv en spirale ou rotation) de 30 proj max et se frag en trois après 3 sec
	for i in range(8):
		for s in rotater.get_children():
			var bullet = phase4spellcard1_proj.instantiate()
			get_tree().root.add_child(bullet)
			if i == 2 or i == 3 or i == 6 or i == 7:
				bullet.clockwise = false
			bullet.spawn = s
			bullet.boss = self
			bullet.radius_growth = 160
			bullet.position = s.global_position
			bullet.rotation = s.global_rotation
		await wait(0.2)
	clockwise = ! clockwise
	await wait(1.5)
	
	
	#partie 4 bonus : laser
	
	laser_count += 1
	set_spawn_points(min(4+(2*laser_count), 24),20, laser_rotater)
	for s in laser_rotater.get_children():
		var bullet = laser_proj.instantiate()
		get_tree().root.add_child(bullet)
		bullet.position = s.global_position
		bullet.rotation = s.global_rotation
	
	#Partie 2 : bullets qui se frag en traine (6 salves rapides (concentrés) de 35-40 proj, décalées entre elles et se frag en 3
	for i in range(6):
		var new_rotation = rotater_2.rotation_degrees + 5
		rotater_2.rotation_degrees = fmod(new_rotation, 360)
		for s in rotater_2.get_children():
			var bullet = boss_proj.instantiate()
			get_tree().root.add_child(bullet)
			bullet.position = s.global_position
			bullet.rotation = s.global_rotation
			bullet.frag()
		await wait(0.2)
	await wait(1.5)
	
	#Partie 3 : Giga bullets (1 salve de gigabullet, se frag en 3 après 2-3 sec)
	
	for s in flower_rotater.get_children():
		var bullet = boss_proj.instantiate()
		get_tree().root.add_child(bullet)
		bullet.get_node("Timer").wait_time = 1.5
		bullet.get_node("Sprite2D").texture = load("res://assets/projectiles/proj_boule.png")
		bullet.scale = Vector2 (2,2)
		bullet.proj_speed = 50
		bullet.position = s.global_position
		bullet.rotation = s.global_rotation
		bullet.frag()
	await wait(1)


func wait(time):
	$AttackTimer.wait_time = time
	$AttackTimer.start()
	await $AttackTimer.timeout


func _on_area_2d_area_entered(area):
	if area.get_parent().is_in_group("Projectile"):
		if !invincible:
			if spellcard_activated:
				current_boss_health = max(0, current_boss_health - SPELLCARD_DAMAGE) 
				area.owner.queue_free()
			else:
				current_boss_health = max(0, current_boss_health - BASE_DAMAGE) 
				area.owner.queue_free()
