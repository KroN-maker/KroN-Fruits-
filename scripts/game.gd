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
var fruit_inventory := [0, 0, 0, 0, 0]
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
var palm_nodes: Array[Node3D] = []
var palm_sway_time := 0.0
var merchant: Node3D
var merchant_button: Button
var fruit_roll_button: Button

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
    palm_sway_time += delta
    for i in range(palm_nodes.size()):
        if is_instance_valid(palm_nodes[i]):
            palm_nodes[i].rotation.z = sin(palm_sway_time * 1.15 + float(i) * 1.7) * 0.045
            palm_nodes[i].rotation.x = cos(palm_sway_time * 0.85 + float(i) * 1.3) * 0.025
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
    if player.global_position.y < -8.0:
        player.global_position = Vector3(0, 1.2, 4)
        player.velocity = Vector3.ZERO
        message_label.text = "Ты вернулся на остров начала!"
    player.global_position.x = clampf(player.global_position.x, -68.0, 68.0)
    player.global_position.z = clampf(player.global_position.z, -68.0, 68.0)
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
    sky_material.sky_top_color = Color(0.035, 0.16, 0.38)
    sky_material.sky_horizon_color = Color(0.78, 0.86, 0.92)
    sky_material.ground_bottom_color = Color(0.08, 0.16, 0.2)
    sky_material.ground_horizon_color = Color(0.48, 0.66, 0.72)
    sky.sky_material = sky_material
    environment.sky = sky
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.78, 0.86, 1.0)
    environment.ambient_light_energy = 0.95
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    environment.tonemap_exposure = 1.15
    environment.glow_enabled = true
    environment.glow_intensity = 0.35
    environment.ssao_enabled = true
    environment.ssao_radius = 2.0
    environment.ssao_intensity = 1.2
    world_environment.environment = environment
    add_child(world_environment)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.35
    sun.shadow_enabled = true
    add_child(sun)

    # Deep blue ocean surrounding the archipelago.
    _make_cylinder(105.0, 0.7, Vector3(0, -1.65, 0), Color(0.025, 0.25, 0.42), false)
    _make_island(Vector3.ZERO, 25.0, Color(0.18, 0.49, 0.22))
    _make_island(Vector3(43, 0, 0), 13.0, Color(0.24, 0.56, 0.25))
    _make_island(Vector3(-43, 0, -12), 14.0, Color(0.14, 0.39, 0.18))
    _make_island(Vector3(0, 0, -49), 16.0, Color(0.43, 0.34, 0.24))

    # Walkable wooden bridges connect all islands.
    _make_box("Merchant Bridge", Vector3(27.5, 0.12, 0), Vector3(16, 0.38, 4.8), Color(0.43, 0.25, 0.12))
    _make_box("Jungle Bridge", Vector3(-38.5, 0.12, -7), Vector3(27, 0.38, 4.8), Color(0.43, 0.25, 0.12))
    _make_box("Volcano Bridge", Vector3(0, 0.12, -33), Vector3(4.8, 0.38, 16), Color(0.43, 0.25, 0.12))
    for i in range(12):
        var x := 20.5 + float(i) * 1.25
        _make_box("Bridge Rail", Vector3(x, 0.65, 2.35), Vector3(0.18, 0.85, 0.18), Color(0.28, 0.16, 0.09))
        _make_box("Bridge Rail", Vector3(x, 0.65, -2.35), Vector3(0.18, 0.85, 0.18), Color(0.28, 0.16, 0.09))

    # Starting island: temple, palms, rocks and thick undergrowth.
    _make_box("Temple", Vector3(0, 1.35, -13.5), Vector3(8, 2.6, 3.4), Color(0.57, 0.48, 0.36))
    _make_box("Temple Roof", Vector3(0, 2.9, -13.5), Vector3(9, 0.45, 4.1), Color(0.32, 0.24, 0.18))
    for i in range(18):
        var angle := TAU * float(i) / 18.0
        var radius := randf_range(19.0, 22.0)
        _make_palm(Vector3(cos(angle) * radius, 0, sin(angle) * radius))
    for i in range(8):
        _make_rock(Vector3(randf_range(-15, 15), 0.25, randf_range(-15, 15)))
    for i in range(42):
        var a := randf() * TAU
        var r := randf_range(7.0, 17.0)
        _make_bush(Vector3(cos(a) * r, 0.0, sin(a) * r))

    # Merchant island: market stall, lanterns and a friendly NPC.
    _make_box("Market Stall", Vector3(43, 1.0, -3.2), Vector3(7, 2, 3.2), Color(0.42, 0.24, 0.12))
    _make_box("Market Canopy", Vector3(43, 2.35, -3.2), Vector3(8, 0.35, 4.0), Color(0.82, 0.2, 0.12))
    _make_box("Market Counter", Vector3(43, 0.85, -1.2), Vector3(6, 1.0, 0.8), Color(0.58, 0.34, 0.16))
    _make_merchant(Vector3(43, 0.0, 1.5))
    for i in range(9):
        var a := TAU * float(i) / 9.0
        _make_palm(Vector3(43 + cos(a) * randf_range(8.0, 10.5), 0, sin(a) * randf_range(8.0, 10.5)))

    # Jungle island: oversized leaves, glowing crystals and ruins.
    for i in range(22):
        var a := randf() * TAU
        var r := randf_range(4.0, 11.0)
        _make_palm(Vector3(-43 + cos(a) * r, 0, -12 + sin(a) * r))
    for i in range(12):
        var crystal := MeshInstance3D.new()
        var prism := PrismMesh.new()
        prism.size = Vector3(0.9, randf_range(1.8, 3.4), 0.9)
        crystal.mesh = prism
        crystal.position = Vector3(-43 + randf_range(-9, 9), 1.0, -12 + randf_range(-9, 9))
        crystal.rotation.y = randf() * TAU
        var cm := StandardMaterial3D.new()
        cm.albedo_color = Color(0.15, 0.82, 0.72)
        cm.emission_enabled = true
        cm.emission = Color(0.04, 0.42, 0.34)
        crystal.material_override = cm
        add_child(crystal)
    _make_box("Jungle Ruin", Vector3(-43, 1.2, -18), Vector3(5, 2.4, 2.0), Color(0.36, 0.42, 0.28))

    # Volcanic island: dark stone, lava glow and a central volcano.
    var volcano := MeshInstance3D.new()
    var cone := CylinderMesh.new()
    cone.top_radius = 0.8
    cone.bottom_radius = 7.0
    cone.height = 7.5
    volcano.mesh = cone
    volcano.position = Vector3(0, 3.7, -51)
    var vm := StandardMaterial3D.new()
    vm.albedo_color = Color(0.19, 0.16, 0.15)
    vm.roughness = 1.0
    volcano.material_override = vm
    add_child(volcano)
    var lava := MeshInstance3D.new()
    var lava_mesh := TorusMesh.new()
    lava_mesh.inner_radius = 0.8
    lava_mesh.outer_radius = 1.15
    lava.mesh = lava_mesh
    lava.position = Vector3(0, 6.8, -51)
    var lm := StandardMaterial3D.new()
    lm.albedo_color = Color(1.0, 0.18, 0.025)
    lm.emission_enabled = true
    lm.emission = Color(1.0, 0.08, 0.01)
    lava.material_override = lm
    add_child(lava)
    for i in range(16):
        var a := TAU * float(i) / 16.0
        _make_rock(Vector3(cos(a) * randf_range(9, 13), 0.35, -49 + sin(a) * randf_range(9, 13)))

