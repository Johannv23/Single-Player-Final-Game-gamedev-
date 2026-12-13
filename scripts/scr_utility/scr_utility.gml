// Limb game - by Johann Varghese, Owen and team

#macro GAME_UI_TEXT_SCALE 1.32
#macro GAME_FPS game_get_speed(gamespeed_fps)   // replaces the deprecated room_speed
// every 15s survived spawn rate bumps (obj_game.difficulty_sec tracks time)
#macro SPAWN_CHANCE_GRUNT (1 / 4)
#macro SPAWN_CHANCE_ELEMENT (1 / 5)
// element spawn rolls: fire shows up more than water
#macro SPAWN_ELEMENT_FIRE_CHANCE (2 / 3)
#macro SPAWN_CHANCE_FIRE ((SPAWN_CHANCE_ELEMENT) * (SPAWN_ELEMENT_FIRE_CHANCE) * 2)
#macro SPAWN_CHANCE_WATER ((SPAWN_CHANCE_ELEMENT) * (1 - SPAWN_ELEMENT_FIRE_CHANCE))
#macro SPAWN_RATE_TIER_SEC 15
#macro SPAWN_RATE_STEP 1.1

function game_set_font() {
    draw_set_font(font_square);
}

// move a value toward a target by a fixed amount, without overshooting
function approach(start, target, amount) {
    if (start < target) return min(start + amount, target);
    return max(start - amount, target);
}

// ---- debug hitboxes (press B in game to toggle) ----
global.show_hitboxes = false;   // script globals run once at game start, before any Create event

function draw_hitbox(col) {
    if (!global.show_hitboxes) return;
    draw_set_color(col);
    draw_set_alpha(0.25);
    draw_rectangle(bbox_left, bbox_top, bbox_right, bbox_bottom, false);
    draw_set_alpha(1);
    draw_rectangle(bbox_left, bbox_top, bbox_right, bbox_bottom, true);
    draw_set_color(c_white);
}

// Sub-pixel movement + pixel-step collision against obj_wall (the professor's move_collide).
// Needs hsp, vsp, x_rem, y_rem set in Create. The fractional part of the speed is carried to
// the next frame, so 1.5 px/frame moves 1, 2, 1, 2... and the instance always sits on whole pixels.

function spawn_difficulty_mult() {
    if (!instance_exists(obj_game)) return 1;
    var tiers = floor(obj_game.difficulty_sec / SPAWN_RATE_TIER_SEC);
    return power(SPAWN_RATE_STEP, tiers);
}

function spawn_tick_frames() {
    return max(8, round(GAME_FPS / spawn_difficulty_mult()));
}

function spawn_chance_roll(base) {
    return random(1) < min(base * spawn_difficulty_mult(), 0.92);
}

function move_collide() {
    var tx = hsp + x_rem, ty = vsp + y_rem;
    var mx = floor(abs(tx)) * sign(tx), my = floor(abs(ty)) * sign(ty);
    x_rem = tx - mx;
    y_rem = ty - my;
    repeat (abs(mx)) {
        if (place_meeting(x + sign(mx), y, obj_wall)) { hsp = 0; x_rem = 0; break; }
        x += sign(mx);
    }
    repeat (abs(my)) {
        if (place_meeting(x, y + sign(my), obj_wall)) { vsp = 0; y_rem = 0; break; }
        y += sign(my);
    }
}

// shove an instance X then Y (like move_collide) - hook/spring use this
function move_displace_inst(inst, dx, dy) {
    with (inst) {
        var mx = round(dx);
        var my = round(dy);
        repeat (abs(mx)) {
            if (place_meeting(x + sign(mx), y, obj_wall)) break;
            x += sign(mx);
        }
        repeat (abs(my)) {
            if (place_meeting(x, y + sign(my), obj_wall)) break;
            y += sign(my);
        }
    }
}

// stuck inside a wall after hook? wiggle outward, then clear velocity carry
function move_unstick_inst(inst, max_steps = 20) {
    with (inst) {
        if (!place_meeting(x, y, obj_wall)) return;
        for (var i = 0; i < max_steps; i++) {
            if (!place_meeting(x, y, obj_wall)) break;
            var moved = false;
            if (!place_meeting(x, y - 1, obj_wall)) { y -= 1; moved = true; }
            else if (!place_meeting(x, y + 1, obj_wall)) { y += 1; moved = true; }
            else if (!place_meeting(x - 1, y, obj_wall)) { x -= 1; moved = true; }
            else if (!place_meeting(x + 1, y, obj_wall)) { x += 1; moved = true; }
            if (!moved) break;
        }
        hsp = 0;
        vsp = 0;
        x_rem = 0;
        y_rem = 0;
    }
}


// ---- debug: draw every solid (walls are invisible, so their own Draw events never run) ----
// Called from obj_juice's Draw event. Toggle with B (or F3). Colors: wall = gray, cover = aqua,
// landmark = purple, door = yellow (red once open), spawn = red ring.
function debug_draw_solids() {
    if (!global.show_hitboxes) exit;
    draw_set_alpha(0.3);
    with (obj_wall) {
        if (visible && object_index != obj_prop) continue;   // those draw their own hitbox
        var col = c_gray;
        if (object_index == obj_prop) col = c_orange;
        else if (object_index == obj_block) col = c_aqua;
        else if (object_index == obj_landmark) col = c_purple;
        else if (object_index == obj_door) col = c_yellow;
        draw_set_color(col);
        draw_rectangle(bbox_left, bbox_top, bbox_right, bbox_bottom, false);
        draw_set_alpha(1);
        draw_rectangle(bbox_left, bbox_top, bbox_right, bbox_bottom, true);
        draw_set_alpha(0.3);
    }
    draw_set_alpha(1);
    draw_set_color(c_red);
    with (obj_spawn) draw_circle(x, y, 14, true);
    draw_set_color(c_white);
}


