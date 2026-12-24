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
var stat_points := 0
var stat_melee := 0
var stat_defense := 0
var stat_sword := 0
var stat_fruit := 0
var stats_layer: CanvasLayer
var stats_summary: Label
var stats_rows: VBoxContainer
var stat_button: Button
var health := 100
var max_health := 100
var stamina := 100.0
var max_stamina := 100.0
var stamina_regen_delay := 0.0
var dash_cooldown := 0.0
var dash_time := 0.0
var dash_direction := Vector3.ZERO
var bat_owned := false
var magma_boss_defeated := false
var quest_index := 0
var quest_progress := 0
var quest_active := false
var attack_cooldown := 0.0
var ember_cooldown := 0.0
var fruit_cooldown := 0.0
var current_fruit := 0
var current_skill := 0
var fruit_mastery := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
var fruit_awakened := [false, false, false, false, false, false, false, false, false, false]
var awakening_button: Button
var fruit_inventory := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
var mastery_label: Label
var mastery_bar: ProgressBar
var skill_button: Button
var fruit_button: Button
var skill_action_buttons: Array[Button] = []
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
var attack_anim_duration := 0.42
var attack_uses_left := false
var combo_step := 0
var combo_reset_timer := 0.0
var cast_anim_time := 0.0
var hurt_anim_time := 0.0
var palm_nodes: Array[Node3D] = []
var palm_sway_time := 0.0
var merchant: Node3D
var merchant_button: Button
var fruit_roll_button: Button
var fruit_roll_in_progress := false
var health_bar: ProgressBar
var stamina_bar: ProgressBar
var stamina_label: Label
var quest_label: Label
var quest_button: Button
var dash_button: Button
var jump_button: Button
var jump_buffer_time := 0.0
var coyote_time := 0.0
var jump_anim_time := 0.0
var bat_pivot: Node3D
var bat_drops: Array[Node3D] = []
var game_paused := false
var pause_layer: CanvasLayer
var pause_status_label: Label
var joystick_base: Panel
var joystick_knob: Panel
var joystick_touch := -1
var joystick_vector := Vector2.ZERO
const JOYSTICK_RADIUS := 68.0

var game_started := false
var selected_server := 0
var menu_layer: CanvasLayer
var menu_content: Control
var loading_bar: ProgressBar
var autosave_timer := 8.0
var save_dirty := false

const SERVER_NAMES := [
    "СЕРВЕР 01 • ИЗУМРУДНЫЕ ОСТРОВА",
    "СЕРВЕР 02 • КРИСТАЛЬНЫЕ ДЖУНГЛИ",
    "СЕРВЕР 03 • ОГНЕННЫЙ ВУЛКАН"
]
const QUEST_NAMES := ["Чистка пляжа", "Налётчики рынка", "Охота в джунглях", "Вулканический громила", "Песчаная буря", "Капитан пустыни", "Ледяной дозор", "Адмирал льда"]
const QUEST_OBJECTIVES := ["Победи 5 врагов", "Победи 8 врагов", "Победи 10 врагов", "Победи 12 врагов", "Победи 12 стражей", "Победи 15 налётчиков", "Победи 15 воинов", "Победи 20 адмиралов"]
const QUEST_REQUIREMENTS := [5, 8, 10, 12, 12, 15, 15, 20]
const QUEST_MIN_LEVELS := [1, 3, 6, 10, 700, 850, 1500, 1700]
const QUEST_TARGET_LEVELS := [1, 3, 6, 10, 700, 850, 1500, 1700]
const QUEST_REWARDS_COINS := [100, 250, 400, 650, 2500, 4000, 8000, 12000]
const QUEST_REWARDS_XP := [50, 120, 220, 350, 1800, 2600, 4500, 6500]
const BASIC_ATTACK_STAMINA := 12.0
const FRUIT_SKILL_STAMINA := 20.0
const DASH_STAMINA := 28.0
const BAT_DROP_CHANCE := 0.05

func _ready() -> void:
    randomize()
    _build_main_menu()

func _build_main_menu() -> void:
    menu_layer = CanvasLayer.new()
    menu_layer.layer = 20
    add_child(menu_layer)
    var background := ColorRect.new()
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    background.color = Color(0.012, 0.025, 0.065, 1.0)
    menu_layer.add_child(background)
    var glow_left := ColorRect.new()
    glow_left.position = Vector2(-190, 90)
    glow_left.size = Vector2(460, 460)
    glow_left.color = Color(0.025, 0.18, 0.29, 0.35)
    menu_layer.add_child(glow_left)
    var glow_right := ColorRect.new()
    glow_right.anchor_left = 1.0
    glow_right.anchor_right = 1.0
    glow_right.position = Vector2(-300, 240)
    glow_right.size = Vector2(460, 460)
    glow_right.color = Color(0.24, 0.09, 0.035, 0.22)
    menu_layer.add_child(glow_right)
    menu_content = Control.new()
    menu_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    menu_layer.add_child(menu_content)
    _show_main_screen()

func _clear_menu_content() -> void:
    if not is_instance_valid(menu_content):
        return
    for child in menu_content.get_children():
        menu_content.remove_child(child)
        child.queue_free()

func _add_centered_label(value: String, width: float, height: float, y_anchor: float, y_offset: float, font_size: int, tint: Color) -> Label:
    var label := Label.new()
    label.text = value
    label.anchor_left = 0.5
    label.anchor_right = 0.5
    label.anchor_top = y_anchor
    label.anchor_bottom = y_anchor
    label.offset_left = -width * 0.5
    label.offset_right = width * 0.5
    label.offset_top = y_offset - height * 0.5
    label.offset_bottom = y_offset + height * 0.5
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    label.add_theme_font_size_override("font_size", font_size)
    label.add_theme_color_override("font_color", tint)
    menu_content.add_child(label)
    return label

func _menu_button_style(fill: Color, outline: Color) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = fill
    style.border_color = outline
    style.set_border_width_all(2)
    style.set_corner_radius_all(16)
    style.content_margin_left = 22.0
    style.content_margin_right = 22.0
    style.content_margin_top = 12.0
    style.content_margin_bottom = 12.0
    return style

func _make_menu_button(value: String, width: float, height: float, y_anchor: float, y_offset: float, callback: Callable, accent: Color) -> Button:
    var button := Button.new()
    button.text = value
    button.anchor_left = 0.5
    button.anchor_right = 0.5
    button.anchor_top = y_anchor
    button.anchor_bottom = y_anchor
    button.offset_left = -width * 0.5
    button.offset_right = width * 0.5
    button.offset_top = y_offset - height * 0.5
    button.offset_bottom = y_offset + height * 0.5
    button.add_theme_font_size_override("font_size", 25)
    button.add_theme_color_override("font_color", Color(0.95, 0.98, 1.0))
    button.add_theme_color_override("font_hover_color", Color.WHITE)
    button.add_theme_stylebox_override("normal", _menu_button_style(Color(0.035, 0.085, 0.14, 0.96), accent))
    button.add_theme_stylebox_override("hover", _menu_button_style(Color(0.07, 0.17, 0.24, 1.0), Color(0.35, 0.85, 1.0)))
    button.add_theme_stylebox_override("pressed", _menu_button_style(Color(0.09, 0.23, 0.28, 1.0), Color(0.6, 0.94, 1.0)))
    button.pressed.connect(callback)
    menu_content.add_child(button)
    return button

func _make_anchored_menu_button(value: String, left_anchor: float, right_anchor: float, top_anchor: float, bottom_anchor: float, callback: Callable, accent: Color) -> Button:
    var button := Button.new()
    button.text = value
    button.anchor_left = left_anchor
    button.anchor_right = right_anchor
    button.anchor_top = top_anchor
    button.anchor_bottom = bottom_anchor
    button.offset_left = 0
    button.offset_right = 0
    button.offset_top = 0
    button.offset_bottom = 0
    button.add_theme_font_size_override("font_size", 18)
    button.add_theme_color_override("font_color", Color(0.95, 0.98, 1.0))
    button.add_theme_stylebox_override("normal", _menu_button_style(Color(0.035, 0.085, 0.14, 0.96), accent))
    button.add_theme_stylebox_override("hover", _menu_button_style(Color(0.07, 0.17, 0.24, 1.0), Color(0.35, 0.85, 1.0)))
    button.add_theme_stylebox_override("pressed", _menu_button_style(Color(0.09, 0.23, 0.28, 1.0), Color(0.6, 0.94, 1.0)))
    button.pressed.connect(callback)
    menu_content.add_child(button)
    return button

func _show_main_screen() -> void:
    _clear_menu_content()
    var title := Label.new()
    title.text = "KroN Fruits"
    title.anchor_left = 0.06
    title.anchor_right = 0.52
    title.anchor_top = 0.08
    title.anchor_bottom = 0.32
    title.add_theme_font_size_override("font_size", 54)
    title.add_theme_color_override("font_color", Color(0.94, 0.98, 1.0))
    menu_content.add_child(title)
    var subtitle := Label.new()
    subtitle.text = "ОТКРОЙ МИР • НАЙДИ СИЛУ"
    subtitle.anchor_left = 0.07
    subtitle.anchor_right = 0.49
    subtitle.anchor_top = 0.31
    subtitle.anchor_bottom = 0.43
    subtitle.add_theme_font_size_override("font_size", 17)
    subtitle.add_theme_color_override("font_color", Color(0.33, 0.86, 1.0))
    menu_content.add_child(subtitle)
    _make_anchored_menu_button("PLAY  ▶", 0.08, 0.43, 0.53, 0.75, Callable(self, "_show_server_menu"), Color(0.12, 0.72, 0.92))
    var server_title := Label.new()
    server_title.text = "ВЫБЕРИ СЕРВЕР"
    server_title.anchor_left = 0.59
    server_title.anchor_right = 0.96
    server_title.anchor_top = 0.06
    server_title.anchor_bottom = 0.18
    server_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    server_title.add_theme_font_size_override("font_size", 22)
    server_title.add_theme_color_override("font_color", Color(0.33, 0.86, 1.0))
    menu_content.add_child(server_title)
    for i in range(SERVER_NAMES.size()):
        var top := 0.20 + float(i) * 0.245
        var card_text := str(SERVER_NAMES[i]) + "\n" + _server_save_summary(i)
        var card := _make_anchored_menu_button(card_text, 0.58, 0.97, top, top + 0.205, Callable(self, "_select_server").bind(i), Color(0.12 + float(i) * 0.07, 0.62, 0.82))
        card.add_theme_font_size_override("font_size", 14)
    var footer := Label.new()
    footer.text = "3 ОСТРОВА • 3 МОРЯ • СОХРАНЕНИЕ ПРОГРЕССА"
    footer.anchor_left = 0.06
    footer.anchor_right = 0.52
    footer.anchor_top = 0.84
    footer.anchor_bottom = 0.95
    footer.add_theme_font_size_override("font_size", 13)
    footer.add_theme_color_override("font_color", Color(0.42, 0.57, 0.68))
    menu_content.add_child(footer)

func _server_save_summary(server_id: int) -> String:
    var config := ConfigFile.new()
    var error := config.load("user://kron_fruits_server_%d.cfg" % (server_id + 1))
    if error != OK:
        return "НОВАЯ ИГРА  •  ЛИЧНОЕ СОХРАНЕНИЕ"
    var saved_level := int(config.get_value("player", "level", 1))
    var saved_coins := int(config.get_value("player", "coins", 0))
    return "ПРОДОЛЖИТЬ  •  УРОВЕНЬ %d  •  %d МОНЕТ" % [saved_level, saved_coins]

func _show_server_menu() -> void:
    _clear_menu_content()
    _add_centered_label("ВЫБЕРИ СЕРВЕР", 760, 70, 0.13, 0, 40, Color(0.94, 0.98, 1.0))
    _add_centered_label("У каждого сервера своё отдельное сохранение", 760, 44, 0.23, 0, 18, Color(0.6, 0.76, 0.86))
    for i in range(SERVER_NAMES.size()):
        var card_text: String = str(SERVER_NAMES[i]) + "\n" + _server_save_summary(i)
        var button := _make_menu_button(card_text, 780, 112, 0.37 + float(i) * 0.19, 0, Callable(self, "_select_server").bind(i), Color(0.12 + float(i) * 0.07, 0.62, 0.82))
        button.add_theme_font_size_override("font_size", 20)
    _make_menu_button("← НАЗАД", 260, 58, 0.94, 0, Callable(self, "_show_main_screen"), Color(0.35, 0.48, 0.62))

