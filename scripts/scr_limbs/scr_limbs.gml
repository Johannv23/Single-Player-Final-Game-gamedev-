// Limb powers (arms, legs, goop, shield, hook, etc.)

#macro LIMB_ABILITY_CD_FRAMES 40
#macro SHOCKWAVE_EXPAND_FRAMES 58
#macro SHOCKWAVE_RADIUS_GROW 2.25
#macro SHOCKWAVE_CD_FRAMES 140
#macro SHOCKWAVE_KNOCKBACK 72
#macro TENTACLE_CD_BAR_COL make_color_rgb(130, 0, 255)
#macro WIZARD_PROJ_DMG round(14 * 1.5)
#macro GUN_BULLET_DMG 7
#macro GUN_MAG_SIZE 30
#macro GUN_RELOAD_CD_FRAMES round(5 * GAME_FPS)
#macro GUN_FIRE_INTERVAL max(1, round(GAME_FPS / 3))
#macro GUN_BULLET_SPEED 14
#macro GUN_ANIM_FRAMES max(2, round(GAME_FPS / 15))
#macro FLOWER_PELLET_DMG 8
#macro FLOWER_SEED_SPEED 10
#macro FLOWER_SEED_LIFE 18
#macro FLOWER_SPREAD 16
#macro FLOWER_PELLET_COUNT 5
#macro FLOWER_CD_FRAMES round(GAME_FPS * 1.75)
#macro FLOWER_KNOCKBACK 30
#macro FLOWER_COL make_color_rgb(255, 130, 195)
#macro TOOTHPICK_DAMAGE 24
#macro TOOTHPICK_REACH 200
#macro TOOTHPICK_KNOCKBACK 38
#macro TOOTHPICK_OUT_FRAMES 9
#macro TOOTHPICK_HOLD_FRAMES 5
#macro TOOTHPICK_BACK_FRAMES 14
#macro TOOTHPICK_HIT_RADIUS 16
#macro TOOTHPICK_CD_FRAMES round(GAME_FPS * 3)
#macro TOOTHPICK_HIT_COL make_color_rgb(225, 230, 240)
#macro TOOTHPICK_LINE_COL make_color_rgb(212, 178, 128)
#macro TOOTHPICK_LINE_WIDTH 7
#macro TENTACLE_SWING_LEN 22
#macro WIZARD_SHOT_CD (14 + GAME_FPS * 2)
#macro WIZARD_SPLASH_RADIUS 52
#macro WIZARD_SPLASH_RING_FRAMES 20
#macro WIZARD_SPLASH_RING_COL c_red
#macro METAL_SHOCK_MAX_HOLD round(4 * GAME_FPS)
#macro METAL_SHOCK_COOLDOWN round(6 * GAME_FPS)
#macro METAL_SHOCK_HIT_INTERVAL GAME_FPS
#macro METAL_SHOCK_DAMAGE 9
#macro METAL_SHOCK_HIT_RADIUS 10
#macro METAL_SHOCK_COL make_color_rgb(255, 230, 60)
#macro LEG_HOOK_CD_FRAMES round(8 * GAME_FPS)
#macro LEG_HOOK_SPEED 15
#macro LEG_HOOK_MAX_RANGE 380
#macro LEG_HOOK_LINE_COL make_color_rgb(94, 58, 28)
#macro LEG_HOOK_ANCHOR_COL make_color_rgb(150, 150, 158)
#macro SHIELD_MAX_USE round(5 * GAME_FPS)
#macro SHIELD_COOLDOWN round(5 * GAME_FPS)
#macro SHIELD_RADIUS 42
#macro SHIELD_PUSH_FORCE 24
#macro SHIELD_RING_COL c_white
#macro GOOP_RING_RADIUS 92
#macro GOOP_RING_LIFE_FRAMES round(20 * GAME_FPS)
#macro GOOP_RING_TICK_FRAMES GAME_FPS
#macro GOOP_RING_CD_FRAMES round(8 * GAME_FPS)
#macro GOOP_RING_COL make_color_rgb(48, 210, 72)
#macro DEFAULT_PUNCH_CD_FRAMES 14
#macro DEFAULT_PUNCH_OUT 5
#macro DEFAULT_PUNCH_HOLD 3
#macro DEFAULT_PUNCH_BACK 8
#macro DEFAULT_PUNCH_REACH 22
#macro DEFAULT_PUNCH_DAMAGE 10
#macro DEFAULT_PUNCH_KNOCK 8
#macro TENTACLE_SWING_DAMAGE 13
#macro TENTACLE_HIT_RADIUS 26
#macro SHOCKWAVE_DAMAGE (TENTACLE_SWING_DAMAGE * 0.5)

