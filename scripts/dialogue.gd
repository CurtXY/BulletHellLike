extends Control

var typing : bool 

var dialogs = [
	{"text": "You're too late...", "left": "res://assets/PlayerDialog.png", "right": "res://assets/BossDialog.png", "side": "right"},
	{"text": "There's still time.", "left": "res://assets/PlayerDialog.png", "right": "res://assets/BossDialog.png", "side": "left"},
	{"text": "5 minutes... That's all you have.", "left": "res://assets/PlayerDialog.png", "right": "res://assets/BossDialog.png", "side": "right"},
	{"text": "That's plenty.", "left": "res://assets/PlayerDialog.png", "right": "res://assets/BossDialog.png", "side": "left"},
	{"text": "Why...why won't you LEAVE ME ALONE !", "left": "res://assets/PlayerDialog.png", "right": "res://assets/BossDialog.png", "side": "right"}
]

var current_dialogue_index = 0
@onready var text_label = $DialogBox/Panel/DialogText
@onready var portrait_left = $DialogBox/PlayerDialog
@onready var portrait_right = $DialogBox/BossDialog

# Called when the node enters the scene tree for the first time.
func _ready():
	var tween = get_tree().create_tween()
	tween.tween_property($Boss, "position", Vector2(552, 96), 2)
	await get_tree().create_timer(2.5).timeout
	dialog(current_dialogue_index)

func dialog(index):
	$DialogBox/Panel.visible = true
	if index >= dialogs.size():
		get_tree().change_scene_to_file("res://scenes/main.tscn")
		return
	var data = dialogs[index]
	
	# Afficher le texte progressivement
	show_text_slowly(data.text)
	
	# Changer les portraits
	portrait_left.texture = load(data.left)
	portrait_right.texture = load(data.right)
	
	# Mettre en avant le personnage qui parle
	if data.side == "left":
		portrait_left.modulate = Color(1,1,1,1)  # Visible
		portrait_right.modulate = Color(1,1,1,0.5)  # Assombri
	else:
		portrait_left.modulate = Color(1,1,1,0.5)
		portrait_right.modulate = Color(1,1,1,1)

func show_text_slowly(full_text):
	typing = true
	text_label.text = ""
	for i in range(full_text.length()):
		text_label.text += full_text[i]
		await get_tree().create_timer(0.025).timeout  # Temps entre chaque lettre
		if !typing:
			text_label.text = full_text
			break
	
	typing = false


func _input(event):
	if event.is_action_pressed("shoot"):
		if typing:
			typing = false
		else:
			current_dialogue_index += 1
			dialog(current_dialogue_index)



