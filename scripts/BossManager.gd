extends Node

enum States {PHASE_3_STATE_1, PHASE_3_SPELLCARD, PHASE_4_STATE_1, PHASE_4_SPELLCARD, PHASE_1_STATE_1, PHASE_1_SPELLCARD, PHASE_2_STATE_1, PHASE_2_SPELLCARD}

enum Position {ONE, TWO, THREE, ONE_DOWN}

var current_state : States = States.PHASE_1_STATE_1

var current_position : Position = Position.ONE

var state_ongoing: bool

var dual_mode : bool = true

var timer_started: bool = false

var clockwise: bool = true

var spawn_points_set: bool = false

var global_attack_count : int = 0

var laser_count : int = 0

@onready var boss_node = $"../Boss"

func _ready():
	state_ongoing = false
	move_to_position_one()
	

func _physics_process(delta):
	# state ou tire double bullet de 4 spawn points
	if current_state == States.PHASE_1_STATE_1 and !state_ongoing:
		state_ongoing = true
		
		if !spawn_points_set:
			boss_node.set_spawn_points(4, 20, boss_node.rotater)
			spawn_points_set = true
		
		boss_node.rotate_speed = 300
		if clockwise:
			var new_rotation = boss_node.rotater.rotation_degrees + boss_node.rotate_speed * delta
			boss_node.rotater.rotation_degrees = fmod(new_rotation, 360)
		else:
			var new_rotation = boss_node.rotater.rotation_degrees - boss_node.rotate_speed * delta
			boss_node.rotater.rotation_degrees = fmod(new_rotation, 360)
		
		phase_1_state_1()
		
		if boss_node.spellcard_activated:
			boss_node.invincible = true
			clear_stage()
			state_ongoing = true
			current_state = States.PHASE_1_SPELLCARD
			spawn_points_set = false
			global_attack_count = 0
			move_to_position_one()
			await wait(2)
			state_ongoing = false
			boss_node.invincible = false
		 
	if current_state == States.PHASE_1_SPELLCARD and !state_ongoing:
		state_ongoing = true
		if !spawn_points_set:
			boss_node.set_spawn_points(8, 5, boss_node.rotater)
			boss_node.set_spawn_points(8, 5, boss_node.rotater_2)
			spawn_points_set = true
		boss_node.rotate_speed = 300
		var new_rotation = boss_node.rotater.rotation_degrees + boss_node.rotate_speed * delta
		boss_node.rotater.rotation_degrees = fmod(new_rotation, 360)
		var new_rotation_2 = boss_node.rotater_2.rotation_degrees - boss_node.rotate_speed * delta
		boss_node.rotater_2.rotation_degrees = fmod(new_rotation_2, 360)
		
		phase_1_spellcard_attack()
	
	if current_state == States.PHASE_2_STATE_1 and !state_ongoing:
		state_ongoing = true
		if !spawn_points_set:
			boss_node.set_spawn_points(50, 5, boss_node.rotater)
			spawn_points_set = true
		if boss_node.finished == true:
			phase_2_state_1_attack()
			if boss_node.spellcard_activated:
				boss_node.invincible = true
				state_ongoing = true
				clear_stage()
				boss_node.finished = false
				current_state = States.PHASE_2_SPELLCARD
				spawn_points_set = false
				global_attack_count = 0
				move_to_position_one()
				await wait(2)
				state_ongoing = false
				boss_node.invincible = false  
				
	
	if current_state == States.PHASE_2_SPELLCARD and !state_ongoing:
		#if !spawn_points_set:
			#boss_node.set_spawn_points(20, 10, boss_node.flower_rotater)
			#spawn_points_set = true
		state_ongoing = true
		
		if $"..".healthbar2_down:
			boss_node.invincible = true         
			state_ongoing = true
			clear_stage()
			current_state = States.PHASE_3_STATE_1
			global_attack_count = 0
			await wait(2)
			spawn_points_set = false
			timer_started = false
			boss_node.spellcard_activated = false
			state_ongoing = false
			boss_node.invincible = false
		
		phase_2_spellcard_attack()
		
		
		
	#if current_state == States.BASIC_ATTACK and !state_ongoing:
		#state_ongoing = true
		#basic_attack()
	#
	#if current_state == States.GLOBAL_ATTACK and !state_ongoing:
		#state_ongoing = true
		#var new_rotation = boss_node.rotater.rotation_degrees + boss_node.rotate_speed * delta
		#boss_node.rotater.rotation_degrees = fmod(new_rotation, 360)
		#var new_rotation_2 = boss_node.rotater_2.rotation_degrees - boss_node.rotate_speed * delta
		#boss_node.rotater_2.rotation_degrees = fmod(new_rotation_2, 360)
		#global_attack()
	#
	#if current_state == States.FLOWER_ATTACK and !state_ongoing:
		#state_ongoing = true
		#var new_rotation = boss_node.flower_rotater.rotation_degrees + boss_node.rotate_speed * delta
		#boss_node.flower_rotater.rotation_degrees = fmod(new_rotation, 360)
		#flower_attack()
	
	if current_state == States.PHASE_3_STATE_1 and !state_ongoing:
		state_ongoing = true
		
		if boss_node.spellcard_activated:
			boss_node.invincible = true
			state_ongoing = true
			clear_stage()
			boss_node.finished = false
			current_state = States.PHASE_3_SPELLCARD
			spawn_points_set = false
			global_attack_count = 0
			move_to_position_one()
			await wait(2)
			state_ongoing = false
			boss_node.invincible = false
			return
		
		phase_3_state_1_attack()
	
	if current_state == States.PHASE_3_SPELLCARD and !state_ongoing:
		state_ongoing = true
		
		if !timer_started:
			$attack3.autostart = true
			$attack3.start()
			timer_started = true
		
		phase_3_spellcard_attack()
		
	if current_state == States.PHASE_4_STATE_1 and !state_ongoing:
		if current_position != Position.ONE_DOWN:
			state_ongoing = true
			move_to_position_one_down()
			state_ongoing = false
		else:
			state_ongoing = true
			
			if !spawn_points_set:
				boss_node.set_spawn_points(18, 20, boss_node.rotater)
				spawn_points_set = true
			if !timer_started:
				$attack4.autostart = true
				$attack4.start()
				timer_started = true 
			
			phase_4_state_1_attack_2()
			
			if boss_node.spellcard_activated:
				state_ongoing = true
				boss_node.invincible = true
				clear_stage()
				boss_node.finished = false
				current_state = States.PHASE_4_SPELLCARD
				spawn_points_set = false
				global_attack_count = 0
				move_to_position_one()
				await wait(2)
				state_ongoing = false
				boss_node.invincible = false
				
	
	if current_state == States.PHASE_4_SPELLCARD and !state_ongoing:
		state_ongoing = true
		
		if !spawn_points_set:
			boss_node.set_spawn_points(28, 20, boss_node.rotater)
			boss_node.set_spawn_points(35, 20, boss_node.rotater_2)
			boss_node.set_spawn_points(30, 20, boss_node.flower_rotater)
			#boss_node.set_spawn_points(24, 20, boss_node.laser_rotater)
			spawn_points_set = true
		
		
		
		phase_4_spellcard_attack()
		
	
