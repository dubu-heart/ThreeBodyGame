extends Area2D
signal era_changed

func _on_body_entered(body):
	self.set_collision_mask_value(2, false)
	era_changed.emit()
