extends Node

signal inventory_updated

var inventory: Array[ItemData] = []
var active_slot_index: int = 0
var player_name: String = "Игрок"

@export var max_inventory_size: int = 6

func add_item(item: ItemData) -> bool:
	if item == null:
		return false
		
	# 1. Проверяем, есть ли уже такой предмет в инвентаре (по имени)
	for existing_item in inventory:
		if existing_item.name == item.name:
			existing_item.amount += 1
			inventory_updated.emit()
			return true
			
	# 2. Если предмета нет, проверяем лимит ячеек инвентаря
	if inventory.size() < max_inventory_size:
		var new_item = item.duplicate()
		new_item.amount = 1
		inventory.append(new_item)
		inventory_updated.emit()
		return true
		
	return false

# Сетевая функция для синхронизации подбора между окнами
@rpc("authority", "call_local", "reliable")
func sync_add_item(res_path: String) -> void:
	if res_path != "" and ResourceLoader.exists(res_path):
		var data = load(res_path) as ItemData
		add_item(data)