func wait(time):
	$"../ManagerTimer".wait_time = time
	$"../ManagerTimer".start()
	await $"../ManagerTimer".timeout


				
func phase_1_state_1():
	boss_node.phase_1_state_1()
	await wait(0.001)
	global_attack_count += 1
	state_ongoing = false
	if global_attack_count >= 80:
		state_ongoing = true
		global_attack_count = 0
		if current_position == Position.ONE:
			move_to_position_two()
			clockwise = false
		elif current_position == Position.TWO:
			move_to_position_three()
		elif current_position == Position.THREE:
			move_to_position_one()
			clockwise = true
		await wait(1.5)
		state_ongoing = false

func phase_1_spellcard_attack():
	boss_node.global_attack()
	await wait(0.2)
	if $"..".healthbar1_down:
		boss_node.invincible = true
		state_ongoing = true
		clear_stage()
		global_attack_count = 0
		await wait(2)
		current_state = States.PHASE_2_STATE_1
		spawn_points_set = false
		boss_node.spellcard_activated = false
		state_ongoing = false
		boss_node.invincible = false 
	state_ongoing = false

func phase_2_state_1_attack():
	if boss_node.finished == true and boss_node.on_motion == false:
		boss_node.on_motion = true
		if current_position == Position.ONE:
			move_to_position_two()
		elif current_position == Position.TWO:
			move_to_position_three()
		elif current_position == Position.THREE:
			move_to_position_one()
	
	await wait(0.75)
	
	boss_node.phase_2_state_1()
	
	boss_node.on_motion = false
	boss_node.finished = true
	if boss_node.spellcard_activated:
		await wait(0.1)
	else:
		await wait(5)
	state_ongoing = false
	

