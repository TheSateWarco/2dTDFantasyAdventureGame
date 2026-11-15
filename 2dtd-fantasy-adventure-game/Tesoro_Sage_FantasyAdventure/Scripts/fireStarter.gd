extends Node2D

@onready var groundLayer = $Ground

func _input(event):
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			var mousePosition = groundLayer.get_local_mouse_position()
			var tilePosition = groundLayer.local_to_map(mousePosition)
			if groundLayer.isFlammable(tilePosition):
				groundLayer.igniteTile(tilePosition)
