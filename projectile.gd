extends Area2D

# ========== PROJECTILE PROPERTIES ==========
var velocity = Vector2.ZERO  # Direction and speed
var damage = 10.0  # How much damage it deals
var lifetime = 5.0  # Disappear after 5 seconds

# ========== INITIALIZATION ==========
func _ready():
    area_entered.connect(_on_area_entered)
    
    # Auto-delete after lifetime
    await get_tree().create_timer(lifetime).timeout
    queue_free()

# ========== MOVEMENT ==========
func _physics_process(delta):
    """Move projectile in straight line"""
    global_position += velocity * delta

# ========== COLLISION ==========
func _on_area_entered(area):
    """What happens when projectile hits something"""
    if area.is_in_group("enemy"):
        area.take_damage(damage)  # Deal damage to enemy
        queue_free()  # Projectile disappears