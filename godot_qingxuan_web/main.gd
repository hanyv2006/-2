extends Node2D

class TouchButton extends Button:
    var touch_id := -1
    var feedback_enabled := true

    func _ready() -> void:
        # Keep the custom touch path authoritative on mobile browsers. The
        # default Button handling still supplies keyboard and mouse focus, but
        # visual feedback is applied here for both real and emulated touches.
        mouse_filter = Control.MOUSE_FILTER_STOP
        focus_mode = Control.FOCUS_NONE

    func _set_press_feedback(active: bool) -> void:
        if not feedback_enabled:
            self_modulate = Color.WHITE
            return
        # A warm tint remains visible over every button style, including the
        # circular MOBA skill buttons, on bright and dark phone screens.
        self_modulate = Color("#ffe4a5") if active else Color.WHITE
        queue_redraw()

    func _gui_input(event: InputEvent) -> void:
        # Browser exports may deliver real touches as InputEventScreenTouch
        # instead of mouse events. Handle them explicitly so every action
        # button works on Android even when mouse-from-touch emulation is off.
        if event is InputEventScreenTouch:
            if event.pressed and touch_id == -1:
                touch_id = event.index
                _set_press_feedback(true)
                button_down.emit()
                accept_event()
            elif not event.pressed and event.index == touch_id:
                touch_id = -1
                _set_press_feedback(false)
                button_up.emit()
                pressed.emit()
                accept_event()
            return
        elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
            if event.pressed and touch_id == -1:
                touch_id = -2
                _set_press_feedback(true)
                button_down.emit()
                accept_event()
            elif not event.pressed and touch_id == -2:
                touch_id = -1
                _set_press_feedback(false)
                button_up.emit()
                pressed.emit()
                accept_event()

class VirtualJoystick extends Control:
    signal vector_changed(value: Vector2)
    var axis := Vector2.ZERO
    var radius := 70.0
    var pointer_id := -1
    var active := false

    func _ready() -> void:
        mouse_filter = Control.MOUSE_FILTER_STOP
        custom_minimum_size = Vector2(184, 184)
        queue_redraw()

    func _gui_input(event: InputEvent) -> void:
        if event is InputEventScreenTouch:
            if event.pressed and not active:
                active = true
                pointer_id = event.index
                _update_axis(event.position)
            elif active and event.index == pointer_id:
                _reset_axis()
            accept_event()
        elif event is InputEventScreenDrag and active and event.index == pointer_id:
            _update_axis(event.position)
            accept_event()
        elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
            if event.pressed:
                active = true
                pointer_id = -2
                _update_axis(event.position)
            elif active and pointer_id == -2:
                _reset_axis()
            accept_event()
        elif event is InputEventMouseMotion and active and pointer_id == -2:
            _update_axis(event.position)
            accept_event()

    func _update_axis(point: Vector2) -> void:
        var delta := point - size * 0.5
        if delta.length() > radius:
            delta = delta.normalized() * radius
        axis = delta / radius
        if axis.length() < 0.12:
            axis = Vector2.ZERO
        vector_changed.emit(axis)
        queue_redraw()

    func _reset_axis() -> void:
        active = false
        pointer_id = -1
        axis = Vector2.ZERO
        vector_changed.emit(axis)
        queue_redraw()

    func _draw() -> void:
        var center := size * 0.5
        var accent := Color("#f5d47d") if active else Color("#d8b76688")
        var knob := Color("#ffe8a2") if active else Color("#f3d98aff")
        draw_circle(center, radius + 12.0, Color("#07141ccc"))
        draw_arc(center, radius + 12.0, 0.0, TAU, 40, accent, 2.0)
        draw_circle(center, radius, Color("#1d3947bb"))
        draw_arc(center, radius, 0.0, TAU, 40, accent, 3.0)
        draw_circle(center + axis * radius * 0.68, 29.0, Color("#d5ad5eff"))
        draw_circle(center + axis * radius * 0.68, 23.0, knob)
        draw_arc(center + axis * radius * 0.68, 23.0, 0.0, TAU, 32, Color("#fff1bcdd"), 2.0)

const WORLD_SIZE := Vector2(10000.0, 7000.0)
const TILE := 16.0
const PLAYER_SPEED := 300.0
const GAME_VERSION := "v0.3"
const ATTACK_FRAME_COUNT := 12
const ATTACK_TOTAL_DURATION := 4.0 / 12.0
const ATTACK_FRAME_DURATION := ATTACK_TOTAL_DURATION / float(ATTACK_FRAME_COUNT)
const ATTACK_GAP := 0.18
const SKILL_GAP := 0.85
const DIRECTIONS := ["n", "ne", "e", "se", "s", "sw", "w", "nw"]
const DIR_VECTORS := {
    "n": Vector2(0, -1), "ne": Vector2(0.707, -0.707), "e": Vector2(1, 0), "se": Vector2(0.707, 0.707),
    "s": Vector2(0, 1), "sw": Vector2(-0.707, 0.707), "w": Vector2(-1, 0), "nw": Vector2(-0.707, -0.707)
}

var player_pos := Vector2(1510, 1125)
var player_velocity := Vector2.ZERO
var facing := "s"
var player_anim_time := 0.0
var hp := 100.0
var cultivation := 0
var stones := 0
var defeated := 0
var inventory := {"灵泉": 1, "剑诀": 1, "回气丹": 99, "灵草": 99, "符箓": 0, "夜明珠": 1, "灵石": 0, "玄铁矿": 0, "灵木": 0, "青莲": 0}
var hotbar := ["灵泉", "剑诀", "回气丹", "灵草", "符箓", "夜明珠", "空位", "空位", "空位"]
var selected_slot := 0
var move_touch := Vector2.ZERO
var effects: Array = []
var resources := [
    {"pos": Vector2(1320, 420), "kind": "灵石", "collected": false}, {"pos": Vector2(2680, 760), "kind": "灵石", "collected": false},
    {"pos": Vector2(760, 1770), "kind": "灵石", "collected": false}, {"pos": Vector2(2450, 1830), "kind": "灵石", "collected": false},
    {"pos": Vector2(2930, 1510), "kind": "灵石", "collected": false}, {"pos": Vector2(3500, 1180), "kind": "灵草", "collected": false},
    {"pos": Vector2(3880, 1760), "kind": "玄铁矿", "collected": false}, {"pos": Vector2(4480, 2500), "kind": "灵木", "collected": false},
    {"pos": Vector2(5640, 1120), "kind": "青莲", "collected": false}, {"pos": Vector2(6900, 1960), "kind": "玄铁矿", "collected": false},
    {"pos": Vector2(7600, 2860), "kind": "灵草", "collected": false}, {"pos": Vector2(8420, 4200), "kind": "灵木", "collected": false},
    {"pos": Vector2(5980, 4720), "kind": "青莲", "collected": false}, {"pos": Vector2(2940, 5200), "kind": "灵草", "collected": false},
    {"pos": Vector2(1200, 5100), "kind": "玄铁矿", "collected": false}, {"pos": Vector2(8400, 1080), "kind": "灵木", "collected": false}
]
var enemies := [
    {"pos": Vector2(1820, 1120), "hp": 2, "alive": true}, {"pos": Vector2(2070, 1240), "hp": 2, "alive": true},
    {"pos": Vector2(1260, 1260), "hp": 2, "alive": true}, {"pos": Vector2(1880, 880), "hp": 2, "alive": true},
    {"pos": Vector2(3560, 1520), "hp": 2, "alive": true}, {"pos": Vector2(4380, 2700), "hp": 2, "alive": true},
    {"pos": Vector2(5860, 980), "hp": 2, "alive": true}, {"pos": Vector2(7040, 2140), "hp": 2, "alive": true},
    {"pos": Vector2(8180, 3920), "hp": 2, "alive": true}, {"pos": Vector2(6420, 4760), "hp": 2, "alive": true}
]
var building_layout: Array = [
    [430,820,310,190], [1090,760,280,170], [1740,760,300,180], [2210,820,330,210],
    [2320,1450,350,200], [780,1430,300,170], [340,1240,280,170], [2730,1240,300,180],
    [1120,1540,260,160], [1780,1510,280,170], [3620,1320,280,170], [4200,2080,320,190],
    [6100,820,300,180], [7460,1540,340,200], [8000,3600,320,190], [6500,4340,360,210],
    [3600,4680,300,180], [1700,5200,330,200]
]
var tree_positions: Array = []
var ui_layer: CanvasLayer
var status_label: Label
var quest_label: Label
var toast_label: Label
var resource_label: Label
var fps_readout: Label
var hotbar_box: HBoxContainer
var inventory_panel: PanelContainer
var map_panel: PanelContainer
var move_buttons := {}
var joystick: VirtualJoystick
var settings_panel: Panel
var settings_button: Button
var quality_label: Label
var haptic_label: Label
var fullscreen_label: Label
var ui_root: Control
var quality_high := true
var haptic_enabled := true
var target_fps := 60
var fps_update_timer := 0.0
var player_sprite: Texture2D
var attack_sprite_sheets: Dictionary = {}
var attack_direction_sheets: Dictionary = {}
var map_preview_texture: Texture2D
var game_started := false
var attack_active := false
var attack_sequence := 1
var attack_frame := 0
var attack_frame_timer := 0.0
var attack_cooldown := 0.0
var skill_cooldowns := {"符箓环": 0.0, "莲花剑印": 0.0}
var combo_sequence := 1
var main_menu_panel: Panel
var menu_background: TextureRect
var menu_help_label: Label
var attack_button: Button
var talisman_button: Button
var lotus_button: Button