func _select_server(server_id: int) -> void:
    selected_server = clampi(server_id, 0, SERVER_NAMES.size() - 1)
    _show_loading_screen()

func _show_loading_screen() -> void:
    _clear_menu_content()
    _add_centered_label("ЗАГРУЗКА МИРА", 720, 76, 0.34, 0, 42, Color(0.93, 0.98, 1.0))
    _add_centered_label(SERVER_NAMES[selected_server], 760, 48, 0.45, 0, 19, Color(0.35, 0.84, 1.0))
    _add_centered_label("Создаём острова • Загружаем героя • Проверяем сохранение", 760, 48, 0.54, 0, 16, Color(0.66, 0.76, 0.86))
    loading_bar = ProgressBar.new()
    loading_bar.min_value = 0.0
    loading_bar.max_value = 100.0
    loading_bar.value = 0.0
    loading_bar.show_percentage = true
    loading_bar.anchor_left = 0.5
    loading_bar.anchor_right = 0.5
    loading_bar.anchor_top = 0.65
    loading_bar.anchor_bottom = 0.65
    loading_bar.offset_left = -260
    loading_bar.offset_right = 260
    loading_bar.offset_top = -14
    loading_bar.offset_bottom = 14
    menu_content.add_child(loading_bar)
    var tween := create_tween()
    tween.tween_property(loading_bar, "value", 100.0, 2.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
    tween.tween_callback(Callable(self, "_load_selected_server"))

func _load_selected_server() -> void:
    if is_instance_valid(menu_layer):
        menu_layer.queue_free()
    menu_layer = null
    menu_content = null
    _build_world()
    _build_player()
    var had_save := _load_game_save()
    _build_hud()
    game_started = true
    for i in range(STARTING_ENEMIES):
        _spawn_enemy()
    autosave_timer = 5.0
    _update_hud()
    if had_save:
        message_label.text = "Сохранение загружено • %s" % SERVER_NAMES[selected_server]
    else:
        message_label.text = "Добро пожаловать! Исследуй острова и найди торговца."
        _save_game()

func _save_file_path() -> String:
    return "user://kron_fruits_server_%d.cfg" % (selected_server + 1)

func _load_game_save() -> bool:
    var config := ConfigFile.new()
    if config.load(_save_file_path()) != OK:
        return false
    level = maxi(1, int(config.get_value("player", "level", 1)))
    xp = maxi(0, int(config.get_value("player", "xp", 0)))
    coins = maxi(0, int(config.get_value("player", "coins", 0)))
    stat_points = maxi(0, int(config.get_value("stats", "points", 0)))
    stat_melee = maxi(0, int(config.get_value("stats", "melee", 0)))
    stat_defense = maxi(0, int(config.get_value("stats", "defense", 0)))
    stat_sword = maxi(0, int(config.get_value("stats", "sword", 0)))
    stat_fruit = maxi(0, int(config.get_value("stats", "fruit", 0)))
    max_health = maxi(100, int(config.get_value("player", "max_health", 100)))
    health = clampi(int(config.get_value("player", "health", max_health)), 1, max_health)
    stamina = clampf(float(config.get_value("player", "stamina", max_stamina)), 0.0, max_stamina)
    bat_owned = bool(config.get_value("player", "bat_owned", false))
    magma_boss_defeated = bool(config.get_value("world", "magma_boss_defeated", false))
    quest_index = clampi(int(config.get_value("quests", "index", 0)), 0, QUEST_NAMES.size())
    quest_progress = maxi(0, int(config.get_value("quests", "progress", 0)))
    quest_active = bool(config.get_value("quests", "active", false))
    if quest_index < QUEST_NAMES.size():
        quest_progress = mini(quest_progress, QUEST_REQUIREMENTS[quest_index])
    current_fruit = clampi(int(config.get_value("fruits", "selected", 0)), 0, FruitCatalog.FRUITS.size() - 1)
    current_skill = clampi(int(config.get_value("fruits", "skill", 0)), 0, 4)
    var inventory_value: Variant = config.get_value("fruits", "inventory", fruit_inventory)
    if inventory_value is Array:
        fruit_inventory.clear()
        for i in range(FruitCatalog.FRUITS.size()):
            var saved_amount := int(inventory_value[i]) if i < inventory_value.size() else 0
            fruit_inventory.append(maxi(0, saved_amount))
    var awakened_value: Variant = config.get_value("fruits", "awakened", fruit_awakened)
    if awakened_value is Array:
        fruit_awakened.clear()
        for i in range(FruitCatalog.FRUITS.size()):
            fruit_awakened.append(bool(awakened_value[i]) if i < awakened_value.size() else false)
    var mastery_value: Variant = config.get_value("fruits", "mastery", fruit_mastery)
    if mastery_value is Array:
        fruit_mastery.clear()
        for i in range(FruitCatalog.FRUITS.size()):
            var saved_mastery := int(mastery_value[i]) if i < mastery_value.size() else 0
            fruit_mastery.append(maxi(0, saved_mastery))
    var saved_position: Variant = config.get_value("world", "player_position", Vector3(0, 1.1, 4))
    if typeof(saved_position) == TYPE_VECTOR3:
        var safe_position: Vector3 = saved_position
        safe_position.x = clampf(safe_position.x, -86.0, 86.0)
        safe_position.z = clampf(safe_position.z, -86.0, 86.0)
        safe_position.y = clampf(safe_position.y, 0.8, 30.0)
        player.global_position = safe_position
    player.rotation.y = float(config.get_value("world", "player_rotation", 0.0))
    if bat_owned:
        _equip_player_bat()
    save_dirty = false
    return true

func _save_game() -> void:
    if not game_started or not is_instance_valid(player):
        return
    var config := ConfigFile.new()
    config.set_value("meta", "version", 1)
    config.set_value("meta", "game_version", "3.0.0")
    config.set_value("meta", "server", SERVER_NAMES[selected_server])
    config.set_value("meta", "saved_at", Time.get_datetime_string_from_system())
    config.set_value("player", "level", level)
    config.set_value("player", "xp", xp)
    config.set_value("player", "coins", coins)
    config.set_value("stats", "points", stat_points)
    config.set_value("stats", "melee", stat_melee)
    config.set_value("stats", "defense", stat_defense)
    config.set_value("stats", "sword", stat_sword)
    config.set_value("stats", "fruit", stat_fruit)
    config.set_value("player", "health", health)
    config.set_value("player", "max_health", max_health)
    config.set_value("player", "stamina", stamina)
    config.set_value("player", "bat_owned", bat_owned)
    config.set_value("world", "magma_boss_defeated", magma_boss_defeated)
    config.set_value("quests", "index", quest_index)
    config.set_value("quests", "progress", quest_progress)
    config.set_value("quests", "active", quest_active)
    config.set_value("fruits", "inventory", fruit_inventory)
    config.set_value("fruits", "mastery", fruit_mastery)
    config.set_value("fruits", "awakened", fruit_awakened)
    config.set_value("fruits", "selected", current_fruit)
    config.set_value("fruits", "skill", current_skill)
    config.set_value("world", "player_position", player.global_position)
    config.set_value("world", "player_rotation", player.rotation.y)
    var error := config.save(_save_file_path())
    if error == OK:
        save_dirty = false
    else:
        push_warning("Не удалось сохранить KroN Fruits: %s" % error_string(error))

func _notification(what: int) -> void:
    if game_started and (what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_PREDELETE):
        _save_game()

func _unhandled_input(event: InputEvent) -> void:
    if not game_started:
        return
    if event is InputEventScreenTouch:
        if event.pressed:
            if _is_inside_joystick(event.position):
                joystick_touch = event.index
                _update_virtual_joystick(event.position)
            elif _is_inside_camera_look_area(event.position):
                look_touch = event.index
                last_look_position = event.position
        else:
            if event.index == joystick_touch:
                joystick_touch = -1
                joystick_vector = Vector2.ZERO
                _center_joystick_knob()
            if event.index == look_touch:
                look_touch = -1
    elif event is InputEventScreenDrag:
        if event.index == joystick_touch:
            _update_virtual_joystick(event.position)
        elif event.index == look_touch:
            _rotate_camera(event.position - last_look_position)
            last_look_position = event.position
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed and _is_inside_camera_look_area(event.position):
            look_touch = 99
            last_look_position = event.position
        elif not event.pressed and look_touch == 99:
            look_touch = -1
    elif event is InputEventMouseMotion and look_touch == 99 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
        _rotate_camera(event.relative)

func _is_inside_joystick(screen_position: Vector2) -> bool:
    return is_instance_valid(joystick_base) and joystick_base.get_global_rect().has_point(screen_position)

func _is_inside_camera_look_area(screen_position: Vector2) -> bool:
    var viewport_size := get_viewport().get_visible_rect().size
    # Camera is controlled only by dragging in the open upper/middle right-side zone.
    # Bottom action buttons and the entire left movement side never rotate the camera.
    return screen_position.x >= viewport_size.x * 0.55 and screen_position.y >= viewport_size.y * 0.16 and screen_position.y <= viewport_size.y * 0.70

func _update_virtual_joystick(screen_position: Vector2) -> void:
    if not is_instance_valid(joystick_base) or not is_instance_valid(joystick_knob):
        return
    var center := joystick_base.get_global_rect().get_center()
    var displacement := (screen_position - center).limit_length(JOYSTICK_RADIUS)
    joystick_vector = displacement / JOYSTICK_RADIUS
    joystick_knob.position = joystick_base.size * 0.5 + displacement - joystick_knob.size * 0.5

func _center_joystick_knob() -> void:
    if is_instance_valid(joystick_knob) and is_instance_valid(joystick_base):
        joystick_knob.position = joystick_base.size * 0.5 - joystick_knob.size * 0.5

func _rotate_camera(delta: Vector2) -> void:
    # Natural drag: swipe right looks right; swipe up looks up.
    camera_yaw -= delta.x * 0.006
    camera_pitch = clampf(camera_pitch - delta.y * 0.004, -0.75, 0.28)

func _process(delta: float) -> void:
    if not game_started:
        return
    autosave_timer -= delta
    if autosave_timer <= 0.0:
        _save_game()
        autosave_timer = 8.0
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    combo_reset_timer = maxf(0.0, combo_reset_timer - delta)
    if combo_reset_timer <= 0.0:
        combo_step = 0
    ember_cooldown = maxf(0.0, ember_cooldown - delta)
    fruit_cooldown = maxf(0.0, fruit_cooldown - delta)
    invulnerability = maxf(0.0, invulnerability - delta)
    dash_cooldown = maxf(0.0, dash_cooldown - delta)
    dash_time = maxf(0.0, dash_time - delta)
    stamina_regen_delay = maxf(0.0, stamina_regen_delay - delta)
    if stamina_regen_delay <= 0.0 and dash_time <= 0.0:
        stamina = minf(max_stamina, stamina + 24.0 * delta)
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
    for drop in bat_drops.duplicate():
        if not is_instance_valid(drop):
            bat_drops.erase(drop)
            continue
        drop.rotation.y += delta * 1.4
        drop.position.y = 0.45 + sin(Time.get_ticks_msec() * 0.003 + float(drop.get_instance_id() % 17)) * 0.12
        if is_instance_valid(player) and player.global_position.distance_to(drop.global_position) < 1.8:
            _pick_up_bat(drop)
    _update_hud()

func _physics_process(delta: float) -> void:
    if not game_started or not is_instance_valid(player):
        return
    var input_vector := Vector2.ZERO
    input_vector.x = float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
    input_vector.y = float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
    for direction in held_directions.values():
        input_vector += direction
    input_vector += joystick_vector
    input_vector = input_vector.limit_length(1.0)
    var forward := -camera.global_basis.z
    var right := camera.global_basis.x
    forward.y = 0.0
    right.y = 0.0
    forward = forward.normalized()
    right = right.normalized()
    var move_direction := (right * input_vector.x + forward * -input_vector.y).normalized()
    if dash_time > 0.0:
        player.velocity.x = dash_direction.x * 17.0
        player.velocity.z = dash_direction.z * 17.0
    else:
        var target_velocity := move_direction * 7.0
        var current_horizontal := Vector3(player.velocity.x, 0.0, player.velocity.z)
        var acceleration := 32.0 if input_vector.length() > 0.05 else 40.0
        var next_horizontal := current_horizontal.move_toward(target_velocity, acceleration * delta)
        player.velocity.x = next_horizontal.x
        player.velocity.z = next_horizontal.z
    var grounded_before_move := player.is_on_floor()
    if grounded_before_move:
        coyote_time = 0.14
    else:
        coyote_time = maxf(0.0, coyote_time - delta)
    jump_buffer_time = maxf(0.0, jump_buffer_time - delta)
    if Input.is_action_just_pressed("ui_accept"):
        _jump_pressed()
    if jump_buffer_time > 0.0 and coyote_time > 0.0:
        player.velocity.y = 9.2
        jump_buffer_time = 0.0
        coyote_time = 0.0
        jump_anim_time = 0.28
        _spawn_particle_burst(player.global_position + Vector3(0, 0.12, 0), Color(0.55, 0.82, 1.0), 8, 0.55, 0.05, 0.2)
    jump_anim_time = maxf(0.0, jump_anim_time - delta)
    player.velocity.y -= 24.0 * delta
    player.move_and_slide()
    _enforce_sea_gates()
    if player.global_position.y < -8.0:
        player.global_position = Vector3(0, 1.2, 4)
        player.velocity = Vector3.ZERO
        message_label.text = "Ты вернулся на остров начала!"
    player.global_position.x = clampf(player.global_position.x, -88.0, 88.0)
    player.global_position.z = clampf(player.global_position.z, -88.0, 88.0)
    if move_direction.length() > 0.1:
        player.rotation.y = lerp_angle(player.rotation.y, atan2(-move_direction.x, -move_direction.z), delta * 11.0)
    if player_visual:
        var moving := Vector2(player.velocity.x, player.velocity.z).length() > 0.5
        walk_time += delta * (10.0 if moving else 2.0)
        var swing := sin(walk_time) * (0.62 if moving else 0.025)
        var airborne := not player.is_on_floor()
        var jump_pose := 0.55 if airborne else 0.0
        var punch_power := 0.0
        if attack_anim_time > 0.0:
            var attack_progress := 1.0 - attack_anim_time / maxf(0.01, attack_anim_duration)
            punch_power = sin(clampf(attack_progress, 0.0, 1.0) * PI)
        var cast_pose := 0.0
        if cast_anim_time > 0.0:
            cast_pose = -sin((1.0 - cast_anim_time / 0.62) * PI) * 1.25
        var combo_force := 1.0 + float(maxi(0, combo_step - 1)) * 0.18
        var punch_arm := 1.28 * punch_power * combo_force
        var recoil_arm := -0.24 * punch_power
        var step_leg := (0.72 if combo_step < 3 else 0.95) * punch_power
        var support_leg := -0.16 * punch_power
        left_arm.rotation.x = swing * 0.8 + (punch_arm if attack_uses_left else recoil_arm) - jump_pose
        right_arm.rotation.x = -swing * 0.8 + (recoil_arm if attack_uses_left else punch_arm) + cast_pose - jump_pose
        left_arm.rotation.z = 0.08 * punch_power if attack_uses_left else 0.0
        right_arm.rotation.z = -0.08 * punch_power if not attack_uses_left else (-0.12 if cast_anim_time > 0.0 else 0.0)
        left_leg.rotation.x = -swing + (step_leg if attack_uses_left else support_leg) + (0.32 if airborne else 0.0)
        right_leg.rotation.x = swing + (support_leg if attack_uses_left else step_leg) - (0.32 if airborne else 0.0)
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
    environment.glow_intensity = 0.48
    environment.glow_bloom = 0.12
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
    _make_cylinder(145.0, 0.7, Vector3(0, -0.35, 0), Color(0.015, 0.16, 0.34, 1.0), false)
    _make_island(Vector3.ZERO, 25.0, Color(0.18, 0.49, 0.22))
    _make_island(Vector3(43, 0, 0), 13.0, Color(0.24, 0.56, 0.25))
    _make_island(Vector3(-43, 0, -12), 14.0, Color(0.14, 0.39, 0.18))
    _make_island(Vector3(0, 0, -49), 16.0, Color(0.43, 0.34, 0.24))
    _make_island(Vector3(48, 0, -43), 13.0, Color(0.72, 0.64, 0.34))
    _make_island(Vector3(-58, 0, 42), 14.0, Color(0.30, 0.37, 0.52))

    # Walkable wooden bridges connect all islands.
    _make_box("Merchant Bridge", Vector3(27.5, 0.12, 0), Vector3(16, 0.38, 4.8), Color(0.43, 0.25, 0.12))
    _make_box("Jungle Bridge", Vector3(-38.5, 0.12, -7), Vector3(27, 0.38, 4.8), Color(0.43, 0.25, 0.12))
    _make_box("Volcano Bridge", Vector3(0, 0.12, -33), Vector3(4.8, 0.38, 16), Color(0.43, 0.25, 0.12))
    _make_bridge_between(Vector3(8, 0.12, -49), Vector3(38, 0.12, -43), 4.8, "Second Sea Bridge")
    _make_bridge_between(Vector3(-48, 0.12, -12), Vector3(-50, 0.12, 30), 4.8, "Third Sea Bridge")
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
    _make_named_npc(Vector3(5, 0, -8), "КАПИТАН РОУ", Color(0.15, 0.24, 0.52), Color(0.85, 0.68, 0.48), "Квесты Первого моря")
    _make_named_npc(Vector3(-43, 0, -12), "ЛЕСНОЙ МАСТЕР", Color(0.10, 0.38, 0.18), Color(0.62, 0.42, 0.25), "Охота в джунглях")
    _make_named_npc(Vector3(0, 0, -51), "СТРАЖ ВУЛКАНА", Color(0.52, 0.10, 0.035), Color(0.92, 0.42, 0.22), "Охота на громил")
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

    # Second Sea: golden dunes, a harbor and an ancient lighthouse.
    _make_box("Second Sea Harbor", Vector3(48, 0.8, -43), Vector3(9, 1.6, 5), Color(0.48, 0.34, 0.18))
    _make_box("Second Sea Lighthouse", Vector3(52, 3.2, -48), Vector3(3.2, 6.4, 3.2), Color(0.82, 0.75, 0.55))
    _make_box("Second Sea Lighthouse Roof", Vector3(52, 6.6, -48), Vector3(4.0, 0.55, 4.0), Color(0.48, 0.13, 0.08))
    _make_world_sign(Vector3(48, 3.0, -33), "ВТОРОЕ МОРЕ • УРОВЕНЬ 700", Color(1.0, 0.78, 0.28))
    _make_named_npc(Vector3(48, 0, -34), "ПУСТЫННЫЙ СТРАЖ", Color(0.72, 0.43, 0.12), Color(0.72, 0.48, 0.30), "Вход во Второе море • 700")
    for i in range(10):
        _make_rock(Vector3(48 + randf_range(-9, 9), 0.35, -43 + randf_range(-9, 9)))

    # Third Sea: cold cliffs, ancient ruins and glowing blue crystals.
    _make_box("Third Sea Citadel", Vector3(-58, 1.8, 42), Vector3(8, 3.6, 6), Color(0.28, 0.34, 0.46))
    _make_box("Third Sea Citadel Roof", Vector3(-58, 3.9, 42), Vector3(10, 0.55, 7), Color(0.12, 0.18, 0.29))
    _make_world_sign(Vector3(-58, 4.4, 32), "ТРЕТЬЕ МОРЕ • УРОВЕНЬ 1500", Color(0.45, 0.85, 1.0))
    _make_named_npc(Vector3(-58, 0, 30), "ЛЕДЯНОЙ ХРАНИТЕЛЬ", Color(0.12, 0.42, 0.72), Color(0.65, 0.78, 0.9), "Вход в Третье море • 1500")
    for i in range(14):
        var crystal := MeshInstance3D.new()
        var crystal_mesh := PrismMesh.new()
        crystal_mesh.size = Vector3(0.8, randf_range(1.5, 3.2), 0.8)
        crystal.mesh = crystal_mesh
        crystal.position = Vector3(-58 + randf_range(-11, 11), 1.1, 42 + randf_range(-11, 11))
        crystal.rotation.y = randf() * TAU
        var crystal_mat := StandardMaterial3D.new()
        crystal_mat.albedo_color = Color(0.22, 0.68, 0.95)
        crystal_mat.emission_enabled = true
        crystal_mat.emission = Color(0.08, 0.34, 0.72)
        crystal.material_override = crystal_mat
        add_child(crystal)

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
    _add_world_details()

func _add_world_details() -> void:
    # Main island: stone torches, crates and a small harbor landmark.
    for pos in [Vector3(-8, 0, -7), Vector3(8, 0, -7), Vector3(-8, 0, -18), Vector3(8, 0, -18)]:
        _make_lantern(pos, Color(1.0, 0.68, 0.24))
    _make_box("Harbor Crate A", Vector3(-11, 0.65, 8), Vector3(1.2, 1.3, 1.2), Color(0.42, 0.24, 0.11))
    _make_box("Harbor Crate B", Vector3(-12.2, 0.5, 7.5), Vector3(1.0, 1.0, 1.0), Color(0.55, 0.32, 0.14))
    _make_box("Harbor Dock", Vector3(-14, 0.18, 11), Vector3(7.5, 0.35, 3.4), Color(0.34, 0.2, 0.1))
    for i in range(5):
        _make_box("Dock Plank", Vector3(-16.8 + float(i) * 1.35, 0.38, 11), Vector3(0.12, 0.12, 3.5), Color(0.2, 0.12, 0.07))

    # Merchant island: warm lights and market storage.
    for pos in [Vector3(38, 0, -5), Vector3(48, 0, -5), Vector3(38, 0, 4), Vector3(48, 0, 4)]:
        _make_lantern(pos, Color(1.0, 0.48, 0.16))
    _make_box("Merchant Crate", Vector3(47, 0.55, 1), Vector3(1.1, 1.1, 1.1), Color(0.48, 0.27, 0.12))
    _make_box("Merchant Supply Chest", Vector3(39, 0.55, 2), Vector3(1.4, 1.1, 0.9), Color(0.2, 0.25, 0.32))

    # Jungle: bioluminescent mushrooms and ancient standing stones.
    for i in range(14):
        var angle := TAU * float(i) / 14.0
        var mushroom_pos := Vector3(-43 + cos(angle) * randf_range(5.5, 10.0), 0, -12 + sin(angle) * randf_range(5.5, 10.0))
        _make_glow_mushroom(mushroom_pos, Color(0.18, 0.85, 0.72))
    for i in range(5):
        var pillar := MeshInstance3D.new()
        var pillar_mesh := CylinderMesh.new()
        pillar_mesh.top_radius = 0.48
        pillar_mesh.bottom_radius = 0.62
        pillar_mesh.height = randf_range(2.2, 3.6)
        pillar.mesh = pillar_mesh
        pillar.position = Vector3(-43 + randf_range(-8, 8), pillar_mesh.height * 0.5, -12 + randf_range(-8, 8))
        var pillar_mat := StandardMaterial3D.new()
        pillar_mat.albedo_color = Color(0.34, 0.39, 0.32)
        pillar_mat.roughness = 1.0
        pillar.material_override = pillar_mat
        add_child(pillar)

    # Volcano: glowing vents around the crater.
    for i in range(7):
        var angle := TAU * float(i) / 7.0
        var vent := MeshInstance3D.new()
        var vent_mesh := SphereMesh.new()
        vent_mesh.radius = 0.65
        vent_mesh.height = 0.45
        vent.mesh = vent_mesh
        vent.position = Vector3(cos(angle) * 4.2, 5.8, -51 + sin(angle) * 4.2)
        var vent_mat := StandardMaterial3D.new()
        vent_mat.albedo_color = Color(1.0, 0.16, 0.025)
        vent_mat.emission_enabled = true
        vent_mat.emission = Color(1.0, 0.08, 0.01)
        vent.material_override = vent_mat
        add_child(vent)

    # Soft clouds give the horizon more depth without heavy textures.
    for i in range(12):
        var cloud := Node3D.new()
        cloud.position = Vector3(randf_range(-62, 62), randf_range(22, 31), randf_range(-62, 62))
        add_child(cloud)
        for part in range(3):
            var puff := MeshInstance3D.new()
            var puff_mesh := SphereMesh.new()
            puff_mesh.radius = randf_range(1.6, 2.8)
            puff_mesh.height = puff_mesh.radius * 1.1
            puff.mesh = puff_mesh
            puff.position = Vector3(float(part - 1) * 1.7, randf_range(-0.2, 0.4), randf_range(-0.5, 0.5))
            puff.scale = Vector3(1.5, 0.65, 1.0)
            var cloud_mat := StandardMaterial3D.new()
            cloud_mat.albedo_color = Color(0.83, 0.9, 0.98, 0.82)
            cloud_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
            cloud_mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
            puff.material_override = cloud_mat
            cloud.add_child(puff)

func _make_lantern(pos: Vector3, tint: Color) -> void:
    var post := MeshInstance3D.new()
    var post_mesh := CylinderMesh.new()
    post_mesh.top_radius = 0.09
    post_mesh.bottom_radius = 0.14
    post_mesh.height = 2.6
    post.mesh = post_mesh
    post.position = pos + Vector3(0, 1.3, 0)
    var wood := StandardMaterial3D.new()
    wood.albedo_color = Color(0.25, 0.15, 0.09)
    post.material_override = wood
    add_child(post)
    var orb := MeshInstance3D.new()
    var orb_mesh := SphereMesh.new()
    orb_mesh.radius = 0.28
    orb_mesh.height = 0.56
    orb.mesh = orb_mesh
    orb.position = pos + Vector3(0, 2.65, 0)
    var glow := StandardMaterial3D.new()
    glow.albedo_color = tint
    glow.emission_enabled = true
    glow.emission = tint * 1.4
    orb.material_override = glow
    add_child(orb)
    var light := OmniLight3D.new()
    light.position = pos + Vector3(0, 2.7, 0)
    light.light_color = tint
    light.light_energy = 0.65
    light.omni_range = 6.5
    add_child(light)

func _make_glow_mushroom(pos: Vector3, tint: Color) -> void:
    var stem := MeshInstance3D.new()
    var stem_mesh := CylinderMesh.new()
    stem_mesh.top_radius = 0.08
    stem_mesh.bottom_radius = 0.13
    stem_mesh.height = 0.65
    stem.mesh = stem_mesh
    stem.position = pos + Vector3(0, 0.32, 0)
    var stem_mat := StandardMaterial3D.new()
    stem_mat.albedo_color = Color(0.62, 0.78, 0.65)
    stem.material_override = stem_mat
    add_child(stem)
    var cap := MeshInstance3D.new()
    var cap_mesh := SphereMesh.new()
    cap_mesh.radius = 0.38
    cap_mesh.height = 0.32
    cap.mesh = cap_mesh
    cap.position = pos + Vector3(0, 0.68, 0)
    var cap_mat := StandardMaterial3D.new()
    cap_mat.albedo_color = tint
    cap_mat.emission_enabled = true
    cap_mat.emission = tint * 0.65
    cap.material_override = cap_mat
    add_child(cap)

func _make_bridge_between(start: Vector3, finish: Vector3, width: float, bridge_name: String) -> void:
    var delta := finish - start
    var bridge := StaticBody3D.new()
    bridge.name = bridge_name
    bridge.position = (start + finish) * 0.5
    bridge.rotation.y = -atan2(delta.z, delta.x)
    var visual := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = Vector3(delta.length(), 0.38, width)
    visual.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.43, 0.25, 0.12)
    material.roughness = 0.88
    visual.material_override = material
    bridge.add_child(visual)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = mesh.size
    collision.shape = shape
    bridge.add_child(collision)
    add_child(bridge)

