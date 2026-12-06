extends CharacterBody2D

enum {
	MOVE,
	ATTACK,
	DAMAGE,
	DEATH
}

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

const SPEED = 300.0
const JUMP_VELOCITY = -400.0

var gold = 0
var health = 100
var state = MOVE
var is_dead = false
var player_pos

@onready var anim = $AnimatedSprite2D

func _ready() -> void:
	Signals.connect("enemy_attack", Callable(self, "_on_damage_received"))

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta 
	if health <= 0 and not is_dead:
		health = 0
		is_dead = true
		state = DEATH
		death_state()
	
	match state:
		MOVE: move_state()
		ATTACK: attack_state()
		DAMAGE: damage_state()
	
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	if Input.is_action_just_pressed("Attack"):
		state = ATTACK
	
	

	move_and_slide()
	
	player_pos = self.position
	Signals.emit_signal("player_position_update", player_pos)

func move_state():
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("Left", "Right")
	if direction:
		velocity.x = direction * SPEED
		if velocity.y == 0:
			anim.play("Run")
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		if velocity.y == 0:
			anim.play("Idle")
	if direction == -1:
		$AnimatedSprite2D.flip_h = true
		
	elif direction == 1:
		$AnimatedSprite2D.flip_h = false

func attack_state():
	velocity.x = 0
	anim.play("Attack")
	await anim.animation_finished
	state = MOVE
	
func damage_state():
	velocity.x = 0
	anim.play("Damage")
	await anim.animation_finished
	state = MOVE
	
func _on_damage_received(enemy_damage):
	health -= enemy_damage
	if health <= 0:
		health = 0
		state = DEATH
	else:
		state = DAMAGE
	

func death_state():
	velocity.x = 0
	anim.play("Death")
	await anim.animation_finished 
	
	get_tree().change_scene_to_file("res://menu.tscn")
	queue_free()
