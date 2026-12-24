extends Node3D

var player: CharacterBody3D
var camera_pivot: Node3D
var enemies: Array[Node3D] = []
var level := 1
var xp := 0
var coins := 0
var hp := 100
var skill_cooldown := 0.0
var attack_cooldown := 0.0
var move_vector := Vector2.ZERO
var hud: Label
var stats: Label
var joystick_origin := Vector2.ZERO
var joystick_active := false

func _ready() -> void:
    _make_world()
    _make_player()
    _make_ui()
    for i in range(5):
        _spawn_enemy(Vector3(randf_range(-12, 12), 1, randf_range(-12, 12)))

func _process(delta: float) -> void:
    skill_cooldown = maxf(0.0, skill_cooldown - delta)
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    _update_camera()
    if stats:
        stats.text = "УРОВЕНЬ %d   XP %d/100   МОНЕТЫ %d   HP %d" % [level, xp, coins, hp]
    if hud:
        hud.text = "KroN Fruits  •  Остров Начала"

func _physics_process(delta: float) -> void:
    if not player:
        return
    var input := Vector2.ZERO
    input.x = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
    input.y = Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
    input += move_vector
    input = input.limit_length(1.0)
    var direction := Vector3(input.x, 0, input.y)
    direction = direction.rotated(Vector3.UP, camera_pivot.rotation.y)
    player.velocity.x = direction.x * 6.0
    player.velocity.z = direction.z * 6.0
    if not player.is_on_floor():
        player.velocity.y -= 22.0 * delta
    else:
        player.velocity.y = -0.5
    player.move_and_slide()
    if direction.length() > 0.1:
        player.rotation.y = lerp_angle(player.rotation.y, atan2(-direction.x, -direction.z), delta * 10.0)

func _make_world() -> void:
    var env := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    environment.sky = Sky.new()
    environment.sky.sky_material = ProceduralSkyMaterial.new()
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.72, 0.82, 1.0)
    environment.ambient_light_energy = 0.8
    env.environment = environment
    add_child(env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.3
    add_child(sun)
    _box("Island", Vector3(0, -0.6, 0), Vector3(48, 1, 48), Color(0.22, 0.62, 0.34))
    _box("Beach", Vector3(0, -0.05, 0), Vector3(22, 0.15, 22), Color(0.84, 0.73, 0.48))
    _box("Temple", Vector3(0, 1.2, -13), Vector3(8, 3, 3), Color(0.56, 0.48, 0.37))
    for i in range(14):
        var x := randf_range(-21, 21)
        var z := randf_range(-21, 21)
        if absf(x) < 7 and absf(z) < 7:
            continue
        _make_palm(Vector3(x, 0, z))

func _box(n: String, pos: Vector3, size: Vector3, color: Color) -> StaticBody3D:
    var body := StaticBody3D.new()
    body.name = n
    body.position = pos
    var mesh := MeshInstance3D.new()
    var shape := BoxMesh.new()
    shape.size = size
    mesh.mesh = shape
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.9
    mesh.material_override = mat
    body.add_child(mesh)
    var collision := CollisionShape3D.new()
    var box_shape := BoxShape3D.new()
    box_shape.size = size
    collision.shape = box_shape
    body.add_child(collision)
    add_child(body)
    return body

func _make_palm(pos: Vector3) -> void:
    var trunk := MeshInstance3D.new()
    var cylinder := CylinderMesh.new()
    cylinder.top_radius = 0.22
    cylinder.bottom_radius = 0.38
    cylinder.height = 4.2
    trunk.mesh = cylinder
    trunk.position = pos + Vector3(0, 2.1, 0)
    var bark := StandardMaterial3D.new()
    bark.albedo_color = Color(0.35, 0.19, 0.09)
    trunk.material_override = bark
    add_child(trunk)
    for i in range(6):
        var leaf := MeshInstance3D.new()
        var leaf_mesh := SphereMesh.new()
        leaf_mesh.radius = 0.35
        leaf_mesh.height = 0.7
        leaf.mesh = leaf_mesh
        leaf.scale = Vector3(0.8, 0.35, 3.0)
        leaf.position = pos + Vector3(0, 4.1, 0)
        leaf.rotation.y = TAU * float(i) / 6.0
        leaf.rotation.x = -0.35
        var green := StandardMaterial3D.new()
        green.albedo_color = Color(0.08, 0.42 + randf() * 0.18, 0.16)
        leaf.material_override = green
        add_child(leaf)

func _make_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.position = Vector3(0, 1.3, 3)
    var mesh := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.48
    capsule.height = 1.9
    mesh.mesh = capsule
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.12, 0.28, 0.72)
    mesh.material_override = mat
    player.add_child(mesh)
    var collision := CollisionShape3D.new()
    var cs := CapsuleShape3D.new()
    cs.radius = 0.48
    cs.height = 1.9
    collision.shape = cs
    player.add_child(collision)
    add_child(player)
    camera_pivot = Node3D.new()
    camera_pivot.position = Vector3(0, 3.5, 0)
    player.add_child(camera_pivot)
    var camera := Camera3D.new()
    camera.position = Vector3(0, 3.0, 8.5)
    camera.rotation_degrees.x = -15
    camera.current = true
    camera_pivot.add_child(camera)

