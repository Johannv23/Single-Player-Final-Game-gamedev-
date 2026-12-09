// Limb game - by Johann Varghese, Owen and team

// ---------------------------------------------------------------------------------------------
// JUICE - screen shake, hit-stop, slow-mo, particles, damage numbers, afterimages, rings, flashes.
// All state lives in global.juice. obj_juice (created by obj_game) ticks and draws it.
// Every function is safe to call when the system isn't up yet (it just does nothing).
//
//   juice_shake(0..1)                         camera trauma (0.1 small, 0.5 big)
//   juice_hitstop(frames)                     freeze the game briefly (keep it 1-5)
//   juice_slow(frames)                        half-speed slow motion
//   juice_flash(col, alpha)                   full-screen flash
//   juice_burst(x, y, col, n, dir, spread, spd_min, spd_max, life, size)   sparks
//   juice_dust(x, y, n)                       grey puffs
//   juice_number(x, y, value, col, big)       floating damage number
//   juice_ring(x, y, r0, r1, life, col, width) expanding ring
//   juice_ghost(spr, idx, x, y, xs, ys, ang, col, life, shrink, add)  afterimage
//   juice_hit(enemy, dmg, col, dir) / juice_enemy_death(enemy, col, dir) / juice_equip_fx(limb)
// ---------------------------------------------------------------------------------------------
#macro JUICE_MAX_PARTS 600
#macro JUICE_MAX_SHAKE 5
#macro JUICE_TRAUMA_CAP 0.5      // shake never builds past this, however many hits land
#macro JUICE_HITSTOP_GAP 10     // min frames between freezes, so chain hits don't stutter
#macro JUICE_BIG_HIT 12

function juice_init() {
    global.juice = {
        parts: [],      // sparks / dust / bubbles
        nums: [],       // floating damage numbers
        rings: [],      // expanding rings
        ghosts: [],     // afterimages
        trauma: 0,
        shake_x: 0,
        shake_y: 0,
        hitstop: 0,
        hitstop_cd: 0,
        slow_t: 0,
        slow_skip: false,
        flash_a: 0,
        flash_col: c_white,
    };
}

function juice_ready() {
    return variable_global_exists("juice");
}

// ---------------- camera / time ----------------

function juice_shake(_amt) {
    if (!juice_ready()) return;
    var j = global.juice;
    j.trauma = min(JUICE_TRAUMA_CAP, j.trauma + _amt * (1 - j.trauma / JUICE_TRAUMA_CAP)); // diminishing returns
}

function juice_hitstop(_frames) {
    if (!juice_ready()) return;
    var j = global.juice;
    if (j.hitstop_cd > 0) return;   // just froze - don't chain freezes
    j.hitstop = clamp(_frames, 0, 4);
    j.hitstop_cd = j.hitstop + JUICE_HITSTOP_GAP;
}

function juice_slow(_frames) {
    if (!juice_ready()) return;
    global.juice.slow_t = max(global.juice.slow_t, _frames);
}

function juice_flash(_col, _alpha) {
    if (!juice_ready()) return;
    var j = global.juice;
    if (_alpha >= j.flash_a) { j.flash_a = _alpha; j.flash_col = _col; }
}

// ---------------- spawners ----------------

function juice_part(_x, _y, _hsp, _vsp, _col, _life, _size, _fric = 0.9, _grav = 0, _add = true) {
    if (!juice_ready()) return;
    var j = global.juice;
    if (array_length(j.parts) >= JUICE_MAX_PARTS) return;
    array_push(j.parts, { x: _x, y: _y, hsp: _hsp, vsp: _vsp, col: _col, life: _life, max: _life,
                          size: _size, fric: _fric, grav: _grav, add: _add });
}