// ---- waves ----
// Rooms listed here run fixed waves (next wave starts once the last enemy dies, door opens after the final one).
// Rooms not listed keep the old endless random spawns. Default limbs (punch = 10 dmg): grunt 18 hp, fire 60 hp.
function wave_make(grunts, fires, waters = 0) {
    var a = [];
    repeat (grunts) array_push(a, obj_enemy_grunt);
    repeat (fires) array_push(a, obj_enemy_fire);
    repeat (waters) array_push(a, obj_enemy_water);
    array_shuffle(a);
    return a;
}

// Difficulty curve. You gain 1 arm + 1 leg per cleared room, so each room gets more (and tougher) enemies:
//   room 1: default limbs only            -> small waves, base hp
//   room 2: +1 arm +1 leg                 -> bigger waves, 1.25x hp, 6 alive at once
//   room 3: +2 arms +2 legs               -> bigger again, 1.5x hp, 7 alive at once, first water enemies
function waves_for_room(rm) {
    if (rm == rm_room_0) return [wave_make(3, 0), wave_make(4, 0), wave_make(3, 1)];
    if (rm == rm_room_1) return [wave_make(5, 0), wave_make(6, 1), wave_make(5, 2), wave_make(6, 3)];
    if (rm == rm_room_2) return [wave_make(6, 1), wave_make(6, 3), wave_make(5, 3, 1), wave_make(8, 4, 1)];
    return undefined;
}

function waves_hp_mult(rm) {
    if (rm == rm_room_1) return 1.25;
    if (rm == rm_room_2) return 1.5;
    return 1;
}

function waves_max_alive(rm) {
    if (rm == rm_room_1) return 6;
    if (rm == rm_room_2) return 7;
    return 5;
}

// returns something with .x / .y, or undefined if nothing is free. If the room has an eye, everything spawns around it.
function wave_spawn_point(obj) {
    if (instance_exists(obj_eye)) {
        var e = instance_find(obj_eye, 0);
        repeat (24) {
            var a = random(360), r = random_range(70, 105);
            var sx = e.x + lengthdir_x(r, a), sy = e.y - 20 + lengthdir_y(r, a) * 0.7;
            if (collision_circle(sx, sy, 14, obj_wall, false, true) == noone) return { x: sx, y: sy };
        }
        return undefined;
    }
    var cands = [], side = [];
    var px = instance_exists(obj_player) ? obj_player.x : 0;
    var py = instance_exists(obj_player) ? obj_player.y : 0;
    var pend = obj_game.pending;
    with (obj_spawn) {
        if (point_distance(x, y, px, py) < 180) continue;
        var taken = false;
        for (var i = 0; i < array_length(pend); i++) {
            if (point_distance(pend[i].x, pend[i].y, x, y) < 4) taken = true;
        }
        if (taken) continue;
        array_push(cands, id);
        if (obj == obj_enemy_fire && x < room_width / 2) array_push(side, id);
        if (obj == obj_enemy_water && x >= room_width / 2) array_push(side, id);
    }
    if (array_length(side) > 0) cands = side;
    if (array_length(cands) == 0) return undefined;
    return cands[irandom(array_length(cands) - 1)];
}

function wave_draw_gui() {
    if (!instance_exists(obj_game)) exit;
    wave_draw_reward();
    if (!obj_game.wave_mode) exit;
    var g = obj_game;
    var msg = "GET READY";
    if (g.cleared) msg = "AREA CLEAR - GO THROUGH THE DOOR";
    else if (g.wave_i >= 0) {
        var left = instance_number(obj_enemy) + array_length(g.wave_queue) + array_length(g.pending);
        msg = "WAVE " + string(g.wave_i + 1) + " / " + string(g.wave_total) + "   -   " + string(left) + " LEFT";
    }
    var cx = display_get_gui_width() / 2;
    game_set_font();
    draw_set_halign(fa_center);
    draw_set_valign(fa_top);
    draw_set_color(c_black);
    draw_text_transformed(cx + 2, 26, msg, 1.2, 1.2, 0);
    draw_set_color(g.cleared ? c_yellow : c_white);
    draw_text_transformed(cx, 24, msg, 1.2, 1.2, 0);
    draw_set_color(c_white);
    draw_set_halign(fa_left);
}


// "NEW LIMBS" banner after a room is cleared
function wave_draw_reward() {
    var g = obj_game;
    if (g.reward_t <= 0 || !variable_global_exists("limb_new") || array_length(global.limb_new) == 0) exit;
    var cx = display_get_gui_width() / 2;
    var cy = display_get_gui_height() * 0.22;
    var a = min(1, g.reward_t / 60);
    game_set_font();
    draw_set_halign(fa_center);
    draw_set_valign(fa_top);
    draw_set_alpha(a);
    var lines = ["NEW LIMBS UNLOCKED"];
    for (var i = 0; i < array_length(global.limb_new); i++) array_push(lines, limb_ui_limb_display_name(global.limb_new[i]));
    array_push(lines, "SHIFT TO EQUIP");
    for (var i = 0; i < array_length(lines); i++) {
        var col = (i == 0) ? c_yellow : ((i == array_length(lines) - 1) ? c_ltgray : c_white);
        draw_set_color(c_black);
        draw_text_transformed(cx + 2, cy + i * 34 + 2, lines[i], 1.3, 1.3, 0);
        draw_set_color(col);
        draw_text_transformed(cx, cy + i * 34, lines[i], 1.3, 1.3, 0);
    }
    draw_set_alpha(1);
    draw_set_color(c_white);
    draw_set_halign(fa_left);
}