func _ready() -> void:
    Engine.max_fps = target_fps
    RenderingServer.set_default_clear_color(Color("#081014"))
    var camera := Camera2D.new()
    camera.position = player_pos
    camera.position_smoothing_enabled = true
    camera.position_smoothing_speed = 7.0
    camera.zoom = Vector2.ONE
    camera.limit_smoothed = true
    camera.limit_left = 0
    camera.limit_top = 0
    camera.limit_right = int(WORLD_SIZE.x)
    camera.limit_bottom = int(WORLD_SIZE.y)
    add_child(camera)
    _build_tree_positions()
    player_sprite = load("res://assets/player_sprite_sheet.png") as Texture2D
    attack_sprite_sheets[1] = load("res://assets/attacks/attack1_12.png") as Texture2D
    attack_sprite_sheets[2] = load("res://assets/attacks/attack2_12.png") as Texture2D
    attack_sprite_sheets[3] = load("res://assets/attacks/attack3_12.png") as Texture2D
    for sequence in range(1, 4):
        for direction in ["sw", "w", "nw", "n", "ne", "e", "se"]:
            var direction_texture := load("res://assets/attacks/directions/attack%d_%s_12.png" % [sequence, direction]) as Texture2D
            if direction_texture:
                attack_direction_sheets["%d_%s" % [sequence, direction]] = direction_texture
    map_preview_texture = load("res://assets/map_preview.jpg") as Texture2D
    _build_ui()
    queue_redraw()
    _toast("云栖镇的雾还未散尽。先去灵泉收集灵石。")

func _build_tree_positions() -> void:
    tree_positions.clear()
    for i in range(180):
        var tx := float(150 + (i * 617) % int(WORLD_SIZE.x - 300))
        var ty := float(180 + (i * 379) % int(WORLD_SIZE.y - 360))
        if (ty > 430 and ty < 730) or (ty > 3040 and ty < 3300) or (ty > 3750 and ty < 4020):
            continue
        tree_positions.append({"pos": Vector2(tx, ty), "variant": i % 3})

func _process(delta: float) -> void:
    _layout_hud()
    player_anim_time += delta
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    for key in skill_cooldowns.keys():
        skill_cooldowns[key] = maxf(0.0, float(skill_cooldowns[key]) - delta)
    _update_combat_buttons()
    if not game_started:
        queue_redraw()
        return

    if attack_active:
        attack_frame_timer += delta
        while attack_frame_timer >= ATTACK_FRAME_DURATION:
            attack_frame_timer -= ATTACK_FRAME_DURATION
            attack_frame += 1
            if attack_frame >= ATTACK_FRAME_COUNT:
                attack_active = false
                attack_frame = 0
                attack_frame_timer = 0.0
                attack_cooldown = ATTACK_GAP
                break

    var input_vec := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    if input_vec == Vector2.ZERO:
        input_vec = move_touch
    if joystick and joystick.axis.length() > 0.05:
        input_vec = joystick.axis
    if input_vec.length() > 1.0:
        input_vec = input_vec.normalized()
    if input_vec.length() > 0.08:
        player_velocity = player_velocity.lerp(input_vec * PLAYER_SPEED, min(1.0, delta * 10.0))
        facing = _direction_from_vector(input_vec)
    else:
        player_velocity = player_velocity.lerp(Vector2.ZERO, min(1.0, delta * 12.0))
    var next_pos := player_pos + player_velocity * delta
    if not _is_blocked(next_pos):
        player_pos = next_pos
    else:
        var slide_x := Vector2(next_pos.x, player_pos.y)
        var slide_y := Vector2(player_pos.x, next_pos.y)
        if not _is_blocked(slide_x):
            player_pos.x = slide_x.x
        if not _is_blocked(slide_y):
            player_pos.y = slide_y.y
    player_pos.x = clamp(player_pos.x, 90.0, WORLD_SIZE.x - 90.0)
    player_pos.y = clamp(player_pos.y, 90.0, WORLD_SIZE.y - 90.0)
    var camera := get_viewport().get_camera_2d()
    if camera:
        camera.position = player_pos
    _collect_nearby()
    if status_label:
        status_label.text = "♥ 气血 %d    + 灵息 %d/100" % [ceil(hp), cultivation]
        resource_label.text = "* 灵石 %d    ◆ 赤焰狐 %d/3" % [stones, defeated]
    fps_update_timer += delta
    if fps_readout and fps_update_timer >= 0.25:
        fps_update_timer = 0.0
        fps_readout.text = "FPS %d" % Engine.get_frames_per_second()
    for effect in effects:
        effect.time -= delta
    effects = effects.filter(func(e): return e.time > 0.0)
    queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_SPACE:
            _attack()
        elif event.keycode == KEY_Q:
            _skill()
        elif event.keycode == KEY_SHIFT:
            _dodge()
        elif event.keycode == KEY_E:
            _interact()
        elif event.keycode == KEY_B or event.keycode == KEY_I:
            _toggle_panel(inventory_panel)
        elif event.keycode == KEY_M:
            _toggle_panel(map_panel)
        elif event.keycode == KEY_O:
            _toggle_settings()
        elif event.keycode >= KEY_1 and event.keycode <= KEY_9:
            _use_hotbar(event.keycode - KEY_1)

func _direction_from_vector(v: Vector2) -> String:
    var angle := atan2(v.y, v.x)
    var index := int(round(angle / (PI / 4.0) + 2.0)) % 8
    return DIRECTIONS[index]

func _is_blocked(pos: Vector2) -> bool:
    if pos.x < 90.0 or pos.y < 90.0 or pos.x > WORLD_SIZE.x - 90.0 or pos.y > WORLD_SIZE.y - 90.0:
        return true
    # Building bodies and the two water channels are solid world geometry.
    for building in building_layout:
        var body := Rect2(Vector2(float(building[0]) - 18.0, float(building[1]) + 10.0), Vector2(float(building[2]) + 36.0, float(building[3]) + 20.0))
        if body.has_point(pos):
            return true
    var on_main_bridge := Rect2(1470.0, 450.0, 200.0, 270.0).has_point(pos)
    if (Rect2(0.0, 470.0, WORLD_SIZE.x, 230.0).has_point(pos) and not on_main_bridge) or Rect2(0.0, 3080.0, WORLD_SIZE.x, 190.0).has_point(pos):
        return true
    for tree_data in tree_positions:
        if tree_data.pos.distance_to(pos) < 42.0:
            return true
    return false

