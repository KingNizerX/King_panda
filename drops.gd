extends Area2D

# ========== DROP PROPERTIES ==========
var rarity = "common"
var drop_type = "ammo"  # Type: ammo, health, or speed
var lifetime = 8.0  # Disappear after 8 seconds if not collected
var collected = false

# ========== INITIALIZATION ==========
func _ready():
    add_to_group("drop")
    area_entered.connect(_on_area_entered)
    
    # Pick random drop type
    drop_type = ["ammo", "health", "speed"][randi() % 3]
    
    # Change color based on type
    match drop_type:
        "ammo":
            $Sprite2D.modulate = Color.YELLOW
        "health":
            $Sprite2D.modulate = Color.RED
        "speed":
            $Sprite2D.modulate = Color.CYAN
    
    # Auto-delete after timeout
    await get_tree().create_timer(lifetime).timeout
    if not collected:
        queue_free()

# ========== MOVEMENT ==========
func _physics_process(delta):
    """If collected, fly toward player"""
    if collected:
        var player = get_tree().get_first_node_in_group("player")
        if player:
            global_position = global_position.move_toward(player.global_position, 400 * delta)

# ========== COLLECTION ==========
func _on_area_entered(area):
    """Trigger when drop touches player"""
    if area.is_in_group("player"):
        collect()

func collect():
    """Apply drop effect to player"""
    collected = true
    
    # Check for COMBO (nearby drops of same type)
    var nearby = get_tree().get_nodes_in_group("drop")
    var same_type_count = 0
    
    for drop in nearby:
        if drop != self and drop.drop_type == self.drop_type:
            if drop.global_position.distance_to(global_position) < 100:
                same_type_count += 1
    
    # Apply COMBO effect if 3+ drops collected
    if same_type_count >= 2:
        apply_combo_effect()
        print("🌟 COMBO ACTIVATED! 🌟")
    else:
        apply_effect()
    
    queue_free()

# ========== NORMAL EFFECT ==========
func apply_effect():
    """Normal single drop effect"""
    var player = get_tree().get_first_node_in_group("player")
    match drop_type:
        "ammo":
            player.current_charge += 20
        "health":
            player.health = min(player.health + 25, player.max_health)
        "speed":
            player.speed += 50
            await get_tree().create_timer(5.0).timeout
            player.speed -= 50

# ========== COMBO EFFECT (BETTER!) ==========
func apply_combo_effect():
    """SUPERCHARGED effect when collecting 3+ of same type"""
    var player = get_tree().get_first_node_in_group("player")
    match drop_type:
        "ammo":
            player.current_charge = player.max_charge  # FULL CHARGE!
            player.fire_rate *= 0.5  # Shoots 2x faster
        "health":
            player.health = player.max_health  # FULL HEAL
            player.max_health += 20  # BONUS MAX HP!
        "speed":
            player.speed += 150  # BIG SPEED BOOST
            await get_tree().create_timer(8.0).timeout
            player.speed -= 150