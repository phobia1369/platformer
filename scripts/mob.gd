extends CharacterBody2D

const SPEED = 50

var bonked = false
var direction = 1

@onready var animated_sprite = $AnimatedSprite2D


func get_stomped():
	bonked = true

func _physics_process(delta: float) -> void:
	if bonked:
		$DeathParicle.restart()
		animated_sprite.play("die")
		return
	
	velocity.x = direction * SPEED
	move_and_slide()
	
	if get_slide_collision_count():
		var collision = get_slide_collision(0)
		if collision.get_collider().is_in_group("player"):
			LevelManager.player_hit_by_mob.emit()
			
	animated_sprite.play("moving")
	
	if direction > 0:
		animated_sprite.flip_h = false
	else:
		animated_sprite.flip_h = true
	
	if is_on_wall():
		direction *= -1

func _on_animated_sprite_2d_animation_finished() -> void:
	if bonked:
		queue_free()