function limbs_limb_abilities_reset(limb) {
    limb.gun_ammo = 0;
    limb.gun_reload_cd = 0;
    limb.gun_fire_cd = 0;
    limb.wizard_cd = 0;
    limb.flower_cd = 0;
    limb.toothpick_cd = 0;
    limb.spring_cd = 0;
    limb.shockwave_cd = 0;
    limb.goop_cd = 0;
    limb.tentacle_cd = 0;
    limb.tentacle_active = 0;
    limb.tentacle_aim = 0;
    limb.tentacle_hit = [];
    limb.metal_active = false;
    limb.metal_hold = 0;
    limb.metal_cd = 0;
    limb_hold_stop(limb);
    limb.metal_draw_seed = irandom(10000);
    if (variable_instance_exists(limb, "metal_hit_map") && ds_exists(limb.metal_hit_map, ds_type_map)) {
        ds_map_destroy(limb.metal_hit_map);
    }
    limb.metal_hit_map = -1;
    limb.shield_active = false;
    limb.shield_hold = 0;
    limb.shield_use_total = 0;
    limb.shield_cd = 0;
    limb.punch_cd = 0;
}

function limbs_limb_punch_reset(limb) {
    limb.state = "rest";
    limb.punch_t = 0;
    limb.punch_dir = 0;
    limb.punch_hit = [];
    limb.punch_out = DEFAULT_PUNCH_OUT;
    limb.punch_hold = DEFAULT_PUNCH_HOLD;
    limb.punch_back = DEFAULT_PUNCH_BACK;
    limb.punch_reach = DEFAULT_PUNCH_REACH;
    limb.punch_damage = DEFAULT_PUNCH_DAMAGE;
    limb.punch_knock = DEFAULT_PUNCH_KNOCK;
}

function limbs_default_punch_begin(arm, dir) {
    limbs_limb_punch_reset(arm);
    arm.start_punch(dir);
}

function limbs_toothpick_punch_extent(arm) {
    var total = arm.punch_out + arm.punch_hold + arm.punch_back;
    if (total <= 0) return 0;
    var t = arm.punch_t;
    var ext;
    if (t <= arm.punch_out) ext = t / arm.punch_out;
    else if (t <= arm.punch_out + arm.punch_hold) ext = 1;
    else ext = 1 - (t - arm.punch_out - arm.punch_hold) / arm.punch_back;
    return clamp(ext, 0, 1);
}

function limbs_toothpick_begin_stab(arm, dir) {
    arm.punch_out = TOOTHPICK_OUT_FRAMES;
    arm.punch_hold = TOOTHPICK_HOLD_FRAMES;
    arm.punch_back = TOOTHPICK_BACK_FRAMES;
    arm.punch_reach = TOOTHPICK_REACH;
    arm.punch_damage = TOOTHPICK_DAMAGE;
    arm.punch_knock = TOOTHPICK_KNOCKBACK;
    arm.start_punch(dir);
}

