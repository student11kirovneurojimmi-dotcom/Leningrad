extends CharacterBody2D

@export var speed: float = 100.0
@export var chase_speed: float = 180.0
@export var distance: float = 200.0
@export var chase_distance: float = 250.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: Area2D = $Hitbox

var player: CharacterBody2D

var direction: int = 1
var start_x: float
var target_x: float
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

func _ready() -> void:
	start_x = global_position.x
	target_x = start_x + distance

	player = get_tree().get_first_node_in_group("player")

	if sprite:
		sprite.play("default")

	if hitbox and not hitbox.body_entered.is_connected(_on_hitbox_body_entered):
		hitbox.body_entered.connect(_on_hitbox_body_entered)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta

	if player:
		var dist = global_position.distance_to(player.global_position)

		if dist <= chase_distance:
			if player.global_position.x > global_position.x:
				velocity.x = chase_speed
				sprite.flip_h = false
			else:
				velocity.x = -chase_speed
				sprite.flip_h = true
		else:
			velocity.x = speed * direction

			if direction == 1 and global_position.x >= target_x:
				direction = -1
			elif direction == -1 and global_position.x <= start_x:
				direction = 1

			sprite.flip_h = direction < 0

	move_and_slide()

# Игрок коснулся врага
func _on_hitbox_body_entered(body: Node2D) -> void:
	# Игнорируем самого врага
	if body == self:
		return
	
	if body.is_in_group("player"):
		# Просто падение без отбрасывания
		if body.has_method("die"):
			body.die(0.0)  # 0 = нет направления, просто падение
		else:
			get_tree().reload_current_scene()


func _on_area_2d_body_entered(body: Node2D) -> void:
	pass
