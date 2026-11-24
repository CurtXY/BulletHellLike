extends Node2D

@onready var boss = $Boss

var transition_ongoing: bool = false

var healthbar1_down :bool = false
var healthbar2_down :bool = false
var healthbar3_down :bool = false
var healthbar4_down :bool = false

# Called when the node enters the scene tree for the first time.
func _ready():
	for i in $CanvasLayer/BossHealthBars.get_children():
		i.max_value = $Boss.current_boss_health
	$CanvasLayer/TimerLabel.text = time_to_minutes_secs_mili($CanvasLayer/Timer.wait_time)
	$CanvasLayer/GameOverScreen.visible = false
	$CanvasLayer/VictoryScreen.visible = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	update_player_lives_and_bombs()
	if !transition_ongoing:
		for i in $CanvasLayer/BossHealthBars.get_children():
			i.value = $Boss.current_boss_health
		update_boss_lives()
	$CanvasLayer/TimerLabel.text = time_to_minutes_secs_mili($CanvasLayer/Timer.time_left)
	if $Player.hits_left == 0:
		$CanvasLayer/GameOverScreen.visible = true
		get_tree().paused = true
	
	if $CanvasLayer/BossHealthBars/BossHealthBar4.value == 0:
		$CanvasLayer/VictoryScreen.visible = true
		get_tree().paused = true
	
	if boss.current_boss_health <= 1000 and !boss.spellcard_activated:
		boss.spellcard_activated = true

func time_to_minutes_secs_mili(time : float):
	var mins = int(time) / 60
	time -= mins * 60
	var secs = int(time) 
	if str(secs).length() == 1:
		return "0" + str(mins) + ":0" + str(secs)
	return "0" + str(mins) + ":" + str(secs)


func _on_timer_timeout():
	$CanvasLayer/GameOverScreen.visible = true
	get_tree().paused = true
	


func _on_restart_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()
	


func _on_rage_quit_pressed():
	get_tree().quit()

func update_boss_lives():
	if $CanvasLayer/BossHealthBars/BossHealthBar1.value == 0 and boss.current_boss_health == 0:
		transition_ongoing = true
		$"CanvasLayer/BossLife/4".visible = false
		$CanvasLayer/BossHealthBars/BossHealthBar1.visible = false
		$CanvasLayer/BossHealthBars/BossHealthBar2.visible = true
		boss.current_boss_health = boss.BOSS_HEALTH
		healthbar1_down = true
		# await $BossManager.wait(1)
		transition_ongoing = false
		$CanvasLayer/BossHealthBars/BossHealthBar1.min_value = 1
	
	if $CanvasLayer/BossHealthBars/BossHealthBar2.value == 0 and boss.current_boss_health == 0:
		transition_ongoing = true
		$"CanvasLayer/BossLife/3".visible = false
		$CanvasLayer/BossHealthBars/BossHealthBar2.visible = false
		$CanvasLayer/BossHealthBars/BossHealthBar3.visible = true
		boss.current_boss_health = boss.BOSS_HEALTH
		healthbar2_down = true
		#await $BossManager.wait(1)
		transition_ongoing = false
		$CanvasLayer/BossHealthBars/BossHealthBar2.min_value = 1
	
	if $CanvasLayer/BossHealthBars/BossHealthBar3.value == 0 and boss.current_boss_health == 0:
		transition_ongoing = false
		$"CanvasLayer/BossLife/2".visible = false
		$CanvasLayer/BossHealthBars/BossHealthBar3.visible = false
		$CanvasLayer/BossHealthBars/BossHealthBar4.visible = true
		boss.current_boss_health = boss.BOSS_HEALTH
		healthbar3_down = true
		#await $BossManager.wait(1)
		transition_ongoing = false
		$CanvasLayer/BossHealthBars/BossHealthBar3.min_value = 1
		$CanvasLayer/BossHealthBars/BossHealthBar4.min_value = 0

func update_player_lives_and_bombs():
	if $Player.bomb_uses == 2:
		$"CanvasLayer/BombsLeft/3".visible = false
	if $Player.bomb_uses == 1:
		$"CanvasLayer/BombsLeft/2".visible = false
	if $Player.bomb_uses == 0:
		$"CanvasLayer/BombsLeft/1".visible = false
	
	if $Player.hits_left == 2:
		$"CanvasLayer/PlayerLives/3".visible = false
	if $Player.hits_left == 1:
		$"CanvasLayer/PlayerLives/2".visible = false
	if $Player.hits_left == 0:
		$"CanvasLayer/PlayerLives/1".visible = false


func _on_area_2d_area_exited(area):
	area.get_parent().queue_free()
