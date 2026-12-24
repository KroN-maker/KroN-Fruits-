extends CharacterBody3D

var target: Node3D
var game: Node
var health := 60
var max_health := 60
var speed := 2.2
var enemy_damage := 8
var enemy_level := 1
var is_boss := false
var enemy_name := "Пляжный головорез"
var shirt_color := Color(0.65, 0.08, 0.07)
var skin_color := Color(0.82, 0.19, 0.16)
var pants_color := Color(0.24, 0.08, 0.08)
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
var knockback_time := 0.0
var knockback_velocity := Vector3.ZERO
var name_label: Label3D
var home_position := Vector3.ZERO
var aggro_radius := 12.0
var leash_radius := 18.0

func setup(player: Node3D, game_node: Node, display_name: String = "Пляжный головорез", level_value: int = 1, shirt_tint: Color = Color(0.65, 0.08, 0.07), skin_tint: Color = Color(0.82, 0.19, 0.16), pants_tint: Color = Color(0.24, 0.08, 0.08), boss_value: bool = false, home_point: Vector3 = Vector3.ZERO, aggro_range: float = 12.0, leash_range: float = 18.0) -> void:
    target = player
    game = game_node
    home_position = home_point
    aggro_radius = aggro_range
    leash_radius = leash_range
    enemy_name = display_name
    enemy_level = maxi(1, level_value)
    shirt_color = shirt_tint
    skin_color = skin_tint
    pants_color = pants_tint
    is_boss = boss_value
    health = 850 if is_boss else mini(2400, 48 + enemy_level * 2)
    max_health = health
    speed = 2.65 if is_boss else 2.1 + float(mini(enemy_level, 30)) * 0.02
    enemy_damage = 24 if is_boss else clampi(7 + int(enemy_level / 35), 7, 55)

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

func _make_bat(parent: Node3D) -> void:
    var bat := Node3D.new()
    bat.name = "WoodenBat"
    bat.position = Vector3(0.02, -0.5, -0.12)
    bat.rotation.z = PI * 0.5
    parent.add_child(bat)

    var grip := MeshInstance3D.new()
    var grip_mesh := CylinderMesh.new()
    grip_mesh.top_radius = 0.052
    grip_mesh.bottom_radius = 0.052
    grip_mesh.height = 0.68
    grip.mesh = grip_mesh
    grip.position = Vector3(0.0, 0.32, 0.0)
    var grip_material := StandardMaterial3D.new()
    grip_material.albedo_color = Color(0.32, 0.16, 0.075)
    grip.material_override = grip_material
    bat.add_child(grip)

    var barrel := MeshInstance3D.new()
    var barrel_mesh := CylinderMesh.new()
    barrel_mesh.top_radius = 0.135
    barrel_mesh.bottom_radius = 0.105
    barrel_mesh.height = 0.82
    barrel.mesh = barrel_mesh
    barrel.position = Vector3(0.0, 0.98, 0.0)
    var barrel_material := StandardMaterial3D.new()
    barrel_material.albedo_color = Color(0.78, 0.59, 0.34)
    barrel_material.roughness = 0.58
    barrel.material_override = barrel_material
    bat.add_child(barrel)

