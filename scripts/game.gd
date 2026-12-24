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
var fruit_cooldown := 0.0
var current_fruit := 0
var current_skill := 0
var fruit_mastery := [0, 0, 0, 0, 0]
var mastery_label: Label
var skill_button: Button
const MASTERY_UNLOCKS := [0, 20, 60, 120, 200]
const FRUIT_SKILLS := [
    ["Огненный шар", "Пламенный рывок", "Огненный дождь", "Вулкан", "Солнечный дракон"],
    ["Ледяной осколок", "Морозный купол", "Ледяные шипы", "Снежная буря", "Абсолютный ноль"],
    ["Искра", "Громовой рывок", "Цепная молния", "Грозовой столб", "Божественный шторм"],
    ["Лианы", "Корневой захват", "Шипастый сад", "Цветочный вихрь", "Древний лес"],
    ["Водяной шар", "Прилив", "Водяные клинки", "Цунами", "Морской дракон"]
]
const SKILL_DAMAGE := [ [24, 32, 38, 52, 75], [20, 28, 36, 48, 70], [22, 30, 42, 55, 78], [20, 30, 40, 54, 72], [22, 32, 40, 56, 76] ]
const SKILL_RADIUS := [ [4.0, 4.8, 6.0, 7.0, 9.0], [4.0, 5.0, 6.0, 7.5, 9.0], [5.0, 5.5, 7.0, 8.0, 10.0], [4.5, 5.5, 6.5, 7.5, 9.0], [4.5, 5.5, 6.5, 8.0, 9.5] ]
const FRUIT_COLORS := [Color(1.0, 0.2, 0.03), Color(0.25, 0.82, 1.0), Color(0.45, 0.65, 1.0), Color(0.12, 0.75, 0.2), Color(0.05, 0.55, 1.0)]
const FRUITS := ["EMBER", "FROST", "THUNDER", "VINE", "TIDE"]
const FRUIT_NAMES := ["Огненный", "Ледяной", "Грозовой", "Лесной", "Морской"]
var fruit_button: Button
var invulnerability := 0.0
var health_label: Label
var info_label: Label
var message_label: Label
var ember_button: Button
var spawn_timer := 0.0
var camera_yaw := 0.0
var camera_pitch := -0.18
var camera_distance := 7.0
var look_touch := -1
var last_look_position := Vector2.ZERO
var player_visual: Node3D
var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D
var walk_time := 0.0
var attack_anim_time := 0.0
var cast_anim_time := 0.0
var hurt_anim_time := 0.0

func _ready() -> void:
    randomize()
    _build_world()
    _build_player()
    _build_hud()
    for i in range(STARTING_ENEMIES):
        _spawn_enemy()

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.42 and event.position.y > 100.0:
            look_touch = event.index
            last_look_position = event.position
        elif not event.pressed and event.index == look_touch:
            look_touch = -1
    elif event is InputEventScreenDrag and event.index == look_touch:
        _rotate_camera(event.position - last_look_position)
        last_look_position = event.position
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed:
            look_touch = 99
            last_look_position = event.position
        else:
            look_touch = -1
    elif event is InputEventMouseMotion and look_touch == 99 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
        _rotate_camera(event.relative)

func _rotate_camera(delta: Vector2) -> void:
    camera_yaw -= delta.x * 0.006
    camera_pitch = clampf(camera_pitch - delta.y * 0.004, -0.75, 0.28)

