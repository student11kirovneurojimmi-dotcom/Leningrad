extends CharacterBody2D

# Скорость движения врага
@export var speed = 100

# Левая и правая точка, где враг будет разворачиваться
@export var left_point = 100
@export var right_point = 500

# Направление движения: 1 = вправо, -1 = влево
var direction = 1


func _physics_process(delta):

	# Двигаем врага
	velocity.x = speed * direction

	# Применяем движение
	move_and_slide()


	# Если враг дошел до правой точки
	if position.x >= right_point:
		direction = -1 # идем назад влево


	# Если враг дошел до левой точки
	if position.x <= left_point:
		direction = 1 # идем вправо
		
