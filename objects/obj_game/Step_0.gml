// Limb game - by Johann Varghese, Owen and team

if (game_paused()) exit;

// ---- first frame: pathfinding grid (16px cells, blocked wherever a wall, cover or door is) ----
if (first_frame) {
    first_frame = false;
    grid = mp_grid_create(0, 0, ceil(room_width / 16), ceil(room_height / 16), 16, 16);
    mp_grid_add_instances(grid, obj_wall, false);
}

difficulty_tick += 1;
if (difficulty_tick >= GAME_FPS) {
    difficulty_tick = 0;
    difficulty_sec += 1;
}

// ---- debug keys ----
if (keyboard_check_pressed(ord("R"))) room_restart();
if (keyboard_check_pressed(ord("N"))) {
    limb_room_complete(self);          // skipping still hands out the reward so later rooms are testable
    limb_progress_save(obj_player);
    if (room_next(room) != -1) room_goto_next(); else room_restart();
}   // debug: skip to the next level
if (keyboard_check_pressed(ord("B")) || keyboard_check_pressed(vk_f3)) global.show_hitboxes = !global.show_hitboxes;
if (keyboard_check_pressed(ord("L"))) with (obj_lighting) enabled = !enabled;
if (keyboard_check_pressed(ord("K"))) with (obj_enemy) take_damage(999);     // test: kill everything to open the door

if (reward_t > 0) reward_t -= 1;
wizard_splash_fx_step();
goop_rings_step();

// ---- spawn warnings count down, then the enemy appears ----
for (var i = array_length(pending) - 1; i >= 0; i--) {
    var p = pending[i];
    p.t -= 1;
    if (p.t <= 0 && instance_number(obj_enemy) >= max_alive) p.t = 1;   // full: wait for a free slot
    if (p.t <= 0) {
        var _e = instance_create_layer(p.x, p.y, "Instances", p.obj);
        _e.max_hp = max(1, round(_e.max_hp * ENEMY_HP_SCALE));
        if (wave_mode && hp_mult != 1) _e.max_hp = max(1, round(_e.max_hp * hp_mult));
        _e.hp = _e.max_hp;
        array_delete(pending, i, 1);
    }
}

// ---- waves: spawn the current wave a few at a time, then the next one, then open the door ----
if (wave_mode && !cleared) {
    if (array_length(wave_queue) > 0) {
        wave_gap -= 1;
        if (wave_gap <= 0 && instance_number(obj_enemy) + array_length(pending) < max_alive) {
            var _o = wave_queue[array_length(wave_queue) - 1];
            var _sp = wave_spawn_point(_o);
            if (_sp != undefined) {
                array_pop(wave_queue);
                with (obj_eye) pulse = 1;
                array_push(pending, { x: _sp.x, y: _sp.y, obj: _o, t: warn_frames });
                wave_gap = intra_gap;
            }
        }
    } else if (array_length(pending) == 0 && instance_number(obj_enemy) == 0) {
        wave_delay -= 1;
        if (wave_delay <= 0) {
            wave_i += 1;
            if (wave_i >= wave_total) {
                cleared = true;
				audio_play_sound(snd_level_pass, 0, false);
                with (obj_door) open_door();
                limb_room_complete(self);
            } else {
                wave_queue = variable_clone(waves[wave_i]);
                wave_delay = inter_delay;
                wave_gap = intra_gap;
            }
        }
    }
}

// ---- (no waves) brief lull with no enemies -> doors open ----
if (!wave_mode && !cleared && array_length(pending) == 0 && instance_number(obj_enemy) == 0) {
    cleared = true;
    with (obj_door) open_door();
}
