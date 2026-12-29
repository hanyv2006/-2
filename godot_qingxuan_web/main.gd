extends Node2D

const WORLD_SIZE := Vector2(10000.0, 7000.0)
const TILE := 32.0
const PLAYER_SPEED := 300.0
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
var qi := 72.0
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
var ui_layer: CanvasLayer
var status_label: Label
var quest_label: Label
var toast_label: Label
var resource_label: Label
var hotbar_box: HBoxContainer
var inventory_panel: PanelContainer
var map_panel: PanelContainer
var move_buttons := {}

func _ready() -> void:
    RenderingServer.set_default_clear_color(Color("#081014"))
    var camera := Camera2D.new()
    camera.position = player_pos
    camera.position_smoothing_enabled = true
    camera.position_smoothing_speed = 7.0
    camera.limit_left = 0
    camera.limit_top = 0
    camera.limit_right = int(WORLD_SIZE.x)
    camera.limit_bottom = int(WORLD_SIZE.y)
    add_child(camera)
    _build_ui()
    queue_redraw()
    _toast("云栖镇的雾还未散尽。先去灵泉收集灵石。")

func _process(delta: float) -> void:
    player_anim_time += delta
    var input_vec := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    if input_vec == Vector2.ZERO:
        input_vec = move_touch
    if input_vec.length() > 1.0:
        input_vec = input_vec.normalized()
    if input_vec.length() > 0.08:
        player_velocity = player_velocity.lerp(input_vec * PLAYER_SPEED, min(1.0, delta * 10.0))
        facing = _direction_from_vector(input_vec)
    else:
        player_velocity = player_velocity.lerp(Vector2.ZERO, min(1.0, delta * 12.0))
    player_pos += player_velocity * delta
    player_pos.x = clamp(player_pos.x, 90.0, WORLD_SIZE.x - 90.0)
    player_pos.y = clamp(player_pos.y, 90.0, WORLD_SIZE.y - 90.0)
    var camera := get_viewport().get_camera_2d()
    if camera:
        camera.position = player_pos
    _collect_nearby()
    qi = min(100.0, qi + delta * 0.8)
    if status_label:
        status_label.text = "♥ 气血 %d    ✦ 灵力 %d    ✧ 灵息 %d/100" % [ceil(hp), ceil(qi), cultivation]
        resource_label.text = "✦ 灵石 %d    ◆ 赤焰狐 %d/3" % [stones, defeated]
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
        elif event.keycode >= KEY_1 and event.keycode <= KEY_9:
            _use_hotbar(event.keycode - KEY_1)

func _direction_from_vector(v: Vector2) -> String:
    var angle := atan2(v.y, v.x)
    var index := int(round(angle / (PI / 4.0) + 2.0)) % 8
    return DIRECTIONS[index]

func _collect_nearby() -> void:
    for resource in resources:
        if resource.collected:
            continue
        if player_pos.distance_to(resource.pos) < 58.0:
            resource.collected = true
            inventory[resource.kind] = int(inventory.get(resource.kind, 0)) + 1
            if resource.kind == "灵石":
                stones += 1
                qi = min(100.0, qi + 6.0)
                cultivation = min(100, cultivation + 8)
            else:
                cultivation = min(100, cultivation + 3)
            _toast("拾取 %s，已收入背包。" % resource.kind)
            effects.append({"type": "pickup", "pos": resource.pos, "time": 0.8})

func _attack() -> void:
    if qi < 8.0:
        _toast("灵力不足")
        return
    qi -= 8.0
    var dir: Vector2 = DIR_VECTORS[facing]
    effects.append({"type": "slash", "pos": player_pos + dir * 38.0, "dir": dir, "time": 0.34})
    for enemy in enemies:
        if enemy.alive and enemy.pos.distance_to(player_pos + dir * 42.0) < 105.0:
            enemy.hp -= 1
            effects.append({"type": "hit", "pos": enemy.pos, "time": 0.45})
            if enemy.hp <= 0:
                enemy.alive = false
                defeated += 1
                cultivation = min(100, cultivation + 12)
                _toast("赤焰狐化作火星，灵息 +12。")

func _skill() -> void:
    if qi < 18.0:
        _toast("灵力不足，无法施放青云诀")
        return
    qi -= 18.0
    var dir: Vector2 = DIR_VECTORS[facing]
    effects.append({"type": "skill", "pos": player_pos + dir * 72.0, "dir": dir, "time": 0.75})
    for enemy in enemies:
        if enemy.alive and enemy.pos.distance_to(player_pos + dir * 72.0) < 180.0:
            enemy.hp -= 2
            if enemy.hp <= 0:
                enemy.alive = false
                defeated += 1
                cultivation = min(100, cultivation + 12)
    _toast("青云诀·落星")