func _collect_nearby() -> void:
    for resource in resources:
        if resource.collected:
            continue
        if player_pos.distance_to(resource.pos) < 58.0:
            resource.collected = true
            inventory[resource.kind] = int(inventory.get(resource.kind, 0)) + 1
            if resource.kind == "灵石":
                stones += 1
                cultivation = min(100, cultivation + 8)
            else:
                cultivation = min(100, cultivation + 3)
            _toast("拾取 %s，已收入背包。" % resource.kind)
            effects.append({"type": "pickup", "pos": resource.pos, "time": 0.8})

func _start_attack(sequence: int) -> void:
    if attack_active or attack_cooldown > 0.0:
        return
    attack_active = true
    attack_sequence = clamp(sequence, 1, 3)
    attack_frame = 0
    attack_frame_timer = 0.0
    attack_cooldown = ATTACK_TOTAL_DURATION + ATTACK_GAP

func _attack() -> void:
    if not game_started:
        return
    if attack_active or attack_cooldown > 0.0:
        return
    var sequence := combo_sequence
    combo_sequence = combo_sequence % 3 + 1
    _start_attack(sequence)
    var dir: Vector2 = DIR_VECTORS[facing]
    var effect_type := "combo%d" % sequence
    effects.append({"type": effect_type, "pos": player_pos + dir * 48.0, "dir": dir, "time": 0.9, "sequence": sequence})
    var hit_count := 0
    var defeated_now := 0
    for enemy in enemies:
        if enemy.alive and enemy.pos.distance_to(player_pos + dir * (42.0 if sequence != 2 else 62.0)) < (105.0 if sequence != 3 else 150.0):
            hit_count += 1
            enemy.hp -= (1 if sequence != 3 else 2)
            effects.append({"type": "hit", "pos": enemy.pos, "time": 0.45})
            if enemy.hp <= 0:
                enemy.alive = false
                defeated += 1
                defeated_now += 1
                cultivation = min(100, cultivation + 12)
    var feedback: String = ["破云斩", "回风连斩", "落星剑印"][sequence - 1]
    if hit_count > 0:
        feedback += "命中 %d 个目标" % hit_count
        if defeated_now > 0:
            feedback += "，击破 %d" % defeated_now
    _toast(feedback)

func _skill() -> void:
    if not game_started:
        return
    _cast_skill("莲花剑印", 3)

func _talisman_skill() -> void:
    if not game_started:
        return
    _cast_skill("符箓环", 2)

func _cast_skill(skill_name: String, sequence: int) -> void:
    if not game_started or attack_active or attack_cooldown > 0.0:
        return
    if float(skill_cooldowns.get(skill_name, 0.0)) > 0.0:
        _toast("技能冷却中")
        return
    _start_attack(sequence)
    if not attack_active:
        return
    skill_cooldowns[skill_name] = SKILL_GAP
    var dir: Vector2 = DIR_VECTORS[facing]
    var effect_name := "lotus" if sequence == 3 else "talisman"
    effects.append({"type": effect_name, "pos": player_pos + dir * 72.0, "dir": dir, "time": 0.75, "sequence": sequence})
    var hit_count := 0
    var defeated_now := 0
    for enemy in enemies:
        if enemy.alive and enemy.pos.distance_to(player_pos + dir * 72.0) < 180.0:
            hit_count += 1
            enemy.hp -= 2
            effects.append({"type": "hit", "pos": enemy.pos, "time": 0.45})
            if enemy.hp <= 0:
                enemy.alive = false
                defeated += 1
                cultivation = min(100, cultivation + 12)
                defeated_now += 1
    var feedback := skill_name
    if hit_count > 0:
        feedback += "命中 %d 个目标" % hit_count
        if defeated_now > 0:
            feedback += "，击破 %d" % defeated_now
    _toast(feedback)

func _update_combat_buttons() -> void:
    if attack_button:
        attack_button.text = "⚔\n攻击" if attack_cooldown <= 0.0 and not attack_active else "⚔\n蓄势"
    if talisman_button:
        var talisman_ready := float(skill_cooldowns.get("符箓环", 0.0)) <= 0.0
        talisman_button.text = "◈\n符环" if talisman_ready else "◈\n%.1f" % float(skill_cooldowns.get("符箓环", 0.0))
    if lotus_button:
        var lotus_ready := float(skill_cooldowns.get("莲花剑印", 0.0)) <= 0.0
        lotus_button.text = "✦\n莲印" if lotus_ready else "✦\n%.1f" % float(skill_cooldowns.get("莲花剑印", 0.0))

func _dodge() -> void:
    var dir: Vector2 = DIR_VECTORS[facing]
    var dodge_target := player_pos + dir * 150.0
    if not _is_blocked(dodge_target):
        player_pos = dodge_target
    else:
        _toast("前方有障碍")
    player_pos.x = clamp(player_pos.x, 90.0, WORLD_SIZE.x - 90.0)
    player_pos.y = clamp(player_pos.y, 90.0, WORLD_SIZE.y - 90.0)
    effects.append({"type": "dodge", "pos": player_pos - dir * 90.0, "time": 0.35})

func _interact() -> void:
    if player_pos.distance_to(Vector2(1590, 300)) < 160.0:
        cultivation = min(100, cultivation + 20)
        _toast("青云石回应了你的神识，灵息 +20。")
    else:
        _toast("这里没有值得停留的气息。")

func _use_hotbar(index: int) -> void:
    selected_slot = clamp(index, 0, 8)
    var item: String = hotbar[selected_slot]
    if item == "回气丹" and inventory[item] > 0:
        inventory[item] -= 1
        hp = min(100.0, hp + 18.0)
        _toast("回气丹化开，气血 +18。")
    elif item == "灵草" and inventory[item] > 0:
        inventory[item] -= 1
        hp = min(100.0, hp + 14.0)
        _toast("灵草清香入脉，气血 +14。")
    elif item == "剑诀":
        _attack()
    elif item == "空位":
        _toast("这个快捷栏还没有物品。")
    _refresh_hotbar()

