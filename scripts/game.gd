extends Node3D

const ENEMY_SCRIPT = preload("res://scripts/enemy.gd")
const STARTING_ENEMIES := 5
const MAX_ENEMIES := 10

var player: CharacterBody3D
var camera: Camera3D
var enemies: Array[Node3D] = []
var held_directions: Dictionary = {}
var level := 1
var xp := 0
var coins := 0
var health := 100
var max_health := 100
var attack_cooldown := 0.0
var ember_cooldown := 0.0
var invulnerability := 0.0
var health_label: Label
var info_label: Label
var message_label: Label
var ember_button: Button
var spawn_timer := 0.0

func _ready() -> void:
    randomize()
    _build_world()
    _build_player()
    _build_hud()
    for i in range(STARTING_ENEMIES):
        _spawn_enemy()

func _process(delta: float) -> void:
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    ember_cooldown = maxf(0.0, ember_cooldown - delta)
    invulnerability = maxf(0.0, invulnerability - delta)
    spawn_timer = maxf(0.0, spawn_timer - delta)
    if enemies.size() < STARTING_ENEMIES and spawn_timer <= 0.0:
        spawn_timer = 2.0
        _spawn_enemy()
    _update_hud()

func _physics_process(delta: float) -> void:
    if not is_instance_valid(player):
        return
    var input_vector := Vector2.ZERO
    input_vector.x = float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
    input_vector.y = float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
    for direction in held_directions.values():
        input_vector += direction
    input_vector = input_vector.limit_length(1.0)
    var forward := -camera.global_basis.z
    var right := camera.global_basis.x
    forward.y = 0.0
    right.y = 0.0
    forward = forward.normalized()
    right = right.normalized()
    var move_direction := (right * input_vector.x + forward * -input_vector.y).normalized()
    player.velocity.x = move_direction.x * 6.5
    player.velocity.z = move_direction.z * 6.5
    player.velocity.y -= 24.0 * delta
    if player.is_on_floor():
        player.velocity.y = -0.5
    player.move_and_slide()
    player.global_position.x = clampf(player.global_position.x, -22.0, 22.0)
    player.global_position.z = clampf(player.global_position.z, -22.0, 22.0)
    if move_direction.length() > 0.1:
        player.rotation.y = lerp_angle(player.rotation.y, atan2(-move_direction.x, -move_direction.z), delta * 11.0)
    var desired_camera := player.global_position + Vector3(0, 5.2, 8.5)
    camera.global_position = camera.global_position.lerp(desired_camera, 1.0 - exp(-5.0 * delta))
    camera.look_at(player.global_position + Vector3(0, 1.0, 0), Vector3.UP)

func _build_world() -> void:
    var world_environment := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color(0.12, 0.34, 0.68)
    sky_material.sky_horizon_color = Color(0.62, 0.78, 0.92)
    sky_material.ground_bottom_color = Color(0.12, 0.18, 0.2)
    sky_material.ground_horizon_color = Color(0.55, 0.65, 0.7)
    sky.sky_material = sky_material
    environment.sky = sky
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.72, 0.82, 1.0)
    environment.ambient_light_energy = 0.85
    world_environment.environment = environment
    add_child(world_environment)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.25
    add_child(sun)
    _make_cylinder(25.0, 1.0, Vector3(0, -0.5, 0), Color(0.78, 0.66, 0.43), true)
    _make_cylinder(18.0, 0.12, Vector3(0, 0.08, 0), Color(0.2, 0.52, 0.25), false)
    _make_box("Temple", Vector3(0, 1.35, -13.5), Vector3(8, 2.6, 3.4), Color(0.57, 0.48, 0.36))
    _make_box("Temple Roof", Vector3(0, 2.9, -13.5), Vector3(9, 0.45, 4.1), Color(0.32, 0.24, 0.18))
    for i in range(18):
        var angle := TAU * float(i) / 18.0
        var radius := randf_range(19.0, 22.0)
        _make_palm(Vector3(cos(angle) * radius, 0, sin(angle) * radius))
    for i in range(7):
        _make_rock(Vector3(randf_range(-15, 15), 0.25, randf_range(-15, 15)))

