extends Area2D
signal dehydrate

func _on_body_entered(body):
	queue_free()
	dehydrate.emit()
