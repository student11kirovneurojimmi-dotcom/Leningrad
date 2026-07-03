extends Area2D

@onready var sprite: Sprite2D = $Sprite2D

var collected = false

func _ready() -> void:
	# Подключаем сигнал подбора
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	
	# Анимация вращения (опционально)
	if sprite:
		sprite.rotation_degrees = 0

func _process(delta: float) -> void:
	# Вращение монетки
	if sprite and not collected:
		sprite.rotation_degrees += 180 * delta

func _on_body_entered(body: Node2D) -> void:
	if collected:
		return
	
	if body.is_in_group("player"):
		collected = true
		print(" Монетка собрана!")
		
		# Вызываем функцию добавления монетки у игрока
		if body.has_method("add_coin"):
			body.add_coin()
		
		# Эффект исчезновения
		if sprite:
			sprite.modulate = Color(1, 1, 1, 0)
		
		# Удаляем монетку
		queue_free()
