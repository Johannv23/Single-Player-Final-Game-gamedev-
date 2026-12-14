// Limb game - by Johann Varghese, Owen and Ben

#macro GAME_UI_TEXT_SCALE 1.32
#macro GAME_FPS game_get_speed(gamespeed_fps)   // replaces the deprecated room_speed
// every 15s survived spawn rate bumps (obj_game.difficulty_sec tracks time)
#macro SPAWN_CHANCE_GRUNT (1 / 3)
#macro SPAWN_CHANCE_ELEMENT (1 / 6)
// element spawn rolls: fire shows up more than water; grunts dominate endless spawns
#macro SPAWN_ELEMENT_FIRE_CHANCE (2 / 3)
#macro SPAWN_CHANCE_FIRE ((SPAWN_CHANCE_ELEMENT) * (SPAWN_ELEMENT_FIRE_CHANCE) * 0.85)
#macro SPAWN_CHANCE_WATER ((SPAWN_CHANCE_ELEMENT) * (1 - SPAWN_ELEMENT_FIRE_CHANCE) * 0.75)
#macro SPAWN_RATE_TIER_SEC 15
#macro SPAWN_RATE_STEP 1.12
#macro ENEMY_HP_SCALE 0.5
#macro ENEMY_SPAWN_COUNT 2   // each spawn slot places this many enemies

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

// Projectiles pass through cover / landmarks; still stop on real walls (and other obj_wall children).
function proj_meeting_stop_wall(_x, _y) {
    var list = ds_list_create();
    var n = collision_point_list(_x, _y, obj_wall, false, true, list, false);
    var stop = false;
    for (var i = 0; i < n; i++) {
        var w = list[| i];
        if (w.object_index != obj_block && w.object_index != obj_landmark) {
            stop = true;
            break;
        }
    }
    ds_list_destroy(list);
    return stop;
}

// Pixel-step wall collide; uses hsp, vsp, x_rem, y_rem on the instance.

function spawn_difficulty_mult() {
    if (!instance_exists(obj_game)) return 1;
    var tiers = floor(obj_game.difficulty_sec / SPAWN_RATE_TIER_SEC);
    return power(SPAWN_RATE_STEP, tiers);
}

function spawn_tick_frames() {
    return max(8, round(GAME_FPS / spawn_difficulty_mult()));
}