func _process(delta: float) -> void:
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    ember_cooldown = maxf(0.0, ember_cooldown - delta)
    fruit_cooldown = maxf(0.0, fruit_cooldown - delta)
    invulnerability = maxf(0.0, invulnerability - delta)
    attack_anim_time = maxf(0.0, attack_anim_time - delta)
    cast_anim_time = maxf(0.0, cast_anim_time - delta)
    hurt_anim_time = maxf(0.0, hurt_anim_time - delta)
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
    if player_visual:
        var moving := Vector2(player.velocity.x, player.velocity.z).length() > 0.5
        walk_time += delta * (10.0 if moving else 2.0)
        var swing := sin(walk_time) * (0.62 if moving else 0.025)
        var attack_pose := 0.0
        if attack_anim_time > 0.0:
            attack_pose = -sin((1.0 - attack_anim_time / 0.34) * PI) * 1.65
        var cast_pose := 0.0
        if cast_anim_time > 0.0:
            cast_pose = -sin((1.0 - cast_anim_time / 0.62) * PI) * 1.25
        left_arm.rotation.x = swing * 0.8
        right_arm.rotation.x = -swing * 0.8 + attack_pose + cast_pose
        left_arm.rotation.z = 0.0
        right_arm.rotation.z = -0.12 if cast_anim_time > 0.0 else 0.0
        left_leg.rotation.x = -swing
        right_leg.rotation.x = swing
        player_visual.position.y = 0.04 + (absf(sin(walk_time * 2.0)) * 0.045 if moving else sin(walk_time) * 0.012)
        player_visual.rotation.z = sin(walk_time * 0.5) * 0.025 if moving else 0.0
        if hurt_anim_time > 0.0:
            player_visual.rotation.z += sin(hurt_anim_time * 45.0) * 0.12
    var target := player.global_position + Vector3(0, 1.25, 0)
    var orbit := Vector3(sin(camera_yaw) * cos(camera_pitch), sin(camera_pitch), cos(camera_yaw) * cos(camera_pitch)) * camera_distance
    var desired_camera := target + orbit
    camera.global_position = camera.global_position.lerp(desired_camera, 1.0 - exp(-9.0 * delta))
    camera.look_at(target, Vector3.UP)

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
    for i in range(34):
        var a := randf() * TAU
        var r := randf_range(7.0, 17.0)
        _make_bush(Vector3(cos(a) * r, 0.0, sin(a) * r))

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

func _make_bush(pos: Vector3) -> void:
    for j in range(3):
        var bush := MeshInstance3D.new()
        var mesh := SphereMesh.new()
        mesh.radius = randf_range(0.35, 0.62)
        mesh.height = mesh.radius * 1.7
        bush.mesh = mesh
        bush.position = pos + Vector3(randf_range(-0.35, 0.35), 0.35, randf_range(-0.35, 0.35))
        bush.scale = Vector3(1.1, 0.75, 1.0)
        var mat := StandardMaterial3D.new()
        mat.albedo_color = Color(0.12, randf_range(0.32, 0.48), 0.12)
        bush.material_override = mat
        add_child(bush)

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