func _build_ui() -> void:
    ui_layer = CanvasLayer.new()
    add_child(ui_layer)
    ui_root = Control.new()
    # Keep a predictable 1280x720 HUD design and scale it uniformly into the
    # current browser viewport. This keeps bottom controls visible on short
    # landscape screens without stretching the circular joystick or buttons.
    ui_root.set_anchors_preset(Control.PRESET_TOP_LEFT)
    ui_root.position = Vector2.ZERO
    ui_root.size = Vector2(1280, 720)
    var ui_theme := Theme.new()
    var cjk_font := load("res://assets/fonts/NotoSansCJKsc-Regular.ttf") as Font
    if cjk_font:
        ui_theme.default_font = cjk_font
    ui_root.theme = ui_theme
    ui_layer.add_child(ui_root)

    _panel_frame(ui_root, Vector2(18, 18), Vector2(420, 58), Color("#0b1924dd"), Color("#d8b766cc"), 16)
    status_label = _label(ui_root, "♥ 气血 100    + 灵息 0/100", Vector2(38, 31), Vector2(382, 30), 16)
    status_label.add_theme_color_override("font_color", Color("#f3e4bf"))
    _panel_frame(ui_root, Vector2(18, 84), Vector2(420, 72), Color("#0b1924bb"), Color("#d8b76677"), 14)
    quest_label = _label(ui_root, "* 当前引导  寻找青云石 · 前往灵泉收集灵石", Vector2(34, 99), Vector2(388, 28), 13)
    quest_label.add_theme_color_override("font_color", Color("#f2d89c"))
    resource_label = _label(ui_root, "* 灵石 0    ◆ 赤焰狐 0/3", Vector2(34, 128), Vector2(388, 24), 13)
    resource_label.add_theme_color_override("font_color", Color("#b9f0cc"))
    fps_readout = _label(ui_root, "FPS 60", Vector2(350, 128), Vector2(78, 24), 12)
    fps_readout.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    fps_readout.add_theme_color_override("font_color", Color("#8fe0c1"))

    _button(ui_root, "包\n背包", Vector2(1038, 18), Vector2(74, 54), Callable(self, "_toggle_bag"))
    _button(ui_root, "图\n地图", Vector2(1120, 18), Vector2(74, 54), Callable(self, "_toggle_world_map"))
    settings_button = _button(ui_root, "设\n置", Vector2(1202, 18), Vector2(62, 54), Callable(self, "_toggle_settings"))

    joystick = VirtualJoystick.new()
    joystick.size = Vector2(184, 184)
    joystick.position = Vector2(32, 494)
    joystick.vector_changed.connect(_on_joystick_changed)
    ui_root.add_child(joystick)

    # MOBA-style combat cluster. The large attack button anchors the thumb while
    # the three smaller circular actions sit around it within easy reach.
    _panel_frame(ui_root, Vector2(944, 500), Vector2(320, 200), Color("#07151d99"), Color("#c9a75d44"), 24)
    attack_button = _round_button(ui_root, "⚔\n攻击", Vector2(1148, 558), Vector2(112, 112), Callable(self, "_attack"), 18)
    talisman_button = _round_button(ui_root, "◈\n符环", Vector2(1048, 612), Vector2(72, 72), Callable(self, "_talisman_skill"), 15)
    lotus_button = _round_button(ui_root, "✦\n莲印", Vector2(1048, 516), Vector2(72, 72), Callable(self, "_skill"), 15)
    _round_button(ui_root, "↯\n闪身", Vector2(968, 612), Vector2(72, 72), Callable(self, "_dodge"), 15)
    _round_button(ui_root, "☯\n交互", Vector2(968, 516), Vector2(72, 72), Callable(self, "_interact"), 15)

    hotbar_box = HBoxContainer.new()
    hotbar_box.position = Vector2(330, 642)
    hotbar_box.add_theme_constant_override("separation", 4)
    ui_root.add_child(hotbar_box)
    _refresh_hotbar()
    toast_label = _label(ui_root, "", Vector2(232, 596), Vector2(650, 36), 13)
    toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    toast_label.add_theme_color_override("font_color", Color("#f2e4bd"))
    inventory_panel = _make_panel(ui_root, "包 背包 · 点击物品后再点击快捷栏", Vector2(340, 150), Vector2(600, 400))
    map_panel = _make_panel(ui_root, "图 云栖镇全域图 · 10000 × 7000", Vector2(250, 100), Vector2(780, 520))
    inventory_panel.visible = false
    map_panel.visible = false
    _build_settings(ui_root)
    menu_background = TextureRect.new()
    menu_background.position = Vector2.ZERO
    menu_background.size = Vector2(1280, 720)
    menu_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
    menu_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    menu_background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    menu_background.texture = map_preview_texture
    ui_root.add_child(menu_background)
    _build_main_menu(ui_root)
    _layout_hud()

func _build_main_menu(parent: Control) -> void:
    main_menu_panel = Panel.new()
    main_menu_panel.position = Vector2(380, 88)
    main_menu_panel.size = Vector2(520, 544)
    var style := StyleBoxFlat.new()
    style.bg_color = Color("#081522e8")
    style.border_color = Color("#e6c56f")
    style.set_border_width_all(2)
    style.set_corner_radius_all(24)
    main_menu_panel.add_theme_stylebox_override("panel", style)
    parent.add_child(main_menu_panel)
    var title := _label(main_menu_panel, "青玄界", Vector2(54, 44), Vector2(412, 64), 42)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_color_override("font_color", Color("#f6d68c"))
    var subtitle := _label(main_menu_panel, "云栖镇 · 修仙开放世界", Vector2(52, 112), Vector2(416, 34), 17)
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_color_override("font_color", Color("#b8ded0"))
    var version := _label(main_menu_panel, "版本 " + GAME_VERSION, Vector2(52, 150), Vector2(416, 26), 13)
    version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    version.add_theme_color_override("font_color", Color("#e0bb70"))
    _button(main_menu_panel, "开始游戏", Vector2(110, 220), Vector2(300, 64), Callable(self, "_start_game"))
    _button(main_menu_panel, "游戏设置", Vector2(110, 300), Vector2(300, 56), Callable(self, "_open_menu_settings"))
    _button(main_menu_panel, "操作说明", Vector2(110, 372), Vector2(300, 56), Callable(self, "_show_menu_help"))
    menu_help_label = _label(main_menu_panel, "摇杆移动 · 右侧技能 · 点击背包使用物品", Vector2(52, 456), Vector2(416, 30), 13)
    menu_help_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    menu_help_label.add_theme_color_override("font_color", Color("#9cb7bd"))
    main_menu_panel.visible = true

func _start_game() -> void:
    game_started = true
    if main_menu_panel:
        main_menu_panel.visible = false
    if menu_background:
        menu_background.visible = false
    _toast("欢迎来到云栖镇，开始你的修仙之旅。")

func _open_menu_settings() -> void:
    if main_menu_panel:
        main_menu_panel.visible = false
    if menu_background:
        menu_background.visible = false
    settings_panel.visible = true

func _show_menu_help() -> void:
    if menu_help_label:
        menu_help_label.text = "左侧摇杆移动 · 攻击键循环三段剑技 · 地图按钮查看全域"

func _layout_hud() -> void:
    if not ui_root:
        return
    var view_size := get_viewport_rect().size
    if view_size.x <= 1.0 or view_size.y <= 1.0:
        return
    var scale_factor: float = minf(view_size.x / 1280.0, view_size.y / 720.0)
    ui_root.scale = Vector2.ONE * scale_factor
    ui_root.position = (view_size - Vector2(1280.0, 720.0) * scale_factor) * 0.5

func _panel_frame(parent: Control, pos: Vector2, size: Vector2, color: Color, border: Color, radius: int) -> Panel:
    var frame := Panel.new()
    frame.position = pos
    frame.size = size
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.border_color = border
    style.set_border_width_all(1)
    style.set_corner_radius_all(radius)
    frame.add_theme_stylebox_override("panel", style)
    frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(frame)
    return frame

func _on_joystick_changed(value: Vector2) -> void:
    move_touch = value

func _build_settings(parent: Control) -> void:
    settings_panel = Panel.new()
    settings_panel.position = Vector2(300, 116)
    settings_panel.size = Vector2(680, 488)
    var style := StyleBoxFlat.new()
    style.bg_color = Color("#0b1b29f5")
    style.border_color = Color("#e0bf6d")
    style.set_border_width_all(2)
    style.set_corner_radius_all(22)
    settings_panel.add_theme_stylebox_override("panel", style)
    parent.add_child(settings_panel)
    var title := _label(settings_panel, "游戏设置", Vector2(30, 24), Vector2(420, 38), 24)
    title.add_theme_color_override("font_color", Color("#f6d68c"))
    var subtitle := _label(settings_panel, "青玄界 · 手机网页设置", Vector2(32, 62), Vector2(400, 28), 13)
    subtitle.add_theme_color_override("font_color", Color("#9cb7bd"))
    quality_label = _label(settings_panel, "画质  高 · 60 FPS", Vector2(46, 126), Vector2(330, 36), 16)
    haptic_label = _label(settings_panel, "按键反馈  开", Vector2(46, 206), Vector2(330, 36), 16)
    fullscreen_label = _label(settings_panel, "屏幕  铺满", Vector2(46, 286), Vector2(330, 36), 16)
    for label in [quality_label, haptic_label, fullscreen_label]:
        label.add_theme_color_override("font_color", Color("#e8e0c5"))
    _button(settings_panel, "切换", Vector2(410, 112), Vector2(136, 54), Callable(self, "_toggle_quality"))
    _button(settings_panel, "切换", Vector2(410, 192), Vector2(136, 54), Callable(self, "_toggle_haptic"))
    _button(settings_panel, "全屏", Vector2(410, 272), Vector2(136, 54), Callable(self, "_toggle_fullscreen"))
    _button(settings_panel, "关闭", Vector2(250, 384), Vector2(180, 58), Callable(self, "_toggle_settings"))
    settings_panel.visible = false

