extends Label


var faded : bool = false


func fade_text():
	var tween = get_tree().create_tween()
	
	# Faire disparaître en 1 seconde
	if !faded:
		tween.tween_property(self, "modulate:a", 0, 1)
		#await get_tree().create_timer(1).timeout
		faded = true
	
	# Faire réapparaître en 1 seconde
	elif faded:
		tween.tween_property(self, "modulate:a", 1, 1)
		#await get_tree().create_timer(1).timeout
		faded = false
	
	# Relancer en boucle


func _on_timer_timeout():
	fade_text()