func _make_island(center: Vector3, radius: float, grass_color: Color) -> void:
    _make_cylinder(radius, 1.0, center + Vector3(0, -0.5, 0), Color(0.78, 0.65, 0.43), true)
    _make_cylinder(radius - 1.0, 0.16, center + Vector3(0, 0.06, 0), grass_color, false)
    for i in range(18):
        var a := TAU * float(i) / 18.0
        var beach_rock := MeshInstance3D.new()
        var rock_mesh := SphereMesh.new()
        rock_mesh.radius = randf_range(0.35, 0.8)
        rock_mesh.height = rock_mesh.radius * 1.3
        beach_rock.mesh = rock_mesh
        beach_rock.position = center + Vector3(cos(a) * randf_range(radius - 1.2, radius - 0.2), 0.18, sin(a) * randf_range(radius - 1.2, radius - 0.2))
        beach_rock.scale = Vector3(1.4, 0.65, 1.0)
        var rm := StandardMaterial3D.new()
        rm.albedo_color = Color(0.42, 0.4, 0.34)
        beach_rock.material_override = rm
        add_child(beach_rock)

func _make_merchant(pos: Vector3) -> void:
    merchant = Node3D.new()
    merchant.name = "IslandMerchant"
    merchant.position = pos
    add_child(merchant)
    var skin := Color(0.88, 0.62, 0.4)
    _make_block(merchant, "MerchantBody", Vector3(0.9, 1.0, 0.48), Vector3(0, 0.55, 0), Color(0.55, 0.16, 0.12))
    _make_block(merchant, "MerchantHead", Vector3(0.68, 0.68, 0.68), Vector3(0, 1.42, 0), skin)
    _make_block(merchant, "MerchantHat", Vector3(0.95, 0.2, 0.95), Vector3(0, 1.82, 0), Color(0.16, 0.12, 0.08))
    _make_block(merchant, "MerchantLegL", Vector3(0.34, 0.72, 0.38), Vector3(-0.23, -0.28, 0), Color(0.18, 0.2, 0.25))
    _make_block(merchant, "MerchantLegR", Vector3(0.34, 0.72, 0.38), Vector3(0.23, -0.28, 0), Color(0.18, 0.2, 0.25))
    _make_block(merchant, "MerchantArmL", Vector3(0.28, 0.78, 0.3), Vector3(-0.6, 0.55, 0), skin)
    _make_block(merchant, "MerchantArmR", Vector3(0.28, 0.78, 0.3), Vector3(0.6, 0.55, 0), skin)
    var sign := Label3D.new()
    sign.text = "ТОРГОВЕЦ"
    sign.position = Vector3(0, 2.6, 0)
    sign.font_size = 48
    sign.modulate = Color(1.0, 0.86, 0.25)
    merchant.add_child(sign)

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
    var pivot := Node3D.new()
    pivot.position = pos
    add_child(pivot)
    palm_nodes.append(pivot)
    var trunk := MeshInstance3D.new()
    var trunk_mesh := CylinderMesh.new()
    trunk_mesh.top_radius = 0.18
    trunk_mesh.bottom_radius = 0.32
    trunk_mesh.height = 4.0
    trunk.mesh = trunk_mesh
    trunk.position = Vector3(0, 2.0, 0)
    var bark := StandardMaterial3D.new()
    bark.albedo_color = Color(0.34, 0.19, 0.1)
    trunk.material_override = bark
    pivot.add_child(trunk)
    for i in range(7):
        var leaf := MeshInstance3D.new()
        var leaf_mesh := SphereMesh.new()
        leaf_mesh.radius = 0.5
        leaf_mesh.height = 1.0
        leaf.mesh = leaf_mesh
        leaf.scale = Vector3(0.7, 0.25, randf_range(2.5, 3.4))
        leaf.position = Vector3(0, 4.0, 0)
        leaf.rotation.y = TAU * float(i) / 7.0
        leaf.rotation.x = -0.3 - randf_range(-0.08, 0.08)
        var leaf_material := StandardMaterial3D.new()
        leaf_material.albedo_color = Color(randf_range(0.04, 0.12), randf_range(0.34, 0.56), randf_range(0.1, 0.2))
        leaf_material.roughness = 0.8
        leaf.material_override = leaf_material
        pivot.add_child(leaf)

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
    title.text = "KroN Fruits  •  МИР ОСТРОВОВ"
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
    merchant_button = _make_action_button(layer, "ТОРГОВЕЦ • 15 МОНЕТ", Vector2(-160, -390), Vector2(190, 58), _trade_with_merchant)
    merchant_button.anchor_left = 0.0
    merchant_button.anchor_right = 0.0
    merchant_button.anchor_top = 0.0
    merchant_button.anchor_bottom = 0.0
    merchant_button.position = Vector2(18, 205)
    merchant_button.visible = false
    fruit_roll_button = _make_action_button(layer, "КРУТИТЬ ФРУКТ • 1000", Vector2(-160, -458), Vector2(220, 58), _roll_random_fruit)
    fruit_roll_button.anchor_left = 0.0
    fruit_roll_button.anchor_right = 0.0
    fruit_roll_button.anchor_top = 0.0
    fruit_roll_button.anchor_bottom = 0.0
    fruit_roll_button.position = Vector2(18, 270)
    fruit_roll_button.visible = false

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