func _toggle_settings() -> void:
    settings_panel.visible = not settings_panel.visible
    if settings_panel.visible:
        inventory_panel.visible = false
        map_panel.visible = false
        if main_menu_panel:
            main_menu_panel.visible = false
        if menu_background:
            menu_background.visible = false
    elif not game_started:
        if main_menu_panel:
            main_menu_panel.visible = true
        if menu_background:
            menu_background.visible = true

func _toggle_quality() -> void:
    quality_high = not quality_high
    target_fps = 60 if quality_high else 30
    Engine.max_fps = target_fps
    quality_label.text = "画质  " + ("高 · 60 FPS" if quality_high else "均衡 · 30 FPS")
    _toast("画质已切换")

func _toggle_haptic() -> void:
    haptic_enabled = not haptic_enabled
    haptic_label.text = "按键反馈  " + ("开" if haptic_enabled else "关")
    _set_touch_feedback_enabled(haptic_enabled)
    _toast("按键反馈已" + ("开启" if haptic_enabled else "关闭"))

func _toggle_fullscreen() -> void:
    if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
        DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
        fullscreen_label.text = "屏幕  铺满"
    else:
        DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
        fullscreen_label.text = "屏幕  全屏"
    _toast("屏幕模式已切换")

func _set_touch_feedback_enabled(enabled: bool) -> void:
    # Settings can disable the tint when a player prefers a quieter interface.
    # Walk the HUD tree so dynamically rebuilt hotbar buttons follow the same
    # preference as the fixed combat controls.
    _set_touch_feedback_on_node(ui_root, enabled)

func _set_touch_feedback_on_node(node: Node, enabled: bool) -> void:
    if node is TouchButton:
        var button := node as TouchButton
        button.feedback_enabled = enabled
        if not enabled:
            button._set_press_feedback(false)
    for child in node.get_children():
        _set_touch_feedback_on_node(child, enabled)

func _label(parent: Control, text: String, pos: Vector2, size: Vector2, font_size: int) -> Label:
    var label := Label.new()
    label.text = text
    label.position = pos
    label.size = size
    label.add_theme_font_size_override("font_size", font_size)
    parent.add_child(label)
    return label

func _button(parent: Control, text: String, pos: Vector2, size: Vector2, callback: Callable) -> Button:
    var button := TouchButton.new()
    button.text = text
    button.feedback_enabled = haptic_enabled
    button.position = pos
    button.size = size
    button.add_theme_font_size_override("font_size", 15)
    button.add_theme_color_override("font_color", Color("#f5dfad"))
    _style_button(button)
    button.pressed.connect(callback)
    parent.add_child(button)
    return button

func _round_button(parent: Control, text: String, pos: Vector2, size: Vector2, callback: Callable, font_size: int) -> Button:
    var button := _button(parent, text, pos, size, callback)
    var radius := int(min(size.x, size.y) * 0.5)
    var normal := StyleBoxFlat.new()
    normal.bg_color = Color("#173241f2")
    normal.border_color = Color("#d8b766cc")
    normal.set_border_width_all(2)
    normal.set_corner_radius_all(radius)
    normal.content_margin_left = 4.0
    normal.content_margin_right = 4.0
    normal.content_margin_top = 4.0
    normal.content_margin_bottom = 4.0
    var hover := normal.duplicate()
    hover.bg_color = Color("#2b5261f5")
    hover.border_color = Color("#fff0ae")
    var pressed := normal.duplicate()
    pressed.bg_color = Color("#9b6b33f5")
    pressed.border_color = Color("#fff8d3")
    button.add_theme_font_size_override("font_size", font_size)
    button.add_theme_stylebox_override("normal", normal)
    button.add_theme_stylebox_override("hover", hover)
    button.add_theme_stylebox_override("pressed", pressed)
    button.add_theme_stylebox_override("focus", hover)
    return button

func _style_button(button: Button) -> void:
    var normal := StyleBoxFlat.new()
    normal.bg_color = Color("#173241e6")
    normal.border_color = Color("#c9a75d99")
    normal.set_border_width_all(1)
    normal.set_corner_radius_all(12)
    normal.content_margin_left = 8.0
    normal.content_margin_right = 8.0
    normal.content_margin_top = 6.0
    normal.content_margin_bottom = 6.0
    var hover := normal.duplicate()
    hover.bg_color = Color("#2b5261f0")
    hover.border_color = Color("#f0d596")
    var pressed := normal.duplicate()
    pressed.bg_color = Color("#8b6633f5")
    pressed.border_color = Color("#fff1bd")
    button.add_theme_stylebox_override("normal", normal)
    button.add_theme_stylebox_override("hover", hover)
    button.add_theme_stylebox_override("pressed", pressed)
    button.add_theme_stylebox_override("focus", hover)

func _build_move_pad(parent: Control) -> void:
    # The four-button pad was replaced by VirtualJoystick in _build_ui.
    pass

func _refresh_hotbar() -> void:
    if not hotbar_box:
        return
    for child in hotbar_box.get_children():
        child.queue_free()
    for i in range(9):
        var name: String = hotbar[i]
        var icon := _item_icon(name)
        var button := TouchButton.new()
        button.text = "%d\n%s\n%s" % [i + 1, icon, name]
        button.feedback_enabled = haptic_enabled
        button.custom_minimum_size = Vector2(68, 66)
        button.add_theme_font_size_override("font_size", 11)
        _style_button(button)
        # Bind the slot value at connect time so every hotbar button keeps its own index.
        button.pressed.connect(_use_hotbar.bind(i))
        hotbar_box.add_child(button)

func _item_icon(name: String) -> String:
    var icons := {"灵泉": "*", "剑诀": "X", "回气丹": "o", "灵草": "+", "符箓": "[]", "夜明珠": "O", "灵石": "$", "玄铁矿": "#", "灵木": "&", "青莲": "*", "空位": "-"}
    return icons.get(name, "-")

func _make_panel(parent: Control, title: String, pos: Vector2, size: Vector2) -> PanelContainer:
    var panel := PanelContainer.new()
    panel.position = pos
    panel.size = size
    var panel_style := StyleBoxFlat.new()
    panel_style.bg_color = Color("#0b1b29f2")
    panel_style.border_color = Color("#d8b766")
    panel_style.set_border_width_all(2)
    panel_style.set_corner_radius_all(18)
    panel.add_theme_stylebox_override("panel", panel_style)
    var box := VBoxContainer.new()
    var title_label := Label.new()
    title_label.text = title + "   ×"
    title_label.add_theme_font_size_override("font_size", 16)
    title_label.mouse_filter = Control.MOUSE_FILTER_PASS
    box.add_child(title_label)
    var body := Label.new()
    body.text = "资源会自动拾取并加入背包。\n点击快捷栏可以使用物品。\n\n灵泉 *   灵石 $   玄铁矿 #\n灵木 &   青莲 *   符箓 []"
    body.add_theme_font_size_override("font_size", 14)
    box.add_child(body)
    if title.begins_with("图") and map_preview_texture:
        var map_image := TextureRect.new()
        map_image.texture = map_preview_texture
        map_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        map_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        map_image.custom_minimum_size = Vector2(720, 365)
        map_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
        box.add_child(map_image)
    panel.add_child(box)
    parent.add_child(panel)
    title_label.gui_input.connect(func(event):
        if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
            panel.visible = false
    )
    return panel

func _toggle_bag() -> void:
    inventory_panel.visible = not inventory_panel.visible
    map_panel.visible = false

func _toggle_world_map() -> void:
    map_panel.visible = not map_panel.visible
    inventory_panel.visible = false

func _toggle_panel(panel: PanelContainer) -> void:
    if panel:
        panel.visible = not panel.visible

func _toast(text: String) -> void:
    if toast_label:
        toast_label.text = "* " + text
        var timer := get_tree().create_timer(2.2)
        timer.timeout.connect(func():
            if toast_label:
                toast_label.text = ""
        )

