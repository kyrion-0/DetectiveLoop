extends Area2D

@onready var place_point = $PlacePoint
var has_item = false
var item_in = null

var unicode = 1
var item_code = 1

func _receive_item(item):
	has_item = true
	item_in = item
	place_point.add_child(item)
	item.position = Vector2.ZERO
	item.visible = true

func _release_item():
	has_item = false
	var temp = item_in
	place_point.remove_child(item_in)
	item_in = null
	return temp
	
		