func _update_camera() -> void:
    if player and camera_pivot:
        camera_pivot.rotation.y = lerp_angle(camera_pivot.rotation.y, 0.0, 0.02)

func _spawn_enemy(pos: Vector3) -> void:
    var enemy := StaticBody3D.new()
    enemy.position = pos
    var mesh := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 0.8
    sphere.height = 1.6
    mesh.mesh = sphere
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.72, 0.16, 0.12)
    mat.emission_enabled = true
    mat.emission = Color(0.18, 0.015, 0.01)
    mesh.material_override = mat
    enemy.add_child(mesh)
    var collision := CollisionShape3D.new()
    var shape := SphereShape3D.new()
    shape.radius = 0.8
    collision.shape = shape
    enemy.add_child(collision)
    add_child(enemy)
    enemies.append(enemy)

func _make_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(18, 16)
    panel.size = Vector2(420, 76)
    layer.add_child(panel)
    var vbox := VBoxContainer.new()
    panel.add_child(vbox)
    hud = Label.new()
    hud.text = "KroN Fruits"
    hud.add_theme_font_size_override("font_size", 22)
    vbox.add_child(hud)
    stats = Label.new()
    vbox.add_child(stats)
    _add_button(layer, "УДАР", Vector2(-150, -110), Vector2(125, 62), _attack)
    _add_button(layer, "EMBER", Vector2(-150, -185), Vector2(125, 62), _ember)
    _add_button(layer, "▲", Vector2(90, -190), Vector2(62, 62), func(): move_vector = Vector2(0, -1))
    _add_button(layer, "▼", Vector2(90, -55), Vector2(62, 62), func(): move_vector = Vector2(0, 1))
    _add_button(layer, "◀", Vector2(25, -122), Vector2(62, 62), func(): move_vector = Vector2(-1, 0))
    _add_button(layer, "▶", Vector2(155, -122), Vector2(62, 62), func(): move_vector = Vector2(1, 0))

func _add_button(layer: CanvasLayer, title: String, offset: Vector2, size: Vector2, callback: Callable) -> void:
    var button := Button.new()
    button.text = title
    button.size = size
    button.position = Vector2(get_viewport().get_visible_rect().size.x + offset.x - size.x, get_viewport().get_visible_rect().size.y + offset.y - size.y)
    button.add_theme_font_size_override("font_size", 18)
    button.pressed.connect(callback)
    layer.add_child(button)

func _attack() -> void:
    if attack_cooldown > 0:
        return
    attack_cooldown = 0.55
    _damage_nearest(18)

func _ember() -> void:
    if skill_cooldown > 0:
        return
    skill_cooldown = 4.0
    _damage_nearest(45)
    var flash := OmniLight3D.new()
    flash.light_color = Color(1.0, 0.25, 0.04)
    flash.light_energy = 4.0
    flash.omni_range = 7.0
    flash.position = player.position + Vector3(0, 1, -2)
    add_child(flash)
    get_tree().create_timer(0.18).timeout.connect(flash.queue_free)

func _damage_nearest(amount: int) -> void:
    var nearest: Node3D
    var distance := 5.0
    for enemy in enemies:
        if not is_instance_valid(enemy):
            continue
        var d := player.global_position.distance_to(enemy.global_position)
        if d < distance:
            distance = d
            nearest = enemy
    if nearest:
        nearest.queue_free()
        enemies.erase(nearest)
        xp += amount
        coins += 5
        if xp >= 100:
            xp -= 100
            level += 1
        _spawn_enemy(Vector3(randf_range(-14, 14), 1, randf_range(-14, 14)))
