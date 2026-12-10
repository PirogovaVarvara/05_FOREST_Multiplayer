extends Area2D

@export var item_name: String = "Мухомор"
@export_file("*.png") var icon_path: String = ""

var is_collected: bool = false

func _ready() -> void:
	# Автоматически подключаем сигнал касания, если не подключен в редакторе
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	
	# Берем текстуру со спрайта гриба, если путь к иконке не указан вручную
	if icon_path == "" and has_node("Sprite2D") and $Sprite2D.texture:
		icon_path = $Sprite2D.texture.resource_path

func _on_body_entered(body: Node2D) -> void:
	if is_collected:
		return
		
	# Проверяем, что гриба коснулся игрок, которым управляет это окно
	if body is CharacterBody2D and body.is_multiplayer_authority():
		request_pickup.rpc_id(1)

@rpc("any_peer", "call_local", "reliable")
func request_pickup() -> void:
	# Обрабатывает только сервер
	if not multiplayer.is_server() or is_collected:
		return
		
	is_collected = true
	
	var sender_id = multiplayer.get_remote_sender_id()
	if sender_id == 0:
		sender_id = 1
		
	# Выдаем предмет игроку, который его подобрал
	Global.sync_add_item.rpc_id(sender_id, item_name, icon_path, 1)
	
	# Удаляем гриб на сервере (MultiplayerSpawner удалит его и у клиента)
	queue_free()