func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO, WORLD_SIZE), Color("#183b38"))
    # Only rasterize tiles around the camera. Drawing all 68k tiles every frame
    # caused avoidable frame drops on Android and made touch input feel delayed.
    var camera := get_viewport().get_camera_2d()
    var view_center := player_pos
    var view_half := Vector2(640.0, 360.0)
    if camera:
        view_center = camera.position
        var zoom_scale: float = maxf(camera.zoom.x, 0.01)
        view_half = get_viewport_rect().size * 0.5 / zoom_scale
    var tile_left: int = maxi(0, int(view_center.x - view_half.x - TILE))
    var tile_top: int = maxi(0, int(view_center.y - view_half.y - TILE))
    var tile_right: int = mini(int(WORLD_SIZE.x), int(view_center.x + view_half.x + TILE))
    var tile_bottom: int = mini(int(WORLD_SIZE.y), int(view_center.y + view_half.y + TILE))
    tile_left = int(floor(float(tile_left) / TILE) * TILE)
    tile_top = int(floor(float(tile_top) / TILE) * TILE)
    var visible_rect := Rect2(Vector2(tile_left, tile_top), Vector2(tile_right - tile_left, tile_bottom - tile_top))
    var colors := [Color("#345f4a"), Color("#2d5946"), Color("#3a684e"), Color("#416f51")]
    for y in range(tile_top, tile_bottom + int(TILE), int(TILE)):
        for x in range(tile_left, tile_right + int(TILE), int(TILE)):
            var n := int((x * 374761393 + y * 668265263) % 100)
            draw_rect(Rect2(x, y, TILE + 1.0, TILE + 1.0), colors[n % colors.size()])
            if quality_high and n % 23 == 0:
                draw_rect(Rect2(x + 4, y + 8, 5, 2), Color("#c6a56e66"))
            if quality_high and n % 37 == 0:
                draw_line(Vector2(x + 3, y + 12), Vector2(x + 10, y + 11), Color("#d7b77b44"), 1.0)
    # The concept map is part of the playable town now. It is placed beneath
    # the collision-aware roads and buildings so its richer roofs, water and
    # gardens show through without changing the established world geometry.
    if map_preview_texture:
        var town_art_rect := Rect2(260.0, 360.0, 3000.0, 1688.0)
        draw_texture_rect(map_preview_texture, town_art_rect, false, Color(1.0, 1.0, 1.0, 0.76))
    draw_rect(Rect2(0, 470, WORLD_SIZE.x, 230), Color("#255d69"))
    draw_rect(Rect2(0, 3080, WORLD_SIZE.x, 190), Color("#214f5d"))
    _draw_road(Rect2(0, 980, WORLD_SIZE.x, 160), visible_rect)
    _draw_road(Rect2(1490, 0, 160, 1200), visible_rect)
    _draw_road(Rect2(0, 3820, WORLD_SIZE.x, 150), visible_rect)
    _draw_road(Rect2(4920, 0, 150, WORLD_SIZE.y), visible_rect)
    _draw_road(Rect2(7200, 1200, 150, 3500), visible_rect)
    _draw_bridge(Rect2(1490, 470, 160, 230), visible_rect)
    for building in building_layout:
        var building_pos := Vector2(building[0], building[1])
        var building_size := Vector2(building[2], building[3])
        if building_pos.x + building_size.x < tile_left - 80 or building_pos.x > tile_right + 80 or building_pos.y + building_size.y < tile_top - 110 or building_pos.y > tile_bottom + 110:
            continue
        _draw_building(building_pos, building_size)
    for i in range(tree_positions.size()):
        if not quality_high and i % 2 == 1:
            continue
        var tree_data: Dictionary = tree_positions[i]
        var tree_pos: Vector2 = tree_data.pos
        if tree_pos.x < tile_left - 70 or tree_pos.x > tile_right + 70 or tree_pos.y < tile_top - 110 or tree_pos.y > tile_bottom + 110:
            continue
        _draw_tree(tree_pos, int(tree_data.variant))
    var dynamic_bounds := visible_rect.grow(120.0)
    for resource in resources:
        if not resource.collected and dynamic_bounds.has_point(resource.pos):
            _draw_resource(resource.pos, resource.kind)
    for enemy in enemies:
        if enemy.alive and dynamic_bounds.has_point(enemy.pos):
            _draw_enemy(enemy.pos)
    _draw_player()
    for effect in effects:
        _draw_effect(effect)

func _draw_road(rect: Rect2, visible_rect: Rect2) -> void:
    if not rect.intersects(visible_rect):
        return
    var clipped := rect.intersection(visible_rect)
    draw_rect(clipped, Color("#856e58cc"))
    var vertical := rect.size.y > rect.size.x
    if vertical:
        var first_y := int(rect.position.y) + 8
        var min_y := int(clipped.position.y) - 15
        if first_y < min_y:
            first_y += int(ceil(float(min_y - first_y) / 24.0)) * 24
        for y in range(first_y, int(clipped.end.y), 24):
            draw_rect(Rect2(rect.position.x + 8, y, rect.size.x - 16, 15), Color("#b09a77aa"))
    else:
        var first_x := int(rect.position.x) + 8
        var min_x := int(clipped.position.x) - 32
        if first_x < min_x:
            first_x += int(ceil(float(min_x - first_x) / 40.0)) * 40
        for x in range(first_x, int(clipped.end.x), 40):
            draw_rect(Rect2(x, rect.position.y + 8, 32, rect.size.y - 16), Color("#b09a77aa"))
            draw_line(Vector2(x + 34, rect.position.y + 12), Vector2(x + 34, rect.end.y - 12), Color("#6e5a4d88"), 2.0)

func _draw_bridge(rect: Rect2, visible_rect: Rect2) -> void:
    if not rect.intersects(visible_rect):
        return
    var clipped := rect.intersection(visible_rect)
    draw_rect(clipped.grow(10.0), Color("#1a2a2b66"))
    draw_rect(clipped, Color("#856e58"))
    for y in range(int(rect.position.y) + 8, int(rect.end.y), 22):
        if y < clipped.position.y - 22 or y > clipped.end.y:
            continue
        draw_rect(Rect2(rect.position.x + 8, y, rect.size.x - 16, 14), Color("#c0a57c"))
        draw_line(Vector2(rect.position.x + 8, y + 14), Vector2(rect.end.x - 8, y + 14), Color("#66564b99"), 2.0)
    draw_line(Vector2(rect.position.x - 8, clipped.position.y), Vector2(rect.position.x - 8, clipped.end.y), Color("#caa66d"), 5.0)
    draw_line(Vector2(rect.end.x + 8, clipped.position.y), Vector2(rect.end.x + 8, clipped.end.y), Color("#caa66d"), 5.0)

func _draw_building(pos: Vector2, size: Vector2) -> void:
    var shadow_points := PackedVector2Array([
        pos + Vector2(-22, size.y + 28), pos + Vector2(size.x + 45, size.y + 28),
        pos + Vector2(size.x + 74, size.y + 62), pos + Vector2(20, size.y + 62)
    ])
    draw_colored_polygon(shadow_points, Color("#0c191c55"))
    draw_ellipse(pos + Vector2(size.x / 2 + 18, size.y + 30), Vector2(size.x / 2 + 28, 20), Color("#101e2077"))
    draw_rect(Rect2(pos + Vector2(0, 12), size), Color("#dbc084"))
    draw_line(pos + Vector2(-36, 22), pos + Vector2(size.x / 2, -75), Color("#7d4a39"), 80.0)
    draw_line(pos + Vector2(size.x / 2, -75), pos + Vector2(size.x + 36, 22), Color("#7d4a39"), 80.0)
    draw_line(pos + Vector2(-22, 40), pos + Vector2(size.x / 2, -16), Color("#563b35"), 18.0)
    draw_line(pos + Vector2(size.x / 2, -16), pos + Vector2(size.x + 22, 40), Color("#563b35"), 18.0)
    for roof_y in range(-46, 28, 14):
        draw_line(pos + Vector2(22, roof_y), pos + Vector2(size.x / 2, roof_y - 58), Color("#9d634a88"), 3.0)
        draw_line(pos + Vector2(size.x / 2, roof_y - 58), pos + Vector2(size.x - 22, roof_y), Color("#9d634a88"), 3.0)
    draw_rect(Rect2(pos + Vector2(size.x / 2 - 24, size.y - 50), Vector2(48, 50)), Color("#30272a"))
    draw_rect(Rect2(pos + Vector2(48, 70), Vector2(44, 42)), Color("#efd579bb"))
    draw_rect(Rect2(pos + Vector2(size.x - 92, 70), Vector2(44, 42)), Color("#efd579bb"))
    # Warm lanterns and timber posts give the town the layered market-street
    # silhouette from the concept image.
    for lantern_x in [pos.x + 24.0, pos.x + size.x - 24.0]:
        var pole_top := Vector2(lantern_x, pos.y + 30.0)
        draw_line(pole_top, pole_top + Vector2(0, 104), Color("#5d4438"), 5.0)
        draw_circle(pole_top + Vector2(0, 18), 10.0, Color("#e5a65f55"))
        draw_rect(Rect2(pole_top + Vector2(-6, 10), Vector2(12, 17)), Color("#d8794c"))
        draw_line(pole_top + Vector2(-6, 27), pole_top + Vector2(6, 27), Color("#f4d77c"), 2.0)