func _make_cylinder(radius: float, height: float, pos: Vector3, color: Color, solid: bool) -> void:
    var mesh_instance := MeshInstance3D.new()
    var mesh := CylinderMesh.new()
    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = height
    mesh_instance.mesh = mesh
    mesh_instance.position = pos
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.95
    mesh_instance.material_override = material
    add_child(mesh_instance)
    if solid:
        var body := StaticBody3D.new()
        body.position = pos
        var collision := CollisionShape3D.new()
        var shape := CylinderShape3D.new()
        shape.radius = radius
        shape.height = height
        collision.shape = shape
        body.add_child(collision)
        add_child(body)

func _make_box(node_name: String, pos: Vector3, size: Vector3, color: Color) -> void:
    var body := StaticBody3D.new()
    body.name = node_name
    body.position = pos
    var visual := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    visual.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    visual.material_override = material
    body.add_child(visual)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)
    add_child(body)

func _make_palm(pos: Vector3) -> void:
    var trunk := MeshInstance3D.new()
    var trunk_mesh := CylinderMesh.new()
    trunk_mesh.top_radius = 0.18
    trunk_mesh.bottom_radius = 0.32
    trunk_mesh.height = 4.0
    trunk.mesh = trunk_mesh
    trunk.position = pos + Vector3(0, 2.0, 0)
    var bark := StandardMaterial3D.new()
    bark.albedo_color = Color(0.34, 0.19, 0.1)
    trunk.material_override = bark
    add_child(trunk)
    for i in range(6):
        var leaf := MeshInstance3D.new()
        var leaf_mesh := SphereMesh.new()
        leaf_mesh.radius = 0.5
        leaf_mesh.height = 1.0
        leaf.mesh = leaf_mesh
        leaf.scale = Vector3(0.7, 0.25, 3.0)
        leaf.position = pos + Vector3(0, 4.0, 0)
        leaf.rotation.y = TAU * float(i) / 6.0
        leaf.rotation.x = -0.3
        var leaf_material := StandardMaterial3D.new()
        leaf_material.albedo_color = Color(0.08, randf_range(0.35, 0.52), 0.15)
        leaf.material_override = leaf_material
        add_child(leaf)

func _make_rock(pos: Vector3) -> void:
    var rock := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = randf_range(0.35, 0.8)
    mesh.height = mesh.radius * 1.3
    rock.mesh = mesh
    rock.position = pos
    rock.scale = Vector3(1.3, 0.7, 1.0)
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.34, 0.36, 0.34)
    rock.material_override = material
    add_child(rock)

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.position = Vector3(0, 1.2, 4)
    var visual := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.45
    capsule.height = 1.8
    visual.mesh = capsule
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.12, 0.28, 0.78)
    visual.material_override = material
    player.add_child(visual)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.45
    shape.height = 1.8
    collision.shape = shape
    player.add_child(collision)
    add_child(player)
    camera = Camera3D.new()
    camera.position = Vector3(0, 5.2, 8.5)
    camera.current = true
    add_child(camera)
    camera.look_at(player.global_position + Vector3(0, 1, 0), Vector3.UP)

func _spawn_enemy() -> void:
    if enemies.size() >= MAX_ENEMIES:
        return
    var enemy = ENEMY_SCRIPT.new()
    var angle := randf() * TAU
    var radius := randf_range(8.0, 15.0)
    enemy.position = Vector3(cos(angle) * radius, 1.0, sin(angle) * radius)
    enemy.setup(player, self)
    add_child(enemy)
    enemies.append(enemy)

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(18, 18)
    panel.custom_minimum_size = Vector2(360, 82)
    layer.add_child(panel)
    var labels := VBoxContainer.new()
    panel.add_child(labels)
    var title := Label.new()
    title.text = "KroN Fruits  •  ОСТРОВ НАЧАЛА"
    title.add_theme_font_size_override("font_size", 19)
    labels.add_child(title)
    info_label = Label.new()
    labels.add_child(info_label)
    health_label = Label.new()
    labels.add_child(health_label)
    message_label = Label.new()
    message_label.text = "Побеждай врагов и собирай монеты!"
    message_label.position = Vector2(18, 112)
    message_label.add_theme_font_size_override("font_size", 16)
    layer.add_child(message_label)
    _make_hold_button(layer, "▲", Vector2(100, -190), Vector2(64, 64), "up", Vector2(0, -1))
    _make_hold_button(layer, "▼", Vector2(100, -55), Vector2(64, 64), "down", Vector2(0, 1))
    _make_hold_button(layer, "◀", Vector2(32, -122), Vector2(64, 64), "left", Vector2(-1, 0))
    _make_hold_button(layer, "▶", Vector2(168, -122), Vector2(64, 64), "right", Vector2(1, 0))
    _make_action_button(layer, "УДАР", Vector2(-160, -105), Vector2(132, 64), _basic_attack)
    ember_button = _make_action_button(layer, "EMBER", Vector2(-160, -180), Vector2(132, 64), _ember_attack)

