extends CanvasLayer

@onready var grid: GridContainer = $MarginContainer/GridContainer

func _ready() -> void:
	Global.inventory_updated.connect(refresh_ui)
	refresh_ui()

func refresh_ui() -> void:
	for child in grid.get_children():
		child.queue_free()
		
	for i in range(Global.inventory.size()):
		var item = Global.inventory[i]
		var slot = Button.new()
		slot.custom_minimum_size = Vector2(26, 26)
		slot.expand_icon = true
		
		if item != null:
			slot.icon = item.icon
			slot.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			
		slot.add_theme_constant_override("icon_max_width", 14)
		
		var current_style = StyleBoxFlat.new()
		current_style.set_corner_radius_all(5)
		
		if i == Global.active_slot_index:
			current_style.bg_color = Color(0.25, 0.14, 0.22, 0.9)
			current_style.set_border_width_all(2)
			current_style.border_color = Color(1.0, 0.35, 0.75) # Ярко-розовая рамка активного слота
		else:
			current_style.bg_color = Color(0.12, 0.08, 0.12, 0.75)
			current_style.set_border_width_all(1)
			current_style.border_color = Color(0.85, 0.45, 0.68, 0.7) # Нежно-розовая обводка
			
		slot.add_theme_stylebox_override("normal", current_style)
		slot.add_theme_stylebox_override("hover", current_style)
		slot.add_theme_stylebox_override("pressed", current_style)
		slot.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		
		if item != null and item.amount > 1:
			var label = Label.new()
			label.text = str(item.amount)
			label.add_theme_font_size_override("font_size", 8)
			label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.95))
			label.position = Vector2(15, 12)
			slot.add_child(label)
			
		grid.add_child(slot)