func _draw_tree(pos: Vector2, variant: int) -> void:
    draw_ellipse(pos + Vector2(18, 30), Vector2(52, 13), Color("#101d1f66"))
    draw_ellipse(pos + Vector2(0, 26), Vector2(46, 14), Color("#182c2977"))
    draw_rect(Rect2(pos + Vector2(-9, -16), Vector2(18, 54)), Color("#624d36"))
    draw_circle(pos + Vector2(-22, -42), 34, Color("#305b46"))
    draw_circle(pos + Vector2(20, -54), 41, Color("#305b46"))
    draw_circle(pos + Vector2(3, -86), 45, Color("#3c704e"))
    if variant == 2:
        draw_circle(pos + Vector2(30, -36), 4, Color("#d3a35f"))

func _draw_resource(pos: Vector2, kind: String) -> void:
    var color: Color = {"灵石": Color("#75d9ae"), "灵草": Color("#78c983"), "玄铁矿": Color("#728eaa"), "灵木": Color("#b98353"), "青莲": Color("#f0a3bc")}.get(kind, Color("#bff9d0"))
    draw_circle(pos, 17.0 + sin(player_anim_time * 2.0 + pos.x) * 2.0, Color(color, .12))
    draw_circle(pos, 12.0, color)
    draw_rect(Rect2(pos + Vector2(-3, -13), Vector2(6, 26)), color)
    draw_circle(pos + Vector2(-4, -5), 3, Color("#f0ffcf"))

func _draw_enemy(pos: Vector2) -> void:
    draw_ellipse(pos + Vector2(0, 24), Vector2(20, 6), Color("#1b252788"))
    draw_circle(pos + Vector2(0, 4), 18, Color("#9a4850"))
    draw_line(pos + Vector2(-12, -2), pos + Vector2(0, -22), Color("#b95d57"), 10.0)
    draw_line(pos + Vector2(0, -22), pos + Vector2(12, -2), Color("#b95d57"), 10.0)
    draw_circle(pos + Vector2(-6, 2), 3, Color("#f5cd7c"))
    draw_circle(pos + Vector2(6, 2), 3, Color("#f5cd7c"))

func _draw_player_sprite() -> void:
    var moving := player_velocity.length() > 20.0
    var walk_phase := float(int(floor(player_anim_time * 12.0)) % 12)
    var bob := sin(player_anim_time * 12.0) * (1.8 if moving else 0.5)
    var p := player_pos + Vector2(0, bob)
    var directions := {"s": 0, "sw": 1, "w": 2, "nw": 3, "n": 4, "ne": 5, "e": 6, "se": 7}
    var row: int = int(directions.get(facing, 0))
    var column := 0
    if attack_active:
        # All eight directions now have a 12-cell strip for each attack.
        var direction_key := "%d_%s" % [attack_sequence, facing]
        var attack_sheet = attack_sprite_sheets.get(attack_sequence) if facing == "s" else attack_direction_sheets.get(direction_key)
        if attack_sheet is Texture2D:
            var ground := player_pos + Vector2(0, 42)
            draw_ellipse(ground + Vector2(16, 2), Vector2(42, 10), Color("#08131755"))
            draw_ellipse(ground, Vector2(32, 7), Color("#0b171b88"))
            var attack_source := Rect2(Vector2(attack_frame * 96, 0), Vector2(96, 96))
            var attack_size := Vector2(144, 144)
            draw_texture_rect_region(attack_sheet, Rect2(ground.x - attack_size.x * 0.5, ground.y - attack_size.y, attack_size.x, attack_size.y), attack_source, Color.WHITE)
            return
        # The directional fallback maps the twelve temporal frames to four
        # directional key poses when a dedicated strip is unavailable.
        var attack_key: int = mini(3, int(attack_frame / 3))
        if attack_sequence == 2:
            attack_key = 3 - attack_key
        elif attack_sequence == 3:
            attack_key = int([0, 2, 1, 3][attack_key])
        column = 4 + attack_key
        var attack_bob := sin(float(attack_frame) / 11.0 * PI) * 3.0
        if attack_sequence == 2:
            p += Vector2(sin(float(attack_frame) * 0.7) * 4.0, attack_bob - 2.0)
        elif attack_sequence == 3:
            p += Vector2(0, attack_bob - 5.0)
    elif moving:
        column = int(walk_phase / 3.0)
        p += Vector2(0, sin(walk_phase / 12.0 * TAU) * 1.4)
    var frame_size := Vector2(float(player_sprite.get_width()) / 8.0, float(player_sprite.get_height()) / 8.0)
    var source := Rect2(Vector2(column, row) * frame_size, frame_size)
    # The sprite and its two-part shadow share one ground anchor. This prevents
    # the feet from hovering above bridges and stone paths.
    var ground := player_pos + Vector2(0, 42)
    draw_ellipse(ground + Vector2(16, 2), Vector2(42, 10), Color("#08131755"))
    draw_ellipse(ground, Vector2(32, 7), Color("#0b171b88"))
    var sprite_size := Vector2(132, 144)
    if attack_active and attack_sequence == 2:
        sprite_size *= Vector2(1.04, 0.98)
    elif attack_active and attack_sequence == 3:
        sprite_size *= Vector2(1.08, 1.08)
    var destination := Rect2(Vector2(ground.x - sprite_size.x * 0.5, ground.y - sprite_size.y), sprite_size)
    draw_texture_rect_region(player_sprite, destination, source, Color.WHITE)