func _make_world_sign(pos: Vector3, text_value: String, tint: Color) -> void:
    var sign := Label3D.new()
    sign.text = text_value
    sign.position = pos
    sign.font_size = 44
    sign.modulate = tint
    sign.outline_size = 10
    sign.no_depth_test = true
    add_child(sign)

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

func _process_level_ups() -> void:
    var gained := 0
    while xp >= level * 100:
        xp -= level * 100
        level += 1
        gained += 1
        stat_points += 3
        max_health += 10
        health = max_health
    if gained > 0:
        message_label.text = "НОВЫЙ УРОВЕНЬ %d! +%d ОЧКА СТАТОВ" % [level, gained * 3]
        _update_hud()

func _open_stats_menu() -> void:
    if is_instance_valid(stats_layer):
        _close_stats_menu()
        return
    stats_layer = CanvasLayer.new()
    stats_layer.layer = 40
    stats_layer.process_mode = Node.PROCESS_MODE_ALWAYS
    add_child(stats_layer)
    var shade := ColorRect.new()
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade.color = Color(0.01, 0.02, 0.05, 0.84)
    shade.mouse_filter = Control.MOUSE_FILTER_STOP
    stats_layer.add_child(shade)
    var panel := PanelContainer.new()
    panel.anchor_left = 0.06
    panel.anchor_right = 0.94
    panel.anchor_top = 0.04
    panel.anchor_bottom = 0.96
    stats_layer.add_child(panel)
    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 7)
    panel.add_child(column)
    var heading := Label.new()
    heading.text = "ПРОКАЧКА ХАРАКТЕРИСТИК"
    heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    heading.add_theme_font_size_override("font_size", 22)
    column.add_child(heading)
    stats_summary = Label.new()
    stats_summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    column.add_child(stats_summary)
    var scroll := ScrollContainer.new()
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    column.add_child(scroll)
    stats_rows = VBoxContainer.new()
    stats_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    stats_rows.add_theme_constant_override("separation", 8)
    scroll.add_child(stats_rows)
    var close := Button.new()
    close.text = "ЗАКРЫТЬ"
    close.custom_minimum_size = Vector2(0, 44)
    close.pressed.connect(_close_stats_menu)
    column.add_child(close)
    _refresh_stats_menu()