func _dodge() -> void:
    var dir: Vector2 = DIR_VECTORS[facing]
    player_pos += dir * 150.0
    player_pos.x = clamp(player_pos.x, 90.0, WORLD_SIZE.x - 90.0)
    player_pos.y = clamp(player_pos.y, 90.0, WORLD_SIZE.y - 90.0)
    effects.append({"type": "dodge", "pos": player_pos - dir * 90.0, "time": 0.35})

func _interact() -> void:
    if player_pos.distance_to(Vector2(1590, 300)) < 160.0:
        cultivation = min(100, cultivation + 20)
        qi = min(100.0, qi + 26.0)
        _toast("青云石回应了你的神识，灵息 +20。")
    else:
        _toast("这里没有值得停留的气息。")

func _use_hotbar(index: int) -> void:
    selected_slot = clamp(index, 0, 8)
    var item: String = hotbar[selected_slot]
    if item == "回气丹" and inventory[item] > 0:
        inventory[item] -= 1
        qi = min(100.0, qi + 18.0)
        _toast("回气丹化开，灵力 +18。")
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
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var ui_theme := Theme.new()
    var cjk_font := load("res://assets/fonts/NotoSansCJKsc-Regular.ttf") as Font
    if cjk_font:
        ui_theme.default_font = cjk_font
    root.theme = ui_theme
    ui_layer.add_child(root)
    status_label = _label(root, "♥ 气血 100    ✦ 灵力 72    ✧ 灵息 0/100", Vector2(320, 18), Vector2(360, 42), 16)
    status_label.add_theme_color_override("font_color", Color("#f3e4bf"))
    quest_label = _label(root, "⚑ 当前引导\n寻找青云石 · 前往灵泉收集灵石", Vector2(18, 84), Vector2(260, 72), 14)
    quest_label.add_theme_color_override("font_color", Color("#f2d89c"))
    resource_label = _label(root, "✦ 灵石 0    ◆ 赤焰狐 0/3", Vector2(1060, 190), Vector2(200, 38), 12)
    resource_label.add_theme_color_override("font_color", Color("#b9f0cc"))
    var map_button := _button(root, "⌖\n地图", Vector2(1160, 18), Vector2(84, 58), Callable(self, "_toggle_world_map"))
    var bag_button := _button(root, "▣\n背包", Vector2(1060, 18), Vector2(84, 58), Callable(self, "_toggle_bag"))
    var skill_button := _button(root, "✹\n技能", Vector2(1130, 610), Vector2(74, 74), Callable(self, "_skill"))
    var dodge_button := _button(root, "➤\n闪身", Vector2(1044, 548), Vector2(68, 68), Callable(self, "_dodge"))
    var attack_button := _button(root, "◈\n攻击", Vector2(1190, 610), Vector2(74, 74), Callable(self, "_attack"))
    var action_button := _button(root, "✦\n交互", Vector2(960, 610), Vector2(74, 74), Callable(self, "_interact"))
    _build_move_pad(root)
    hotbar_box = HBoxContainer.new()
    hotbar_box.position = Vector2(380, 645)
    hotbar_box.add_theme_constant_override("separation", 4)
    root.add_child(hotbar_box)
    _refresh_hotbar()
    toast_label = _label(root, "", Vector2(18, 640), Vector2(330, 46), 12)
    toast_label.add_theme_color_override("font_color", Color("#f2e4bd"))
    inventory_panel = _make_panel(root, "▣ 背包 · 点击物品后再点击快捷栏", Vector2(340, 150), Vector2(600, 400))
    map_panel = _make_panel(root, "⌖ 云栖镇全域图 · 10000 × 7000", Vector2(250, 100), Vector2(780, 520))
    inventory_panel.visible = false
    map_panel.visible = false

func _label(parent: Control, text: String, pos: Vector2, size: Vector2, font_size: int) -> Label:
    var label := Label.new()
    label.text = text
    label.position = pos
    label.size = size
    label.add_theme_font_size_override("font_size", font_size)
    parent.add_child(label)
    return label

func _button(parent: Control, text: String, pos: Vector2, size: Vector2, callback: Callable) -> Button:
    var button := Button.new()
    button.text = text
    button.position = pos
    button.size = size
    button.add_theme_font_size_override("font_size", 15)
    button.add_theme_color_override("font_color", Color("#f5dfad"))
    button.pressed.connect(callback)
    parent.add_child(button)
    return button