func _ready() -> void:
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.43
    shape.height = 1.9
    collision.shape = shape
    add_child(collision)

    avatar = Node3D.new()
    avatar.name = "RobloxBlockAvatar"
    add_child(avatar)

    # Version 2.0: unified R6 proportions with connected shoulders, hands and shoes.
    _part(avatar, "Torso", Vector3(0.76, 0.88, 0.40), Vector3(0, 0.02, 0), shirt_color)
    _part(avatar, "WaistBand", Vector3(0.77, 0.10, 0.415), Vector3(0, -0.40, 0), Color(0.08, 0.07, 0.06))
    var head := MeshInstance3D.new()
    head.name = "ClassicR6SquareHead"
    var head_mesh := BoxMesh.new()
    head_mesh.size = Vector3(0.66, 0.66, 0.66)
    head.mesh = head_mesh
    head.position = Vector3(0, 0.82, 0)
    var head_material := StandardMaterial3D.new()
    head_material.albedo_color = skin_color
    head_material.roughness = 0.72
    head.material_override = head_material
    avatar.add_child(head)
    _part(avatar, "LeftEye", Vector3(0.06, 0.105, 0.025), Vector3(-0.115, 0.86, -0.337), Color(0.025, 0.02, 0.018))
    _part(avatar, "RightEye", Vector3(0.06, 0.105, 0.025), Vector3(0.115, 0.86, -0.337), Color(0.025, 0.02, 0.018))
    _part(avatar, "Smile", Vector3(0.18, 0.028, 0.02), Vector3(0, 0.70, -0.34), Color(0.06, 0.025, 0.02))
    arm_l = Node3D.new()
    arm_l.position = Vector3(-0.53, 0.39, 0)
    avatar.add_child(arm_l)
    _part(arm_l, "LeftArm", Vector3(0.30, 0.72, 0.32), Vector3(0, -0.36, 0), skin_color)
    _part(arm_l, "LeftHand", Vector3(0.28, 0.18, 0.30), Vector3(0, -0.79, -0.005), skin_color)
    arm_r = Node3D.new()
    arm_r.position = Vector3(0.53, 0.39, 0)
    avatar.add_child(arm_r)
    _part(arm_r, "RightArm", Vector3(0.30, 0.72, 0.32), Vector3(0, -0.36, 0), skin_color)
    _part(arm_r, "RightHand", Vector3(0.28, 0.18, 0.30), Vector3(0, -0.79, -0.005), skin_color)
    _make_bat(arm_r)
    leg_l = Node3D.new()
    leg_l.position = Vector3(-0.19, -0.42, 0)
    avatar.add_child(leg_l)
    _part(leg_l, "LeftLeg", Vector3(0.36, 0.70, 0.38), Vector3(0, -0.35, 0), pants_color)
    _part(leg_l, "LeftShoe", Vector3(0.37, 0.18, 0.46), Vector3(0, -0.77, -0.045), Color(0.045, 0.035, 0.03))
    leg_r = Node3D.new()
    leg_r.position = Vector3(0.19, -0.42, 0)
    avatar.add_child(leg_r)
    _part(leg_r, "RightLeg", Vector3(0.36, 0.70, 0.38), Vector3(0, -0.35, 0), pants_color)
    _part(leg_r, "RightShoe", Vector3(0.37, 0.18, 0.46), Vector3(0, -0.77, -0.045), Color(0.045, 0.035, 0.03))

    name_label = Label3D.new()
    name_label.name = "EnemyNameAndLevel"
    name_label.text = "%s\nУР. %d" % [enemy_name, enemy_level]
    name_label.position = Vector3(0, 2.05, 0)
    name_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    name_label.font_size = 48
    name_label.pixel_size = 0.0065
    name_label.outline_size = 8
    name_label.modulate = Color(1.0, 0.22, 0.08) if is_boss else Color(1.0, 0.94, 0.78)
    name_label.no_depth_test = true
    avatar.add_child(name_label)
    if is_boss:
        avatar.scale = Vector3.ONE * 1.55

func _health_label_text() -> String:
    var ratio := clampf(float(health) / float(maxi(1, max_health)), 0.0, 1.0)
    var filled := int(round(ratio * 10.0))
    var bar := "█".repeat(filled) + "░".repeat(10 - filled)
    return "%s  •  УР. %d\n%s\n%d / %d HP" % [enemy_name, enemy_level, bar, maxi(0, health), max_health]

func _physics_process(delta: float) -> void:
    if not alive or not is_instance_valid(target):
        return
    attack_timer = maxf(0.0, attack_timer - delta)
    hit_timer = maxf(0.0, hit_timer - delta)
    attack_anim = maxf(0.0, attack_anim - delta)
    var player_offset := target.global_position - global_position
    player_offset.y = 0.0
    var player_distance := player_offset.length()
    var player_inside_zone := Vector2(target.global_position.x - home_position.x, target.global_position.z - home_position.z).length() <= aggro_radius
    var return_offset := home_position - global_position
    return_offset.y = 0.0
    var outside_leash := Vector2(global_position.x - home_position.x, global_position.z - home_position.z).length() > leash_radius
    var chasing := player_inside_zone and player_distance > 2.15 and not outside_leash
    var returning := outside_leash or (not player_inside_zone and return_offset.length() > 1.0)
    var move_offset := return_offset if returning else player_offset
    var moving := (chasing or returning) and move_offset.length() > 0.85
    if knockback_time > 0.0:
        knockback_time = maxf(0.0, knockback_time - delta)
        velocity.x = knockback_velocity.x
        velocity.z = knockback_velocity.z
        knockback_velocity = knockback_velocity.move_toward(Vector3.ZERO, 18.0 * delta)
    elif moving:
        var direction := move_offset.normalized()
        # Gentle separation keeps enemy avatars from stacking on each other.
        var separation := Vector3.ZERO
        if game and game.get("enemies") is Array:
            for other in game.get("enemies"):
                if other == self or not is_instance_valid(other):
                    continue
                var away: Vector3 = global_position - other.global_position
                away.y = 0.0
                var distance: float = away.length()
                if distance > 0.01 and distance < 1.55:
                    separation += away.normalized() * ((1.55 - distance) / 1.55)
        direction = (direction + separation * 1.25).normalized()
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed
        rotation.y = atan2(-direction.x, -direction.z)
    else:
        velocity.x = move_toward(velocity.x, 0.0, 10.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, 10.0 * delta)
        # Attacks are allowed only while the player is inside this camp and close enough.
        if player_inside_zone and player_distance <= 2.55 and attack_timer <= 0.0:
            attack_timer = 1.25
            attack_anim = 0.3
            if game and game.has_method("damage_player"):
                game.damage_player(enemy_damage)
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
    if is_instance_valid(name_label):
        name_label.text = _health_label_text()
    hit_timer = 0.22
    if is_instance_valid(target):
        var push_direction := global_position - target.global_position
        push_direction.y = 0.0
        if push_direction.length() > 0.01:
            knockback_velocity = push_direction.normalized() * (7.5 if is_boss else 5.5)
            knockback_time = 0.16 if is_boss else 0.20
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
