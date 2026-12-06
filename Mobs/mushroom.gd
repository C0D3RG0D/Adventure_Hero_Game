extends CharacterBody2D

enum {
	IDLE,
	ATTACK,
	CHASE
}

var state: int = 0:
	set(value): 
		state = value
		match state:
			IDLE: idle_state()
			ATTACK: attack_state()

@onready var anim = $AnimatedSprite2D

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var player
var direction
var damage = 20

func _ready() -> void:
	Signals.connect("player_position_update", Callable(self, "_on_player_position_update"))
	$AttackDirection/DamageBox/HitBox/CollisionShape2D.disabled = true

func _physics_process(_delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * _delta 
	if state == CHASE:
		chase_state()
		
	move_and_slide()

func _on_player_position_update(player_pos):
	player = player_pos

func _on_attack_range_body_entered(_body: Node2D) -> void:
	state = ATTACK
	
func idle_state():
	anim.play("Idle")
	await get_tree().create_timer(1).timeout
	$AttackDirection/AttackRange/CollisionShape2D.set_deferred("disabled", false)
	state = CHASE

func attack_state():
	anim.play("Attack")
	
	# Ждём, пока пройдёт замах (кадры 0–5) и наступит 6-й кадр удара
	while anim.animation == "Attack" and anim.frame < 6:
		await anim.frame_changed
		
	# Включаем хитбокс ровно на 6-м кадре
	if anim.animation == "Attack":
		$AttackDirection/DamageBox/HitBox/CollisionShape2D.set_deferred("disabled", false)
		
	# Ждём конца анимации (кадр 7) и выключаем хитбоксы
	await anim.animation_finished
	$AttackDirection/DamageBox/HitBox/CollisionShape2D.set_deferred("disabled", true)
	$AttackDirection/AttackRange/CollisionShape2D.set_deferred("disabled", true)
	state = IDLE

	
func chase_state():
	direction = (player - self.position).normalized()
	if direction.x < 0:
		anim.flip_h = true
		$AttackDirection.rotation_degrees = 180
	else:
		anim.flip_h = false
		$AttackDirection.rotation_degrees = 0


func _on_hit_box_area_entered(_area: Area2D) -> void:
	Signals.emit_signal("enemy_attack", damage)
	
	
	 