// _dir = -1 -> all directions
function juice_burst(_x, _y, _col, _n, _dir = -1, _spread = 180, _spd_min = 1, _spd_max = 3.5, _life = 18, _size = 2) {
    if (!juice_ready()) return;
    for (var i = 0; i < _n; i++) {
        var d = (_dir < 0) ? random(360) : _dir + random_range(-_spread, _spread);
        var s = random_range(_spd_min, _spd_max);
        juice_part(_x, _y, lengthdir_x(s, d), lengthdir_y(s, d), _col,
                   _life * random_range(0.6, 1.2), _size * random_range(0.7, 1.3), 0.88, 0, true);
    }
}

function juice_dust(_x, _y, _n, _spread = 8) {
    if (!juice_ready()) return;
    for (var i = 0; i < _n; i++) {
        var d = random(360);
        var s = random_range(0.3, 1.6);
        juice_part(_x + random_range(-_spread, _spread), _y + random_range(-_spread * 0.4, _spread * 0.4),
                   lengthdir_x(s, d), lengthdir_y(s, d) - 0.3, make_color_rgb(190, 180, 165),
                   random_range(16, 28), random_range(2, 4), 0.9, 0, false);
    }
}

// little ejected shell casing
function juice_shell(_x, _y, _dir) {
    if (!juice_ready()) return;
    var d = _dir + 90 * choose(-1, 1) + random_range(-25, 25);
    var s = random_range(1.2, 2.4);
    juice_part(_x, _y, lengthdir_x(s, d), lengthdir_y(s, d) - 1.2, make_color_rgb(235, 200, 90),
               26, 1.6, 0.93, 0.12, false);
}

function juice_number(_x, _y, _value, _col = c_white, _big = false) {
    if (!juice_ready()) return;
    var j = global.juice;
    array_push(j.nums, { x: _x + random_range(-5, 5), y: _y - 6, vy: -1.1, text: string(_value), col: _col,
                         life: 38, max: 38, sc: _big ? 1.35 : 0.9 });
}

function juice_ring(_x, _y, _r0, _r1, _life, _col = c_white, _width = 2) {
    if (!juice_ready()) return;
    array_push(global.juice.rings, { x: _x, y: _y, r0: _r0, r1: _r1, life: _life, max: _life, col: _col, w: _width });
}

function juice_ghost(_spr, _idx, _x, _y, _xs, _ys, _ang, _col, _life, _shrink = false, _add = false) {
    if (!juice_ready()) return;
    var j = global.juice;
    if (array_length(j.ghosts) > 160) return;
    array_push(j.ghosts, { spr: _spr, idx: _idx, x: _x, y: _y, xs: _xs, ys: _ys, ang: _ang, col: _col,
                           life: _life, max: _life, shrink: _shrink, add: _add });
}

// ---------------- composed effects ----------------

// call from obj_enemy.take_damage
function juice_hit(_e, _dmg, _col, _dir) {
    if (!juice_ready()) return;
    var big = (_dmg >= JUICE_BIG_HIT);
    juice_number(_e.x, _e.bbox_top, round(_dmg), (_col == c_white) ? make_color_rgb(255, 235, 150) : _col, big);
    var d = (_dir < 0) ? -1 : _dir;
    juice_burst(_e.x, _e.y, _col, big ? 10 : 6, d, 70, 1.2, big ? 4.5 : 3.2, 16, 2);
    juice_burst(_e.x, _e.y, c_white, 3, d, 70, 1.5, 3.5, 10, 1.5);
    juice_dust(_e.x, _e.y + 2, big ? 5 : 3, 6);
    // squash: flatten along the hit, pop back in Step
    if (variable_instance_exists(_e, "sq_x")) {
        _e.sq_x = big ? 1.45 : 1.28;
        _e.sq_y = big ? 0.65 : 0.78;
    }
    if (variable_instance_exists(_e, "hit_off_x") && d >= 0) {
        var kb = big ? 5 : 3;
        _e.hit_off_x = lengthdir_x(kb, d);
        _e.hit_off_y = lengthdir_y(kb, d);
    }
    var hit_spr = _e.sprite_index;
    if (hit_spr != -1 && sprite_exists(hit_spr)) {
        var ec = variable_instance_exists(_e, "col") ? merge_color(_e.col, _col, 0.35) : _col;
        juice_ghost(hit_spr, _e.image_index, _e.x, _e.y, _e.image_xscale * 1.06, _e.image_yscale * 0.9,
            0, merge_color(ec, c_white, 0.5), big ? 8 : 5, false, true);
    }
    if (big) juice_shake(0.07);
}