func _close_stats_menu() -> void:
    if is_instance_valid(stats_layer):
        stats_layer.queue_free()
    stats_layer = null
    stats_rows = null
    stats_summary = null

func _refresh_stats_menu() -> void:
    if is_instance_valid(stats_summary):
        stats_summary.text = "Свободные очки: %d • За уровень: +3" % stat_points
    if not is_instance_valid(stats_rows):
        return
    for child in stats_rows.get_children():
        stats_rows.remove_child(child)
        child.free()
    var entries := [
        ["melee", "БОЕВОЙ СТИЛЬ", stat_melee, "Урон кулаками +4% за очко"],
        ["defense", "ЗАЩИТА", stat_defense, "Получаемый урон -2% за очко"],
        ["sword", "МЕЧ / БИТА", stat_sword, "Урон оружием +4% за очко"],
        ["fruit", "ФРУКТ", stat_fruit, "Урон фруктом +3.5% за очко"]
    ]
    for entry in entries:
        var line := HBoxContainer.new()
        line.custom_minimum_size = Vector2(0, 54)
        var label := Label.new()
        label.text = "%s • %d\n%s" % [entry[1], entry[2], entry[3]]
        label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
        line.add_child(label)
        var add := Button.new()
        add.text = "+1"
        add.custom_minimum_size = Vector2(58, 44)
        add.disabled = stat_points <= 0
        var stat_key: String = entry[0]
        add.pressed.connect(func(): _spend_stat_point(stat_key))
        line.add_child(add)
        stats_rows.add_child(line)

func _spend_stat_point(stat_name: String) -> void:
    if stat_points <= 0:
        return
    match stat_name:
        "melee":
            stat_melee += 1
        "defense":
            stat_defense += 1
        "sword":
            stat_sword += 1
        "fruit":
            stat_fruit += 1
        _:
            return
    stat_points -= 1
    if stat_name == "defense":
        max_health += 5
        health = mini(max_health, health + 5)
    _save_game()
    _update_hud()
    if is_instance_valid(stats_layer):
        _refresh_stats_menu()

func _enforce_sea_gates() -> void:
    if not is_instance_valid(player):
        return
    var point := Vector2(player.global_position.x, player.global_position.z)
    if point.distance_to(Vector2(48.0, -43.0)) < 14.0 and level < 700:
        player.global_position = Vector3(0, 1.1, 4)
        player.velocity = Vector3.ZERO
        message_label.text = "ВТОРОЕ МОРЕ ЗАКРЫТО • НУЖЕН 700 УРОВЕНЬ"
    elif point.distance_to(Vector2(-58.0, 42.0)) < 14.0 and level < 1500:
        player.global_position = Vector3(0, 1.1, 4)
        player.velocity = Vector3.ZERO
        message_label.text = "ТРЕТЬЕ МОРЕ ЗАКРЫТО • НУЖЕН 1500 УРОВЕНЬ"

func _make_named_npc(pos: Vector3, npc_name: String, outfit: Color, skin: Color, role_text: String) -> void:
    var npc := Node3D.new()
    npc.name = npc_name.replace(" ", "_")
    npc.position = pos
    add_child(npc)
    _make_block(npc, "Body", Vector3(0.9, 1.0, 0.48), Vector3(0, 0.55, 0), outfit)
    _make_block(npc, "Head", Vector3(0.68, 0.68, 0.68), Vector3(0, 1.42, 0), skin)
    _make_block(npc, "LeftLeg", Vector3(0.34, 0.72, 0.38), Vector3(-0.23, -0.28, 0), Color(0.12, 0.14, 0.2))
    _make_block(npc, "RightLeg", Vector3(0.34, 0.72, 0.38), Vector3(0.23, -0.28, 0), Color(0.12, 0.14, 0.2))
    var label := Label3D.new()
    label.text = npc_name + "\n" + role_text
    label.position = Vector3(0, 2.5, 0)
    label.font_size = 34
    label.modulate = Color(1.0, 0.9, 0.55)
    label.outline_size = 8
    label.no_depth_test = true
    npc.add_child(label)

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
    sign.text = "ТОРГОВЕЦ ФРУКТАМИ\nСЛУЧАЙНЫЙ ФРУКТ • 100 МОНЕТ"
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
    material.albedo_color = Color(color.r, color.g, color.b, 1.0)
    material.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
    material.roughness = 0.32
    material.metallic = 0.08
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

func _distance_to_segment_2d(point: Vector2, start: Vector2, finish: Vector2) -> float:
    var segment := finish - start
    var length_sq := segment.length_squared()
    if length_sq <= 0.0001:
        return point.distance_to(start)
    var t := clampf((point - start).dot(segment) / length_sq, 0.0, 1.0)
    return point.distance_to(start + segment * t)

func _is_bridge_clearance(pos: Vector3) -> bool:
    var p := Vector2(pos.x, pos.z)
    var corridors := [
        [Vector2(19.0, 0.0), Vector2(36.0, 0.0)],
        [Vector2(-25.0, -7.0), Vector2(-52.0, -7.0)],
        [Vector2(0.0, -25.0), Vector2(0.0, -41.0)],
        [Vector2(8.0, -49.0), Vector2(38.0, -43.0)],
        [Vector2(-48.0, -12.0), Vector2(-50.0, 30.0)]
    ]
    for corridor in corridors:
        if _distance_to_segment_2d(p, corridor[0], corridor[1]) < 6.5:
            return true
    return false