func phase_2_spellcard_attack():
	if $"..".healthbar2_down:
		return
	if boss_node.finished:
		boss_node.phase_2_spellcard() 
		#if $"..".healthbar2_down:
			#boss_node.invincible = true         
			#state_ongoing = true
			#clear_stage()
			#current_state = States.PHASE_3_STATE_1
			#global_attack_count = 0
			#await wait(2)
			#spawn_points_set = false
			#timer_started = false
			#boss_node.spellcard_activated = false
			#state_ongoing = false
			#boss_node.invincible = false
		await wait(2.5) 
		if $"..".healthbar2_down:
			clear_stage()
			return
		await wait(4)
		boss_node.finished = true
		state_ongoing = false

func phase_3_state_1_attack():
	if boss_node.spellcard_activated:
		boss_node.invincible = true
		state_ongoing = false
		return
	for i in range(5):
		await wait(1)
		boss_node.phase_3_state_1()
		if boss_node.spellcard_activated:
			boss_node.invincible  = true
			state_ongoing = false
			return
	await wait(1)
	if current_position == Position.ONE:
		move_to_position_two()
	elif current_position == Position.TWO:
		move_to_position_three()
	elif current_position == Position.THREE:
		move_to_position_one()
	if boss_node.spellcard_activated:
		boss_node.invincible = true
		state_ongoing = false
		return
	await wait(2)
	state_ongoing = false

func phase_3_spellcard_attack():
	boss_node.phase_3_spellcard()
	await wait(0.05)
	if $"..".healthbar3_down:
			boss_node.invincible = true
			state_ongoing = true
			clear_stage()
			global_attack_count = 0
			current_state = States.PHASE_4_STATE_1
			await wait(2)
			spawn_points_set = false
			timer_started = false
			boss_node.spellcard_activated = false
			state_ongoing = false
			boss_node.invincible = false
	state_ongoing = false

func phase_3_spellcard_attack_2():
	boss_node.phase_3_spellcard_2($"../Player")
	state_ongoing = false

func phase_4_state_1_attack():
	boss_node.phase_4_state_1()
	state_ongoing = false

func phase_4_state_1_attack_2():
	boss_node.phase_4_state_1_2()
	await wait(0.3)
	state_ongoing = false

func phase_4_spellcard_attack():
	boss_node.phase_4_spellcard()
	await wait(9)
	state_ongoing = false

func flower_attack():
	boss_node.flower_attack()
	global_attack_count += 1
	await wait(0.2)
	state_ongoing = false
	if global_attack_count >= 80:
		state_ongoing = true
		global_attack_count = 0
		await wait(2)
		#current_state = States.BASIC_ATTACK
		state_ongoing = false
	
func move_to_position_one():
	var new_boss_pos = Vector2(616, 180)
	var tween = get_tree().create_tween()
	tween.tween_property(boss_node, "position", new_boss_pos, 0.5)
	current_position = Position.ONE
	await wait(1)

func move_to_position_two():
	var new_boss_pos = Vector2(850, 200)
	var tween = get_tree().create_tween()
	tween.tween_property(boss_node, "position", new_boss_pos, 0.5)
	current_position = Position.TWO
	await wait(1)

func move_to_position_three():
	var new_boss_pos = Vector2(380, 220)
	var tween = get_tree().create_tween()
	tween.tween_property(boss_node, "position", new_boss_pos, 0.5)
	current_position = Position.THREE
	await wait(1)

func move_to_position_one_down():
	var new_boss_pos = Vector2(616, 300)
	var tween = get_tree().create_tween()
	tween.tween_property(boss_node, "position", new_boss_pos, 0.5)
	current_position = Position.ONE_DOWN
	await wait(1)

func _on_attack_3_timeout():
	if current_state == States.PHASE_3_SPELLCARD:
		if current_position == Position.ONE:
			move_to_position_two()
		elif current_position == Position.TWO:
			move_to_position_three()
		elif current_position == Position.THREE:
			move_to_position_one()
		await wait(0.5)
		phase_3_spellcard_attack_2()

func _on_attack_4_timeout():
	if current_state == States.PHASE_4_STATE_1:
		phase_4_state_1_attack()

func clear_stage():
	var proj_array = get_tree().get_nodes_in_group("BossProj")
	for i in proj_array:
		i.queue_free()