func _make_hold_button(layer: CanvasLayer, title: String, offset: Vector2, size: Vector2, key: String, direction: Vector2) -> void:
    var button := Button.new()
    button.text = title
    button.size = size
    button.anchor_left = 1.0
    button.anchor_right = 1.0
    button.anchor_top = 1.0
    button.anchor_bottom = 1.0
    button.position = offset - size
    button.add_theme_font_size_override("font_size", 23)
    button.button_down.connect(func(): held_directions[key] = direction)
    button.button_up.connect(func(): held_directions.erase(key))
    layer.add_child(button)

func _make_action_button(layer: CanvasLayer, title: String, offset: Vector2, size: Vector2, callback: Callable) -> Button:
    var button := Button.new()
    button.text = title
    button.size = size
    button.anchor_left = 1.0
    button.anchor_right = 1.0
    button.anchor_top = 1.0
    button.anchor_bottom = 1.0
    button.position = offset - size
    button.add_theme_font_size_override("font_size", 18)
    button.pressed.connect(callback)
    layer.add_child(button)
    return button

func _basic_attack() -> void:
    if attack_cooldown > 0.0:
        return
    attack_cooldown = 0.48
    _damage_nearby(22, 2.6, false)

func _ember_attack() -> void:
    if ember_cooldown > 0.0:
        return
    ember_cooldown = 5.0
    _damage_nearby(55, 6.0, true)
    _show_ember_burst()
    message_label.text = "EMBER! Огненная волна!"

func _damage_nearby(amount: int, radius: float, area_attack: bool) -> void:
    var hit_count := 0
    for enemy in enemies.duplicate():
        if not is_instance_valid(enemy):
            enemies.erase(enemy)
            continue
        if player.global_position.distance_to(enemy.global_position) <= radius:
            enemy.take_damage(amount)
            hit_count += 1
            if not area_attack:
                break
    if hit_count == 0:
        message_label.text = "Подойди ближе к врагу!"

func _show_ember_burst() -> void:
    var burst := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 1.0
    sphere.height = 2.0
    burst.mesh = sphere
    burst.position = player.position + Vector3(0, 0.8, 0)
    burst.scale = Vector3(0.3, 0.3, 0.3)
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(1.0, 0.24, 0.025, 0.55)
    material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    material.emission_enabled = true
    material.emission = Color(1.0, 0.12, 0.01)
    burst.material_override = material
    add_child(burst)
    var tween := create_tween()
    tween.tween_property(burst, "scale", Vector3(6, 6, 6), 0.28)
    tween.parallel().tween_property(material, "albedo_color:a", 0.0, 0.28)
    tween.tween_callback(burst.queue_free)

func damage_player(amount: int) -> void:
    if invulnerability > 0.0 or health <= 0:
        return
    health = maxi(0, health - amount)
    invulnerability = 0.65
    if health == 0:
        health = max_health
        player.global_position = Vector3(0, 1.2, 4)
        message_label.text = "Ты возродился! Продолжай бой."
    else:
        message_label.text = "Получен урон: -%d HP" % amount

func on_enemy_defeated(enemy: Node3D) -> void:
    enemies.erase(enemy)
    xp += 25
    coins += 5
    while xp >= level * 100:
        xp -= level * 100
        level += 1
        max_health += 10
        health = max_health
        message_label.text = "НОВЫЙ УРОВЕНЬ: %d!" % level
    _update_hud()

func _update_hud() -> void:
    if info_label:
        info_label.text = "Уровень %d   XP %d/%d   Монеты %d" % [level, xp, level * 100, coins]
    if health_label:
        health_label.text = "HP %d / %d" % [health, max_health]
    if ember_button:
        ember_button.text = ("EMBER  %.1f" % ember_cooldown) if ember_cooldown > 0.0 else "EMBER"
