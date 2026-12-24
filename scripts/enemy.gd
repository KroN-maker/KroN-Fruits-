extends CharacterBody3D

var target: Node3D
var game: Node
var health := 60
var speed := 2.2
var attack_timer := 0.0
var alive := true
var walk_time := 0.0
var arm_l: Node3D
var arm_r: Node3D
var leg_l: Node3D
var leg_r: Node3D
var avatar: Node3D
var hit_timer := 0.0
var attack_anim := 0.0

func setup(player: Node3D, game_node: Node) -> void:
    target = player
    game = game_node

func _part(parent: Node3D, part_name: String, size: Vector3, pos: Vector3, color: Color) -> void:
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.name = part_name
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    mesh_instance.position = pos
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.8
    mesh_instance.material_override = material
    parent.add_child(mesh_instance)

func _ready() -> void:
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.43
    shape.height = 1.9
    collision.shape = shape
    add_child(collision)
    avatar = Node3D.new()
    avatar.name = "BlockEnemy"
    add_child(avatar)
    var skin := Color(0.82, 0.19, 0.16)
    _part(avatar, "Torso", Vector3(0.88, 0.9, 0.46), Vector3(0, 0.0, 0), Color(0.68, 0.08, 0.08))
    _part(avatar, "Head", Vector3(0.66, 0.66, 0.66), Vector3(0, 0.85, 0), skin)
    _part(avatar, "Eyes", Vector3(0.3, 0.07, 0.025), Vector3(0, 0.88, -0.34), Color(0.12, 0.02, 0.02))
    arm_l = Node3D.new()
    arm_l.position = Vector3(-0.6, 0.38, 0)
    avatar.add_child(arm_l)
    _part(arm_l, "Arm", Vector3(0.28, 0.76, 0.32), Vector3(0, -0.34, 0), skin)
    arm_r = Node3D.new()
    arm_r.position = Vector3(0.6, 0.38, 0)
    avatar.add_child(arm_r)
    _part(arm_r, "Arm", Vector3(0.28, 0.76, 0.32), Vector3(0, -0.34, 0), skin)
    leg_l = Node3D.new()
    leg_l.position = Vector3(-0.23, -0.45, 0)
    avatar.add_child(leg_l)
    _part(leg_l, "Leg", Vector3(0.34, 0.7, 0.38), Vector3(0, -0.33, 0), Color(0.24, 0.08, 0.08))
    leg_r = Node3D.new()
    leg_r.position = Vector3(0.23, -0.45, 0)
    avatar.add_child(leg_r)
    _part(leg_r, "Leg", Vector3(0.34, 0.7, 0.38), Vector3(0, -0.33, 0), Color(0.24, 0.08, 0.08))

func _physics_process(delta: float) -> void:
    if not alive or not is_instance_valid(target):
        return
    attack_timer = maxf(0.0, attack_timer - delta)
    hit_timer = maxf(0.0, hit_timer - delta)
    attack_anim = maxf(0.0, attack_anim - delta)
    var offset := target.global_position - global_position
    offset.y = 0.0
    var moving := offset.length() > 1.45
    if moving:
        var direction := offset.normalized()
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed
        rotation.y = atan2(-direction.x, -direction.z)
    else:
        velocity.x = move_toward(velocity.x, 0.0, 10.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, 10.0 * delta)
        if attack_timer <= 0.0:
            attack_timer = 1.25
            attack_anim = 0.3
            if game and game.has_method("damage_player"):
                game.damage_player(8)
    velocity.y -= 24.0 * delta
    if is_on_floor():
        velocity.y = -0.5
    move_and_slide()
    walk_time += delta * (9.0 if moving else 2.0)
    var swing := sin(walk_time) * (0.55 if moving else 0.02)
    var punch := 0.0
    if attack_anim > 0.0:
        punch = -sin((1.0 - attack_anim / 0.3) * PI) * 1.35
    arm_l.rotation.x = swing
    arm_r.rotation.x = -swing + punch
    leg_l.rotation.x = -swing
    leg_r.rotation.x = swing
    avatar.position.y = absf(sin(walk_time * 2.0)) * (0.035 if moving else 0.012)
    avatar.rotation.z = sin(walk_time * 0.5) * 0.018 if moving else 0.0
    if hit_timer > 0.0:
        avatar.scale = Vector3.ONE * (1.0 + sin(hit_timer * 55.0) * 0.07)
    else:
        avatar.scale = avatar.scale.lerp(Vector3.ONE, 1.0 - exp(-18.0 * delta))

func take_damage(amount: int) -> void:
    if not alive:
        return
    health -= amount
    hit_timer = 0.22
    if health <= 0:
        alive = false
        set_physics_process(false)
        if game and game.has_method("on_enemy_defeated"):
            game.on_enemy_defeated(self)
        var death_tween := create_tween()
        death_tween.set_parallel(true)
        death_tween.tween_property(avatar, "scale", Vector3(1.0, 0.05, 1.0), 0.28)
        death_tween.tween_property(avatar, "rotation:z", 1.35, 0.28)
        death_tween.tween_property(avatar, "position:y", -0.5, 0.28)
        death_tween.chain().tween_callback(queue_free)