func _trade_with_merchant() -> void:
    if not is_instance_valid(merchant) or player.global_position.distance_to(merchant.global_position) > 6.0:
        message_label.text = "Найди торговца на восточном острове!"
        return
    if coins < 15:
        message_label.text = "Торговец: нужно 15 монет за лечебное зелье."
        return
    if health >= max_health:
        message_label.text = "Здоровье уже полностью восстановлено!"
        return
    coins -= 15
    health = mini(max_health, health + 50)
    message_label.text = "Куплено зелье! +50 HP за 15 монет."
    _update_hud()

func _roll_random_fruit() -> void:
    if not is_instance_valid(merchant) or player.global_position.distance_to(merchant.global_position) > 6.0:
        message_label.text = "Найди торговца на восточном острове!"
        return
    if coins < 1000:
        message_label.text = "Торговец: нужно 1000 монет, у тебя %d." % coins
        return
    coins -= 1000
    var rolled_fruit := randi_range(0, FRUITS.size() - 1)
    fruit_inventory[rolled_fruit] += 1
    current_fruit = rolled_fruit
    current_skill = 0
    message_label.text = "УДАЧА! Выпал %s фрукт! В инвентаре: %d шт." % [FRUIT_NAMES[rolled_fruit], fruit_inventory[rolled_fruit]]
    _update_hud()