function limbs_toothpick_step(p) {
    var slots = ["arm_l", "arm_r"];
    for (var i = 0; i < array_length(slots); i++) {
        var slot = slots[i];
        if (!limb_slot_has(p, slot, "spr_giant_toothpick")) continue;
        var arm = variable_instance_get(p, slot);
        if (!instance_exists(arm)) continue;
        if (arm.toothpick_cd > 0) arm.toothpick_cd -= 1;
        if (arm.is_punching() || arm.toothpick_cd > 0) continue;
        if (!limb_arm_slot_key_pressed(slot)) continue;
        var aim = point_direction(p.x, p.y, mouse_x, mouse_y);
        arm.toothpick_cd = TOOTHPICK_CD_FRAMES;
        limbs_toothpick_begin_stab(arm, aim);
        limb_play("spr_giant_toothpick", "use");
        juice_shake(0.08);
    }
}

function limbs_toothpick_draw(p, arm) {
    var ext = limbs_toothpick_punch_extent(arm);
    if (ext <= 0.01) return;
    var dir = arm.punch_dir;
    var len = TOOTHPICK_REACH * ext;
    var x2 = p.x + lengthdir_x(len, dir);
    var y2 = p.y + lengthdir_y(len, dir);
    draw_set_color(make_color_rgb(150, 115, 72));
    draw_line_width(p.x, p.y, x2, y2, TOOTHPICK_LINE_WIDTH + 2);
    draw_set_color(TOOTHPICK_LINE_COL);
    draw_line_width(p.x, p.y, x2, y2, TOOTHPICK_LINE_WIDTH);
    draw_set_color(c_white);
}

function limbs_default_punch_step(p) {
    var slots = ["arm_l", "arm_r"];
    for (var i = 0; i < array_length(slots); i++) {
        var slot = slots[i];
        if (!limb_slot_has(p, slot, "spr_arm_default")) continue;
        var arm = variable_instance_get(p, slot);
        if (!instance_exists(arm)) continue;

        if (arm.punch_cd > 0) arm.punch_cd -= 1;
        if (arm.is_punching() || arm.punch_cd > 0) continue;
        if (!limb_arm_slot_key_pressed(slot)) continue;

        var aim = limbs_aim_dir(p);
        limbs_default_punch_begin(arm, aim);
        arm.punch_cd = DEFAULT_PUNCH_CD_FRAMES;
        var ax = lengthdir_x(1, aim);
        if (ax < -0.1) p.side = -1;
        else if (ax > 0.1) p.side = 1;
    }
}

function limbs_limb_on_equipped_id(limb, equipped_id) {
    limbs_limb_abilities_reset(limb);
    limbs_limb_punch_reset(limb);
    switch (equipped_id) {
        case "spr_arm_gun": limb.gun_ammo = GUN_MAG_SIZE; break;
    }
}

function limbs_refresh_move_speed(p) {
    if (!variable_instance_exists(p, "base_max_speed")) p.base_max_speed = p.max_speed;
    var mult = 1;
    if (!variable_instance_exists(p, "hedgehog_mult")) p.hedgehog_mult = 1.35;
    if (limb_slot_has(p, "leg_l", "spr_leg_sonic")) mult *= p.hedgehog_mult;
    if (limb_slot_has(p, "leg_r", "spr_leg_sonic")) mult *= p.hedgehog_mult;
    p.max_speed = p.base_max_speed * mult;
}

function limbs_init(p) {
    p.limbs_on = false;
    p.base_max_speed = p.max_speed;

    p.spring_timer = 0;
    p.spring_dir = 0;
    p.spring_cd_max = round(3 * GAME_FPS);
    p.shockwave_timer = 0;
    p.shockwave_radius = 0;
    p.shockwave_radius_max = 148;
    p.shockwave_x = 0;
    p.shockwave_y = 0;
    p.shockwave_hit = [];
    p.hedgehog_mult = 1.35;
    p.hook_active = false;
    p.hook_tx = 0;
    p.hook_ty = 0;
    p.hook_slot = "";
    p.shield_bubble = false;
}

