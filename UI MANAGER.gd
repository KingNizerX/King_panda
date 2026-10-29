extends CanvasLayer

# ========== UI ELEMENT REFERENCES ==========
@onready var player = get_tree().get_first_node_in_group("player")
@onready var wave_label = $VBoxContainer/WaveLabel
@onready var health_label = $VBoxContainer/HealthLabel
@onready var charge_label = $VBoxContainer/ChargeLabel
@onready var score_label = $VBoxContainer/ScoreLabel

var score = 0

# ========== UPDATE UI EVERY FRAME ==========
func _process(delta):
    """Update all UI labels"""
    if not player:
        return
    
    # Get spawner to show current wave
    var spawner = get_tree().get_first_node_in_group("spawner")
    if spawner:
        wave_label.text = "Wave: %d" % spawner.wave
    
    # Show player health
    health_label.text = "Health: %.0f/%.0f" % [player.health, player.max_health]
    
    # Show charge level
    charge_label.text = "Charge: %.0f/%.0f" % [player.current_charge, player.max_charge]
    
    # Show score
    score_label.text = "Score: %d" % score

# ========== SCORE TRACKING ==========
func add_score(amount):
    """Called when player gets points"""
    score += amount