extends Node2D

# ========== SCENE REFERENCES ==========
var enemy_scene = preload("res://Enemy.tscn")
@onready var player = get_tree().get_first_node_in_group("player")

# ========== SPAWN SETTINGS ==========
var spawn_radius = 500.0  # How far away enemies spawn
var spawn_cooldown = 0.0
var spawn_rate = 0.3  # Time between spawns

# ========== WAVE SYSTEM ==========
var wave = 1
var wave_enemies = 0
var max_wave_enemies = 5  # Max enemies allowed at once

# ========== MAIN UPDATE ==========
func _process(delta):
    """Continuously spawn enemies in waves"""
    if not player:
        return
    
    spawn_cooldown -= delta
    
    # Calculate max enemies for current wave
    max_wave_enemies = 5 + (wave * 2)  # Gets harder each wave
    
    # If cooldown done AND we haven't hit the enemy limit, spawn one
    var current_enemies = get_tree().get_nodes_in_group("enemy").size()
    
    if spawn_cooldown <= 0 and current_enemies < max_wave_enemies:
        spawn_enemy()
        spawn_cooldown = spawn_rate - (wave * 0.02)  # Faster spawns each wave
        wave_enemies += 1

# ========== SPAWN LOGIC ==========
func spawn_enemy():
    """Create a new enemy at a random position around player"""
    var enemy = enemy_scene.instantiate()
    add_child(enemy)
    
    # Spawn in circle around player (random angle)
    var angle = randf() * TAU
    var spawn_pos = player.global_position + Vector2(cos(angle), sin(angle)) * spawn_radius
    enemy.global_position = spawn_pos
    
    # Make enemies harder each wave
    enemy.speed *= 1.0 + (wave * 0.1)  # 10% faster per wave
    enemy.health *= 1.0 + (wave * 0.15)  # 15% tougher per wave