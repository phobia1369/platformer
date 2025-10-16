extends CharacterBody2D

@export var fall_death = 800
@export var jump_force = 400
@export var speed = 100

const GRAVITY = 1200

var is_dead = false
var is_invincible = false 

@onready var animated_sprite = $AnimatedSprite2D
@onready var immunity_timer = $Timer 

func _ready() -> void:
	LevelManager.player_hit_by_mob.connect(die)

func _physics_process(delta: float) -> void:
	if global_position.y > fall_death:
		die()
	
	if is_dead:
		return
	
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = -jump_force
		$JumpParticle.restart()
		
	var direction = Input.get_axis("move_left", "move_right")
	velocity.x = direction * speed
	

	var was_in_air = not is_on_floor()

	
	move_and_slide()

	
	if was_in_air and is_on_floor():
		$JumpParticle.restart()
		var collision = get_last_slide_collision()
		if collision and collision.get_collider().is_in_group("mob"):
			collision.get_collider().get_stomped()
			velocity.y = -jump_force * 0.75
	
	
	update_animation()
	update_visuals()

func update_animation():
	if not is_on_floor():
		animated_sprite.play("jump")
	elif velocity.x == 0:
		animated_sprite.play("idle")
		$RunParticle.emitting = false
	else:
		animated_sprite.play("run")
		$RunParticle.emitting = true

	
	if velocity.x < 0:
		animated_sprite.flip_h = true
		$RunParticle.process_material.direction  = Vector3(1, -0.5, 0)
	elif velocity.x > 0:
		animated_sprite.flip_h = false
		$RunParticle.process_material.direction = Vector3(-1, -0.5, 0)

func update_visuals():
	if is_invincible:
		animated_sprite.self_modulate.a = 0.5
	else:
		animated_sprite.self_modulate.a = 1.0

func die():
	if is_dead or is_invincible:
		return
	is_dead = true
	$DeathParticle.restart()
	set_physics_process(false)
	animated_sprite.play("dead")

func reset_player():
	is_dead = false
	set_physics_process(true)
	is_invincible = true
	immunity_timer.start()

func _on_animated_sprite_2d_animation_finished() -> void:
	if animated_sprite.animation == "dead":
		hide()
		LevelManager.game_over()

func _on_timer_timeout():
	is_invincible = false