function limbs_limb_hook_hidden(p, limb) {
    if (!variable_instance_exists(p, "hook_active") || !p.hook_active) return false;
    if (limb.kind != "leg") return false;
    if (!variable_instance_exists(p, "hook_slot") || p.hook_slot == "") return false;
    if (!limb_slot_has_any(p, p.hook_slot, ["spr_leg_spring", "spr_leg_hook"])) return false;
    if (!variable_instance_exists(p, p.hook_slot)) return false;
    return (variable_instance_get(p, p.hook_slot) == limb);
}

function limbs_prototype_grant(p) {
    p.limbs_on = true;
    limbs_refresh_move_speed(p);
    p.limb_arm_l = true;
    p.limb_arm_r = true;
    p.limb_leg_l = true;
    p.limb_leg_r = true;
}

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

function limbs_flower_proj_object() {
    var o = asset_get_index("obj_proj_flower_seed");
    if (o != -1 && object_exists(o)) return o;
    return obj_proj_gun;
}

function limbs_flower_configure_seed(proj) {
    proj.flower_seed = true;
    proj.sprite_index = spr_arm_flower_seed;
    proj.life = FLOWER_SEED_LIFE;
    proj.bolt_speed = FLOWER_SEED_SPEED;
    proj.damage = FLOWER_PELLET_DMG;
    proj.knockback = FLOWER_KNOCKBACK;
    proj.hit_col = FLOWER_COL;
    proj.limb_src = "spr_arm_flower";
}

function limbs_flower_fire_burst(p, arm) {
    var pose = limb_ranged_weapon_solve(arm.shoulder_x, arm.shoulder_y,
        arm.sprite_index, arm.arm_scale, arm.ranged_flip_y);
    arm.ranged_flip_y = pose.flip_y;
    arm.ranged_weapon_pose = pose;
    var base = pose.aim;
    var proj_obj = limbs_flower_proj_object();
    var spread_step = (FLOWER_PELLET_COUNT > 1)
        ? (FLOWER_SPREAD * 2) / (FLOWER_PELLET_COUNT - 1) : 0;
    for (var i = 0; i < FLOWER_PELLET_COUNT; i++) {
        var off = -FLOWER_SPREAD + spread_step * i + random_range(-2, 2);
        var proj = instance_create_depth(pose.muzzle_x, pose.muzzle_y, p.depth - 2, proj_obj);
        proj.direction = base + off;
        proj.speed = 0;
        proj.hspeed = 0;
        proj.vspeed = 0;
        proj.pause_bolt_x = proj.x;
        proj.pause_bolt_y = proj.y;
        limbs_flower_configure_seed(proj);
    }
    juice_burst(pose.muzzle_x, pose.muzzle_y, FLOWER_COL, 10, base, FLOWER_SPREAD * 2 + 8, 1.2, 4, 10, 2.5);
    juice_shake(0.12);
    limb_play("spr_arm_flower", "use");
}

function limbs_flower_step(p) {
    var slots = ["arm_l", "arm_r"];
    for (var i = 0; i < array_length(slots); i++) {
        var slot = slots[i];
        if (!limb_slot_has(p, slot, "spr_arm_flower")) continue;
        var arm = variable_instance_get(p, slot);
        if (!instance_exists(arm)) continue;
        if (arm.flower_cd > 0) arm.flower_cd -= 1;
        if (arm.flower_cd > 0) continue;
        if (limb_slot_has(p, slot, "spr_arm_metal")) continue;
        if (limb_slot_has(p, slot, "spr_arm_shield") && arm.shield_active) continue;
        if (!limb_arm_slot_key_pressed(slot)) continue;
        arm.flower_cd = FLOWER_CD_FRAMES;
        limbs_flower_fire_burst(p, arm);
    }
}