func _make_palm(pos: Vector3) -> void:
    # Keep a wide, unobstructed walking lane on every bridge.
    if _is_bridge_clearance(pos):
        return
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
    # Slim classic block-avatar proportions: shoulder width matches torso exactly.
    _make_block(player_visual, "Torso", Vector3(0.76, 0.88, 0.40), Vector3(0, 0.02, 0), shirt)
    _make_block(player_visual, "ShirtCollar", Vector3(0.24, 0.09, 0.025), Vector3(0, 0.43, -0.213), Color(0.88, 0.94, 1.0))
    _make_block(player_visual, "WaistBand", Vector3(0.77, 0.10, 0.415), Vector3(0, -0.40, 0), Color(0.07, 0.10, 0.18))
    var rounded_head := MeshInstance3D.new()
    rounded_head.name = "ClassicR6Head"
    var rounded_head_mesh := BoxMesh.new()
    rounded_head_mesh.size = Vector3(0.66, 0.66, 0.66)
    rounded_head.mesh = rounded_head_mesh
    rounded_head.position = Vector3(0, 0.82, 0)
    var head_material := StandardMaterial3D.new()
    head_material.albedo_color = skin
    head_material.roughness = 0.72
    rounded_head.material_override = head_material
    player_visual.add_child(rounded_head)
    _make_block(player_visual, "LeftEye", Vector3(0.06, 0.105, 0.025), Vector3(-0.115, 0.86, -0.337), Color(0.025, 0.02, 0.018))
    _make_block(player_visual, "RightEye", Vector3(0.06, 0.105, 0.025), Vector3(0.115, 0.86, -0.337), Color(0.025, 0.02, 0.018))
    _make_block(player_visual, "Smile", Vector3(0.18, 0.028, 0.02), Vector3(0, 0.70, -0.34), Color(0.06, 0.025, 0.02))
    left_arm = Node3D.new()
    left_arm.position = Vector3(-0.53, 0.39, 0)
    player_visual.add_child(left_arm)
    _make_block(left_arm, "LeftArm", Vector3(0.30, 0.72, 0.32), Vector3(0, -0.36, 0), skin)
    _make_block(left_arm, "LeftHand", Vector3(0.28, 0.18, 0.30), Vector3(0, -0.79, -0.005), skin)
    right_arm = Node3D.new()
    right_arm.position = Vector3(0.53, 0.39, 0)
    player_visual.add_child(right_arm)
    _make_block(right_arm, "RightArm", Vector3(0.30, 0.72, 0.32), Vector3(0, -0.36, 0), skin)
    _make_block(right_arm, "RightHand", Vector3(0.28, 0.18, 0.30), Vector3(0, -0.79, -0.005), skin)
    left_leg = Node3D.new()
    left_leg.position = Vector3(-0.19, -0.42, 0)
    player_visual.add_child(left_leg)
    _make_block(left_leg, "LeftLeg", Vector3(0.36, 0.70, 0.38), Vector3(0, -0.35, 0), pants)
    _make_block(left_leg, "LeftShoe", Vector3(0.37, 0.18, 0.46), Vector3(0, -0.77, -0.045), Color(0.035, 0.045, 0.065))
    right_leg = Node3D.new()
    right_leg.position = Vector3(0.19, -0.42, 0)
    player_visual.add_child(right_leg)
    _make_block(right_leg, "RightLeg", Vector3(0.36, 0.70, 0.38), Vector3(0, -0.35, 0), pants)
    _make_block(right_leg, "RightShoe", Vector3(0.37, 0.18, 0.46), Vector3(0, -0.77, -0.045), Color(0.035, 0.045, 0.065))
    add_child(player)
    camera = Camera3D.new()
    camera.current = true
    camera.fov = 72.0
    add_child(camera)
    camera.global_position = player.global_position + Vector3(0, 4.0, 7.0)
    camera.look_at(player.global_position + Vector3(0, 1.0, 0), Vector3.UP)

func _spawn_enemy() -> void:
    if enemies.size() >= MAX_ENEMIES or not is_instance_valid(player):
        return
    var player_point := Vector2(player.global_position.x, player.global_position.z)
    var market_distance := player_point.distance_to(Vector2(43.0, 0.0))
    var jungle_distance := player_point.distance_to(Vector2(-43.0, -12.0))
    var volcano_distance := player_point.distance_to(Vector2(0.0, -51.0))
    var second_sea_distance := player_point.distance_to(Vector2(48.0, -43.0))
    var third_sea_distance := player_point.distance_to(Vector2(-58.0, 42.0))

    var enemy_title := "Пляжный головорез"
    var enemy_level := 1
    var shirt_tint := Color(0.12, 0.34, 0.88)
    var skin_tint := Color(1.0, 0.76, 0.52)
    var pants_tint := Color(0.12, 0.16, 0.28)
    if volcano_distance < 16.0 and volcano_distance < market_distance and volcano_distance < jungle_distance:
        enemy_title = "Лавовый громила"
        enemy_level = 10
        shirt_tint = Color(0.62, 0.12, 0.055)
        skin_tint = Color(0.92, 0.42, 0.22)
        pants_tint = Color(0.20, 0.07, 0.055)
    elif jungle_distance < 14.0 and jungle_distance < market_distance:
        enemy_title = "Лесной разбойник"
        enemy_level = 6
        shirt_tint = Color(0.10, 0.42, 0.18)
        skin_tint = Color(0.72, 0.49, 0.30)
        pants_tint = Color(0.15, 0.24, 0.12)
    elif second_sea_distance < 13.0:
        enemy_title = "Пустынный страж" if randf() < 0.5 else "Песчаный налётчик"
        enemy_level = 700
        shirt_tint = Color(0.76, 0.48, 0.12)
        skin_tint = Color(0.72, 0.48, 0.30)
        pants_tint = Color(0.28, 0.19, 0.09)
    elif third_sea_distance < 14.0:
        enemy_title = "Ледяной адмирал" if randf() < 0.5 else "Полярный воин"
        enemy_level = 1500
        shirt_tint = Color(0.12, 0.42, 0.72)
        skin_tint = Color(0.65, 0.78, 0.9)
        pants_tint = Color(0.08, 0.16, 0.30)
    elif market_distance < 13.0:
        enemy_title = "Рыночный налётчик"
        enemy_level = 3
        shirt_tint = Color(0.42, 0.16, 0.56)
        skin_tint = Color(0.88, 0.61, 0.40)
        pants_tint = Color(0.18, 0.13, 0.24)

    var spawn_boss := volcano_distance < 16.0 and level >= 10 and not magma_boss_defeated
    if spawn_boss:
        for active_enemy in enemies:
            if is_instance_valid(active_enemy) and bool(active_enemy.get("is_boss")):
                return
    var spawn_points: Array[Vector3] = [Vector3(-5, 1, -5), Vector3(6, 1, -4), Vector3(-6, 1, 7), Vector3(7, 1, 6)]
    var zone_center := Vector3.ZERO
    if spawn_boss or volcano_distance < 16.0:
        zone_center = Vector3(0, 1, -51)
        spawn_points = [Vector3(-8, 1, -56), Vector3(8, 1, -56), Vector3(-8, 1, -46), Vector3(8, 1, -46)]
    elif second_sea_distance < 13.0:
        zone_center = Vector3(48, 1, -43)
        spawn_points = [Vector3(40, 1, -49), Vector3(56, 1, -49), Vector3(40, 1, -37), Vector3(56, 1, -37)]
    elif third_sea_distance < 14.0:
        zone_center = Vector3(-58, 1, 42)
        spawn_points = [Vector3(-66, 1, 36), Vector3(-50, 1, 36), Vector3(-66, 1, 48), Vector3(-50, 1, 48)]
    elif jungle_distance < 14.0:
        zone_center = Vector3(-43, 1, -12)
        spawn_points = [Vector3(-51, 1, -18), Vector3(-35, 1, -18), Vector3(-51, 1, -6), Vector3(-35, 1, -6)]
    elif market_distance < 13.0:
        zone_center = Vector3(43, 1, 0)
        spawn_points = [Vector3(35, 1, -6), Vector3(51, 1, -6), Vector3(35, 1, 6), Vector3(51, 1, 6)]
    else:
        zone_center = Vector3.ZERO

    # Select a predefined camp point with the fewest nearby enemies.
    var selected_spawn: Vector3 = spawn_points[0]
    var lowest_occupancy := 999
    for point in spawn_points:
        var occupancy := 0
        for other in enemies:
            if is_instance_valid(other) and other.global_position.distance_to(point) < 5.0:
                occupancy += 1
        if occupancy < lowest_occupancy:
            lowest_occupancy = occupancy
            selected_spawn = point
    var spawn_position := selected_spawn
    if spawn_boss:
        spawn_position = Vector3(0, 1, -51)
    var enemy = ENEMY_SCRIPT.new()
    enemy.position = spawn_position
    enemy.setup(player, self, "АДМИРАЛ МАГМЫ • БОСС" if spawn_boss else enemy_title, 15 if spawn_boss else enemy_level, Color(0.55, 0.08, 0.025) if spawn_boss else shirt_tint, Color(1.0, 0.34, 0.08) if spawn_boss else skin_tint, Color(0.16, 0.055, 0.035) if spawn_boss else pants_tint, spawn_boss, spawn_position, 14.0 if spawn_boss else 12.0, 22.0 if spawn_boss else 18.0)
    add_child(enemy)
    enemies.append(enemy)

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(18, 18)
    panel.custom_minimum_size = Vector2(390, 172)
    layer.add_child(panel)
    var labels := VBoxContainer.new()
    panel.add_child(labels)
    var title := Label.new()
    title.text = "KroN Fruits  •  ВЕРСИЯ 3.0"
    title.add_theme_font_size_override("font_size", 19)
    labels.add_child(title)
    info_label = Label.new()
    labels.add_child(info_label)
    stat_button = Button.new()
    stat_button.text = "СТАТИСТИКА / ПРОКАЧКА"
    stat_button.custom_minimum_size = Vector2(260, 46)
    stat_button.pressed.connect(_open_stats_menu)
    labels.add_child(stat_button)
    health_label = Label.new()
    labels.add_child(health_label)
    health_bar = _make_status_bar(340.0, Color(0.12, 0.88, 0.26))
    labels.add_child(health_bar)
    stamina_label = Label.new()
    labels.add_child(stamina_label)
    stamina_bar = _make_status_bar(340.0, Color(0.12, 0.66, 1.0))
    labels.add_child(stamina_bar)
    message_label = Label.new()
    message_label.text = "Побеждай врагов и собирай монеты!"
    message_label.position = Vector2(18, 194)
    message_label.size = Vector2(720, 30)
    message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    message_label.add_theme_font_size_override("font_size", 16)
    layer.add_child(message_label)
    _build_virtual_joystick(layer)
    _make_action_button(layer, "УДАР", Vector2(-160, -105), Vector2(132, 64), _basic_attack)
    dash_button = _make_action_button(layer, "РЫВОК", Vector2(-310, -105), Vector2(128, 64), _perform_dash)
    jump_button = _make_action_button(layer, "ПРЫЖОК ⤴", Vector2(-310, -180), Vector2(128, 64), _jump_pressed)
    fruit_button = Button.new()
    fruit_button.text = "🍎 EMBER"
    fruit_button.anchor_left = 0.0
    fruit_button.anchor_right = 0.0
    fruit_button.anchor_top = 0.0
    fruit_button.anchor_bottom = 0.0
    fruit_button.position = Vector2(18, 320)
    fruit_button.size = Vector2(150, 48)
    fruit_button.add_theme_font_size_override("font_size", 14)
    fruit_button.pressed.connect(_cycle_fruit)
    layer.add_child(fruit_button)
    skill_button = _make_action_button(layer, "НАВЫКИ", Vector2(-160, -316), Vector2(150, 58), _cycle_skill)
    skill_button.visible = false
    # Five separate skill buttons are stacked in their own right-side column.
    for skill_index in range(5):
        var ability_button := _make_action_button(layer, "НАВЫК %d" % (skill_index + 1), Vector2(-150, -355 + skill_index * 46), Vector2(140, 40), _use_fruit_ability_for_skill.bind(skill_index))
        ability_button.add_theme_font_size_override("font_size", 12)
        skill_action_buttons.append(ability_button)
    awakening_button = _make_action_button(layer, "ПРОБУЖДЕНИЕ", Vector2(-238, 86), Vector2(220, 54), _awaken_current_fruit)
    awakening_button.anchor_left = 1.0
    awakening_button.anchor_right = 1.0
    awakening_button.anchor_top = 0.0
    awakening_button.anchor_bottom = 0.0
    awakening_button.visible = false
    ember_button = _make_action_button(layer, "СПОСОБНОСТЬ", Vector2(-160, -248), Vector2(150, 58), _use_fruit_ability)
    ember_button.visible = false
    mastery_label = Label.new()
    mastery_label.position = Vector2(18, 224)
    mastery_label.size = Vector2(390, 22)
    mastery_label.add_theme_font_size_override("font_size", 14)
    layer.add_child(mastery_label)
    mastery_bar = ProgressBar.new()
    mastery_bar.position = Vector2(18, 248)
    mastery_bar.size = Vector2(360, 18)
    mastery_bar.min_value = 0.0
    mastery_bar.max_value = 200.0
    mastery_bar.value = 0.0
    mastery_bar.show_percentage = false
    layer.add_child(mastery_bar)
    quest_label = Label.new()
    quest_label.position = Vector2(18, 274)
    quest_label.size = Vector2(390, 54)
    quest_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    quest_label.add_theme_font_size_override("font_size", 14)
    layer.add_child(quest_label)
    quest_button = _make_action_button(layer, "ВЗЯТЬ КВЕСТ", Vector2(-160, -390), Vector2(190, 54), _quest_action)
    quest_button.anchor_left = 0.0
    quest_button.anchor_right = 0.0
    quest_button.anchor_top = 0.0
    quest_button.anchor_bottom = 0.0
    quest_button.position = Vector2(18, 312)
    merchant_button = _make_action_button(layer, "ЗЕЛЬЕ • 15 МОНЕТ", Vector2(-160, -390), Vector2(190, 58), _trade_with_merchant)
    merchant_button.anchor_left = 0.0
    merchant_button.anchor_right = 0.0
    merchant_button.anchor_top = 0.0
    merchant_button.anchor_bottom = 0.0
    merchant_button.position = Vector2(18, 372)
    merchant_button.visible = false
    fruit_roll_button = _make_action_button(layer, "ВЫБИТЬ ФРУКТ • 100", Vector2(-160, -458), Vector2(220, 58), _roll_random_fruit)
    fruit_roll_button.anchor_left = 0.0
    fruit_roll_button.anchor_right = 0.0
    fruit_roll_button.anchor_top = 0.0
    fruit_roll_button.anchor_bottom = 0.0
    fruit_roll_button.position = Vector2(18, 436)
    fruit_roll_button.visible = false

    var pause_button := Button.new()
    pause_button.text = "Ⅱ"
    pause_button.anchor_left = 1.0
    pause_button.anchor_right = 1.0
    pause_button.anchor_top = 0.0
    pause_button.anchor_bottom = 0.0
    pause_button.offset_left = -102.0
    pause_button.offset_right = -18.0
    pause_button.offset_top = 18.0
    pause_button.offset_bottom = 74.0
    pause_button.add_theme_font_size_override("font_size", 25)
    pause_button.pressed.connect(_toggle_pause)
    layer.add_child(pause_button)