func _basic_attack() -> void:
    if attack_cooldown > 0.0:
        return
    attack_cooldown = 0.48
    attack_anim_time = 0.34
    _damage_nearby(22, 2.6, false)

func _cycle_fruit() -> void:
    var has_fruit := false
    for amount in fruit_inventory:
        if amount > 0:
            has_fruit = true
            break
    if not has_fruit:
        message_label.text = "У тебя пока нет фрукта. Купи случайный у торговца за 1000 монет!"
        return
    for step in range(1, FRUITS.size() + 1):
        var candidate := (current_fruit + step) % FRUITS.size()
        if fruit_inventory[candidate] > 0:
            current_fruit = candidate
            break
    current_skill = 0
    message_label.text = "Выбран фрукт: %s (в инвентаре %d)" % [FRUIT_NAMES[current_fruit], fruit_inventory[current_fruit]]
    _update_hud()

func _cycle_skill() -> void:
    if fruit_inventory[current_fruit] <= 0:
        message_label.text = "Сначала получи фрукт у торговца!"
        return
    current_skill = (current_skill + 1) % 5
    _update_hud()
    message_label.text = "Выбран навык: %s" % FRUIT_SKILLS[current_fruit][current_skill]

func _use_fruit_ability() -> void:
    if fruit_inventory[current_fruit] <= 0:
        message_label.text = "У тебя нет фрукта! Купи случайный у торговца за 1000 монет."
        return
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
    var owns_current_fruit := fruit_inventory[current_fruit] > 0
    if ember_button:
        ember_button.visible = owns_current_fruit
        ember_button.text = ("WAIT  %.1f" % fruit_cooldown) if fruit_cooldown > 0.0 else "СПОСОБНОСТЬ"
    if fruit_button:
        fruit_button.text = "🍎 " + (FRUITS[current_fruit] if owns_current_fruit else "НЕТ ФРУКТА")
    if skill_button:
        skill_button.visible = owns_current_fruit
        skill_button.text = "НАВЫК %d/5 ▶" % [current_skill + 1]
    if mastery_label:
        if owns_current_fruit:
            mastery_label.text = "МАСТЕРСТВО %s: %d XP   •   %s   •   В инвентаре: %d" % [FRUITS[current_fruit], fruit_mastery[current_fruit], FRUIT_SKILLS[current_fruit][current_skill], fruit_inventory[current_fruit]]
        else:
            mastery_label.text = "ФРУКТ НЕ ПОЛУЧЕН • Купи случайный у торговца за 1000 монет"
    if merchant_button:
        var near_merchant := is_instance_valid(merchant) and is_instance_valid(player) and player.global_position.distance_to(merchant.global_position) <= 6.0
        merchant_button.visible = near_merchant
        merchant_button.text = "ЗЕЛЬЕ • 15 МОНЕТ"
    if fruit_roll_button:
        var near_merchant := is_instance_valid(merchant) and is_instance_valid(player) and player.global_position.distance_to(merchant.global_position) <= 6.0
        fruit_roll_button.visible = near_merchant
        fruit_roll_button.text = "КРУТИТЬ ФРУКТ • 1000"
