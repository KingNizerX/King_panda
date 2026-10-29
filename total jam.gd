extends CharacterBody2D

@export var speed = 300.0
@export var max_charge = 100.0

var current_charge = 0.0
var health = 100.0
var max_health = 100.0

@onready var left_hand = $LeftHand
@onready var right_hand = $RightHand
@onready var body_sprite = $Body

var fire_rate = 0.15
var fire_cooldown = 0.0
var is_autopilot = false

func _ready():
    add_to_group("player")

func _physics_process(delta):
    handle_input()
    handle_movement(delta)
    handle_aiming(delta)
    update_charge(delta)
    move_and_slide()

func handle_input():
    var input_vector = Vector2.ZERO
    
    if Input.is_action_pressed("ui_up"):
        input_vector.y -= 1
    if Input.is_action_pressed("ui_down"):
        input_vector.y += 1
    if Input.is_action_pressed("ui_left"):
        input_vector.x -= 1
    if Input.is_action_pressed("ui_right"):
        input_vector.x += 1
    
    velocity = input_vector.normalized() * speed
    
    if Input.is_action_just_pressed("ui_select"):
        is_autopilot = !is_autopilot

func handle_movement(delta):
    pass

func update_charge(delta):
    # Charge up over time
    current_charge = min(current_charge + (80.0 * delta), max_charge)
    
    # Visual feedback - body scales with charge
    var charge_scale = 1.0 + (current_charge / max_charge) * 0.2
    body_sprite.scale = Vector2(charge_scale, charge_scale)

func handle_aiming(delta):
    var aim_direction = get_aim_direction()
    var aim_angle = aim_direction.angle()
    
    left_hand.rotation = aim_angle
    right_hand.rotation = aim_angle
    
    fire_cooldown -= delta
    
    if is_autopilot or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
        if fire_cooldown <= 0:
            shoot(aim_direction)
            fire_cooldown = fire_rate

func get_aim_direction():
    var mouse_pos = get_global_mouse_position()
    return (mouse_pos - global_position).normalized()

func shoot(direction):
    if current_charge < 10:
        return
    
    var projectile = preload("res://Projectile.tscn").instantiate()
    get_parent().add_child(projectile)
    projectile.global_position = left_hand.global_position
    projectile.velocity = direction * (300 + current_charge * 2)
    projectile.damage = 10 + (current_charge / max_charge) * 20
    
    current_charge *= 0.7  # Drain charge on shoot

func take_damage(amount):
    health -= amount
    if health <= 0:
        die()

func die():
    get_tree().reload_current_scene()


extends CharacterBody2D

@export var speed = 80.0
@export var health = 20.0
var max_health = 20.0

@onready var player = get_tree().get_first_node_in_group("player")
var knockback = Vector2.ZERO

func _ready():
    add_to_group("enemy")
    max_health = health

func _physics_process(delta):
    if not player:
        return
    
    var direction = (player.global_position - global_position).normalized()
    velocity = direction * speed + knockback
    knockback = knockback.move_toward(Vector2.ZERO, 400 * delta)
    move_and_slide()

func take_damage(amount):
    health -= amount
    knockback = (global_position - player.global_position).normalized() * 200
    
    # Flash effect
    $Sprite2D.modulate = Color.RED
    await get_tree().create_timer(0.1).timeout
    $Sprite2D.modulate = Color.WHITE
    
    if health <= 0:
        die()

func die():
    # Spawn drops
    for i in range(2):
        spawn_drop()
    queue_free()

func spawn_drop():
    var drop = preload("res://Drop.tscn").instantiate()
    get_parent().add_child(drop)
    drop.global_position = global_position + Vector2(randf_range(-20, 20), randf_range(-20, 20))



extends Node2D

var enemy_scene = preload("res://Enemy.tscn")
var spawn_radius = 500.0
var spawn_cooldown = 0.0
var spawn_rate = 0.3
var wave = 1
var wave_enemies = 0
var max_wave_enemies = 5

@onready var player = get_tree().get_first_node_in_group("player")

