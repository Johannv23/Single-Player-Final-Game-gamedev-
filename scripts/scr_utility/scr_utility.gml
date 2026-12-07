// Limb game - by Johann Varghese, Owen and team

#macro GAME_UI_TEXT_SCALE 1.32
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
function approach(start, end, amount) {
    if (start < end) return min(start + amount, end);
    return max(start - amount, end);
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
    return max(8, round(room_speed / spawn_difficulty_mult()));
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
