extends CanvasLayer 

@export var label: Label 
@export var name_label: Label

var item_count: int = 0 

func _ready() -> void: 
	Global.item_collected.connect(_on_item_collected) 
	name_label.text = Global.player_name
# Функция что вызывается при обновление сигнала item_collected 
func _on_item_collected(item_name: String) -> void: 
	if item_name == 'mushrooms': 
		item_count += 1 
		label.text = str(item_count)
