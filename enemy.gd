extends CharacterBody2D

# ========== ENEMY STATS ==========
@export var speed = 80.0
@export var health = 20.0
var max_health = 20.0

# ========== REFERENCES ==========
@onready var player = get_tree().get_first_node_in_group("player")
var knockback = Vector2.ZERO  # When hit, enemy gets pushed back

# ========== INITIALIZATION ==========
func _ready():
    add_to_group("enemy")
    max_health = health

# ========== MAIN UPDATE ==========
func _physics_process(delta):
    """Move enemy toward player"""
    if not player:
        return
    
    # Calculate direction TO the player
    var direction = (player.global_position - global_position).normalized()
    
    # Move forward while also applying knockback (from being hit)
    velocity = direction * speed + knockback
    knockback = knockback.move_toward(Vector2.ZERO, 400 * delta)  # Friction
    
    move_and_slide()

# ========== DAMAGE SYSTEM ==========
func take_damage(amount):
    """Enemy gets hit by projectile"""
    health -= amount
    
    # Knockback when hit
    knockback = (global_position - player.global_position).normalized() * 200
    
    # Red flash effect
    $Sprite2D.modulate = Color.RED
    await get_tree().create_timer(0.1).timeout
    $Sprite2D.modulate = Color.WHITE
    
    if health <= 0:
        die()

# ========== DEATH ==========
func die():
    """Enemy dies - spawn loot"""
    # Spawn 2 random drops
    for i in range(2):
        spawn_drop()
    queue_free()

func spawn_drop():
    """Create a drop item at death location"""
    var drop = preload("res://Drop.tscn").instantiate()
    get_parent().add_child(drop)
    drop.global_position = global_position + Vector2(randf_range(-20, 20), randf_range(-20, 20))