func _make_block(parent: Node3D, node_name: String, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
    var part := MeshInstance3D.new()
    part.name = node_name
    var mesh := BoxMesh.new()
    mesh.size = size
    part.mesh = mesh
    part.position = pos
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.78
    part.material_override = material
    parent.add_child(part)
    return part

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.position = Vector3(0, 1.1, 4)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.42
    shape.height = 2.0
    collision.shape = shape
    player.add_child(collision)
    player_visual = Node3D.new()
    player_visual.name = "RobloxAvatar"
    player.add_child(player_visual)
    var skin := Color(1.0, 0.72, 0.48)
    var shirt := Color(0.08, 0.32, 0.95)
    var pants := Color(0.12, 0.16, 0.24)
    _make_block(player_visual, "Torso", Vector3(0.92, 0.95, 0.48), Vector3(0, 0.05, 0), shirt)
    _make_block(player_visual, "Head", Vector3(0.68, 0.68, 0.68), Vector3(0, 0.88, 0), skin)
    _make_block(player_visual, "Hair", Vector3(0.72, 0.18, 0.72), Vector3(0, 1.25, 0), Color(0.16, 0.09, 0.045))
    _make_block(player_visual, "Face", Vector3(0.36, 0.08, 0.025), Vector3(0, 0.9, -0.35), Color(0.12, 0.08, 0.06))
    left_arm = Node3D.new()
    left_arm.position = Vector3(-0.62, 0.42, 0)
    player_visual.add_child(left_arm)
    _make_block(left_arm, "LeftArm", Vector3(0.3, 0.78, 0.34), Vector3(0, -0.34, 0), skin)
    right_arm = Node3D.new()
    right_arm.position = Vector3(0.62, 0.42, 0)
    player_visual.add_child(right_arm)
    _make_block(right_arm, "RightArm", Vector3(0.3, 0.78, 0.34), Vector3(0, -0.34, 0), skin)
    left_leg = Node3D.new()
    left_leg.position = Vector3(-0.24, -0.48, 0)
    player_visual.add_child(left_leg)
    _make_block(left_leg, "LeftLeg", Vector3(0.36, 0.72, 0.4), Vector3(0, -0.34, 0), pants)
    right_leg = Node3D.new()
    right_leg.position = Vector3(0.24, -0.48, 0)
    player_visual.add_child(right_leg)
    _make_block(right_leg, "RightLeg", Vector3(0.36, 0.72, 0.4), Vector3(0, -0.34, 0), pants)
    add_child(player)
    camera = Camera3D.new()
    camera.current = true
    camera.fov = 72.0
    add_child(camera)
    camera.global_position = player.global_position + Vector3(0, 4.0, 7.0)
    camera.look_at(player.global_position + Vector3(0, 1.0, 0), Vector3.UP)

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
    fruit_button = _make_action_button(layer, "🍎 EMBER", Vector2(-160, -180), Vector2(150, 58), _cycle_fruit)
    skill_button = _make_action_button(layer, "НАВЫК 1/5 ▶", Vector2(-160, -316), Vector2(150, 58), _cycle_skill)
    ember_button = _make_action_button(layer, "СПОСОБНОСТЬ", Vector2(-160, -248), Vector2(150, 58), _use_fruit_ability)
    mastery_label = Label.new()
    mastery_label.position = Vector2(18, 145)
    mastery_label.add_theme_font_size_override("font_size", 15)
    layer.add_child(mastery_label)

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
    attack_anim_time = 0.34
    _damage_nearby(22, 2.6, false)

func _cycle_fruit() -> void:
    current_fruit = (current_fruit + 1) % FRUITS.size()
    current_skill = 0
    message_label.text = "Получен фрукт: %s!" % FRUIT_NAMES[current_fruit]
    _update_hud()

func _cycle_skill() -> void:
    current_skill = (current_skill + 1) % 5
    _update_hud()
    message_label.text = "Выбран навык: %s" % FRUIT_SKILLS[current_fruit][current_skill]

func _use_fruit_ability() -> void:
    if fruit_cooldown > 0.0:
        message_label.text = "Навык перезаряжается!"
        return
    var required_mastery: int = MASTERY_UNLOCKS[current_skill]
    if fruit_mastery[current_fruit] < required_mastery:
        message_label.text = "Нужно мастерство %d для этого навыка!" % required_mastery
        return
    fruit_cooldown = maxf(2.5, 7.0 - float(current_skill) * 0.65)
    cast_anim_time = 0.62
    var damage: int = SKILL_DAMAGE[current_fruit][current_skill]
    var radius: float = SKILL_RADIUS[current_fruit][current_skill]
    var hits := 0
    match current_fruit:
        0:
            hits = _damage_nearby(damage, radius, true)
            _show_fruit_impact(FRUIT_COLORS[0], radius, current_skill)
        1:
            hits = _damage_nearby(damage, radius, true)
            _show_fruit_impact(FRUIT_COLORS[1], radius, current_skill)
            if current_skill >= 2: _show_ice_spikes()
        2:
            hits = _damage_nearby(damage, radius, true)
            _show_lightning()
            _spawn_particle_burst(player.global_position + Vector3(0, 1.0, 0), FRUIT_COLORS[2], 36 + current_skill * 8, 3.2, 0.12, 0.65)
        3:
            hits = _damage_nearby(damage, radius, true)
            _show_vines()
            _spawn_particle_burst(player.global_position, FRUIT_COLORS[3], 30 + current_skill * 7, 2.8, 0.14, 0.85)
        4:
            hits = _damage_nearby(damage, radius, true)
            _show_fruit_impact(FRUIT_COLORS[4], radius, current_skill)
            _spawn_particle_burst(player.global_position + Vector3(0, 0.5, 0), Color(0.55, 0.9, 1.0), 40 + current_skill * 8, 3.5, 0.13, 0.9)
    if hits > 0:
        fruit_mastery[current_fruit] += hits * (5 + current_skill * 2)
        message_label.text = "%s! +%d мастерства" % [FRUIT_SKILLS[current_fruit][current_skill], hits * (5 + current_skill * 2)]
    else:
        message_label.text = "%s!" % FRUIT_SKILLS[current_fruit][current_skill]
    _update_hud()

func _show_ice_spikes() -> void:
    for i in range(8):
        var spike := MeshInstance3D.new()
        var mesh := CylinderMesh.new()
        mesh.top_radius = 0.0
        mesh.bottom_radius = 0.32
        mesh.height = 1.8
        spike.mesh = mesh
        var angle := TAU * float(i) / 8.0
        spike.position = player.global_position + Vector3(cos(angle) * 3.2, 0.9, sin(angle) * 3.2)
        var mat := StandardMaterial3D.new()
        mat.albedo_color = Color(0.45, 0.9, 1.0)
        mat.emission_enabled = true
        mat.emission = Color(0.2, 0.65, 1.0)
        spike.material_override = mat
        add_child(spike)
        var tw := create_tween()
        tw.tween_property(spike, "scale", Vector3(1, 0.01, 1), 0.7).set_delay(0.45)
        tw.tween_callback(spike.queue_free)

func _show_element_burst(tint: Color, final_scale: float) -> void:
    var burst := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 1.0
    sphere.height = 2.0
    burst.mesh = sphere
    burst.position = player.global_position + Vector3(0, 0.9, 0)
    burst.scale = Vector3(0.25, 0.25, 0.25)
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(tint.r, tint.g, tint.b, 0.62)
    material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    material.emission_enabled = true
    material.emission = tint
    burst.material_override = material
    add_child(burst)
    var tween := create_tween()
    tween.set_parallel(true)
    tween.tween_property(burst, "scale", Vector3(final_scale, final_scale, final_scale), 0.55)
    tween.tween_property(material, "albedo_color:a", 0.0, 0.55)
    tween.chain().tween_callback(burst.queue_free)

func _show_lightning() -> void:
    for enemy in enemies.duplicate():
        if not is_instance_valid(enemy):
            continue
        if player.global_position.distance_to(enemy.global_position) <= 9.0:
            var bolt := MeshInstance3D.new()
            var mesh := CylinderMesh.new()
            mesh.top_radius = 0.07
            mesh.bottom_radius = 0.22
            mesh.height = 5.0
            bolt.mesh = mesh
            bolt.position = enemy.global_position + Vector3(0, 2.5, 0)
            var mat := StandardMaterial3D.new()
            mat.albedo_color = Color(0.5, 0.85, 1.0)
            mat.emission_enabled = true
            mat.emission = Color(0.25, 0.65, 1.0)
            bolt.material_override = mat
            add_child(bolt)
            var tw := create_tween()
            tw.tween_interval(0.18)
            tw.tween_callback(bolt.queue_free)

func _show_vines() -> void:
    for i in range(10):
        var vine := MeshInstance3D.new()
        var mesh := CylinderMesh.new()
        mesh.top_radius = 0.12
        mesh.bottom_radius = 0.3
        mesh.height = randf_range(1.5, 3.2)
        vine.mesh = mesh
        var angle := TAU * float(i) / 10.0
        vine.position = player.global_position + Vector3(cos(angle) * 3.4, mesh.height * 0.5, sin(angle) * 3.4)
        vine.rotation.z = randf_range(-0.3, 0.3)
        var mat := StandardMaterial3D.new()
        mat.albedo_color = Color(0.08, 0.65, 0.18)
        mat.emission_enabled = true
        mat.emission = Color(0.02, 0.2, 0.04)
        vine.material_override = mat
        add_child(vine)
        var tw := create_tween()
        tw.tween_property(vine, "scale", Vector3(1, 0.01, 1), 0.8).set_delay(0.5)
        tw.tween_callback(vine.queue_free)


func _spawn_particle_burst(origin: Vector3, tint: Color, count: int, spread: float, size: float, lifetime: float) -> void:
    for i in range(count):
        var particle := MeshInstance3D.new()
        var mesh := SphereMesh.new()
        mesh.radius = size * randf_range(0.55, 1.25)
        mesh.height = mesh.radius * 2.0
        particle.mesh = mesh
        particle.position = origin + Vector3(randf_range(-0.45, 0.45), randf_range(0.0, 0.7), randf_range(-0.45, 0.45))
        var mat := StandardMaterial3D.new()
        mat.albedo_color = tint
        mat.emission_enabled = true
        mat.emission = tint
        particle.material_override = mat
        add_child(particle)
        var direction := Vector3(randf_range(-1.0, 1.0), randf_range(0.15, 1.0), randf_range(-1.0, 1.0)).normalized()
        var tw := create_tween()
        tw.set_parallel(true)
        tw.tween_property(particle, "position", particle.position + direction * spread, lifetime)
        tw.tween_property(particle, "scale", Vector3.ZERO, lifetime)
        tw.tween_callback(particle.queue_free).set_delay(lifetime)

func _show_fruit_impact(tint: Color, radius: float, style: int) -> void:
    _show_element_burst(tint, radius)
    _spawn_particle_burst(player.global_position + Vector3(0, 0.8, 0), tint, 26 + style * 8, 2.2 + style * 0.8, 0.16, 0.7 + style * 0.12)
    for i in range(3 + style):
        var ring := MeshInstance3D.new()
        var torus := TorusMesh.new()
        torus.inner_radius = 0.82
        torus.outer_radius = 1.0
        ring.mesh = torus
        ring.position = player.global_position + Vector3(0, 0.18 + i * 0.12, 0)
        ring.scale = Vector3(0.35, 0.35, 0.35)
        var mat := StandardMaterial3D.new()
        mat.albedo_color = Color(tint.r, tint.g, tint.b, 0.8)
        mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        mat.emission_enabled = true
        mat.emission = tint
        ring.material_override = mat
        add_child(ring)
        var tw := create_tween()
        tw.set_parallel(true)
        tw.tween_property(ring, "scale", Vector3(radius, radius, radius), 0.65 + style * 0.08)
        tw.tween_property(mat, "albedo_color:a", 0.0, 0.65 + style * 0.08)
        tw.tween_callback(ring.queue_free).set_delay(0.7 + style * 0.08)
    if style >= 2:
        for i in range(6 + style * 2):
            var shard := MeshInstance3D.new()
            var prism := PrismMesh.new()
            prism.size = Vector3(0.22, 0.9 + style * 0.12, 0.22)
            shard.mesh = prism
            var angle := TAU * float(i) / float(6 + style * 2)
            shard.position = player.global_position + Vector3(cos(angle) * radius * 0.65, 0.65, sin(angle) * radius * 0.65)
            shard.rotation.z = randf_range(-0.25, 0.25)
            var sm := StandardMaterial3D.new()
            sm.albedo_color = tint
            sm.emission_enabled = true
            sm.emission = tint
            shard.material_override = sm
            add_child(shard)
            var st := create_tween()
            st.tween_property(shard, "position:y", 0.05, 0.85)
            st.tween_callback(shard.queue_free)

func _damage_nearby(amount: int, radius: float, area_attack: bool) -> int:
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
    return hit_count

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
    hurt_anim_time = 0.28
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
        ember_button.text = ("WAIT  %.1f" % fruit_cooldown) if fruit_cooldown > 0.0 else "СПОСОБНОСТЬ"
    if fruit_button:
        fruit_button.text = "🍎 " + FRUITS[current_fruit]
    if skill_button:
        skill_button.text = "НАВЫК %d/5 ▶" % [current_skill + 1]
    if mastery_label:
        mastery_label.text = "МАСТЕРСТВО %s: %d XP   •   %s" % [FRUITS[current_fruit], fruit_mastery[current_fruit], FRUIT_SKILLS[current_fruit][current_skill]]
