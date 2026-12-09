//FOR PROTOTYPE - subject to change
//(remove / replace, inventory, etc.)
//limbs_on = has all four limbs, no visuals for player yet
function limbs_init(p) {
    p.limbs_on = false;
    p.base_max_speed = p.max_speed;

    p.tentacle_cd = 0;
	p.tentacle_active = 0;
	p.tentacle_aim = 0;
	p.tentacle_swing_max = 20;//how fast tentacle swings
	p.tentacle_draw = 0;

    p.wizard_cd = 0;
    p.spring_timer = 0;
    p.spring_dir = 0;
    p.hedgehog_mult = 1.35;

    // filled each Step for Draw (sync with hit)
    p.tentacle_draw = 0;
}

function limbs_prototype_grant(p) {
    p.limbs_on = true;
    p.max_speed = p.base_max_speed * p.hedgehog_mult;
    // if you use GUI icons:
    p.limb_arm_l = true;
    p.limb_arm_r = true;
    p.limb_leg_l = true;
    p.limb_leg_r = true;
}

<<<<<<< Updated upstream
//mouse aim in room space
function limbs_aim_dir(p){
	return point_direction(p.x,p.y,mouse_x,mouse_y);
=======
function limbs_aim_dir(p) {
    return point_direction(p.x, p.y, mouse_x, mouse_y);
}

function limbs_gun_anim_start(limb) {
    if (!instance_exists(limb)) return;
    limb.gun_anim_timer = GUN_ANIM_FRAMES;
}

function limbs_gun_arm_slot(limb) {
    if (!instance_exists(limb) || limb.kind != "arm" || !instance_exists(limb.owner)) return "";
    return (limb.side < 0) ? "arm_l" : "arm_r";
}

function limbs_gun_anim_step(limb) {
    var slot = limbs_gun_arm_slot(limb);
    if (slot == "" || !limb_slot_has(limb.owner, slot, "spr_arm_gun")) return;
    limb.image_speed = 0; // manual frames only when shooting
    if (limb.gun_anim_timer > 0) {
        var n = max(1, sprite_get_number(limb.sprite_index));
        var t = 1 - (limb.gun_anim_timer / GUN_ANIM_FRAMES);
        limb.image_index = clamp(floor(t * n), 0, n - 1);
        limb.gun_anim_timer -= 1;
        if (limb.gun_anim_timer <= 0) limb.image_index = 0;
    } else {
        limb.image_index = 0;
    }
}

function limbs_gun_fire_shot(p, gun) {
	audio_play_sound(snd_arm_gun_use_bullet, 0, false);
    limb_ranged_spawn_projectile(p, gun, obj_proj_gun, GUN_BULLET_SPEED, GUN_BULLET_DMG);
    limbs_gun_fire_juice(gun);
    limbs_gun_anim_start(gun);
    limb_play("spr_arm_gun", "use");
    gun.gun_ammo -= 1;
    gun.gun_fire_cd = GUN_FIRE_INTERVAL;
    if (gun.gun_ammo <= 0) gun.gun_reload_cd = GUN_RELOAD_CD_FRAMES;
}

// each gun arm has its own mag + reload (stacks if you wear two)
function limbs_gun_step(p) {
    var slots = ["arm_l", "arm_r"];
    for (var i = 0; i < array_length(slots); i++) {
        var slot = slots[i];
        if (!limb_slot_has(p, slot, "spr_arm_gun")) continue;
        var gun = variable_instance_get(p, slot);
        if (!instance_exists(gun)) continue;
        if (gun.gun_ammo <= 0 && gun.gun_reload_cd <= 0) gun.gun_ammo = GUN_MAG_SIZE;

        if (gun.gun_fire_cd > 0) gun.gun_fire_cd -= 1;
        if (gun.gun_reload_cd > 0) {
            gun.gun_reload_cd -= 1;
            if (gun.gun_reload_cd <= 0) gun.gun_ammo = GUN_MAG_SIZE;
        }
        if (gun.gun_reload_cd > 0 || gun.gun_ammo <= 0 || gun.gun_fire_cd > 0) continue;
        if (limb_slot_has(p, slot, "spr_arm_metal")) continue;
        if (limb_slot_has(p, slot, "spr_arm_shield") && gun.shield_active) continue;
        if (!limb_arm_slot_key_held(slot)) continue;
        limbs_gun_fire_shot(p, gun);
    }
}

function limbs_metal_hit_map_ensure(limb) {
    if (!variable_instance_exists(limb, "metal_hit_map") || !ds_exists(limb.metal_hit_map, ds_type_map)) {
        limb.metal_hit_map = ds_map_create();
    }
}

function limbs_metal_shock_cds_tick(limb) {
    if (!variable_instance_exists(limb, "metal_hit_map") || !ds_exists(limb.metal_hit_map, ds_type_map)) return;
    var keys = ds_map_keys_to_array(limb.metal_hit_map);
    for (var i = 0; i < array_length(keys); i++) {
        var k = keys[i];
        if (!instance_exists(k)) {
            ds_map_delete(limb.metal_hit_map, k);
            continue;
        }
        var v = limb.metal_hit_map[? k] - 1;
        if (v <= 0) ds_map_delete(limb.metal_hit_map, k);
        else limb.metal_hit_map[? k] = v;
    }
}

function limbs_metal_shock_damage_enemy(limb, enemy) {
    limbs_metal_hit_map_ensure(limb);
    if (ds_map_exists(limb.metal_hit_map, enemy)) return; // 1 hit per second per enemy max
    enemy.take_damage(METAL_SHOCK_DAMAGE, METAL_SHOCK_COL, -1, "spr_arm_metal");
    if (instance_exists(enemy)) {
        enemy.stun = 14;
        juice_burst(enemy.x, enemy.y, METAL_SHOCK_COL, 10, -1, 180, 1.5, 4, 12, 2);
        juice_ring(enemy.x, enemy.y, 3, 22, 8, METAL_SHOCK_COL, 1);
    }
    juice_shake(0.2);
    juice_hitstop(2);
    limb.metal_hit_map[? enemy] = METAL_SHOCK_HIT_INTERVAL;
}

function limbs_metal_shock_hits(p, limb, x1, y1, x2, y2) {
    if (!limb.metal_active) return;
    limbs_metal_shock_cds_tick(limb);
    if (irandom(1) == 0) juice_burst(x1, y1, METAL_SHOCK_COL, 2, -1, 180, 0.8, 2.5, 8, 2);
    var len = point_distance(x1, y1, x2, y2);
    var steps = max(1, ceil(len / 10)); // sample circles along the zap line
    var list = ds_list_create();
    for (var s = 0; s <= steps; s++) {
        var t = s / steps;
        var px = lerp(x1, x2, t);
        var py = lerp(y1, y2, t);
        collision_circle_list(px, py, METAL_SHOCK_HIT_RADIUS, obj_enemy, false, true, list, false);
    }
    for (var i = 0; i < ds_list_size(list); i++) {
        var e = list[| i];
        limbs_metal_shock_damage_enemy(limb, e);
    }
    ds_list_destroy(list);
}

function limbs_metal_shock_noise(i, frame, seed) {
    return sin(frame * 0.4 + i * 2 + seed) * 7;
}

function limbs_metal_shock_draw_zap(x1, y1, x2, y2, seed, frame) {
    var len = point_distance(x1, y1, x2, y2);
    if (len < 2) return;
    var dir = point_direction(x1, y1, x2, y2);
    var perp = dir + 90;
    var segs = max(4, floor(len / 18));
    var px = x1;
    var py = y1;

    draw_set_alpha(0.9);
    draw_set_color(METAL_SHOCK_COL);
    for (var i = 1; i <= segs; i++) {
        var t = i / segs;
        var tx = (i < segs) ? lerp(x1, x2, t) : x2;
        var ty = (i < segs) ? lerp(y1, y2, t) : y2;
        if (i < segs) {
            var j = limbs_metal_shock_noise(i, frame, seed);
            tx += lengthdir_x(j, perp);
            ty += lengthdir_y(j, perp);
        }
        draw_line_width(px, py, tx, ty, 3);
        px = tx;
        py = ty;
    }
    draw_set_alpha(1);
    draw_set_color(c_white);
}

function limbs_metal_shock_line_end(pose) {
    var max_len = 420;
    var ox = pose.muzzle_x;
    var oy = pose.muzzle_y;
    var aim = pose.aim;
    var mx = ox + lengthdir_x(max_len, aim);
    var my = oy + lengthdir_y(max_len, aim);
    var dist_mouse = point_distance(ox, oy, mouse_x, mouse_y);
    if (dist_mouse < max_len) {
        mx = mouse_x;
        my = mouse_y;
    }
    return { x: mx, y: my };
}

function limbs_player_shield_active(p) {
    return variable_instance_exists(p, "shield_bubble") && p.shield_bubble;
}

function limbs_shield_place_on_ring(p, e, r) {
    if (!instance_exists(e)) return;
    var dir = point_direction(p.x, p.y, e.x, e.y);
    if (point_distance(p.x, p.y, e.x, e.y) < 1) dir = random(360);
    var ex = p.x + lengthdir_x(r, dir);
    var ey = p.y + lengthdir_y(r, dir);
    if (!place_meeting(ex, ey, obj_wall)) {
        e.x = ex;
        e.y = ey;
    }
}

function limbs_shield_eject_inside(p, r) {
    var list = ds_list_create();
    var n = collision_circle_list(p.x, p.y, r, obj_enemy, false, true, list, false);
    for (var i = 0; i < n; i++) {
        var e = list[| i];
        if (point_distance(p.x, p.y, e.x, e.y) < r) {
            limbs_shield_place_on_ring(p, e, r + 4);
        }
    }
    ds_list_destroy(list);
}

function limbs_shield_push_enemies(p, r) {
    var list = ds_list_create();
    var reach = r + 14;
    var n = collision_circle_list(p.x, p.y, reach, obj_enemy, false, true, list, false);
    for (var i = 0; i < n; i++) {
        var e = list[| i];
        if (!instance_exists(e)) continue;
        var dist = point_distance(p.x, p.y, e.x, e.y);
        if (dist >= reach) continue;
        var dir = point_direction(p.x, p.y, e.x, e.y);
        if (dist < 1) dir = random(360);
        var kx = lengthdir_x(SHIELD_PUSH_FORCE, dir);
        var ky = lengthdir_y(SHIELD_PUSH_FORCE, dir);
        if (irandom(3) == 0) {   // ripple where the enemy hits the bubble
            var rx = p.x + lengthdir_x(r, dir), ry = p.y + lengthdir_y(r, dir);
            juice_ring(rx, ry, 2, 10, 8, c_white, 1);
            juice_burst(rx, ry, c_white, 2, dir, 40, 1, 2.5, 8, 2);
        }
        if (dist < r) {
            limbs_shield_place_on_ring(p, e, r + 6);
        }
        if (!place_meeting(e.x + kx, e.y, obj_wall)) e.x += kx;
        if (!place_meeting(e.x, e.y + ky, obj_wall)) e.y += ky;
    }
    ds_list_destroy(list);
}

// hold Q/E - bubble pushes enemies, 5s of block then 5s cooldown per arm
function limbs_shield_step(p) {
    p.shield_bubble = false;
    var slots = ["arm_l", "arm_r"];
    for (var i = 0; i < array_length(slots); i++) {
        var slot = slots[i];
        if (!limb_slot_has(p, slot, "spr_arm_shield")) continue;
        var arm = variable_instance_get(p, slot);
        if (!instance_exists(arm)) continue;

        if (arm.shield_cd > 0) {
            arm.shield_cd -= 1;
            arm.shield_active = false;
            arm.shield_hold = 0;
            arm.shield_use_total = 0;
            continue;
        }

        if (limb_arm_slot_key_held(slot)) {
            if (!arm.shield_active) {
                limb_play("spr_arm_shield", "use");
                arm.shield_active = true;
                arm.shield_hold = 0;
            }
            arm.shield_hold += 1;
            arm.shield_use_total += 1;
            p.shield_bubble = true;

            if (arm.shield_hold == 1) {
                limbs_shield_eject_inside(p, SHIELD_RADIUS); // first frame - kick anyone already inside
                juice_ring(p.x, p.y, 8, SHIELD_RADIUS + 6, 14, c_white, 2);
                juice_burst(p.x, p.y, c_white, 14, -1, 180, 1.5, 3.5, 14, 2);
                juice_shake(0.12);
            }
            limbs_shield_push_enemies(p, SHIELD_RADIUS);

            if (arm.shield_use_total >= SHIELD_MAX_USE) {
                juice_burst(p.x, p.y, c_white, 24, -1, 180, 2, 5, 20, 2.5);   // bubble pops
                juice_ring(p.x, p.y, SHIELD_RADIUS, SHIELD_RADIUS + 24, 12, c_white, 2);
                juice_flash(c_white, 0.15);
                juice_shake(0.25);
                arm.shield_active = false;
                arm.shield_hold = 0;
                arm.shield_use_total = 0;
                arm.shield_cd = SHIELD_COOLDOWN;
            }
        } else if (arm.shield_active) {
            arm.shield_active = false;
            arm.shield_hold = 0;
        }
    }

    if (p.shield_bubble) {
        p.invuln = max(p.invuln, 4);
    }
}

function limbs_shield_draw(p) {
    if (!limbs_player_shield_active(p)) return;
    draw_set_alpha(0.75);
    draw_set_color(SHIELD_RING_COL);
    draw_circle(p.x, p.y, SHIELD_RADIUS, true);
    draw_set_alpha(1);
    draw_set_color(c_white);
}

function limbs_metal_shock_step(p) {
    var slots = ["arm_l", "arm_r"];
    for (var i = 0; i < array_length(slots); i++) {
        var slot = slots[i];
        if (!limb_slot_has(p, slot, "spr_arm_metal")) continue;
        var arm = variable_instance_get(p, slot);
        if (!instance_exists(arm)) continue;

        if (arm.metal_cd > 0) {
            arm.metal_cd -= 1;
            arm.metal_active = false;
            limb_hold_stop(arm);
            arm.metal_hold = 0;
            continue;
        }

        if (limb_arm_slot_key_held(slot)) {
            if (!arm.metal_active) { limb_play("spr_arm_metal", "use"); limb_hold_start(arm, "spr_arm_metal"); juice_flash(METAL_SHOCK_COL, 0.15); juice_shake(0.15); }
            arm.metal_active = true;
            arm.metal_hold += 1;
            juice_shake(0.025);
            if (irandom(5) == 0) juice_flash(METAL_SHOCK_COL, 0.05);
            if (arm.metal_hold >= METAL_SHOCK_MAX_HOLD) { // held too long - force cooldown
                arm.metal_active = false;
                arm.metal_hold = 0;
                arm.metal_cd = METAL_SHOCK_COOLDOWN;
                limb_hold_stop(arm);
                continue;
            }
            arm.ranged_weapon_pose = limb_ranged_weapon_solve(arm.shoulder_x, arm.shoulder_y,
                arm.sprite_index, arm.arm_scale, arm.ranged_flip_y);
            arm.ranged_flip_y = arm.ranged_weapon_pose.flip_y;
            var pose = arm.ranged_weapon_pose;
            var shock_end = limbs_metal_shock_line_end(pose);
            limbs_metal_shock_hits(p, arm, pose.muzzle_x, pose.muzzle_y, shock_end.x, shock_end.y);
        } else {
            arm.metal_active = false;
            arm.metal_hold = 0;
            limb_hold_stop(arm);
        }
    }
}

function limbs_metal_shock_draw_all(p) {
    var slots = ["arm_l", "arm_r"];
    var frame = current_time * 0.001 * room_speed;
    for (var i = 0; i < array_length(slots); i++) {
        var slot = slots[i];
        if (!limb_slot_has(p, slot, "spr_arm_metal")) continue;
        var arm = variable_instance_get(p, slot);
        if (!instance_exists(arm) || !arm.metal_active) continue;
        if (is_undefined(arm.ranged_weapon_pose)) continue;
        var pose = arm.ranged_weapon_pose;
        var shock_end = limbs_metal_shock_line_end(pose);
        limbs_metal_shock_draw_zap(pose.muzzle_x, pose.muzzle_y, shock_end.x, shock_end.y, arm.metal_draw_seed, frame + i * 17);
        gpu_set_blendmode(bm_add);   // flickering glow at the muzzle
        draw_set_color(METAL_SHOCK_COL);
        draw_set_alpha(0.25 + random(0.25));
        draw_circle(pose.muzzle_x, pose.muzzle_y, 6 + random(4), false);
        draw_set_alpha(1);
        gpu_set_blendmode(bm_normal);
        draw_set_color(c_white);
    }
}

function wizard_proj_splash_vfx(x, y) {
    if (!instance_exists(obj_game)) return;
    array_push(obj_game.wizard_splash_fx, { x: x, y: y, t: WIZARD_SPLASH_RING_FRAMES });
}

function wizard_splash_fx_step() {
    if (!instance_exists(obj_game)) return;
    var fx = obj_game.wizard_splash_fx;
    for (var i = array_length(fx) - 1; i >= 0; i--) {
        fx[i].t -= 1;
        if (fx[i].t <= 0) array_delete(fx, i, 1);
    }
}

function wizard_splash_fx_draw() {
    if (!instance_exists(obj_game)) return;
    for (var i = 0; i < array_length(obj_game.wizard_splash_fx); i++) {
        var s = obj_game.wizard_splash_fx[i];
        var k = s.t / WIZARD_SPLASH_RING_FRAMES;
        draw_set_alpha(0.4 + 0.5 * k);
        draw_set_color(WIZARD_SPLASH_RING_COL);
        draw_circle(s.x, s.y, WIZARD_SPLASH_RADIUS, true);
    }
    draw_set_alpha(1);
    draw_set_color(c_white);
}

// green circle on the floor - ticks damage like AK bullets
function limbs_goop_ring_spawn(x, y) {
    limb_play("spr_leg_goop", "use");
    juice_burst(x, y, GOOP_RING_COL, 16, -1, 180, 1, 3.5, 20, 3);
    juice_ring(x, y, 4, GOOP_RING_RADIUS, 18, GOOP_RING_COL, 2);
    juice_shake(0.12);
    if (!instance_exists(obj_game)) return;
    array_push(obj_game.goop_rings, {
        x: x,
        y: y,
        life: GOOP_RING_LIFE_FRAMES,
        tick: GOOP_RING_TICK_FRAMES,
    });
}

function goop_rings_step() {
    if (!instance_exists(obj_game)) return;
    var rings = obj_game.goop_rings;
    var gcol = GOOP_RING_COL;
    for (var i = array_length(rings) - 1; i >= 0; i--) {
        var r = rings[i];
        r.life -= 1;
        if (r.life <= 0) {
            juice_burst(r.x, r.y, gcol, 10, -1, 180, 0.5, 2, 20, 2.5);
            array_delete(rings, i, 1);
            continue;
        }
        if (irandom(3) == 0) {   // bubbles rising out of the puddle
            var ba = random(360);
            var bd = sqrt(random(1)) * GOOP_RING_RADIUS;
            juice_part(r.x + lengthdir_x(bd, ba), r.y + lengthdir_y(bd, ba) * 0.8, random_range(-0.15, 0.15),
                random_range(-0.6, -0.25), gcol, random_range(22, 36), random_range(2, 3.5), 0.99, 0, true);
        }
        r.tick -= 1;
        var ticking = (r.tick <= 0);
        if (ticking) r.tick = GOOP_RING_TICK_FRAMES; // ~once per second while enemy stands in it
        var list = ds_list_create();
        collision_circle_list(r.x, r.y, GOOP_RING_RADIUS, obj_enemy, false, true, list, false);
        for (var j = 0; j < ds_list_size(list); j++) {
            var e = list[| j];
            if (!instance_exists(e)) continue;
            e.goop_t = 6;   // green tint while standing in it
            if (ticking) e.take_damage(GUN_BULLET_DMG, gcol, -1, "spr_leg_goop");
        }
        ds_list_destroy(list);
    }
}

function goop_rings_draw() {
    if (!instance_exists(obj_game)) return;
    for (var i = 0; i < array_length(obj_game.goop_rings); i++) {
        var r = obj_game.goop_rings[i];
        var fade = clamp(r.life / GOOP_RING_LIFE_FRAMES, 0, 1);
        draw_set_color(GOOP_RING_COL);
        draw_set_alpha(0.4 + 0.5 * fade);
        draw_circle(r.x, r.y, GOOP_RING_RADIUS, true);
    }
    draw_set_alpha(1);
    draw_set_color(c_white);
}

function wizard_proj_splash(x, y, damage) {
    wizard_proj_splash_vfx(x, y);
    var wcol = make_color_rgb(255, 90, 40);
    juice_burst(x, y, wcol, 28, -1, 180, 1.5, 5.5, 24, 3);
    juice_burst(x, y, make_color_rgb(255, 220, 120), 12, -1, 180, 1, 4, 16, 2);
    juice_ring(x, y, 6, WIZARD_SPLASH_RADIUS, 16, make_color_rgb(255, 120, 50), 3);
    juice_flash(make_color_rgb(255, 140, 60), 0.18);
    juice_shake(0.4);
    juice_hitstop(2);
    var hits = ds_list_create();
    var n = collision_circle_list(x, y, WIZARD_SPLASH_RADIUS, obj_enemy, false, true, hits, false);
    for (var i = 0; i < n; i++) {
        var e = hits[| i];
        if (!instance_exists(e)) continue;
        var dist = point_distance(x, y, e.x, e.y);
        var falloff = 1 - clamp(dist / WIZARD_SPLASH_RADIUS, 0, 1) * 0.55;
        e.take_damage(max(1, round(damage * falloff)), wcol, point_direction(x, y, e.x, e.y), "spr_arm_wizard_arm");
    }
    ds_list_destroy(hits);
}

function limbs_wizard_step(p) {
    var slots = ["arm_l", "arm_r"];
    for (var i = 0; i < array_length(slots); i++) {
        var slot = slots[i];
        var limb = variable_instance_get(p, slot);
        if (!instance_exists(limb)) continue;
        if (limb.wizard_cd > 0) limb.wizard_cd -= 1;
        if (!limb_slot_has(p, slot, "spr_arm_wizard_arm")) continue;
        if (limb.wizard_cd > 0) continue;
        if (!limb_arm_slot_key_pressed(slot)) continue;
        limb.wizard_cd = WIZARD_SHOT_CD;
        limb_play("spr_arm_wizard_arm", "use");
        limb_ranged_spawn_projectile(p, limb, obj_proj_wizard, 5, WIZARD_PROJ_DMG);
        limbs_wizard_fire_juice(limb);
    }
}

// --- Tentacle Q swing (arc + hits unchanged; draw pins thick base to socket) ---

function limbs_tentacle_swing_progress(frames_left, frames_max) {
    var t = 1 - frames_left / max(1, frames_max);
    t = clamp(t, 0, 1);
    // smoothstep: ease in at start, ease out at end
    return t * t * (3 - 2 * t);
}

function limbs_tentacle_tip_direction(aim, prog) {
    return aim + 270 - prog * 180;
}

function limbs_tentacle_swing_scale() {
    return LIMB_ARM_SCALE * 2.72;
}

// tentacle swing hitbox - same points as the draw
function limbs_tentacle_swing_pose_limb(p, limb, frames_left) {
    var prog = limbs_tentacle_swing_progress(frames_left, TENTACLE_SWING_LEN);
    var dir = limbs_tentacle_tip_direction(limb.tentacle_aim, prog);
    var sc = limbs_tentacle_swing_scale();
    var spr = spr_arm_tentacle;
    var ang = dir - 90;
    var ox = sprite_get_xoffset(spr);
    var oy = sprite_get_yoffset(spr);
    var base_x = (sprite_get_bbox_left(spr) + sprite_get_bbox_right(spr)) * 0.5;
    var base_y = sprite_get_bbox_top(spr);
    var lx = (base_x - ox) * sc;
    var ly = (base_y - oy) * sc;
    var plen = point_distance(0, 0, lx, ly);
    var pld = point_direction(0, 0, lx, ly);
    var sock_x = limb.shoulder_x;
    var sock_y = limb.shoulder_y;
    var draw_x = sock_x - lengthdir_x(plen, pld + ang);
    var draw_y = sock_y - lengthdir_y(plen, pld + ang);
    var tip_x = (sprite_get_bbox_left(spr) + sprite_get_bbox_right(spr)) * 0.5;
    var tip_y = sprite_get_bbox_bottom(spr);
    var tlx = (tip_x - ox) * sc;
    var tly = (tip_y - oy) * sc;
    var tlen = point_distance(0, 0, tlx, tly);
    var tld = point_direction(0, 0, tlx, tly);
    return {
        socket_x: sock_x,
        socket_y: sock_y,
        draw_x: draw_x,
        draw_y: draw_y,
        tip_x: draw_x + lengthdir_x(tlen, tld + ang),
        tip_y: draw_y + lengthdir_y(tlen, tld + ang),
        angle: ang,
        scale: sc,
    };
}

function limbs_tentacle_swing_draw_limb(p, limb, frames_left) {
    if (frames_left <= 0) return;
    var pose = limbs_tentacle_swing_pose_limb(p, limb, frames_left);
    draw_sprite_ext(spr_arm_tentacle, 0, pose.draw_x, pose.draw_y,
        pose.scale, pose.scale, pose.angle, c_white, 1);
}

function limbs_tentacle_swing_hit_limb(p, limb, frames_left) {
    if (frames_left <= 0) return;
    if (!variable_instance_exists(limb, "tentacle_hit")) limb.tentacle_hit = [];
    var pose = limbs_tentacle_swing_pose_limb(p, limb, frames_left);
    var tcol = make_color_rgb(190, 90, 255);
    juice_ghost(spr_arm_tentacle, 0, pose.draw_x, pose.draw_y, pose.scale, pose.scale, pose.angle, tcol, 9, false, true);
    juice_burst(pose.tip_x, pose.tip_y, tcol, 1, -1, 180, 0.3, 1.2, 12, 2.5);
    var list = ds_list_create();
    collision_line_list(pose.socket_x, pose.socket_y, pose.tip_x, pose.tip_y,
        obj_enemy, false, true, list, false);
    collision_circle_list(pose.tip_x, pose.tip_y, TENTACLE_HIT_RADIUS,
        obj_enemy, false, true, list, false);
    for (var i = 0; i < ds_list_size(list); i++) {
        var e = list[| i];
        if (array_contains(limb.tentacle_hit, e)) continue;
        array_push(limb.tentacle_hit, e);
        e.take_damage(TENTACLE_SWING_DAMAGE, tcol, point_direction(pose.socket_x, pose.socket_y, e.x, e.y), "spr_arm_tentacle");
        juice_shake(0.15);
        juice_hitstop(2);
    }
    ds_list_destroy(list);
}

function limbs_tentacle_step(p) {
    var slots = ["arm_l", "arm_r"];
    for (var i = 0; i < array_length(slots); i++) {
        var slot = slots[i];
        var arm = variable_instance_get(p, slot);
        if (!instance_exists(arm)) continue;
        if (!limb_slot_has(p, slot, "spr_arm_tentacle")) continue;

        if (arm.tentacle_cd > 0) arm.tentacle_cd -= 1;
        if (arm.tentacle_active > 0) {
            limbs_tentacle_swing_hit_limb(p, arm, arm.tentacle_active);
            arm.tentacle_active -= 1;
        }
        if (arm.tentacle_cd > 0 || arm.tentacle_active > 0) continue;
        if (!limb_arm_slot_key_pressed(slot)) continue;

        arm.tentacle_aim = limbs_aim_dir(p);
        arm.tentacle_active = TENTACLE_SWING_LEN;
        limb_play("spr_arm_tentacle", "use");
        juice_shake(0.12);
        arm.tentacle_cd = LIMB_ABILITY_CD_FRAMES;
        arm.tentacle_hit = [];
    }
}

function limbs_shockwave_start(p) {
    limb_play("spr_leg_muscle", "use");
    p.shockwave_timer = SHOCKWAVE_EXPAND_FRAMES;
    p.shockwave_radius = 8;
    p.shockwave_x = p.x;
    p.shockwave_y = p.y;
    p.shockwave_hit = [];
    juice_shake(0.5);
    juice_flash(c_white, 0.2);
    juice_dust(p.x, p.y + 8, 16, 14);
    juice_ring(p.x, p.y, 6, p.shockwave_radius_max, 30, make_color_rgb(255, 170, 70), 3);
}

function limbs_shockwave_step(p) {
    if (p.shockwave_timer <= 0) return;
    p.shockwave_radius = min(p.shockwave_radius + SHOCKWAVE_RADIUS_GROW, p.shockwave_radius_max);
    p.shockwave_timer -= 1;
    if (p.shockwave_radius >= p.shockwave_radius_max) p.shockwave_timer = 0;
    for (var di = 0; di < 2; di++) {   // dust kicked up along the ring edge
        var da = random(360);
        juice_part(p.shockwave_x + lengthdir_x(p.shockwave_radius, da), p.shockwave_y + lengthdir_y(p.shockwave_radius, da),
            lengthdir_x(0.6, da), lengthdir_y(0.6, da) - 0.3, make_color_rgb(190, 180, 165), 20, 3, 0.9, 0, false);
    }
    var ring = 16;
    var list = ds_list_create();
    collision_circle_list(p.shockwave_x, p.shockwave_y, p.shockwave_radius + ring, obj_enemy, false, true, list, false);
    for (var i = 0; i < ds_list_size(list); i++) {
        var e = list[| i];
        var d = point_distance(e.x, e.y, p.shockwave_x, p.shockwave_y);
        if (d < p.shockwave_radius - ring) continue;
        if (array_contains(p.shockwave_hit, e)) continue;
        array_push(p.shockwave_hit, e);
        e.take_damage(SHOCKWAVE_DAMAGE, make_color_rgb(255, 170, 70), point_direction(p.shockwave_x, p.shockwave_y, e.x, e.y), "spr_leg_muscle");
        juice_shake(0.25);
        juice_hitstop(2);
        if (instance_exists(e)) {
            var push = point_direction(p.shockwave_x, p.shockwave_y, e.x, e.y);
            var kx = lengthdir_x(SHOCKWAVE_KNOCKBACK, push);
            var ky = lengthdir_y(SHOCKWAVE_KNOCKBACK, push);
            if (!place_meeting(e.x + kx, e.y, obj_wall)) e.x += kx;
            if (!place_meeting(e.x, e.y + ky, obj_wall)) e.y += ky;
        }
    }
    ds_list_destroy(list);
}

function limbs_shockwave_draw(p) {
    if (p.shockwave_timer <= 0) return;
    var t = p.shockwave_radius / p.shockwave_radius_max;
    var a = (1 - t) * 0.9;
    if (a < 0.03) return;
    draw_set_color(c_black);
    draw_set_alpha(a);
    draw_circle(p.shockwave_x, p.shockwave_y, p.shockwave_radius, true);
    draw_set_alpha(1);
    draw_set_color(c_white);
}

function limbs_legs_tick_cooldowns(p) {
    var slots = ["leg_l", "leg_r"];
    for (var i = 0; i < array_length(slots); i++) {
        var leg = variable_instance_get(p, slots[i]);
        if (!instance_exists(leg)) continue;
        if (leg.spring_cd > 0) leg.spring_cd -= 1;
        if (leg.shockwave_cd > 0) leg.shockwave_cd -= 1;
        if (leg.goop_cd > 0) leg.goop_cd -= 1;
    }
}

// Z/C legs - shockwave / hook / goop (run before movement each frame)
function limbs_legs_input(p) {
    limbs_legs_tick_cooldowns(p);

    if (p.shockwave_timer <= 0) {
        if (keyboard_check_pressed(ord("Z")) && limb_slot_has(p, "leg_l", "spr_leg_muscle")) {
            var ml = p.leg_l;
            if (ml.shockwave_cd <= 0) {
                limbs_shockwave_start(p);
                ml.shockwave_cd = SHOCKWAVE_CD_FRAMES;
            }
        }
        if (keyboard_check_pressed(ord("C")) && limb_slot_has(p, "leg_r", "spr_leg_muscle")) {
            var mr = p.leg_r;
            if (mr.shockwave_cd <= 0) {
                limbs_shockwave_start(p);
                mr.shockwave_cd = SHOCKWAVE_CD_FRAMES;
            }
        }
    }

    if (!p.hook_active && p.spring_timer <= 0 && p.shockwave_timer <= 0) {
        if (keyboard_check_pressed(ord("Z")) && limb_slot_has_any(p, "leg_l", ["spr_leg_spring", "spr_leg_hook"])) {
            var hl = p.leg_l;
            if (hl.spring_cd <= 0) {
                limbs_hook_start(p, "leg_l");
                hl.spring_cd = LEG_HOOK_CD_FRAMES;
            }
        }
        if (keyboard_check_pressed(ord("C")) && limb_slot_has_any(p, "leg_r", ["spr_leg_spring", "spr_leg_hook"])) {
            var hr = p.leg_r;
            if (hr.spring_cd <= 0) {
                limbs_hook_start(p, "leg_r");
                hr.spring_cd = LEG_HOOK_CD_FRAMES;
            }
        }
    }

    if (p.shockwave_timer <= 0 && !p.hook_active && p.spring_timer <= 0) {
        if (keyboard_check_pressed(ord("Z")) && limb_slot_has(p, "leg_l", "spr_leg_goop")) {
            var gl = p.leg_l;
            if (gl.goop_cd <= 0) {
                limbs_goop_ring_spawn(p.x, p.y);
                gl.goop_cd = GOOP_RING_CD_FRAMES;
            }
        }
        if (keyboard_check_pressed(ord("C")) && limb_slot_has(p, "leg_r", "spr_leg_goop")) {
            var gr = p.leg_r;
            if (gr.goop_cd <= 0) {
                limbs_goop_ring_spawn(p.x, p.y);
                gr.goop_cd = GOOP_RING_CD_FRAMES;
            }
        }
    }

    if (p.spring_timer <= 0 && !p.hook_active) {
        if (keyboard_check_pressed(ord("Z")) && limb_slot_has(p, "leg_l", "spr_wheel")) {
            var wl = p.leg_l;
            if (wl.spring_cd <= 0) {
                limbs_spring_start(p);
                wl.spring_cd = p.spring_cd_max;
            }
        }
        if (keyboard_check_pressed(ord("C")) && limb_slot_has(p, "leg_r", "spr_wheel")) {
            var wr = p.leg_r;
            if (wr.spring_cd <= 0) {
                limbs_spring_start(p);
                wr.spring_cd = p.spring_cd_max;
            }
        }
    }
}

function limbs_legs_step(p) {
    limbs_shockwave_step(p);
}

function limbs_step_abilities_only(p) {
    limbs_refresh_move_speed(p);
    limbs_default_punch_step(p);
    limbs_tentacle_step(p);
    limbs_legs_step(p);
    limbs_shield_step(p);
    limbs_metal_shock_step(p);
    limbs_wizard_step(p);
    limbs_gun_step(p);
>>>>>>> Stashed changes
}

//main call for limb actives
function limbs_step(p) {
    if (!p.limbs_on) return;

    p.tentacle_draw = p.tentacle_active;

    if (p.tentacle_cd > 0) p.tentacle_cd -= 1;

    if (p.tentacle_active > 0) {
        limbs_tentacle_swing(p, false, p.tentacle_active);
        p.tentacle_active -= 1;
    }

    if (p.wizard_cd > 0) p.wizard_cd -= 1;

    if (keyboard_check_pressed(ord("Q")) && p.tentacle_cd <= 0 && p.tentacle_active <= 0) {
        p.tentacle_aim = limbs_aim_dir(p);
        p.tentacle_active = p.tentacle_swing_max;
        p.tentacle_cd = 20;
        p.tentacle_draw = p.tentacle_active;
    }

    if (keyboard_check_pressed(ord("E")) && p.wizard_cd <= 0) {
        p.wizard_cd = 14;
        var dir = limbs_aim_dir(p);
        var ox = 14;
        var proj = instance_create_depth(
            p.x + lengthdir_x(ox, dir),
            p.y + lengthdir_y(ox, dir),
            p.depth - 2,
            obj_proj_wizard
        );
        proj.direction = dir;
        proj.speed = 5;
        proj.damage = 14;
    }

    if (keyboard_check_pressed(ord("Z")) && p.spring_timer <= 0) {
        limbs_spring_start(p);
    }
}
//call at start of lpayer step,
function limbs_spring_step(p){
	if(p.spring_timer <=0) return false;
	
	p.invuln = max(p.invuln, p.spring_timer);
	var sp = 5;
	var dx = lengthdir_x(sp, p.spring_dir);
	var dy = lengthdir_y(sp, p.spring_dir);
	
	//tiny arc feel, extra vertical nudge from SINE for small animated leap
	var arc = sin((p.spring_total - p.spring_timer) / p.spring_total * pi) * 2;
	dx += lengthdir_x(arc, p.spring_dir - 90);
	dy += lengthdir_y(arc, p.spring_dir - 90);
	
	if(!place_meeting(p.x + dx, p.y, obj_wall)) p.x += dx;
	if(!place_meeting(p.x, p.y + dy, obj_wall)) p.y += dy;
	
	p.spring_timer -= 1;
	return true;
}

function limbs_spring_start(p) {
    var ix = keyboard_check(ord("D")) - keyboard_check(ord("A"));
    var iy = keyboard_check(ord("S")) - keyboard_check(ord("W"));
    var dir = p.facing * 45;
    if (ix != 0 || iy != 0) {
        dir = point_direction(0, 0, ix, iy);
    }
    p.spring_dir = dir;
    p.spring_total = 22;
    p.spring_timer = p.spring_total;
    p.hsp = 0;
    p.vsp = 0;
}

//draw sprite
function limbs_tentacle_swing(p, do_draw, frames_left) {
    if (!p.limbs_on || frames_left <= 0) return;
    var prog = 1 - frames_left / p.tentacle_swing_max;
    var swing_ang = p.tentacle_aim - prog * 180; 

    var ax = p.x;
    var ay = p.y;

    var sc = 1.25;
    var reach = 50 * sc;
    var hit_rad = 26 * sc;

    var draw_ang = swing_ang + 90;

    if (do_draw) {
        draw_sprite_ext(spr_arm_tentacle, 0, ax, ay, sc, sc, draw_ang, c_white, 1);
        return;
    }

    var hx = ax + lengthdir_x(reach, swing_ang);
    var hy = ay + lengthdir_y(reach, swing_ang);
    with (obj_enemy) {
        if (point_distance(x, y, hx, hy) < hit_rad) take_damage(16);
    }
}

function limbs_draw_help() {
    var gh = display_get_gui_height();
    var pad = 16;
    var line_h = 18;
    draw_set_halign(fa_left);
    draw_set_valign(fa_bottom);
    draw_set_color(c_white);
    draw_text(pad, gh - pad, "PROTOTYPE: P = get all limbs");
    draw_text(pad, gh - pad - line_h, "Q tentacle  E wizard  Z spring  hedgehog = faster walk");
    if (limbs_on) {
        draw_set_color(make_color_rgb(140, 255, 140));
        draw_text(pad, gh - pad - line_h * 2, "Limbs equipped");
    }
    draw_set_valign(fa_top); // reset if other GUI draw expects default
}



	