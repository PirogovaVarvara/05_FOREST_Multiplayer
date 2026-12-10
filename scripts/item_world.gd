extends Node2D

@export var item_resources: ItemData
@onready var sprite: Sprite2D = $Sprite2D

var is_collected: bool = false

func _ready() -> void:
	if item_resources and sprite:
		sprite.texture = item_resources.icon

func _on_area_2d_body_entered(body: Node2D) -> void:
	if is_collected:
		return
		
	if body is CharacterBody2D and body.is_multiplayer_authority():
		request_pickup.rpc_id(1)

@rpc("any_peer", "call_local", "reliable")
func request_pickup() -> void:
	# Обрабатывает только сервер
	if not multiplayer.is_server() or is_collected:
		return
		
	if item_resources != null:
		# Проверяем, есть ли место в инвентаре хоста
		if Global.add_item(item_resources):
			is_collected = true
			# Рассылаем остальным игрокам команду добавить этот предмет
			for peer_id in multiplayer.get_peers():
				Global.sync_add_item.rpc_id(peer_id, item_resources.resource_path)
			# Удаляем предмет со сцены у всех игроков
			remove_item.rpc()

@rpc("authority", "call_local", "reliable")
func remove_item() -> void:
	queue_free()