func _make_status_bar(bar_width: float, fill_color: Color) -> ProgressBar:
    var bar := ProgressBar.new()
    bar.custom_minimum_size = Vector2(bar_width, 16.0)
    bar.min_value = 0.0
    bar.max_value = 100.0
    bar.value = 100.0
    bar.show_percentage = false
    var background := StyleBoxFlat.new()
    background.bg_color = Color(0.018, 0.03, 0.045, 0.9)
    background.set_corner_radius_all(7)
    var fill := StyleBoxFlat.new()
    fill.bg_color = fill_color
    fill.set_corner_radius_all(7)
    bar.add_theme_stylebox_override("background", background)
    bar.add_theme_stylebox_override("fill", fill)
    return bar

func _build_virtual_joystick(layer: CanvasLayer) -> void:
    joystick_base = Panel.new()
    joystick_base.name = "MovementJoystick"
    joystick_base.anchor_left = 0.0
    joystick_base.anchor_right = 0.0
    joystick_base.anchor_top = 1.0
    joystick_base.anchor_bottom = 1.0
    joystick_base.offset_left = 28.0
    joystick_base.offset_top = -218.0
    joystick_base.offset_right = 212.0
    joystick_base.offset_bottom = -34.0
    joystick_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var base_style := StyleBoxFlat.new()
    base_style.bg_color = Color(0.035, 0.075, 0.11, 0.56)
    base_style.border_color = Color(0.48, 0.78, 0.9, 0.78)
    base_style.set_border_width_all(3)
    base_style.set_corner_radius_all(92)
    joystick_base.add_theme_stylebox_override("panel", base_style)
    layer.add_child(joystick_base)

    joystick_knob = Panel.new()
    joystick_knob.name = "MovementKnob"
    joystick_knob.size = Vector2(82.0, 82.0)
    joystick_knob.position = joystick_base.size * 0.5 - joystick_knob.size * 0.5
    joystick_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var knob_style := StyleBoxFlat.new()
    knob_style.bg_color = Color(0.22, 0.66, 0.82, 0.88)
    knob_style.border_color = Color(0.78, 0.94, 1.0, 0.95)
    knob_style.set_border_width_all(3)
    knob_style.set_corner_radius_all(41)
    joystick_knob.add_theme_stylebox_override("panel", knob_style)
    joystick_base.add_child(joystick_knob)

func _spend_stamina(amount: float) -> bool:
    if stamina + 0.001 < amount:
        message_label.text = "Не хватает стамины! Подожди восстановления."
        return false
    stamina = maxf(0.0, stamina - amount)
    stamina_regen_delay = 0.85
    _update_hud()
    return true

func _jump_pressed() -> void:
    if not game_started or not is_instance_valid(player):
        return
    jump_buffer_time = 0.18

func _perform_dash() -> void:
    if dash_cooldown > 0.0 or dash_time > 0.0:
        return
    if not _spend_stamina(DASH_STAMINA):
        return
    var input_vector := joystick_vector
    for direction in held_directions.values():
        input_vector += direction
    var forward := -camera.global_basis.z
    var right := camera.global_basis.x
    forward.y = 0.0
    right.y = 0.0
    forward = forward.normalized()
    right = right.normalized()
    if input_vector.length() > 0.08:
        dash_direction = (right * input_vector.x + forward * -input_vector.y).normalized()
    else:
        dash_direction = -player.global_basis.z
        dash_direction.y = 0.0
        dash_direction = dash_direction.normalized()
    dash_time = 0.22
    dash_cooldown = 0.55
    invulnerability = maxf(invulnerability, 0.25)
    message_label.text = "РЫВОК! -28 стамины"
    _spawn_particle_burst(player.global_position + Vector3(0, 0.7, 0), Color(0.45, 0.85, 1.0), 12, 1.2, 0.08, 0.35)

func _quest_action() -> void:
    if quest_index >= QUEST_NAMES.size():
        message_label.text = "Все квесты выполнены! Ты легенда островов."
        return
    if not quest_active:
        if level < QUEST_MIN_LEVELS[quest_index]:
            message_label.text = "ЭТО ЗАДАНИЕ ОТКРОЕТСЯ НА %d УРОВНЕ" % QUEST_MIN_LEVELS[quest_index]
            return
        quest_active = true
        quest_progress = 0
        message_label.text = "Квест принят: %s" % QUEST_NAMES[quest_index]
    elif quest_progress >= QUEST_REQUIREMENTS[quest_index]:
        var reward_coins: int = QUEST_REWARDS_COINS[quest_index]
        var reward_xp: int = QUEST_REWARDS_XP[quest_index]
        coins += reward_coins
        xp += reward_xp
        # Route quest XP through the shared level-up handler so quest rewards
        # grant the same +3 stat points and health increase as combat XP.
        _process_level_ups()
        message_label.text = "КВЕСТ ВЫПОЛНЕН! +%d монет, +%d XP" % [reward_coins, reward_xp]
        quest_index += 1
        quest_progress = 0
        quest_active = false
    else:
        message_label.text = "Продолжай квест: %d / %d" % [quest_progress, QUEST_REQUIREMENTS[quest_index]]
    _update_hud()
    _save_game()

func _equip_player_bat() -> void:
    if is_instance_valid(bat_pivot) or not is_instance_valid(right_arm):
        return
    bat_pivot = _make_bat_model(right_arm, Vector3(0.03, -0.55, -0.12), 0.78)

func _make_bat_model(parent: Node3D, local_position: Vector3, scale_value: float) -> Node3D:
    var root := Node3D.new()
    root.position = local_position
    root.scale = Vector3.ONE * scale_value
    root.rotation.z = PI * 0.5
    parent.add_child(root)

    var handle := MeshInstance3D.new()
    var handle_mesh := CylinderMesh.new()
    handle_mesh.top_radius = 0.055
    handle_mesh.bottom_radius = 0.055
    handle_mesh.height = 0.72
    handle.mesh = handle_mesh
    handle.position = Vector3(0.0, 0.35, 0.0)
    var handle_material := StandardMaterial3D.new()
    handle_material.albedo_color = Color(0.36, 0.19, 0.09)
    handle_material.roughness = 0.82
    handle.material_override = handle_material
    root.add_child(handle)

    var barrel := MeshInstance3D.new()
    var barrel_mesh := CylinderMesh.new()
    barrel_mesh.top_radius = 0.13
    barrel_mesh.bottom_radius = 0.105
    barrel_mesh.height = 0.78
    barrel.mesh = barrel_mesh
    barrel.position = Vector3(0.0, 1.05, 0.0)
    var barrel_material := StandardMaterial3D.new()
    barrel_material.albedo_color = Color(0.77, 0.57, 0.32)
    barrel_material.metallic = 0.05
    barrel_material.roughness = 0.55
    barrel.material_override = barrel_material
    root.add_child(barrel)
    return root

func _spawn_bat_drop(world_position: Vector3) -> void:
    var drop := Node3D.new()
    drop.name = "DroppedBat"
    add_child(drop)
    drop.global_position = world_position + Vector3(0.0, 0.35, 0.0)
    _make_bat_model(drop, Vector3.ZERO, 1.0)
    bat_drops.append(drop)
    message_label.text = "Враг выронил биту! Подбери её."

func _pick_up_bat(drop: Node3D) -> void:
    bat_drops.erase(drop)
    if not bat_owned:
        bat_owned = true
        _equip_player_bat()
        message_label.text = "БИТА ПОЛУЧЕНА! Удар теперь наносит 40 урона."
    else:
        coins += 35
        message_label.text = "Запасная бита продана за 35 монет."
    drop.queue_free()
    _update_hud()
    _save_game()

func _toggle_pause() -> void:
    if game_paused:
        _close_pause_menu()
    else:
        _open_pause_menu()

func _open_pause_menu() -> void:
    if game_paused:
        return
    _save_game()
    game_paused = true
    pause_layer = CanvasLayer.new()
    pause_layer.layer = 30
    pause_layer.process_mode = Node.PROCESS_MODE_ALWAYS
    add_child(pause_layer)

    var shade := ColorRect.new()
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade.color = Color(0.008, 0.018, 0.035, 0.84)
    shade.mouse_filter = Control.MOUSE_FILTER_STOP
    pause_layer.add_child(shade)

    var panel := PanelContainer.new()
    panel.anchor_left = 0.5
    panel.anchor_right = 0.5
    panel.anchor_top = 0.5
    panel.anchor_bottom = 0.5
    panel.offset_left = -205.0
    panel.offset_right = 205.0
    panel.offset_top = -175.0
    panel.offset_bottom = 175.0
    var panel_style := StyleBoxFlat.new()
    panel_style.bg_color = Color(0.025, 0.07, 0.11, 0.98)
    panel_style.border_color = Color(0.18, 0.68, 0.86, 0.95)
    panel_style.set_border_width_all(2)
    panel_style.set_corner_radius_all(20)
    panel.add_theme_stylebox_override("panel", panel_style)
    pause_layer.add_child(panel)

    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 15)
    panel.add_child(column)

    var title := Label.new()
    title.text = "ИГРА НА ПАУЗЕ"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 30)
    title.add_theme_color_override("font_color", Color(0.88, 0.96, 1.0))
    column.add_child(title)

    pause_status_label = Label.new()
    pause_status_label.text = "Прогресс сохраняется автоматически"
    pause_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    pause_status_label.add_theme_font_size_override("font_size", 15)
    pause_status_label.add_theme_color_override("font_color", Color(0.62, 0.78, 0.88))
    column.add_child(pause_status_label)

    _make_pause_menu_button(column, "ПРОДОЛЖИТЬ", _close_pause_menu)
    _make_pause_menu_button(column, "СОХРАНИТЬ ПРОГРЕСС", _save_from_pause)

    get_tree().paused = true

func _make_pause_menu_button(parent: VBoxContainer, title: String, callback: Callable) -> void:
    var button := Button.new()
    button.text = title
    button.custom_minimum_size = Vector2(320.0, 62.0)
    button.add_theme_font_size_override("font_size", 21)
    button.pressed.connect(callback)
    parent.add_child(button)

func _save_from_pause() -> void:
    _save_game()
    if is_instance_valid(pause_status_label):
        pause_status_label.text = "ПРОГРЕСС СОХРАНЁН ✓"

