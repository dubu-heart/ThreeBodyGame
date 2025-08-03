extends CanvasLayer

@onready var animation_player = $AnimationPlayer
@onready var text_label = $ColorRect/CenterContainer/TextLabel

func fade_from_black():
	animation_player.play("fade_from_black")
	await animation_player.animation_finished
	
func fade_to_black():
	animation_player.play("fade_to_black")
	await animation_player.animation_finished
