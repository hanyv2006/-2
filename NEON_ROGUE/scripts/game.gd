extends Node2D

const PLAYER_SPEED := 310.0
const BULLET_SPEED := 680.0
const ENEMY_SPEED := 105.0
const ARENA := Vector2(960, 540)

var player := Vector2(480, 270)
var aim := Vector2.RIGHT
var hp := 5
var score := 0
var elapsed := 0.0
var fire_timer := 0.0
var spawn_timer := 0.5
var invuln := 0.0
var enemies: Array[Dictionary] = []
var bullets: Array[Dictionary] = []
var touch_target := Vector2.ZERO
var has_touch_target := false
var dead := false
var font: Font

func _ready() -> void:
    font = ThemeDB.fallback_font
    touch_target = player
    for i in range(5):
        _spawn_enemy()

func _process(delta: float) -> void:
    if dead:
        queue_redraw()
        return
    elapsed += delta
    invuln = maxf(0.0, invuln - delta)
    fire_timer -= delta
    spawn_timer -= delta
    var move := Vector2.ZERO
    if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): move.x -= 1
    if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): move.x += 1
    if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): move.y -= 1
    if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): move.y += 1
    if move.length() > 0.1:
        player += move.normalized() * PLAYER_SPEED * delta
    elif has_touch_target:
        var diff := touch_target - player
        if diff.length() > 9:
            player += diff.normalized() * PLAYER_SPEED * delta
    player.x = clampf(player.x, 22, ARENA.x - 22)
    player.y = clampf(player.y, 64, ARENA.y - 22)

    if spawn_timer <= 0:
        _spawn_enemy()
        spawn_timer = maxf(0.32, 1.15 - elapsed * 0.006)
    if fire_timer <= 0 and not enemies.is_empty():
        var target: Vector2 = enemies[0].pos
        var best := player.distance_squared_to(target)
        for e in enemies:
            var d: float = player.distance_squared_to(e.pos)
            if d < best:
                best = d
                target = e.pos
        aim = (target - player).normalized()
        bullets.append({"pos": player + aim * 20, "vel": aim * BULLET_SPEED, "life": 1.25})
        fire_timer = 0.22

    for b in bullets:
        b.pos += b.vel * delta
        b.life -= delta
    bullets = bullets.filter(func(b): return b.life > 0 and b.pos.x > -20 and b.pos.x < 980 and b.pos.y > 40 and b.pos.y < 560)

    for e in enemies:
        var direction: Vector2 = (player - e.pos).normalized()
        e.pos += direction * (ENEMY_SPEED + minf(90, elapsed * 0.7)) * delta
        e.flash = maxf(0.0, e.flash - delta)
        if e.pos.distance_to(player) < 25 and invuln <= 0:
            hp -= 1
            invuln = 0.8
            if hp <= 0:
                dead = true
    for bi in range(bullets.size() - 1, -1, -1):
        var hit := false
        for ei in range(enemies.size() - 1, -1, -1):
            if bullets[bi].pos.distance_to(enemies[ei].pos) < 19:
                enemies[ei].hp -= 1
                enemies[ei].flash = 0.1
                hit = true
                if enemies[ei].hp <= 0:
                    enemies.remove_at(ei)
                    score += 10
                break
        if hit:
            bullets.remove_at(bi)
    queue_redraw()

func _spawn_enemy() -> void:
    var side := randi() % 4
    var p := Vector2.ZERO
    match side:
        0: p = Vector2(randf_range(0, ARENA.x), 62)
        1: p = Vector2(ARENA.x, randf_range(65, ARENA.y))
        2: p = Vector2(randf_range(0, ARENA.x), ARENA.y)
        _: p = Vector2(0, randf_range(65, ARENA.y))
    enemies.append({"pos": p, "hp": 1 + int(elapsed > 75), "flash": 0.0})

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        has_touch_target = event.pressed
        if event.pressed:
            touch_target = event.position
    elif event is InputEventScreenDrag:
        has_touch_target = true
        touch_target = event.position
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        has_touch_target = event.pressed
        if event.pressed:
            touch_target = event.position
    elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
        touch_target = event.position
        has_touch_target = true
    elif event is InputEventKey and event.pressed and event.keycode == KEY_R and dead:
        get_tree().reload_current_scene()

func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO, ARENA), Color("#050817"))
    for x in range(0, 961, 40):
        draw_line(Vector2(x, 48), Vector2(x, 540), Color(0.08, 0.32, 0.42, 0.22), 1)
    for y in range(48, 541, 40):
        draw_line(Vector2(0, y), Vector2(960, y), Color(0.08, 0.32, 0.42, 0.22), 1)
    draw_rect(Rect2(0, 0, 960, 48), Color("#0b1029"))
    draw_string(font, Vector2(22, 31), "NEON ROGUE", HORIZONTAL_ALIGNMENT_LEFT, -1, 23, Color("#55f7ff"))
    draw_string(font, Vector2(300, 30), "SCORE  %06d" % score, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("#f8f7ff"))
    draw_string(font, Vector2(760, 30), "HP  " + "♥".repeat(maxi(0, hp)), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#ff4e91"))
    for b in bullets:
        draw_circle(b.pos, 5, Color("#fff27a"))
        draw_circle(b.pos, 10, Color(1, 0.85, 0.3, 0.18))
    for e in enemies:
        var c := Color("#ff3c8e") if e.flash <= 0 else Color.WHITE
        draw_circle(e.pos, 16, Color(c, 0.16))
        draw_circle(e.pos, 10, c)
        draw_circle(e.pos, 4, Color("#160c28"))
    if invuln <= 0 or int(Time.get_ticks_msec() / 90) % 2 == 0:
        draw_circle(player, 21, Color(0.1, 0.95, 1, 0.18))
        draw_circle(player, 13, Color("#52f6ff"))
        draw_circle(player + aim * 9, 5, Color.WHITE)
    draw_string(font, Vector2(20, 520), "MOVE: WASD / ARROWS / TOUCH   •   AUTO FIRE", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.5, 0.75, 0.88))
    if dead:
        draw_rect(Rect2(0, 48, 960, 492), Color(0.01, 0.01, 0.04, 0.82))
        draw_string(font, Vector2(350, 245), "SYSTEM FAILURE", HORIZONTAL_ALIGNMENT_LEFT, -1, 36, Color("#ff4e91"))
        draw_string(font, Vector2(385, 290), "SCORE  %06d" % score, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color.WHITE)
        draw_string(font, Vector2(355, 335), "TAP RESTART / PRESS R", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("#55f7ff"))