func _build_move_pad(parent: Control) -> void:
    var center := Vector2(104, 610)
    # Update movement on press rather than release. The old pressed callback
    # raced button_up on touch devices and made the pad appear unresponsive.
    var up := _button(parent, "▲", center + Vector2(0, -58), Vector2(52, 46), func(): pass)
    var down := _button(parent, "▼", center + Vector2(0, 12), Vector2(52, 46), func(): pass)
    var left := _button(parent, "◀", center + Vector2(-58, -23), Vector2(52, 46), func(): pass)
    var right := _button(parent, "▶", center + Vector2(58, -23), Vector2(52, 46), func(): pass)
    up.button_down.connect(func(): move_touch = Vector2(0, -1))
    down.button_down.connect(func(): move_touch = Vector2(0, 1))
    left.button_down.connect(func(): move_touch = Vector2(-1, 0))
    right.button_down.connect(func(): move_touch = Vector2(1, 0))
    for button in [up, down, left, right]:
        button.button_up.connect(func(): move_touch = Vector2.ZERO)
        button.mouse_exited.connect(func(): move_touch = Vector2.ZERO)

func _refresh_hotbar() -> void:
    if not hotbar_box:
        return
    for child in hotbar_box.get_children():
        child.queue_free()
    for i in range(9):
        var name: String = hotbar[i]
        var icon := _item_icon(name)
        var button := Button.new()
        button.text = "%d\n%s\n%s" % [i + 1, icon, name]
        button.custom_minimum_size = Vector2(70, 66)
        button.add_theme_font_size_override("font_size", 11)
        # Bind the slot value at connect time so every hotbar button keeps its own index.
        button.pressed.connect(_use_hotbar.bind(i))
        hotbar_box.add_child(button)

func _item_icon(name: String) -> String:
    var icons := {"灵泉": "✦", "剑诀": "◈", "回气丹": "❈", "灵草": "☘", "符箓": "◇", "夜明珠": "☽", "灵石": "◆", "玄铁矿": "⬢", "灵木": "♣", "青莲": "❋", "空位": "♢"}
    return icons.get(name, "◇")

func _make_panel(parent: Control, title: String, pos: Vector2, size: Vector2) -> PanelContainer:
    var panel := PanelContainer.new()
    panel.position = pos
    panel.size = size
    var box := VBoxContainer.new()
    var title_label := Label.new()
    title_label.text = title + "   ×"
    title_label.add_theme_font_size_override("font_size", 16)
    title_label.mouse_filter = Control.MOUSE_FILTER_PASS
    box.add_child(title_label)
    var body := Label.new()
    body.text = "资源会自动拾取并加入背包。\n点击快捷栏可以使用物品。\n\n灵泉 ✦   灵石 ◆   玄铁矿 ⬢\n灵木 ♣   青莲 ❋   符箓 ◇"
    body.add_theme_font_size_override("font_size", 14)
    box.add_child(body)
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
        toast_label.text = "✦ " + text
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
    var colors := [Color("#345f4a"), Color("#2d5946"), Color("#3a684e"), Color("#416f51")]
    for y in range(tile_top, tile_bottom + int(TILE), int(TILE)):
        for x in range(tile_left, tile_right + int(TILE), int(TILE)):
            var n := int((x * 374761393 + y * 668265263) % 100)
            draw_rect(Rect2(x, y, TILE + 1.0, TILE + 1.0), colors[n % colors.size()])
            if n % 23 == 0:
                draw_rect(Rect2(x + 8, y + 14, 8, 3), Color("#c6a56e66"))
    draw_rect(Rect2(0, 470, WORLD_SIZE.x, 230), Color("#255d69"))
    draw_rect(Rect2(0, 3080, WORLD_SIZE.x, 190), Color("#214f5d"))
    _draw_road(Rect2(0, 980, WORLD_SIZE.x, 160))
    _draw_road(Rect2(1490, 0, 160, 1200))
    _draw_road(Rect2(0, 3820, WORLD_SIZE.x, 150))
    _draw_road(Rect2(4920, 0, 150, WORLD_SIZE.y))
    _draw_road(Rect2(7200, 1200, 150, 3500))
    var buildings := [[430,820,310,190], [1090,760,280,170], [1740,760,300,180], [2210,820,330,210], [2320,1450,350,200], [780,1430,300,170], [340,1240,280,170], [2730,1240,300,180], [1120,1540,260,160], [1780,1510,280,170], [3620,1320,280,170], [4200,2080,320,190], [6100,820,300,180], [7460,1540,340,200], [8000,3600,320,190], [6500,4340,360,210], [3600,4680,300,180], [1700,5200,330,200]]
    for building in buildings:
        _draw_building(Vector2(building[0], building[1]), Vector2(building[2], building[3]))
    for i in range(180):
        var tx := float(150 + (i * 617) % int(WORLD_SIZE.x - 300))
        var ty := float(180 + (i * 379) % int(WORLD_SIZE.y - 360))
        if (ty > 430 and ty < 730) or (ty > 3040 and ty < 3300) or (ty > 3750 and ty < 4020):
            continue
        _draw_tree(Vector2(tx, ty), i % 3)
    for resource in resources:
        if not resource.collected:
            _draw_resource(resource.pos, resource.kind)
    for enemy in enemies:
        if enemy.alive:
            _draw_enemy(enemy.pos)
    _draw_player()
    for effect in effects:
        _draw_effect(effect)