func _process(delta):
    if not player:
        return
    
    spawn_cooldown -= delta
    
    var current_enemies = get_tree().get_nodes_in_group("enemy").size()
    max_wave_enemies = 5 + (wave * 2)
    
    if spawn_cooldown <= 0 and current_enemies < max_wave_enemies:
        spawn_enemy()
        spawn_cooldown = spawn_rate - (wave * 0.02)
        wave_enemies += 1

func spawn_enemy():
    var enemy = enemy_scene.instantiate()
    add_child(enemy)
    
    var angle = randf() * TAU
    var spawn_pos = player.global_position + Vector2(cos(angle), sin(angle)) * spawn_radius
    enemy.global_position = spawn_pos
    
    # Scale with wave
    enemy.speed *= 1.0 + (wave * 0.1)
    enemy.health *= 1.0 + (wave * 0.15)

func check_wave_complete():
    if wave_enemies > 20 and get_tree().get_nodes_in_group("enemy").size() == 0:
        wave += 1
        wave_enemies = 0
        spawn_rate *= 0.95

extends Area2D

var velocity = Vector2.ZERO
var damage = 10.0
var lifetime = 5.0

func _ready():
    area_entered.connect(_on_area_entered)
    await get_tree().create_timer(lifetime).timeout
    queue_free()

func _physics_process(delta):
    global_position += velocity * delta

func _on_area_entered(area):
    if area.is_in_group("enemy"):
        area.take_damage(damage)
        queue_free()

extends Area2D

var rarity = "common"  # common, rare, epic
var drop_type = "ammo"
var lifetime = 8.0
var collected = false

# Combo tracking
static var nearby_drops = []

func _ready():
    add_to_group("drop")
    area_entered.connect(_on_area_entered)
    
    # Random drop type
    drop_type = ["ammo", "health", "speed"][randi() % 3]
    
    # Set visuals
    match drop_type:
        "ammo":
            $Sprite2D.modulate = Color.YELLOW
        "health":
            $Sprite2D.modulate = Color.RED
        "speed":
            $Sprite2D.modulate = Color.CYAN
    
    await get_tree().create_timer(lifetime).timeout
    if not collected:
        queue_free()

func _physics_process(delta):
    if collected:
        var player = get_tree().get_first_node_in_group("player")
        if player:
            global_position = global_position.move_toward(player.global_position, 400 * delta)

func _on_area_entered(area):
    if area.is_in_group("player"):
        collect()

func collect():
    collected = true
    
    # Check for combos near player
    var player = get_tree().get_first_node_in_group("player")
    var nearby = get_tree().get_nodes_in_group("drop")
    
    var same_type_count = 0
    for drop in nearby:
        if drop != self and drop.drop_type == self.drop_type and drop.global_position.distance_to(global_position) < 100:
            same_type_count += 1
    
    # Apply effect based on type and combo count
    if same_type_count >= 2:
        # COMBO! Better effect
        apply_combo_effect()
    else:
        apply_effect()
    
    queue_free()

func apply_effect():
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

func apply_combo_effect():
    var player = get_tree().get_first_node_in_group("player")
    match drop_type:
        "ammo":
            player.current_charge = player.max_charge  # FULL CHARGE
            player.fire_rate *= 0.5  # Faster shooting
        "health":
            player.health = player.max_health  # FULL HEAL
            player.max_health += 20  # Bonus HP
        "speed":
            player.speed += 150  # BIG SPEED BOOST
            await get_tree().create_timer(8.0).timeout
            player.speed -= 150
    
    print("COMBO!")



extends CanvasLayer

@onready var player = get_tree().get_first_node_in_group("player")
@onready var wave_label = $VBoxContainer/WaveLabel
@onready var health_label = $VBoxContainer/HealthLabel
@onready var charge_label = $VBoxContainer/ChargeLabel
@onready var score_label = $VBoxContainer/ScoreLabel

var score = 0

func _process(delta):
    if not player:
        return
    
    wave_label.text = "Wave: %d" % get_tree().get_first_node_in_group("spawner").wave
    health_label.text = "Health: %.0f/%.0f" % [player.health, player.max_health]
    charge_label.text = "Charge: %.0f/%.0f" % [player.current_charge, player.max_charge]
    score_label.text = "Score: %d" % score

func add_score(amount):
    score += amount