function limbs_gun_fire_shot(p, gun) {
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

function limbs_shield_destroy_projectiles(p, r) {
    with (obj_proj_wizard) {
        if (target_player && point_distance(x, y, p.x, p.y) <= r) {
            juice_burst(x, y, c_white, 6, -1, 180, 0.6, 2.5, 10, 2);
            instance_destroy();
        }
    }
    with (obj_proj_gun) {
        if (point_distance(x, y, p.x, p.y) <= r) {
            juice_burst(x, y, c_white, 4, -1, 180, 0.5, 2, 8, 2);
            instance_destroy();
        }
    }
    var seed_obj = asset_get_index("obj_proj_flower_seed");
    if (seed_obj != -1 && object_exists(seed_obj)) {
        with (seed_obj) {
            if (point_distance(x, y, p.x, p.y) <= r) {
                juice_burst(x, y, c_white, 4, -1, 180, 0.5, 2, 8, 2);
                instance_destroy();
            }
        }
    }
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
            limbs_shield_destroy_projectiles(p, SHIELD_RADIUS);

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
    var frame = current_time * 0.001 * GAME_FPS;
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
    var g = obj_game;
    var gcol = GOOP_RING_COL;
    for (var i = array_length(g.goop_rings) - 1; i >= 0; i--) {
        var r = g.goop_rings[i];
        r.life -= 1;
        if (r.life <= 0) {
            juice_burst(r.x, r.y, gcol, 10, -1, 180, 0.5, 2, 20, 2.5);
            array_delete(g.goop_rings, i, 1);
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

// Drawn from obj_juice (depth -16000) so the puddle stays visible above the lighting multiply pass.
function goop_rings_draw() {
    if (!instance_exists(obj_game)) return;
    var rings = obj_game.goop_rings;
    if (array_length(rings) <= 0) return;

    gpu_set_blendmode(bm_normal);
    draw_set_circle_precision(48);
    var col = GOOP_RING_COL;
    var rad = GOOP_RING_RADIUS;

    for (var i = 0; i < array_length(rings); i++) {
        var r = rings[i];
        var fade = clamp(r.life / GOOP_RING_LIFE_FRAMES, 0, 1);
        draw_set_color(col);
        draw_set_alpha(0.28 + 0.4 * fade);
        draw_circle(r.x, r.y, rad, false);
        draw_set_alpha(0.5 + 0.5 * fade);
        for (var w = 0; w < 3; w++)
            draw_circle(r.x, r.y, rad - w * 0.5, true);
    }
    draw_set_alpha(1);
    draw_set_color(c_white);
    gpu_set_blendmode(bm_normal);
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

// Shift / Space legs — shockwave / hook / goop (run before movement each frame)
function limbs_legs_input(p) {
    limbs_legs_tick_cooldowns(p);

    if (p.shockwave_timer <= 0) {
        if (limb_leg_slot_key_pressed("leg_l") && limb_slot_has(p, "leg_l", "spr_leg_muscle")) {
            var ml = p.leg_l;
            if (ml.shockwave_cd <= 0) {
                limbs_shockwave_start(p);
                ml.shockwave_cd = SHOCKWAVE_CD_FRAMES;
            }
        }
        if (limb_leg_slot_key_pressed("leg_r") && limb_slot_has(p, "leg_r", "spr_leg_muscle")) {
            var mr = p.leg_r;
            if (mr.shockwave_cd <= 0) {
                limbs_shockwave_start(p);
                mr.shockwave_cd = SHOCKWAVE_CD_FRAMES;
            }
        }
    }

    if (!p.hook_active && p.spring_timer <= 0 && p.shockwave_timer <= 0) {
        if (limb_leg_slot_key_pressed("leg_l") && limb_slot_has_any(p, "leg_l", ["spr_leg_spring", "spr_leg_hook"])) {
            var hl = p.leg_l;
            if (hl.spring_cd <= 0) {
                limbs_hook_start(p, "leg_l");
                hl.spring_cd = LEG_HOOK_CD_FRAMES;
            }
        }
        if (limb_leg_slot_key_pressed("leg_r") && limb_slot_has_any(p, "leg_r", ["spr_leg_spring", "spr_leg_hook"])) {
            var hr = p.leg_r;
            if (hr.spring_cd <= 0) {
                limbs_hook_start(p, "leg_r");
                hr.spring_cd = LEG_HOOK_CD_FRAMES;
            }
        }
    }

    if (p.shockwave_timer <= 0 && !p.hook_active && p.spring_timer <= 0) {
        if (limb_leg_slot_key_pressed("leg_l") && limb_slot_has(p, "leg_l", "spr_leg_goop")) {
            var gl = p.leg_l;
            if (gl.goop_cd <= 0) {
                limbs_goop_ring_spawn(p.x, p.y);
                gl.goop_cd = GOOP_RING_CD_FRAMES;
            }
        }
        if (limb_leg_slot_key_pressed("leg_r") && limb_slot_has(p, "leg_r", "spr_leg_goop")) {
            var gr = p.leg_r;
            if (gr.goop_cd <= 0) {
                limbs_goop_ring_spawn(p.x, p.y);
                gr.goop_cd = GOOP_RING_CD_FRAMES;
            }
        }
    }

    if (p.spring_timer <= 0 && !p.hook_active) {
        if (limb_leg_slot_key_pressed("leg_l") && limb_slot_has(p, "leg_l", "spr_wheel")) {
            var wl = p.leg_l;
            if (wl.spring_cd <= 0) {
                limbs_spring_start(p);
                wl.spring_cd = p.spring_cd_max;
            }
        }
        if (limb_leg_slot_key_pressed("leg_r") && limb_slot_has(p, "leg_r", "spr_wheel")) {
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
    limbs_flower_step(p);
    limbs_toothpick_step(p);
}

function limbs_step(p) {
    limbs_step_abilities_only(p);
}

function limbs_hook_resolve_target(px, py, tx, ty) {
    var dir = point_direction(px, py, tx, ty);
    var dist = min(point_distance(px, py, tx, ty), LEG_HOOK_MAX_RANGE);
    if (dist < 8) {
        return { x: px + lengthdir_x(24, dir), y: py + lengthdir_y(24, dir) };
    }
    var step = 6;
    var lx = px;
    var ly = py;
    for (var d = step; d <= dist; d += step) {
        var probe_x = px + lengthdir_x(d, dir);
        var probe_y = py + lengthdir_y(d, dir);
        if (place_meeting(probe_x, probe_y, obj_wall)) break;
        lx = probe_x;
        ly = probe_y;
    }
    return { x: lx, y: ly };
}

function limbs_hook_start(p, slot) {
    limb_play(limb_get_equipped_id(p, slot), "use");
    var t = limbs_hook_resolve_target(p.x, p.y, mouse_x, mouse_y);
    p.hook_tx = t.x;
    p.hook_ty = t.y;
    juice_burst(p.hook_tx, p.hook_ty, make_color_rgb(200, 205, 215), 10, -1, 180, 1, 3.5, 14, 2);
    juice_ring(p.hook_tx, p.hook_ty, 2, 14, 10, make_color_rgb(200, 205, 215), 2);
    juice_shake(0.1);
    p.hook_active = true;
    p.hook_slot = slot;
    p.hsp = 0;
    p.vsp = 0;
    p.x_rem = 0;
    p.y_rem = 0;
}

// spring leg pull - returns true while it's eating normal movement
function limbs_hook_step(p) {
    if (!p.hook_active) return false;

    p.invuln = max(p.invuln, 2);
    juice_ghost(p.sprite_index, p.image_index, p.x, p.y, p.side_face, 1, 0, make_color_rgb(150, 220, 255), 8, false, true);
    var remain = point_distance(p.x, p.y, p.hook_tx, p.hook_ty);
    if (remain <= LEG_HOOK_SPEED) {
        move_displace_inst(p, p.hook_tx - p.x, p.hook_ty - p.y);
        move_unstick_inst(p); // don't stay glued to wall at end of pull
        juice_dust(p.x, p.y + 8, 8, 10);
        juice_shake(0.12);
        p.hook_active = false;
        p.hook_slot = "";
        return false;
    }

    var dir = point_direction(p.x, p.y, p.hook_tx, p.hook_ty);
    var before_x = p.x;
    var before_y = p.y;
    move_displace_inst(p, lengthdir_x(LEG_HOOK_SPEED, dir), lengthdir_y(LEG_HOOK_SPEED, dir));
    move_unstick_inst(p);
    if (p.x == before_x && p.y == before_y) {
        p.hook_active = false;
        p.hook_slot = "";
    }
    return p.hook_active;
}

function limbs_hook_draw(p) {
    if (!p.hook_active) return;
    draw_set_color(LEG_HOOK_LINE_COL);
    draw_set_alpha(0.92);
    draw_line_width(p.x, p.y, p.hook_tx, p.hook_ty, 4);
    draw_set_alpha(1);
    draw_set_color(LEG_HOOK_ANCHOR_COL);
    draw_circle(p.hook_tx, p.hook_ty, 6, true);
    draw_set_color(c_white);
}

function limbs_spring_step(p) {
    if (p.spring_timer <= 0) return false;

    p.invuln = max(p.invuln, p.spring_timer);
    juice_ghost(p.sprite_index, p.image_index, p.x, p.y, p.side_face, 1, 0, c_white, 9, false, true);
    juice_dust(p.x, p.y + 8, 1, 4);
    var sp = 10;
    var dx = lengthdir_x(sp, p.spring_dir);
    var dy = lengthdir_y(sp, p.spring_dir);

    move_displace_inst(p, dx, dy);
    move_unstick_inst(p);

    p.spring_timer -= 1;
    return true;
}

function limbs_spring_start(p) {
    limb_play("spr_wheel", "use");
    juice_dust(p.x, p.y + 8, 10, 10);
    juice_shake(0.08);
    var ix = keyboard_check(ord("D")) - keyboard_check(ord("A"));
    var iy = keyboard_check(ord("S")) - keyboard_check(ord("W"));
    var dir = p.facing * 45;
    if (ix != 0 || iy != 0) {
        dir = point_direction(0, 0, ix, iy);
    }
    p.spring_dir = dir;
    p.spring_total = 12;
    p.spring_timer = p.spring_total;
    p.hsp = 0;
    p.vsp = 0;
}

function limbs_draw_cooldown_bar(p, cd, cd_max, y_above, fill_col) {
    if (cd <= 0) return;
    var bw = 28;
    var bh = 4;
    var bx = p.x - bw * 0.5;
    var by = p.bbox_top - y_above;
    var ratio = cd / max(1, cd_max);
    draw_set_color(c_black);
    draw_rectangle(bx - 1, by - 1, bx + bw + 1, by + bh + 1, false);
    draw_set_color(make_color_rgb(70, 70, 80));
    draw_rectangle(bx, by, bx + bw, by + bh, false);
    draw_set_color(fill_col);
    draw_rectangle(bx, by, bx + bw * ratio, by + bh, false);
    draw_set_color(c_white);
}

// each limb gets its own bar; row stacks up when you have multiple on cooldown
function limbs_draw_limb_cooldowns(p, limb, slot, row) {
    if (!instance_exists(limb)) return row;

    if (limb_slot_has(p, slot, "spr_arm_gun") && limb.gun_reload_cd > 0) {
        limbs_draw_cooldown_bar(p, limb.gun_reload_cd, GUN_RELOAD_CD_FRAMES, row, make_color_rgb(200, 200, 210));
        row += 7;
    }
    if (limb_slot_has(p, slot, "spr_arm_wizard_arm") && limb.wizard_cd > 0) {
        limbs_draw_cooldown_bar(p, limb.wizard_cd, WIZARD_SHOT_CD, row, make_color_rgb(130, 90, 255));
        row += 7;
    }
    if (limb_slot_has(p, slot, "spr_arm_flower") && limb.flower_cd > 0) {
        limbs_draw_cooldown_bar(p, limb.flower_cd, FLOWER_CD_FRAMES, row, FLOWER_COL);
        row += 7;
    }
    if (limb_slot_has(p, slot, "spr_giant_toothpick") && limb.toothpick_cd > 0) {
        limbs_draw_cooldown_bar(p, limb.toothpick_cd, TOOTHPICK_CD_FRAMES, row, TOOTHPICK_HIT_COL);
        row += 7;
    }
    if (limb_slot_has(p, slot, "spr_arm_tentacle") && limb.tentacle_cd > 0) {
        limbs_draw_cooldown_bar(p, limb.tentacle_cd, LIMB_ABILITY_CD_FRAMES, row, TENTACLE_CD_BAR_COL);
        row += 7;
    }
    if (limb_slot_has(p, slot, "spr_arm_metal") && limb.metal_cd > 0) {
        limbs_draw_cooldown_bar(p, limb.metal_cd, METAL_SHOCK_COOLDOWN, row, METAL_SHOCK_COL);
        row += 7;
    }
    if (limb_slot_has(p, slot, "spr_arm_shield") && limb.shield_cd > 0) {
        limbs_draw_cooldown_bar(p, limb.shield_cd, SHIELD_COOLDOWN, row, SHIELD_RING_COL);
        row += 7;
    }
    if (limb_slot_has_any(p, slot, ["spr_leg_spring", "spr_leg_hook"]) && limb.spring_cd > 0) {
        limbs_draw_cooldown_bar(p, limb.spring_cd, LEG_HOOK_CD_FRAMES, row, LEG_HOOK_LINE_COL);
        row += 7;
    }
    if (limb_slot_has(p, slot, "spr_wheel") && limb.spring_cd > 0) {
        limbs_draw_cooldown_bar(p, limb.spring_cd, p.spring_cd_max, row, c_aqua);
        row += 7;
    }
    if (limb_slot_has(p, slot, "spr_leg_muscle") && limb.shockwave_cd > 0) {
        limbs_draw_cooldown_bar(p, limb.shockwave_cd, SHOCKWAVE_CD_FRAMES, row, make_color_rgb(255, 130, 50));
        row += 7;
    }
    if (limb_slot_has(p, slot, "spr_leg_goop") && limb.goop_cd > 0) {
        limbs_draw_cooldown_bar(p, limb.goop_cd, GOOP_RING_CD_FRAMES, row, GOOP_RING_COL);
        row += 7;
    }
    return row;
}

function limbs_draw_ability_cooldowns(p) {
    var row = 10;
    var order = ["arm_l", "arm_r", "leg_l", "leg_r"];
    for (var i = 0; i < array_length(order); i++) {
        var slot = order[i];
        var limb = variable_instance_get(p, slot);
        row = limbs_draw_limb_cooldowns(p, limb, slot, row);
    }
}

// ---------------- juice helpers ----------------

function limbs_gun_fire_juice(gun) {
    var pose = gun.ranged_weapon_pose;
    if (is_undefined(pose)) return;
    var d = pose.aim;
    var gcol = make_color_rgb(255, 220, 110);
    juice_burst(pose.muzzle_x, pose.muzzle_y, gcol, 6, d, 22, 1.5, 4, 8, 2.5);
    juice_burst(pose.muzzle_x, pose.muzzle_y, c_white, 2, d, 10, 2, 4, 6, 3);
    juice_ring(pose.muzzle_x, pose.muzzle_y, 2, 9, 6, gcol, 1);
    juice_shell(pose.muzzle_x, pose.muzzle_y, d);
    juice_shake(0.07);
}

function limbs_wizard_fire_juice(limb) {
    var pose = limb.ranged_weapon_pose;
    if (is_undefined(pose)) return;
    var wcol = make_color_rgb(255, 90, 40);
    juice_burst(pose.muzzle_x, pose.muzzle_y, wcol, 12, pose.aim, 50, 1, 3.5, 16, 3);
    juice_ring(pose.muzzle_x, pose.muzzle_y, 2, 16, 10, wcol, 2);
    juice_flash(wcol, 0.05);
    juice_shake(0.1);
}