func _draw_road(rect: Rect2) -> void:
    draw_rect(rect, Color("#856e58cc"))
    var vertical := rect.size.y > rect.size.x
    if vertical:
        for y in range(int(rect.position.y) + 8, int(rect.end.y), 24):
            draw_rect(Rect2(rect.position.x + 8, y, rect.size.x - 16, 15), Color("#b09a77aa"))
    else:
        for x in range(int(rect.position.x) + 8, int(rect.end.x), 40):
            draw_rect(Rect2(x, rect.position.y + 8, 32, rect.size.y - 16), Color("#b09a77aa"))

func _draw_building(pos: Vector2, size: Vector2) -> void:
    draw_ellipse(pos + Vector2(size.x / 2, size.y + 18), Vector2(size.x / 2 + 22, 22), Color("#15282877"))
    draw_rect(Rect2(pos + Vector2(0, 12), size), Color("#dbc084"))
    draw_line(pos + Vector2(-36, 22), pos + Vector2(size.x / 2, -75), Color("#7d4a39"), 80.0)
    draw_line(pos + Vector2(size.x / 2, -75), pos + Vector2(size.x + 36, 22), Color("#7d4a39"), 80.0)
    draw_line(pos + Vector2(-22, 40), pos + Vector2(size.x / 2, -16), Color("#563b35"), 18.0)
    draw_line(pos + Vector2(size.x / 2, -16), pos + Vector2(size.x + 22, 40), Color("#563b35"), 18.0)
    draw_rect(Rect2(pos + Vector2(size.x / 2 - 24, size.y - 50), Vector2(48, 50)), Color("#30272a"))
    draw_rect(Rect2(pos + Vector2(48, 70), Vector2(44, 42)), Color("#efd579bb"))
    draw_rect(Rect2(pos + Vector2(size.x - 92, 70), Vector2(44, 42)), Color("#efd579bb"))

func _draw_tree(pos: Vector2, variant: int) -> void:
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

func _draw_player() -> void:
    var bob: float = sin(player_anim_time * 9.0) * (2.0 if player_velocity.length() > 20.0 else .6)
    draw_ellipse(player_pos + Vector2(0, 28), Vector2(22, 7), Color("#101d2099"))
    draw_rect(Rect2(player_pos + Vector2(-18, 2 + bob), Vector2(36, 30)), Color("#6e8e86"))
    draw_rect(Rect2(player_pos + Vector2(-14, 6 + bob), Vector2(28, 22)), Color("#a9d1bc"))
    draw_rect(Rect2(player_pos + Vector2(-14, -18 + bob), Vector2(28, 22)), Color("#724c67"))
    draw_rect(Rect2(player_pos + Vector2(-8, -25 + bob), Vector2(22, 10)), Color("#43334d"))
    if facing in ["n", "ne", "nw"]:
        draw_rect(Rect2(player_pos + Vector2(-15, -16 + bob), Vector2(30, 10)), Color("#43334d"))
    else:
        draw_rect(Rect2(player_pos + Vector2(-10, -7 + bob), Vector2(5, 5)), Color("#f2c18a"))
        draw_rect(Rect2(player_pos + Vector2(6, -7 + bob), Vector2(5, 5)), Color("#f2c18a"))
    var dir: Vector2 = DIR_VECTORS[facing]
    draw_line(player_pos + Vector2(16, 0), player_pos + Vector2(16, 0) + dir * 28, Color("#d9bc74"), 4)
    draw_line(player_pos + Vector2(18, 0), player_pos + Vector2(18, 0) + dir * 28, Color("#9ae0ba"), 2)

func _draw_effect(effect: Dictionary) -> void:
    var progress: float = 1.0 - float(effect.time) / (0.75 if effect.type == "skill" else 0.45)
    if effect.type == "slash":
        var dir: Vector2 = effect.dir
        draw_arc(effect.pos, 54.0 + progress * 22.0, dir.angle() - 1.12, dir.angle() + 1.12, 24, Color("#f4d88a"), 7.0)
        draw_arc(effect.pos, 72.0, dir.angle() - 1.0, dir.angle() + 1.0, 24, Color("#b0f0c8"), 2.0)
    elif effect.type == "skill":
        draw_circle(effect.pos, 34.0 + progress * 80.0, Color(0.5, 0.9, 1.0, 0.15 * (1.0 - progress)))
        draw_arc(effect.pos, 38.0 + progress * 76.0, 0, TAU, 32, Color("#c8f6ff"), 5.0)
        draw_arc(effect.pos, 58.0 + progress * 84.0, 0, TAU, 32, Color("#ffe9a8"), 2.0)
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