func _draw_player() -> void:
    # The generated hero atlas is a 8-direction x 4-state sheet. Keep the
    # procedural painter below as a fallback if the asset is unavailable.
    if player_sprite:
        _draw_player_sprite()
        return
    # Layered pixel silhouette with distinct front, back and side profiles.
    # Side-facing frames keep the face, hair, sleeves and sword readable while moving left/right.
    var moving := player_velocity.length() > 20.0
    var step := sin(player_anim_time * 12.0) * (4.0 if moving else 0.8)
    var bob := sin(player_anim_time * 9.0) * (1.8 if moving else 0.5)
    var p := player_pos + Vector2(0, bob)
    var side_view := facing in ["e", "w", "ne", "nw", "se", "sw"]
    var left_view := facing in ["w", "nw", "sw"]
    var hair := Color("#30243f")
    var hair_light := Color("#4e3560")
    var robe := Color("#6d948b")
    var robe_light := Color("#b8d9bd")
    var robe_shadow := Color("#426c6a")
    var skin := Color("#f2c18a")

    draw_ellipse(p + Vector2(0, 34), Vector2(25, 8), Color("#101d2099"))
    # Feet and robe hem use alternating offsets to make the walk cycle obvious.
    draw_rect(Rect2(p + Vector2(-13, 25 + step), Vector2(10, 14)), Color("#253b4b"))
    draw_rect(Rect2(p + Vector2(3, 25 - step), Vector2(10, 14)), Color("#253b4b"))
    draw_rect(Rect2(p + Vector2(-17, 37 + step), Vector2(15, 5)), Color("#1b2b3b"))
    draw_rect(Rect2(p + Vector2(2, 37 - step), Vector2(15, 5)), Color("#1b2b3b"))
    draw_rect(Rect2(p + Vector2(-21, 3), Vector2(42, 29)), robe_shadow)
    draw_rect(Rect2(p + Vector2(-16, 1), Vector2(32, 27)), robe)
    draw_rect(Rect2(p + Vector2(-10, 5), Vector2(20, 22)), robe_light)
    draw_rect(Rect2(p + Vector2(-19, 27), Vector2(38, 6)), Color("#d2ae67"))
    draw_line(p + Vector2(-18, 25), p + Vector2(18, 25), Color("#f0d58b"), 2.0)

    if side_view:
        var sx := -1.0 if left_view else 1.0
        # The far sleeve sits behind the torso, then the near sleeve and hand overlap it.
        draw_rect(Rect2(p + Vector2(-19 if sx > 0 else 9, 6), Vector2(10, 19)), robe_shadow)
        draw_rect(Rect2(p + Vector2(9 * sx - 2, 7), Vector2(12, 18)), robe)
        draw_rect(Rect2(p + Vector2(15 * sx - 2, 21), Vector2(9, 7)), skin)
        # Profile head, nose and long hair point toward the travel direction.
        draw_rect(Rect2(p + Vector2(-12 + 7 * sx, -19), Vector2(24, 22)), skin)
        draw_rect(Rect2(p + Vector2(-16 if sx > 0 else -2, -22), Vector2(22, 10)), hair)
        draw_rect(Rect2(p + Vector2(-17 if sx > 0 else 5, -14), Vector2(12, 17)), hair_light)
        draw_rect(Rect2(p + Vector2(12 * sx - 2, -11), Vector2(4, 4)), Color("#3c2b48"))
        draw_rect(Rect2(p + Vector2(16 * sx - 2, -8), Vector2(4, 3)), skin)
    elif facing == "n":
        draw_rect(Rect2(p + Vector2(-14, -19), Vector2(28, 23)), hair_light)
        draw_rect(Rect2(p + Vector2(-17, -22), Vector2(34, 12)), hair)
        draw_rect(Rect2(p + Vector2(-12, -13), Vector2(24, 14)), hair)
    else:
        draw_rect(Rect2(p + Vector2(-14, -19), Vector2(28, 23)), skin)
        draw_rect(Rect2(p + Vector2(-17, -23), Vector2(34, 12)), hair)
        draw_rect(Rect2(p + Vector2(-13, -15), Vector2(8, 8)), hair_light)
        draw_rect(Rect2(p + Vector2(-10, -8), Vector2(5, 5)), Color("#392849"))
        draw_rect(Rect2(p + Vector2(6, -8), Vector2(5, 5)), Color("#392849"))
        draw_rect(Rect2(p + Vector2(-2, 0), Vector2(5, 3)), Color("#d88c72"))

    var dir: Vector2 = DIR_VECTORS[facing]
    var hand := p + Vector2(16 if dir.x >= 0 else -16, 7)
    var blade_end := hand + dir * 42.0 + Vector2(0, -8)
    draw_line(hand, blade_end, Color("#f1d98f"), 5.0)
    draw_line(hand + Vector2(0, 2), blade_end + Vector2(0, 2), Color("#93e5d4"), 2.0)
    draw_circle(hand, 5.0, Color("#d2a45c"))

func _draw_effect(effect: Dictionary) -> void:
    var duration := 0.45
    if effect.type in ["skill", "lotus", "talisman"]:
        duration = 0.75
    elif effect.type in ["combo1", "combo2", "combo3"]:
        duration = 0.9
    var progress: float = clamp(1.0 - float(effect.time) / duration, 0.0, 1.0)
    if effect.type == "combo1":
        var dir: Vector2 = effect.dir
        draw_arc(effect.pos, 42.0 + progress * 34.0, dir.angle() - 1.2, dir.angle() + 1.2, 24, Color("#f7e3a0"), 7.0)
        draw_arc(effect.pos, 66.0 + progress * 24.0, dir.angle() - 1.0, dir.angle() + 1.0, 24, Color("#91e7d0"), 3.0)
    elif effect.type == "combo2":
        var spin := progress * TAU * 1.5
        draw_arc(effect.pos, 46.0 + progress * 22.0, spin, spin + 2.4, 24, Color("#c7f6ff"), 6.0)
        draw_arc(effect.pos, 62.0, spin + PI, spin + PI + 1.8, 20, Color("#e5c879"), 3.0)
        draw_circle(effect.pos + Vector2(cos(spin), sin(spin)) * 58.0, 7.0, Color("#a9f4df"))
    elif effect.type == "combo3":
        draw_circle(effect.pos, 26.0 + progress * 50.0, Color(0.4, 0.9, 1.0, 0.15 * (1.0 - progress)))
        for i in range(6):
            var angle := float(i) / 6.0 * TAU + progress * 0.8
            var point: Vector2 = effect.pos + Vector2(cos(angle), sin(angle)) * (24.0 + progress * 72.0)
            draw_circle(point, 5.0, Color("#eaf7b1"))
        draw_arc(effect.pos, 34.0 + progress * 74.0, 0.0, TAU, 32, Color("#c8f6ff"), 4.0)
    elif effect.type == "slash":
        var dir: Vector2 = effect.dir
        draw_arc(effect.pos, 54.0 + progress * 22.0, dir.angle() - 1.12, dir.angle() + 1.12, 24, Color("#f4d88a"), 7.0)
        draw_arc(effect.pos, 72.0, dir.angle() - 1.0, dir.angle() + 1.0, 24, Color("#b0f0c8"), 2.0)
    elif effect.type == "skill" or effect.type == "lotus":
        draw_circle(effect.pos, 34.0 + progress * 80.0, Color(0.5, 0.9, 1.0, 0.15 * (1.0 - progress)))
        draw_arc(effect.pos, 38.0 + progress * 76.0, 0, TAU, 32, Color("#c8f6ff"), 5.0)
        draw_arc(effect.pos, 58.0 + progress * 84.0, 0, TAU, 32, Color("#ffe9a8"), 2.0)
    elif effect.type == "talisman":
        var spin := progress * TAU * 1.5
        draw_arc(effect.pos, 34.0 + progress * 42.0, spin, spin + 4.8, 28, Color("#ffe6a0"), 5.0)
        draw_arc(effect.pos, 54.0 + progress * 58.0, spin + PI, spin + PI + 4.8, 28, Color("#8fdcf4"), 3.0)
        for i in range(6):
            var angle := spin + float(i) / 6.0 * TAU
            var talisman_pos: Vector2 = effect.pos + Vector2(cos(angle), sin(angle)) * (42.0 + progress * 48.0)
            draw_rect(Rect2(talisman_pos - Vector2(6, 9), Vector2(12, 18)), Color("#e3b95f"), true)
            draw_line(talisman_pos + Vector2(-3, -4), talisman_pos + Vector2(3, 4), Color("#8d4f43"), 2.0)
    elif effect.type == "hit":
        draw_arc(effect.pos, 18.0 + progress * 26.0, 0, TAU, 18, Color("#fff0af"), 3.0)
    elif effect.type == "dodge":
        draw_arc(effect.pos, 20.0 + progress * 34.0, 0, TAU, 20, Color("#b8d398"), 4.0)
    elif effect.type == "pickup":
        draw_arc(effect.pos, 18.0 + progress * 36.0, 0, TAU, 20, Color("#a6f1c4"), 3.0)

func draw_ellipse(center: Vector2, radius: Vector2, color: Color) -> void:
    draw_set_transform(center, 0.0, radius)
    draw_circle(Vector2.ZERO, 1.0, color)
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
