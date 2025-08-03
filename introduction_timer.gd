extends Node

@export var next_level : PackedScene

@onready var sophon_countdown = $SophonCountdown
@onready var sophon_timer = $VBoxContainer/SophonTimer
@onready var whats_happening_timer = $WhatsHappeningTimer
@onready var thoughts = $Thoughts

var time_left = 43200000
var on_screen_text = [[4, "Press Enter to skip intro...", 240, 170, Color.BLACK, Color.WHITE], 
[3, "what's happening?", 30, 40, Color.BLACK, Color.WHITE], 
[1, "I can't get this timer...", 30, 50, Color.BLACK, Color.WHITE],
[2, "I can't get this timer... out of my vision", 30, 50, Color.BLACK, Color.WHITE],
[2.5, "", 30, 40, Color.WHITE, Color.BLACK],
[1, "What?", 30, 100, Color.BLACK, Color.WHITE],
[1, "Even looking directly at the sun", 30, 100, Color.BLACK, Color.WHITE],
[3, "Even looking directly at the sun\n Didn't make it go away!!", 30, 100, Color.BLACK, Color.WHITE],]

var i = 0

func time_convert(time_in_sec):
	var seconds = time_in_sec%60
	var minutes = (time_in_sec/60)%60
	var hours = (time_in_sec/60)/60
	
	#returns a string with the format "HH:MM:SS"
	return "%02d:%02d:%02d" % [hours, minutes, seconds]

# Called when the node enters the scene tree for the first time.
func _ready():
	RenderingServer.set_default_clear_color(Color.BLACK)
	whats_happening_timer.set_wait_time(on_screen_text[0][0])
	thoughts.set_as_top_level(true)
	thoughts.text = on_screen_text[i][1]
	thoughts.set_position(Vector2(on_screen_text[i][2], on_screen_text[i][3]))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	time_left = int(sophon_countdown.get_time_left())
	sophon_timer.text = time_convert(time_left)
	if Input.is_action_pressed("ui_accept"):
		get_tree().change_scene_to_file("res://start_menu.tscn")

func _on_whats_happening_timer_timeout():
	if i == 0:
		thoughts.add_theme_font_override("font", load("res://Gamegirl Classic Regular.ttf"))
	
	i += 1
	
	if i < len(on_screen_text):
		whats_happening_timer.set_wait_time(on_screen_text[i][0])
		whats_happening_timer.start()
		thoughts.text = on_screen_text[i][1]
		thoughts.set_position(Vector2(on_screen_text[i][2], on_screen_text[i][3]))
		thoughts.add_theme_color_override("font_color", on_screen_text[i][5])
		sophon_timer.add_theme_color_override("font_color", on_screen_text[i][5])
		RenderingServer.set_default_clear_color(on_screen_text[i][4])
	else:
		get_tree().change_scene_to_file("res://start_menu.tscn")