function juice_enemy_death(_e, _col, _dir) {
    if (!juice_ready()) return;
    var c = variable_instance_exists(_e, "col") ? _e.col : _col;
    juice_burst(_e.x, _e.y, c, 22, -1, 180, 1.5, 5.5, 26, 3);
    juice_burst(_e.x, _e.y, _col, 12, _dir, 90, 2, 6, 22, 2);
    juice_burst(_e.x, _e.y, c_white, 8, -1, 180, 1, 4, 14, 2);
    juice_ring(_e.x, _e.y, 4, 34, 14, c_white, 3);
    juice_dust(_e.x, _e.y + 4, 10, 12);
    var death_spr = _e.sprite_index;
    if (death_spr == -1 || !sprite_exists(death_spr)) death_spr = spr_enemy_box;
    juice_ghost(death_spr, _e.image_index, _e.x, _e.y, _e.image_xscale * 1.2, _e.image_yscale * 1.2, random(40) - 20, c, 14, true, false);
    juice_ghost(death_spr, _e.image_index, _e.x, _e.y, _e.image_xscale * 1.35, _e.image_yscale * 1.35, random(40) - 20, c_white, 10, true, true);
    juice_shake(0.2);
    juice_hitstop(3);
    // last enemy of the wave -> slow-mo finisher
    if (instance_number(obj_enemy) <= 1) {
        juice_slow(44);
        juice_flash(c_white, 0.35);
        juice_shake(0.15);
    }
}

// a limb was just equipped
function juice_equip_fx(_limb) {
    if (!juice_ready() || !instance_exists(_limb)) return;
    // inventory equip: skip fullscreen flash/shake (juice_step pauses there and flash would stick)
    if (variable_global_exists("limb_inventory_paused") && global.limb_inventory_paused) return;
    var cx = _limb.x, cy = _limb.y;
    juice_burst(cx, cy, make_color_rgb(255, 240, 160), 16, -1, 180, 1, 4, 22, 2.5);
    juice_ring(cx, cy, 4, 30, 16, make_color_rgb(255, 240, 160), 2);
    // glow pop: the new limb flashes bigger than it is, then settles
    var s = _limb.arm_scale;
    var side_s = limb_draw_xscale(_limb.side, 1, s);
    juice_ghost(_limb.sprite_index, 0, cx, cy, side_s * 1.6, s * 1.6, 0, c_white, 14, false, true);
    juice_flash(c_white, 0.12);
    juice_shake(0.08);
}

// ---------------- tick ----------------

function juice_step() {
    if (!juice_ready()) return;
    var j = global.juice;
    // fade screen flash even while inventory is open
    j.flash_a = max(0, j.flash_a - 0.035);

    if (variable_global_exists("limb_inventory_paused") && global.limb_inventory_paused) return;

    if (j.hitstop_cd > 0) j.hitstop_cd -= 1;

    // hit-stop freezes everything (including the effects themselves)
    if (j.hitstop > 0) { j.hitstop -= 1; return; }

    // slow-mo = every other frame frozen (game_paused() reads slow_skip)
    if (j.slow_t > 0) { j.slow_t -= 1; j.slow_skip = !j.slow_skip; }
    else j.slow_skip = false;
    if (j.slow_skip) return;

    // camera shake
    j.trauma = max(0, j.trauma - 0.045);
    var sh = j.trauma * j.trauma * JUICE_MAX_SHAKE;
    j.shake_x = round(random_range(-sh, sh));
    j.shake_y = round(random_range(-sh, sh));

    // particles
    for (var i = array_length(j.parts) - 1; i >= 0; i--) {
        var p = j.parts[i];
        p.x += p.hsp; p.y += p.vsp;
        p.hsp *= p.fric; p.vsp *= p.fric;
        p.vsp += p.grav;
        p.life -= 1;
        if (p.life <= 0) array_delete(j.parts, i, 1);
    }
    for (var i = array_length(j.nums) - 1; i >= 0; i--) {
        var n = j.nums[i];
        n.y += n.vy; n.vy *= 0.94;
        n.life -= 1;
        if (n.life <= 0) array_delete(j.nums, i, 1);
    }
    for (var i = array_length(j.rings) - 1; i >= 0; i--) {
        j.rings[i].life -= 1;
        if (j.rings[i].life <= 0) array_delete(j.rings, i, 1);
    }
    for (var i = array_length(j.ghosts) - 1; i >= 0; i--) {
        j.ghosts[i].life -= 1;
        if (j.ghosts[i].life <= 0) array_delete(j.ghosts, i, 1);
    }
}

