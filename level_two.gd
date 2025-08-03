extends Node2D

@export var next_level : PackedScene

var level_time = 0.0
var start_level_msec = 0.0
var health = 100
var eras = [0.04, 0, 2]
var dehydrate_health_back = 15
var era = 0
var health_loss = 1

@onready var hint_timer = $HintTimer
@onready var hint = $CanvasLayer/Hint
@onready var health_label = $CanvasLayer/HealthLabel
@onready var level_completed = $CanvasLayer/LevelCompleted
@onready var start_in = %StartIn
@onready var start_in_label = %StartInLabel
@onready var animation_player = $AnimationPlayer
@onready var level_time_label = %LevelTimeLabel
@onready var health_timer = $HealthTimer
@onready var player = $Player
@onready var texture_progress_bar = $CanvasLayer/TextureProgressBar
@onready var dehydrate = $CanvasLayer/Dehydrate
@onready var level_tile_map = $LevelTileMap
@onready var stable = $Stable
@onready var dehydrate_label = $CanvasLayer/Dehydrate/CenterContainer/DehydrateLabel
@onready var era_label = $CanvasLayer/EraLabel
@onready var stable_bg = $StableBG
@onready var chaotic_bg = $ChaoticBG

func _ready():
	health_timer.wait_time = eras[era]
	health_label.set_text("Health: " + str(health))
	if not eras[era] == 0:
		era_label.set_text("Era: [color=red]Chaotic[/color]")
		health_timer.start()
	else:
		era_label.set_text("Era: [color=green]Stable[/color]")
	if not next_level is PackedScene:
		level_completed.next_level_button.text = "Victory Screen"
		next_level = load("res://victory_screen.tscn")
	Events.level_completed.connect(show_level_completed)
	get_tree().paused = true
	start_in.visible = true
	await LevelTransition.fade_from_black()
	if Deaths.death_count > 3:
		hint_timer.set_wait_time(6.5)
		hint_timer.start()
		hint.visible = true
	animation_player.play("countdown")
	await animation_player.animation_finished
	get_tree().paused = false
	start_level_msec = Time.get_ticks_msec()

func retry():
	await LevelTransition.fade_to_black()
	get_tree().paused = false
	get_tree().change_scene_to_file(scene_file_path)

func go_to_next_level():
	if not next_level is PackedScene: return
	dehydrate_label.text = "3: Jumping Space and Time"
	await LevelTransition.fade_to_black()
	dehydrate.visible = true
	await LevelTransition.fade_from_black()
	await get_tree().create_timer(2).timeout
	await LevelTransition.fade_to_black()
	dehydrate.visible = false
	get_tree().paused = false
	Deaths.death_count = 0
	get_tree().change_scene_to_packed(next_level)
	#	get_tree().paused = true

func _process(delta):
	level_time = Time.get_ticks_msec() - start_level_msec
	level_time_label.text = str(level_time / 1000.0)
	if health == 0:
		Deaths.death_count += 1
		retry()

func show_level_completed():
	level_completed.show()
	level_completed.retry_button.grab_focus()
	get_tree().paused = true

func _on_level_completed_next_level():
	go_to_next_level()

func _on_level_completed_retry():
	Deaths.death_count = 0
	retry()
	
func _on_health_timer_timeout():
	health -= health_loss
	health_label.set_text("Health: " + str(health))
	texture_progress_bar.value = health

func change_era():
	if not eras[era] == 0:
		era_label.set_text("Era: [color=red]Chaotic[/color]")
		level_tile_map.visible = true
		chaotic_bg.visible = true
		stable.visible = false
		stable_bg.visible = false
		health_timer.set_wait_time(eras[era])
		health_timer.start()
	else:
		era_label.set_text("Era: [color=green]Stable[/color]")
		level_tile_map.visible = false
		chaotic_bg.visible = false
		stable.visible = true
		stable_bg.visible = true
		health_timer.stop()

func _on_era_changer_era_changed():
	era += 1
	change_era()

func dehyrestore(health_back, envmult, era_change):
	if era_change:
		era += 1
		change_era()
	dehydrate_label.text = "Dehydrating!"
	get_tree().paused = true
	health_timer.stop()
	await LevelTransition.fade_to_black()
	dehydrate.visible = true
	await LevelTransition.fade_from_black()
	health += health_back
	health_timer.set_wait_time(eras[era] * envmult)
	await get_tree().create_timer(0.2).timeout
	dehydrate_label.text = "---"
	await get_tree().create_timer(0.15).timeout
	dehydrate_label.text = "Rehydrating!"
	await get_tree().create_timer(0.2).timeout
	await LevelTransition.fade_to_black()
	dehydrate.visible = false
	await LevelTransition.fade_from_black()
	get_tree().paused = false
	if not era_change:
		health_timer.start()

func _on_heart_dehydrate():
	dehyrestore(15, 3, false)

func _on_heart_2_dehydrate():
	dehyrestore(15, 1, true)

func _on_player_died():
	Deaths.death_count += 1

func _on_hint_timer_timeout():
	hint.visible = false