func _close_pause_menu() -> void:
    if not game_paused:
        return
    get_tree().paused = false
    game_paused = false
    if is_instance_valid(pause_layer):
        pause_layer.queue_free()
    pause_layer = null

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
        message_label.text = "Найди торговца фруктами на восточном острове!"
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
    _save_game()

func _roll_random_fruit() -> void:
    if fruit_roll_in_progress:
        return
    if not is_instance_valid(merchant) or player.global_position.distance_to(merchant.global_position) > 6.0:
        message_label.text = "Найди торговца на восточном острове!"
        return
    if coins < 100:
        message_label.text = "Торговец: нужно 100 монет, у тебя %d." % coins
        return

    fruit_roll_in_progress = true
    coins -= 100
    if is_instance_valid(fruit_roll_button):
        fruit_roll_button.disabled = true

    # Determine the actual reward first; the animation only reveals this result.
    var roll := randi_range(1, 100)
    var cumulative := 0
    var rolled_fruit := 0
    for i in range(FruitCatalog.FRUIT_ROLL_WEIGHTS.size()):
        cumulative += FruitCatalog.FRUIT_ROLL_WEIGHTS[i]
        if roll <= cumulative:
            rolled_fruit = i
            break

    var roll_layer := CanvasLayer.new()
    roll_layer.layer = 70
    roll_layer.process_mode = Node.PROCESS_MODE_ALWAYS
    add_child(roll_layer)

    var shade := ColorRect.new()
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade.color = Color(0.015, 0.02, 0.055, 0.88)
    shade.mouse_filter = Control.MOUSE_FILTER_STOP
    roll_layer.add_child(shade)

    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    center.mouse_filter = Control.MOUSE_FILTER_IGNORE
    roll_layer.add_child(center)

    var panel := PanelContainer.new()
    panel.custom_minimum_size = Vector2(300, 252)
    center.add_child(panel)

    var column := VBoxContainer.new()
    column.alignment = BoxContainer.ALIGNMENT_CENTER
    column.add_theme_constant_override("separation", 12)
    panel.add_child(column)

    var title := Label.new()
    title.text = "ПРОКРУТКА ФРУКТА"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 21)
    column.add_child(title)

    var symbol := Label.new()
    symbol.text = "✦"
    symbol.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    symbol.add_theme_font_size_override("font_size", 58)
    column.add_child(symbol)

    var fruit_name := Label.new()
    fruit_name.text = "..."
    fruit_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    fruit_name.add_theme_font_size_override("font_size", 28)
    fruit_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    column.add_child(fruit_name)

    var rarity_label := Label.new()
    rarity_label.text = "ВЫБИРАЕМ..."
    rarity_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    rarity_label.add_theme_font_size_override("font_size", 17)
    column.add_child(rarity_label)

    var hint := Label.new()
    hint.text = "Торговец забрал 100 монет"
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hint.add_theme_font_size_override("font_size", 13)
    column.add_child(hint)

    # Fast previews gradually slow down like a real roulette.
    var preview_index := 0
    for step in range(30):
        preview_index = randi_range(0, FruitCatalog.FRUITS.size() - 1)
        if step == 29:
            preview_index = rolled_fruit
        symbol.add_theme_color_override("font_color", FruitCatalog.FRUIT_COLORS[preview_index])
        fruit_name.text = FruitCatalog.FRUITS[preview_index]
        fruit_name.add_theme_color_override("font_color", FruitCatalog.FRUIT_COLORS[preview_index])
        rarity_label.text = FruitCatalog.FRUIT_RARITIES[preview_index]
        rarity_label.add_theme_color_override("font_color", _fruit_rarity_color(FruitCatalog.FRUIT_RARITIES[preview_index]))
        var wait_time := lerpf(0.045, 0.24, float(step) / 29.0)
        await get_tree().create_timer(wait_time).timeout

    fruit_inventory[rolled_fruit] += 1
    current_fruit = rolled_fruit
    current_skill = 0
    var final_rarity: String = FruitCatalog.FRUIT_RARITIES[rolled_fruit]
    var is_legendary := final_rarity == "ЛЕГЕНДАРНЫЙ"
    var is_mythic := final_rarity == "МИФИЧЕСКИЙ"
    var is_rare_reveal := is_legendary or is_mythic

    # Rare rewards get their own dramatic reveal without changing the roll odds.
    if is_rare_reveal:
        title.text = "⚡ ОСОБАЯ НАХОДКА ⚡" if is_legendary else "✦ НЕВЕРОЯТНАЯ НАХОДКА ✦"
        title.add_theme_font_size_override("font_size", 23 if is_legendary else 21)
        shade.color = Color(0.10, 0.065, 0.005, 0.96) if is_legendary else Color(0.075, 0.005, 0.12, 0.97)
        rarity_label.text = "ЛЕГЕНДАРНЫЙ!!!" if is_legendary else "МИФИЧЕСКИЙ!!!!!!!!"
        rarity_label.add_theme_font_size_override("font_size", 25 if is_legendary else 27)
        rarity_label.add_theme_color_override("font_color", Color(1.0, 0.72, 0.12) if is_legendary else Color(0.92, 0.35, 1.0))
        symbol.text = "✹" if is_legendary else "✦"
        symbol.add_theme_font_size_override("font_size", 88 if is_legendary else 100)
        hint.text = "ТЕБЕ ОЧЕНЬ ПОВЕЗЛО!" if is_legendary else "ЭТО МИФИЧЕСКИЙ ФРУКТ!"
        # Brief full-screen flash, then a strong expanding reward pulse.
        var flash := ColorRect.new()
        flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        flash.color = Color(1.0, 0.78, 0.2, 0.0) if is_legendary else Color(0.78, 0.18, 1.0, 0.0)
        flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
        roll_layer.add_child(flash)
        var flash_tween := create_tween()
        flash_tween.tween_property(flash, "color:a", 0.48 if is_legendary else 0.62, 0.12)
        flash_tween.tween_property(flash, "color:a", 0.0, 0.55)
        var special_pulse := create_tween()
        special_pulse.set_loops(3)
        special_pulse.tween_property(symbol, "scale", Vector2(1.35, 1.35), 0.22)
        special_pulse.tween_property(symbol, "scale", Vector2.ONE, 0.22)
        await get_tree().create_timer(0.75 if is_legendary else 1.1).timeout

    symbol.text = "★" if not is_mythic else "✦"
    symbol.add_theme_font_size_override("font_size", 76 if is_rare_reveal else 68)
    fruit_name.text = FruitCatalog.FRUIT_NAMES[rolled_fruit] + " • " + FruitCatalog.FRUITS[rolled_fruit]
    fruit_name.add_theme_color_override("font_color", FruitCatalog.FRUIT_COLORS[rolled_fruit])
    rarity_label.text = ("ВЫПАЛО: " + final_rarity) if not is_rare_reveal else rarity_label.text
    if not is_rare_reveal:
        rarity_label.add_theme_color_override("font_color", _fruit_rarity_color(final_rarity))
    hint.text = "Фрукт добавлен в инвентарь: %d шт." % fruit_inventory[rolled_fruit]
    var pulse := create_tween()
    pulse.tween_property(panel, "scale", Vector2(1.12, 1.12) if is_rare_reveal else Vector2(1.06, 1.06), 0.18)
    pulse.tween_property(panel, "scale", Vector2.ONE, 0.24)
    message_label.text = "ВЫПАЛ %s • %s!" % [final_rarity, FruitCatalog.FRUITS[rolled_fruit]]
    _update_hud()
    _save_game()

    await get_tree().create_timer(2.5 if is_mythic else (2.0 if is_legendary else 1.25)).timeout
    if is_instance_valid(roll_layer):
        roll_layer.queue_free()
    fruit_roll_in_progress = false
    if is_instance_valid(fruit_roll_button):
        fruit_roll_button.disabled = false
    _update_hud()


func _fruit_rarity_color(rarity: String) -> Color:
    match rarity:
        "МИФИЧЕСКИЙ":
            return Color(0.8, 0.35, 1.0)
        "ЛЕГЕНДАРНЫЙ":
            return Color(1.0, 0.72, 0.18)
        "ЭПИЧЕСКИЙ":
            return Color(1.0, 0.35, 0.65)
        "РЕДКИЙ":
            return Color(0.3, 0.7, 1.0)
        "НЕОБЫЧНЫЙ":
            return Color(0.35, 0.9, 0.5)
        _:
            return Color(0.88, 0.9, 1.0)

func _basic_attack() -> void:
    if attack_cooldown > 0.0:
        return
    if combo_reset_timer <= 0.0:
        combo_step = 0
    combo_step = (combo_step % 3) + 1
    var stamina_cost := 18.0 if combo_step == 3 else 10.0
    if not _spend_stamina(stamina_cost):
        combo_step = 0
        combo_reset_timer = 0.0
        return
    combo_reset_timer = 0.95
    attack_cooldown = 0.62 if combo_step == 3 else 0.36
    attack_uses_left = not attack_uses_left
    attack_anim_duration = 0.56 if combo_step == 3 else 0.38
    attack_anim_time = attack_anim_duration
    var base_damage := (64 if combo_step == 3 else (46 if combo_step == 2 else 40)) if bat_owned else (38 if combo_step == 3 else (26 if combo_step == 2 else 22))
    var stat_bonus := stat_sword if bat_owned else stat_melee
    var hit_radius := (3.0 if combo_step < 3 else 3.5) if bat_owned else (2.6 if combo_step < 3 else 3.1)
    var final_damage := CombatRules.melee_damage(base_damage, stat_bonus, combo_step)
    var hit_count := _damage_nearby(final_damage, hit_radius, false)
    if hit_count > 0:
        message_label.text = "КОМБО %d/3%s" % [combo_step, " • ФИНИШЕР!" if combo_step == 3 else ""]
    _update_hud()

func _awaken_current_fruit() -> void:
    if fruit_inventory[current_fruit] <= 0:
        return
    if fruit_mastery[current_fruit] < 200:
        message_label.text = "Для пробуждения нужно мастерство 200!"
        return
    if bool(fruit_awakened[current_fruit]):
        message_label.text = "Этот фрукт уже пробуждён!"
        return
    fruit_awakened[current_fruit] = true
    message_label.text = "ПРОБУЖДЕНИЕ %s! УРОН +50%% • РАДИУС +20%% • ПЕРЕЗАРЯДКА -10%%" % FruitCatalog.FRUITS[current_fruit]
    _spawn_particle_burst(player.global_position + Vector3(0, 1.0, 0), FruitCatalog.FRUIT_COLORS[current_fruit], 100, 5.5, 0.2, 1.25)
    _update_hud()
    _save_game()

func _cycle_fruit() -> void:
    var has_fruit := false
    for amount in fruit_inventory:
        if amount > 0:
            has_fruit = true
            break
    if not has_fruit:
        message_label.text = "У тебя пока нет фрукта. Купи случайный у торговца за 100 монет!"
        return
    for step in range(1, FruitCatalog.FRUITS.size() + 1):
        var candidate := (current_fruit + step) % FruitCatalog.FRUITS.size()
        if fruit_inventory[candidate] > 0:
            current_fruit = candidate
            break
    current_skill = 0
    message_label.text = "Выбран фрукт: %s (в инвентаре %d)" % [FruitCatalog.FRUIT_NAMES[current_fruit], fruit_inventory[current_fruit]]
    _update_hud()
    _save_game()

func _cycle_skill() -> void:
    if fruit_inventory[current_fruit] <= 0:
        message_label.text = "Сначала получи фрукт у торговца!"
        return
    current_skill = (current_skill + 1) % 5
    _update_hud()
    message_label.text = "Выбран навык: %s" % FruitCatalog.FRUIT_SKILLS[current_fruit][current_skill]
    _save_game()

func _use_fruit_ability_for_skill(skill_index: int) -> void:
    if skill_index < 0 or skill_index >= 5:
        return
    current_skill = skill_index
    _update_hud()
    _use_fruit_ability()

