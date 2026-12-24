extends CharacterBody3D

var target: Node3D
var game: Node
var health := 60
var speed := 2.2
var attack_timer := 0.0
var alive := true

func setup(player: Node3D, game_node: Node) -> void:
    target = player
    game = game_node

func _ready() -> void:
    var visual := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = 0.55
    mesh.height = 1.65
    visual.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.72, 0.13, 0.12)
    material.emission_enabled = true
    material.emission = Color(0.12, 0.015, 0.01)
    visual.material_override = material
    add_child(visual)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.55
    shape.height = 1.65
    collision.shape = shape
    add_child(collision)

func _physics_process(delta: float) -> void:
    if not alive or not is_instance_valid(target):
        return
    attack_timer = maxf(0.0, attack_timer - delta)
    var offset := target.global_position - global_position
    offset.y = 0.0
    if offset.length() > 1.45:
        var direction := offset.normalized()
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed
        rotation.y = atan2(-direction.x, -direction.z)
    else:
        velocity.x = move_toward(velocity.x, 0.0, 10.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, 10.0 * delta)
        if attack_timer <= 0.0:
            attack_timer = 1.25
            if game and game.has_method("damage_player"):
                game.damage_player(8)
    velocity.y -= 24.0 * delta
    if is_on_floor():
        velocity.y = -0.5
    move_and_slide()

func take_damage(amount: int) -> void:
    if not alive:
        return
    health -= amount
    if health <= 0:
        alive = false
        if game and game.has_method("on_enemy_defeated"):
            game.on_enemy_defeated(self)
        queue_free()