// ---------------- draw (world space) ----------------

function juice_draw() {
    if (!juice_ready()) return;
    var j = global.juice;

    // afterimages
    for (var i = 0; i < array_length(j.ghosts); i++) {
        var g = j.ghosts[i];
        var k = g.life / g.max;
        var s = g.shrink ? k : 1;
        if (g.add) gpu_set_blendmode(bm_add);
        draw_sprite_ext(g.spr, g.idx, g.x, g.y, g.xs * s, g.ys * s, g.ang, g.col, k * 0.7);
        if (g.add) gpu_set_blendmode(bm_normal);
    }

    // rings
    for (var i = 0; i < array_length(j.rings); i++) {
        var r = j.rings[i];
        var k = 1 - r.life / r.max;
        var rad = lerp(r.r0, r.r1, 1 - (1 - k) * (1 - k));
        draw_set_color(r.col);
        draw_set_alpha(1 - k);
        for (var w = 0; w < r.w; w++) draw_circle(r.x, r.y, rad + w, true);
    }

    // particles (glowing ones additive, dust normal)
    for (var pass = 0; pass < 2; pass++) {
        var add = (pass == 1);
        if (add) gpu_set_blendmode(bm_add);
        for (var i = 0; i < array_length(j.parts); i++) {
            var p = j.parts[i];
            if (p.add != add) continue;
            var k = p.life / p.max;
            var sz = max(1, p.size * (add ? k : (0.6 + 0.6 * (1 - k))));
            draw_set_color(p.col);
            draw_set_alpha(add ? min(1, k * 1.6) : k * 0.6);
            draw_rectangle(p.x - sz * 0.5, p.y - sz * 0.5, p.x + sz * 0.5, p.y + sz * 0.5, false);
        }
        if (add) gpu_set_blendmode(bm_normal);
    }

    // damage numbers
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    for (var i = 0; i < array_length(j.nums); i++) {
        var n = j.nums[i];
        var k = n.life / n.max;
        var pop = (k > 0.85) ? lerp(1.5, 1, (1 - k) / 0.15) : 1; // quick pop-in
        var sc = n.sc * pop * (0.7 + 0.3 * min(1, k * 3));
        draw_set_alpha(min(1, k * 2));
        draw_set_color(c_black);
        draw_text_transformed(n.x + 1, n.y + 1, n.text, sc, sc, 0);
        draw_text_transformed(n.x - 1, n.y + 1, n.text, sc, sc, 0);
        draw_set_color(n.col);
        draw_text_transformed(n.x, n.y, n.text, sc, sc, 0);
    }
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_alpha(1);
    draw_set_color(c_white);
}

// ---------------- draw (GUI space) ----------------

function juice_draw_gui() {
    if (!juice_ready()) return;
    if (variable_global_exists("limb_inventory_paused") && global.limb_inventory_paused) return;
    var j = global.juice;
    if (j.flash_a <= 0.01) return;
    draw_set_alpha(j.flash_a);
    draw_set_color(j.flash_col);
    draw_rectangle(0, 0, display_get_gui_width(), display_get_gui_height(), false);
    draw_set_alpha(1);
    draw_set_color(c_white);
}
