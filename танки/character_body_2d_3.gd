extends CharacterBody2D  # Или StaticBody2D если мина неподвижна

@onready var sprite: Sprite2D = $Sprite2D  # Или AnimatedSprite2D если есть анимация
@onready var hitbox: Area2D = $Hitbox

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var exploded = false

func _ready() -> void:
	randomize()  # Для случайных чисел
	
	print("🔍 === ПРОВЕРКА МИНЫ ===")
	
	if hitbox:
		print("✅ Hitbox мины найден")
		print("   Monitoring: ", hitbox.monitoring)
		print("   Collision layer: ", hitbox.collision_layer)
		print("   Collision mask: ", hitbox.collision_mask)
		
		# Подключаем сигнал
		if not hitbox.body_entered.is_connected(_on_hitbox_body_entered):
			hitbox.body_entered.connect(_on_hitbox_body_entered)
			print("✅ Сигнал body_entered подключен")
		else:
			print("️ Сигнал уже был подключен")
	else:
		print("❌ Hitbox НЕ найден! Добавьте Area2D с именем Hitbox")
	
	print("🔍 ===================\n")

func _physics_process(delta: float) -> void:
	# Если мина на CharacterBody2D - добавляем гравитацию
	if not is_on_floor():
		velocity.y += gravity * delta
		move_and_slide()

# Игрок наступил на мину
func _on_hitbox_body_entered(body: Node2D) -> void:
	# Игнорируем саму мину
	if body == self:
		return
	
	# Защита от двойного срабатывания
	if exploded:
		return
	
	if body.is_in_group("player"):
		exploded = true
		print("💥 МИНА СРАБОТАЛА! Тело: ", body.name)
		
		# Случайное направление: -1 (влево) или 1 (вправо)
		var random_dir = 1.0 if randi() % 2 == 0 else -1.0
		print("   Направление отлёта: ", "ВЛЕВО" if random_dir < 0 else "ВПРАВО")
		
		# Вызываем специальную функцию смерти от мины
		if body.has_method("die_mine"):
			body.die_mine(random_dir)
		elif body.has_method("die"):
			# Запасной вариант, если нет die_mine
			body.die(random_dir * 2.5)
		else:
			get_tree().reload_current_scene()
		
		# Эффект взрыва (опционально - мигание перед удалением)
		if sprite:
			sprite.modulate = Color(1.0, 0.5, 0.0)  # Оранжевый
		
		# Удаляем мину с небольшой задержкой
		await get_tree().create_timer(0.1).timeout
		queue_free()
	else:
		print("❌ Это не игрок (нет в группе 'player')")


func _on_area_2d_body_entered(body: Node2D) -> void:
	pass
