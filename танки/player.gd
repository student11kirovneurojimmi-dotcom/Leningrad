extends CharacterBody2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var coin_label: Label = null

var coins = 0

const SPEED = 300.0
const JUMP_FORCE = -400.0
const GRAVITY = 1000.0

var is_dying = false
var death_direction = 0
var death_type = "normal"
var death_timer: float = 0.0

func _ready() -> void:
	add_to_group("player")
	randomize()
	
	# Ищем Label автоматически
	coin_label = get_tree().root.find_child("Label", true, false)
	if coin_label:
		coin_label.text = "Монетки: 0"
		print("✅ Label найден!")
	else:
		print("⚠️ Label НЕ найден!")
	
	update_coin_display()

func _physics_process(delta):
	if is_dying:
		death_timer += delta
		velocity.y += GRAVITY * delta
		
		if death_type == "mine":
			# МИНА: сильный отлёт
			velocity.x = death_direction * 1200.0
			anim.rotation += 0.3
			print("💥 МИНА: отлёт velocity.x = ", velocity.x)
		else:
			# ВРАГ: просто падение
			velocity.x = move_toward(velocity.x, 0, 50)
			anim.rotation += 0.05
		
		move_and_slide()
		
		# Перезагрузка через 2 секунды или при падении
		if death_timer > 2.0 or global_position.y > 1500:
			print("🔄 Перезагрузка сцены...")
			get_tree().reload_current_scene()
		return

	# Гравитация
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	# Движение
	var direction = Input.get_axis("ui_left", "ui_right")

	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	# Прыжок
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_FORCE

	# Поворот
	if direction < 0:
		anim.flip_h = true
	elif direction > 0:
		anim.flip_h = false

	# Анимации
	if not is_on_floor():
		if anim.sprite_frames.has_animation("jump"):
			if anim.animation != "jump":
				anim.play("jump")
		else:
			if anim.animation != "run":
				anim.play("run")
	else:
		if direction == 0:
			if anim.animation != "idle":
				anim.play("idle")
		else:
			if anim.animation != "run":
				anim.play("run")

	move_and_slide()


func add_coin():
	coins += 1
	print("🪙 Монетки: ", coins)
	update_coin_display()


func update_coin_display():
	if coin_label:
		coin_label.text = "Монетки: " + str(coins)


# СМЕРТЬ ОТ ВРАГА
func die(knockback_direction: float = 0.0):
	print("💀 die() вызвана! knockback_direction = ", knockback_direction)
	
	if is_dying:
		print("   Уже умирает, выходим")
		return
	
	is_dying = true
	death_type = "normal"
	death_direction = knockback_direction
	death_timer = 0.0
	velocity.x = 0
	
	anim.modulate = Color(1.0, 0.2, 0.2)
	
	if anim.sprite_frames.has_animation("death"):
		anim.play("death")
	else:
		anim.play("jump")
	
	velocity.y = -150.0
	print("   is_dying = ", is_dying)
	print("   velocity.y = ", velocity.y)


# СМЕРТЬ ОТ МИНЫ
func die_mine(knockback_direction: float):
	print("💥 die_mine() вызвана! knockback_direction = ", knockback_direction)
	
	if is_dying:
		print("   Уже умирает, выходим")
		return
	
	is_dying = true
	death_type = "mine"
	death_direction = knockback_direction
	death_timer = 0.0
	velocity.x = 0
	
	anim.modulate = Color(1.0, 0.0, 0.0)
	
	if anim.sprite_frames.has_animation("death"):
		anim.play("death")
	else:
		anim.play("jump")
	
	velocity.y = -700.0
	print("   is_dying = ", is_dying)
	print("   death_type = ", death_type)
	print("   velocity.y = ", velocity.y)
	print("   velocity.x будет = ", knockback_direction * 1200.0)
