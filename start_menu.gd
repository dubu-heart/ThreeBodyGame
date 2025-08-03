extends CenterContainer

@onready var start_game_button = $VBoxContainer/StartGameButton
@onready var dehydrate_label = $CanvasLayer/Dehydrate/CenterContainer/DehydrateLabel
@onready var dehydrate = $CanvasLayer/Dehydrate

func _ready():
	RenderingServer.set_default_clear_color(Color.BLACK)
	start_game_button.grab_focus()


func _on_start_game_button_pressed():
	dehydrate_label.text = "1: A Tale of Three Eras"
	await LevelTransition.fade_to_black()
	dehydrate.visible = true
	await LevelTransition.fade_from_black()
	await get_tree().create_timer(2).timeout
	await LevelTransition.fade_to_black()
	dehydrate.visible = false
	get_tree().change_scene_to_file("res://level_one.tscn")
	LevelTransition.fade_from_black()

func _on_quit_button_pressed():
	get_tree().quit()