func _use_fruit_ability() -> void:
    if fruit_inventory[current_fruit] <= 0:
        message_label.text = "У тебя нет фрукта! Купи случайный у торговца за 100 монет."
        return
    if fruit_cooldown > 0.0:
        message_label.text = "Навык перезаряжается!"
        return
    var required_mastery: int = FruitCatalog.MASTERY_UNLOCKS[current_skill]
    if fruit_mastery[current_fruit] < required_mastery:
        message_label.text = "Нужно мастерство %d для этого навыка!" % required_mastery
        return
    if not _spend_stamina(FRUIT_SKILL_STAMINA):
        return
    fruit_cooldown = maxf(2.5, 7.0 - float(current_skill) * 0.65) * (0.9 if bool(fruit_awakened[current_fruit]) else 1.0)
    cast_anim_time = 0.62
    var awakened := bool(fruit_awakened[current_fruit])
    var awakening_power := 1.5 if awakened else 1.0
    var damage: int = CombatRules.fruit_damage(FruitCatalog.SKILL_DAMAGE[current_fruit][current_skill], stat_fruit, awakened)
    var radius: float = CombatRules.fruit_radius(FruitCatalog.SKILL_RADIUS[current_fruit][current_skill], awakened)
    var hits := 0
    match current_fruit:
        0:
            hits = _damage_nearby(damage, radius, true)
            _show_fruit_impact(FruitCatalog.FRUIT_COLORS[0], radius, current_skill)
        1:
            hits = _damage_nearby(damage, radius, true)
            _show_fruit_impact(FruitCatalog.FRUIT_COLORS[1], radius, current_skill)
            if current_skill >= 2: _show_ice_spikes()
        2:
            hits = _damage_nearby(damage, radius, true)
            _show_lightning()
            _show_element_burst(FruitCatalog.FRUIT_COLORS[2], radius)
            _spawn_particle_burst(player.global_position + Vector3(0, 1.0, 0), FruitCatalog.FRUIT_COLORS[2], 44 + current_skill * 10, 3.8, 0.13, 0.8)
        3:
            hits = _damage_nearby(damage, radius, true)
            _show_vines()
            _spawn_particle_burst(player.global_position, FruitCatalog.FRUIT_COLORS[3], 30 + current_skill * 7, 2.8, 0.14, 0.85)
        4:
            hits = _damage_nearby(damage, radius, true)
            _show_fruit_impact(FruitCatalog.FRUIT_COLORS[4], radius, current_skill)
            _spawn_particle_burst(player.global_position + Vector3(0, 0.5, 0), Color(0.55, 0.9, 1.0), 40 + current_skill * 8, 3.5, 0.13, 0.9)
        5:
            hits = _damage_nearby(damage, radius, true)
            _show_fruit_impact(FruitCatalog.FRUIT_COLORS[5], radius, current_skill)
            _spawn_particle_burst(player.global_position, FruitCatalog.FRUIT_COLORS[5], 42 + current_skill * 8, 3.8, 0.16, 0.95)
        6:
            hits = _damage_nearby(damage, radius, true)
            _show_element_burst(FruitCatalog.FRUIT_COLORS[6], radius)
            _spawn_particle_burst(player.global_position + Vector3(0, 1.0, 0), FruitCatalog.FRUIT_COLORS[6], 38 + current_skill * 8, 3.2, 0.14, 0.75)
        7:
            hits = _damage_nearby(damage, radius, true)
            _show_element_burst(FruitCatalog.FRUIT_COLORS[7], radius)
            _spawn_particle_burst(player.global_position, FruitCatalog.FRUIT_COLORS[7], 48 + current_skill * 8, 4.5, 0.12, 0.8)
        8:
            hits = _damage_nearby(damage, radius, true)
            _show_fruit_impact(FruitCatalog.FRUIT_COLORS[8], radius, current_skill)
            _spawn_particle_burst(player.global_position, FruitCatalog.FRUIT_COLORS[8], 34 + current_skill * 8, 2.8, 0.2, 0.9)
        9:
            hits = _damage_nearby(damage, radius, true)
            _show_element_burst(FruitCatalog.FRUIT_COLORS[9], radius)
            _spawn_particle_burst(player.global_position + Vector3(0, 0.8, 0), FruitCatalog.FRUIT_COLORS[9], 50 + current_skill * 10, 4.0, 0.17, 1.0)
    if hits > 0:
        fruit_mastery[current_fruit] += hits * (5 + current_skill * 2)
        message_label.text = "%s! +%d мастерства" % [FruitCatalog.FRUIT_SKILLS[current_fruit][current_skill], hits * (5 + current_skill * 2)]
    else:
        message_label.text = "%s!" % FruitCatalog.FRUIT_SKILLS[current_fruit][current_skill]
    _update_hud()
    _save_game()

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
    var reduced_amount := maxi(1, int(round(float(amount) * maxf(0.35, 1.0 - float(stat_defense) * 0.02))))
    health = maxi(0, health - reduced_amount)
    hurt_anim_time = 0.28
    invulnerability = 0.65
    if health == 0:
        health = max_health
        player.global_position = Vector3(0, 1.2, 4)
        player.velocity = Vector3.ZERO
        message_label.text = "Ты возродился! Продолжай бой."
    else:
        message_label.text = "Получен урон: -%d HP" % reduced_amount
    _save_game()

func on_enemy_defeated(enemy: Node3D) -> void:
    enemies.erase(enemy)
    var defeated_level := maxi(1, int(enemy.get("enemy_level")))
    var defeated_boss := bool(enemy.get("is_boss"))
    xp += 25 + defeated_level * 3
    coins += 5 + defeated_level
    if defeated_boss:
        magma_boss_defeated = true
        xp += 500
        coins += 1000
        message_label.text = "БОСС ПОБЕЖДЁН! +500 XP • +1000 МОНЕТ!"
    if quest_active and quest_index < QUEST_NAMES.size() and defeated_level >= QUEST_TARGET_LEVELS[quest_index]:
        quest_progress = mini(QUEST_REQUIREMENTS[quest_index], quest_progress + 1)
        if quest_progress >= QUEST_REQUIREMENTS[quest_index]:
            message_label.text = "КВЕСТ ГОТОВ! Вернись к значку квеста за наградой."
    if randf() < BAT_DROP_CHANCE:
        _spawn_bat_drop(enemy.global_position)
    _process_level_ups()
    _update_hud()
    _save_game()

func _update_hud() -> void:
    if info_label:
        var sea_name := "ПЕРВОЕ МОРЕ"
        if level >= 1500:
            sea_name = "ТРЕТЬЕ МОРЕ"
        elif level >= 700:
            sea_name = "ВТОРОЕ МОРЕ"
        var island_hint := " • ВУЛКАН: БОСС ПОБЕЖДЁН" if magma_boss_defeated else (" • ВУЛКАН: БОСС ОТ УР.10" if level < 10 else "")
        info_label.text = "%s • УР. %d • XP %d/%d • 💰 %d • ✦ %d%s%s" % [sea_name, level, xp, level * 100, coins, stat_points, " • БИТА" if bat_owned else "", island_hint]
    if health_label:
        health_label.text = "ЗДОРОВЬЕ  %d / %d" % [health, max_health]
    if stat_button:
        stat_button.text = "ПРОКАЧКА • %d ОЧКОВ" % stat_points
    if health_bar:
        health_bar.max_value = max_health
        health_bar.value = health
    if stamina_label:
        stamina_label.text = "СТАМИНА  %d / %d" % [int(round(stamina)), int(max_stamina)]
    if stamina_bar:
        stamina_bar.max_value = max_stamina
        stamina_bar.value = stamina
    if dash_button:
        dash_button.disabled = stamina < DASH_STAMINA or dash_cooldown > 0.0
        dash_button.text = "РЫВОК %.1f" % dash_cooldown if dash_cooldown > 0.0 else "РЫВОК"
    if quest_label:
        if quest_index >= QUEST_NAMES.size():
            quest_label.text = "КВЕСТЫ: ВСЁ ВЫПОЛНЕНО ✓"
        elif not quest_active and level < QUEST_MIN_LEVELS[quest_index]:
            quest_label.text = "ЗАДАНИЕ ЗАКРЫТО • %s • НУЖЕН УР. %d" % [QUEST_NAMES[quest_index], QUEST_MIN_LEVELS[quest_index]]
        elif not quest_active:
            quest_label.text = "КВЕСТ: %s • %s • НАГРАДА %d МОНЕТ / %d XP" % [QUEST_NAMES[quest_index], QUEST_OBJECTIVES[quest_index], QUEST_REWARDS_COINS[quest_index], QUEST_REWARDS_XP[quest_index]]
        else:
            quest_label.text = "КВЕСТ: %s • %d / %d" % [QUEST_NAMES[quest_index], quest_progress, QUEST_REQUIREMENTS[quest_index]]
    if quest_button:
        if quest_index >= QUEST_NAMES.size():
            quest_button.text = "КВЕСТЫ ВЫПОЛНЕНЫ"
            quest_button.disabled = true
        elif not quest_active and level < QUEST_MIN_LEVELS[quest_index]:
            quest_button.text = "НУЖЕН УРОВЕНЬ %d" % QUEST_MIN_LEVELS[quest_index]
            quest_button.disabled = true
        elif not quest_active:
            quest_button.text = "ВЗЯТЬ КВЕСТ"
            quest_button.disabled = false
        elif quest_progress >= QUEST_REQUIREMENTS[quest_index]:
            quest_button.text = "ЗАБРАТЬ НАГРАДУ"
            quest_button.disabled = false
        else:
            quest_button.text = "КВЕСТ В ПРОЦЕССЕ"
            quest_button.disabled = false
    var owns_current_fruit: bool = int(fruit_inventory[current_fruit]) > 0
    if ember_button:
        ember_button.visible = false
    if fruit_button:
        fruit_button.text = "🍎 " + (FruitCatalog.FRUITS[current_fruit] if owns_current_fruit else "НЕТ ФРУКТА")
    if skill_button:
        skill_button.visible = false
    for skill_index in range(skill_action_buttons.size()):
        var ability_button := skill_action_buttons[skill_index]
        ability_button.visible = owns_current_fruit
        var skill_name: String = FruitCatalog.FRUIT_SKILLS[current_fruit][skill_index]
        var required_mastery: int = FruitCatalog.MASTERY_UNLOCKS[skill_index]
        var unlocked: bool = int(fruit_mastery[current_fruit]) >= required_mastery
        ability_button.text = ("⏳ " if fruit_cooldown > 0.0 and skill_index == current_skill else "") + skill_name if unlocked else "ЗАКРЫТО • " + skill_name
        ability_button.disabled = not unlocked or fruit_cooldown > 0.0
    if awakening_button:
        awakening_button.visible = owns_current_fruit and fruit_mastery[current_fruit] >= 200
        awakening_button.disabled = bool(fruit_awakened[current_fruit])
        awakening_button.text = "✓ ПРОБУЖДЁН" if bool(fruit_awakened[current_fruit]) else "ПРОБУДИТЬ ФРУКТ"
    if mastery_label:
        if owns_current_fruit:
            var current_mastery: int = int(fruit_mastery[current_fruit])
            var next_unlock := 200
            for unlock_value in FruitCatalog.MASTERY_UNLOCKS:
                if int(unlock_value) > current_mastery:
                    next_unlock = int(unlock_value)
                    break
            var mastery_goal := mini(200, next_unlock)
            mastery_label.text = "%s • МАСТЕРСТВО: %d / %d • %s" % [FruitCatalog.FRUITS[current_fruit], current_mastery, mastery_goal, "ПРОБУЖДЁН" if bool(fruit_awakened[current_fruit]) else "ОБЫЧНЫЙ"]
            if mastery_bar:
                mastery_bar.visible = true
                mastery_bar.max_value = 200.0
                mastery_bar.value = mini(current_mastery, 200)
                mastery_bar.tooltip_text = "Мастерство фрукта: %d / 200. Следующие навыки открываются на 20, 60, 120 и 200." % current_mastery
        else:
            mastery_label.text = "ФРУКТ НЕ ПОЛУЧЕН • Купи случайный у торговца за 100 монет"
            if mastery_bar:
                mastery_bar.visible = false
    if merchant_button:
        var near_merchant := is_instance_valid(merchant) and is_instance_valid(player) and player.global_position.distance_to(merchant.global_position) <= 6.0
        merchant_button.visible = near_merchant
        merchant_button.text = "ЗЕЛЬЕ • 15 МОНЕТ"
    if fruit_roll_button:
        var near_merchant := is_instance_valid(merchant) and is_instance_valid(player) and player.global_position.distance_to(merchant.global_position) <= 6.0
        fruit_roll_button.visible = near_merchant
        fruit_roll_button.text = "КРУТИТЬ ФРУКТ • 100"