function spawn_chance_roll(base) {
    return random(1) < min(base * spawn_difficulty_mult(), 0.97);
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

// Knockback can park enemies inside obj_wall; nudge out (cardinals, then ring search like shield bubble).
function enemy_eject_from_walls(inst, max_r = 56) {
    if (!instance_exists(inst)) return;
    move_unstick_inst(inst, 28);
    with (inst) {
        if (!place_meeting(x, y, obj_wall)) return;
        var ox = x, oy = y;
        for (var r = 4; r <= max_r; r += 4) {
            for (var k = 0; k < 24; k++) {
                var a = k * 15;
                var tx = ox + lengthdir_x(r, a);
                var ty = oy + lengthdir_y(r, a);
                if (!place_meeting(tx, ty, obj_wall)) {
                    x = tx;
                    y = ty;
                    exit;
                }
            }
        }
    }
}


// Debug solids (B / F3); drawn from obj_juice.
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


// ---- waves (listed rooms use tables; others use obj_spawn endless) ----
function wave_make(grunts, fires, waters = 0, spawn_mul = undefined) {
    var m = is_undefined(spawn_mul) ? ENEMY_SPAWN_COUNT : spawn_mul;
    grunts *= m;
    fires *= m;
    waters *= m;
    var a = [];
    repeat (grunts) array_push(a, obj_enemy_grunt);
    repeat (fires) array_push(a, obj_enemy_fire);
    repeat (waters) array_push(a, obj_enemy_water);
    array_shuffle(a);
    return a;
}

// Room asset may be missing from .yyp — compare by name, not bare constant.
function waves_room_matches(rm, asset_name) {
    var idx = asset_get_index(asset_name);
    return (idx != -1 && rm == idx);
}

function waves_is_room6(rm) {
    return waves_room_matches(rm, "room_6");
}

function waves_for_room(rm) {
    // spawn_mul 1 = exact counts (no ENEMY_SPAWN_COUNT stack); intro ≤5, room_1 ≤8 total
    if (rm == room_intro) return [wave_make(5, 0, 0, 1)];
    if (rm == room_1) return [wave_make(4, 0, 0, 1), wave_make(3, 1, 0, 1)];
    if (rm == room_2) return [wave_make(3, 0), wave_make(3, 1)];
    if (rm == room_3) return [wave_make(4, 0), wave_make(4, 1), wave_make(4, 1, 1)];
    if (rm == room_4) return [
        wave_make(6, 2), wave_make(6, 3), wave_make(5, 3, 1), wave_make(5, 4, 2),
    ];
    if (rm == room_5) return [
        wave_make(8, 2), wave_make(7, 3), wave_make(7, 4, 2), wave_make(6, 5, 3),
    ];
    if (waves_is_room6(rm)) return [
        wave_make(9, 2), wave_make(8, 4), wave_make(8, 5, 2), wave_make(7, 6, 3),
    ];
    if (waves_room_matches(rm, "Room2")) return [
        wave_make(8, 2), wave_make(7, 3), wave_make(6, 4, 2), wave_make(5, 5, 2),
    ];
    return undefined;
}

function waves_hp_mult(rm) {
    if (rm == room_2) return 1.15;
    if (rm == room_3) return 1.25;
    if (rm == room_4) return 1.35;
    if (rm == room_5) return 1.5;
    if (waves_is_room6(rm)) return 1.65;
    if (waves_room_matches(rm, "Room2")) return 1.75;
    return 1;
}

function waves_max_alive(rm) {
    if (rm == room_2) return 6;
    if (rm == room_3) return 7;
    if (rm == room_4) return 11;
    if (rm == room_5) return 13;
    if (waves_is_room6(rm)) return 14;
    if (waves_room_matches(rm, "Room2")) return 12;
    return 6;
}

// Frames between spawns inside a wave (lower = faster).
function waves_intra_gap(rm) {
    if (rm == room_4) return 14;
    if (rm == room_5) return 10;
    if (waves_is_room6(rm)) return 8;
    if (waves_room_matches(rm, "Room2")) return 8;
    if (rm == room_3) return 24;
    return 32;
}

// Calm between waves at room start / after a wave clears.
function waves_inter_delay(rm) {
    if (rm == room_4 || rm == room_5) return 75;
    if (waves_is_room6(rm) || waves_room_matches(rm, "Room2")) return 55;
    return 100;
}

// How far the player must be before an obj_spawn can be used (waves pick random free points).
function waves_spawn_player_dist(rm) {
    if (rm == room_4 || rm == room_5) return 130;
    if (waves_is_room6(rm) || waves_room_matches(rm, "Room2")) return 90;
    return 180;
}

// Water enemies: wave tables only from room_3; block endless spawns in intro / room_1 / room_2.
function campaign_water_unlocked() {
    return (room == room_3 || room == room_4 || room == room_5
        || waves_room_matches(room, "Room2") || waves_is_room6(room));
}

// Returns an instance id at a spawn point (.x / .y), or undefined. Prefers obj_spawn; eye ring is fallback only.
function wave_spawn_point(obj) {
    var px = instance_exists(obj_player) ? obj_player.x : 0;
    var py = instance_exists(obj_player) ? obj_player.y : 0;
    var pend = instance_exists(obj_game) ? obj_game.pending : [];
    var min_dist = waves_spawn_player_dist(room);

    var pick = wave_spawn_point_from_markers(obj, px, py, pend, min_dist);
    if (pick != noone) return pick;
    if (min_dist > 0)
        pick = wave_spawn_point_from_markers(obj, px, py, pend, 0);
    if (pick != noone) return pick;

    if (instance_exists(obj_eye)) {
        var e = instance_find(obj_eye, 0);
        repeat (24) {
            var a = random(360), r = random_range(70, 105);
            var sx = e.x + lengthdir_x(r, a), sy = e.y - 20 + lengthdir_y(r, a) * 0.7;
            if (collision_circle(sx, sy, 14, obj_wall, false, true) == noone) return { x: sx, y: sy };
        }
    }
    return undefined;
}

function wave_spawn_point_from_markers(obj, px, py, pend, min_dist) {
    if (instance_number(obj_spawn) <= 0) return noone;
    var cands = [], side = [];
    with (obj_spawn) {
        if (min_dist > 0 && point_distance(x, y, px, py) < min_dist) continue;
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
    if (array_length(cands) == 0) return noone;
    return cands[irandom(array_length(cands) - 1)];
}

function game_is_final_room(_rm = room) {
    return room_next(_rm) == -1;
}

function game_room_cleared(game) {
    game.cleared = true;
    if (game_is_final_room()) game.victory = true;
    with (obj_door) open_door();
    limb_room_complete(game);
}

function player_death_restart() {
    limb_progress_reset();
    global.limb_saved = undefined;
    room_goto(room_intro);
}

function victory_replay_final_room() {
    if (!game_is_final_room()) return;
    global.limb_preserve_progress = true;
    if (instance_exists(obj_player)) limb_progress_save(obj_player);
    room_restart();
}

function victory_draw_gui() {
    if (!instance_exists(obj_game) || !obj_game.victory) exit;
    var gw = display_get_gui_width();
    var gh = display_get_gui_height();
    var cx = gw / 2;
    var cy = gh * 0.4;
    draw_set_alpha(0.55);
    draw_set_color(c_black);
    draw_rectangle(0, 0, gw, gh, false);
    draw_set_alpha(1);
    game_set_font();
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(c_black);
    draw_text_transformed(cx + 2, cy + 2, "VICTORY", 1.4, 1.4, 0);
    draw_set_color(c_yellow);
    draw_text_transformed(cx, cy, "VICTORY", 1.4, 1.4, 0);
    var y_space = cy + 56;
    var y_tab = cy + 108;
    draw_set_color(c_black);
    draw_text_transformed(cx + 2, y_space + 2, "SPACE - NEW RUN", 0.95, 0.95, 0);
    draw_set_color(c_ltgray);
    draw_text_transformed(cx, y_space, "SPACE - NEW RUN", 0.95, 0.95, 0);
    draw_set_color(c_black);
    draw_text_transformed(cx + 2, y_tab + 2, "TAB - PLAY THIS ROOM AGAIN", 0.95, 0.95, 0);
    draw_set_color(c_white);
    draw_text_transformed(cx, y_tab, "TAB - PLAY THIS ROOM AGAIN", 0.95, 0.95, 0);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}

function player_death_draw_gui() {
    if (!instance_exists(obj_player) || !obj_player.dead) exit;
	if (!global.death_sound) {
		audio_play_sound(snd_youdied, 0, false);
		global.death_sound = true;
	}
    var gw = display_get_gui_width();
    var gh = display_get_gui_height();
    var cx = gw / 2;
    var cy = gh * 0.44;
    draw_set_alpha(0.55);
    draw_set_color(c_black);
    draw_rectangle(0, 0, gw, gh, false);
    draw_set_alpha(1);
    game_set_font();
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(c_black);
    draw_text_transformed(cx + 2, cy + 2, "YOU DIED", 1.35, 1.35, 0);
    draw_set_color(c_white);
    draw_text_transformed(cx, cy, "YOU DIED", 1.35, 1.35, 0);
    draw_set_color(c_black);
    draw_text_transformed(cx + 2, cy + 50 + 2, "PRESS SPACE TO START OVER", 1.05, 1.05, 0);
    draw_set_color(c_ltgray);
    draw_text_transformed(cx, cy + 50, "PRESS SPACE TO START OVER", 1.05, 1.05, 0);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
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
    array_push(lines, "TAB TO EQUIP");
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
