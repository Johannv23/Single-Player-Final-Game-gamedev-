// Limb game - by Johann Varghese, Owen and team

// ---------------------------------------------------------------------------------------------
// LIMB EQUIP / LOADOUT - player knows what is equipped per slot; visuals follow loadout.
//
//   limb_loadout_init(player)           // once in Create
//   limb_equip(player, "arm_r", spr_x)  // equip + remember
//   limb_loadout_apply(player)         // push saved loadout to limb instances
//   limb_get_equipped_id(player, "arm_r") // e.g. "spr_arm_tentacle"
//   limb_slot_has(player, "arm_r", "spr_arm_tentacle")
// ---------------------------------------------------------------------------------------------
#macro LIMB_ARM_SCALE 0.8
#macro LIMB_LEG_SCALE 0.64
#macro LIMB_LEG_SLOT_X_L -5
#macro LIMB_LEG_SLOT_X_R 5
#macro LIMB_LEG_SLOT_Y 15
#macro LIMB_LEG_PREVIEW_EXTENT 10
#macro LIMB_SPRITE_REST_DIR 90
#macro LIMB_RANGED_REST_TIP_DIR 90
#macro LIMB_RANGED_AIM_DEADZONE 3
#macro LIMB_RANGED_RAISE_Y -6
// limb sprites: middle-left origin; gun tip points down at angle 0

function limb_all_slots() {
    return ["arm_l", "arm_r", "leg_l", "leg_r"];
}

function limb_slot_scale(slot) {
    return (slot == "arm_l" || slot == "arm_r") ? LIMB_ARM_SCALE : LIMB_LEG_SCALE;
}

// -1 = left side slots, 1 = right
function limb_slot_side(slot) {
    return (slot == "arm_l" || slot == "leg_l") ? -1 : 1;
}

// limbs don't swap to the other side when you turn (only the player body flips)
function limb_draw_xscale(limb_side, face, scale) {
    return limb_side * scale;
}

function limb_draw_sprite(x, y, spr, subimg, limb_side, face, scale, angle, blend) {
    draw_sprite_ext(spr, subimg, x, y,
        limb_draw_xscale(limb_side, face, scale), scale, angle, blend, 1);
}

function limb_ranged_sprite_names() {
    return ["spr_arm_gun", "spr_arm_wizard_arm", "spr_arm_flower"];
}

function limb_equipped_is_ranged(equipped_id) {
    return array_contains(limb_ranged_sprite_names(), equipped_id);
}

// gun + wizard always track the mouse; metal too while you're holding
function limb_arm_uses_aim_pose(limb) {
    if (!instance_exists(limb) || limb.kind != "arm") return false;
    if (limb_equipped_is_ranged(limb.equipped)) return true;
    if (limb.equipped == "spr_arm_metal" && variable_instance_exists(limb, "metal_active") && limb.metal_active) {
        return true;
    }
    return false;
}

// aiming "across" your body - left arm shooting right, or right arm shooting left
function limb_ranged_aim_crosses_player(player, limb) {
    if (!instance_exists(player) || !instance_exists(limb) || limb.kind != "arm") return false;
    var aim = limb_aim_direction(limb.shoulder_x, limb.shoulder_y);
    if (variable_instance_exists(limb, "ranged_weapon_pose") && !is_undefined(limb.ranged_weapon_pose)) {
        aim = limb.ranged_weapon_pose.aim;
    }
    var hx = lengthdir_x(1, aim); // horizontal part of aim
    if (abs(hx) < 0.08) return false; // mostly up/down - not "across"
    var left_arm = (limb.side < 0);
    if (left_arm) return hx > 0;
    return hx < 0;
}

function limb_ranged_draw_depth(player, limb) {
    if (!instance_exists(player)) return limb.depth;
    if (limb_ranged_aim_crosses_player(player, limb)) return player.depth + 4;
    return player.depth - 2;
}

function limb_draw_ranged_limb(limb, blend) {
    if (!instance_exists(limb) || !limb_arm_uses_aim_pose(limb)) return;
    var pose = limb.ranged_weapon_pose;
    if (is_undefined(pose)) {
        pose = limb_ranged_weapon_solve(limb.shoulder_x, limb.shoulder_y,
            limb.sprite_index, limb.arm_scale, limb.ranged_flip_y);
    }
    limb_draw_ranged_weapon(limb.sprite_index, limb.image_index, pose, blend);
}

// cross-body guns get a second draw pass on the player (see obj_limb Draw - skips them there)
function limbs_draw_ranged_arms_over_player(player) {
    if (!instance_exists(player)) return;
    var blend = (player.hurt_flash > 0) ? c_red : c_white;
    var slots = ["arm_l", "arm_r"];
    for (var i = 0; i < array_length(slots); i++) {
        var limb = variable_instance_get(player, slots[i]);
        if (!instance_exists(limb)) continue;
        if (!limb_ranged_aim_crosses_player(player, limb)) continue;
        limb_draw_ranged_limb(limb, blend);
    }
}

function limb_aim_direction(from_x, from_y) {
    return point_direction(from_x, from_y, mouse_x, mouse_y);
}

// shoulder pivot = top-left corner of the sprite bbox
function limb_ranged_grip_local(spr) {
    return { x: sprite_get_bbox_left(spr), y: sprite_get_bbox_top(spr) };
}

function limb_ranged_muzzle_local(spr) {
    return {
        x: (sprite_get_bbox_left(spr) + sprite_get_bbox_right(spr)) * 0.5,
        y: sprite_get_bbox_bottom(spr),
    };
}

function limb_ranged_origin_for_grip(grip_x, grip_y, spr, sx, sy, ang, gx, gy) {
    var ox = sprite_get_xoffset(spr);
    var oy = sprite_get_yoffset(spr);
    var lx = (gx - ox) * sx;
    var ly = (gy - oy) * sy;
    var len = point_distance(0, 0, lx, ly);
    var ld = point_direction(0, 0, lx, ly);
    return {
        x: grip_x - lengthdir_x(len, ld + ang),
        y: grip_y - lengthdir_y(len, ld + ang),
    };
}

function limb_ranged_local_to_world(origin_x, origin_y, spr, sx, sy, ang, lx, ly) {
    var ox = sprite_get_xoffset(spr);
    var oy = sprite_get_yoffset(spr);
    var dx = (lx - ox) * sx;
    var dy = (ly - oy) * sy;
    var len = point_distance(0, 0, dx, dy);
    var ld = point_direction(0, 0, dx, dy);
    return {
        x: origin_x + lengthdir_x(len, ld + ang),
        y: origin_y + lengthdir_y(len, ld + ang),
    };
}

// figure out rotation + draw pos so grip stays on socket and barrel points at cursor
function limb_ranged_weapon_solve(grip_x, grip_y, spr, scale, flip_y_prev = undefined) {
    grip_y += LIMB_RANGED_RAISE_Y;
    var aim = limb_aim_direction(grip_x, grip_y);
    var flip = (aim > 90 && aim < 270); // aiming left half of the circle
    if (!is_undefined(flip_y_prev)) {
        // don't flicker flip when aim is near straight up/down
        if (abs(aim - 90) < LIMB_RANGED_AIM_DEADZONE || abs(aim - 270) < LIMB_RANGED_AIM_DEADZONE) {
            flip = flip_y_prev;
        }
    }
    var ang = aim - LIMB_RANGED_REST_TIP_DIR + 180; // sprite "rest" points down - add 180 to aim out
    var sx = scale;
    var sy = scale;
    if (flip) {
        ang = aim + LIMB_RANGED_REST_TIP_DIR + 180;
        sy = -scale; // mirror art vertically when aiming left
    }
    var grip = limb_ranged_grip_local(spr);
    var origin = limb_ranged_origin_for_grip(grip_x, grip_y, spr, sx, sy, ang, grip.x, grip.y);
    var muzzle = limb_ranged_muzzle_local(spr);
    var tip = limb_ranged_local_to_world(origin.x, origin.y, spr, sx, sy, ang, muzzle.x, muzzle.y);
    return {
        aim: aim,
        flip_y: flip,
        angle: ang,
        sx: sx,
        sy: sy,
        draw_x: origin.x,
        draw_y: origin.y,
        muzzle_x: tip.x,
        muzzle_y: tip.y,
    };
}

function limb_draw_ranged_weapon(spr, subimg, pose, blend) {
    draw_sprite_ext(spr, subimg, pose.draw_x, pose.draw_y, pose.sx, pose.sy, pose.angle, blend, 1);
}

// Arms: mouse buttons (labels on HUD). Legs: Shift / Space.
function limb_arm_slot_key_held(slot) {
    if (slot == "arm_l") return mouse_check_button(mb_left);
    if (slot == "arm_r") return mouse_check_button(mb_right);
    return false;
}

function limb_arm_slot_key_pressed(slot) {
    if (slot == "arm_l") return mouse_check_button_pressed(mb_left);
    if (slot == "arm_r") return mouse_check_button_pressed(mb_right);
    return false;
}

function limb_leg_slot_key_held(slot) {
    if (slot == "leg_l") return keyboard_check(vk_shift);
    if (slot == "leg_r") return keyboard_check(vk_space);
    return false;
}

function limb_leg_slot_key_pressed(slot) {
    if (slot == "leg_l") return keyboard_check_pressed(vk_shift);
    if (slot == "leg_r") return keyboard_check_pressed(vk_space);
    return false;
}

function limb_ranged_spawn_projectile(player, limb, proj_obj, speed, damage) {
    var pose = limb_ranged_weapon_solve(limb.shoulder_x, limb.shoulder_y,
        limb.sprite_index, limb.arm_scale, limb.ranged_flip_y);
    limb.ranged_flip_y = pose.flip_y;
    limb.ranged_weapon_pose = pose;
    var proj = instance_create_depth(pose.muzzle_x, pose.muzzle_y, player.depth - 2, proj_obj);
    proj.direction = pose.aim;
    proj.bolt_speed = speed;
    proj.speed = 0; // we move with bolt_speed in Step so pause doesn't break velocity
    proj.hspeed = 0;
    proj.vspeed = 0;
    proj.damage = damage;
    return proj;
}

function limb_loadout_init(player) {
    if (!variable_instance_exists(player, "limb_loadout")) player.limb_loadout = {};
    if (!variable_instance_exists(player, "limb_mode")) player.limb_mode = "default";
    var slots = limb_all_slots();
    for (var i = 0; i < array_length(slots); i++) {
        var s = slots[i];
        if (!variable_struct_exists(player.limb_loadout, s)) {
            player.limb_loadout[$ s] = { sprite: -1, scale: 1, id: "" };
        }
    }
}

function limb_loadout_get(player, slot) {
    limb_loadout_init(player);
    return player.limb_loadout[$ slot];
}

function limb_slot_has(player, slot, sprite_name) {
    return limb_get_equipped_id(player, slot) == sprite_name;
}

function limb_slot_has_any(player, slot, sprite_names) {
    for (var i = 0; i < array_length(sprite_names); i++) {
        if (limb_slot_has(player, slot, sprite_names[i])) return true;
    }
    return false;
}

// trust loadout data over the limb instance (instance can lag behind)
function limb_get_equipped_id(player, slot) {
    var e = limb_loadout_get(player, slot);
    if (e.sprite != -1 && sprite_exists(e.sprite) && e.id != "") return e.id;
    if (e.sprite != -1 && sprite_exists(e.sprite)) return sprite_get_name(e.sprite);
    if (!variable_instance_exists(player, slot)) return "";
    var l = variable_instance_get(player, slot);
    if (instance_exists(l)) return l.equipped;
    return "";
}

// save to loadout + swap sprite on the limb object (catalog_id if name != sprite name)
function limb_equip(player, slot, sprite, scale = undefined, catalog_id = undefined) {
    if (is_undefined(scale)) scale = limb_slot_scale(slot);
    if (!sprite_exists(sprite)) { show_debug_message("limb_equip: not a sprite"); return false; }
    if (!variable_instance_exists(player, slot)) { show_debug_message("limb_equip: no slot " + string(slot)); return false; }
    var l = variable_instance_get(player, slot);
    if (!instance_exists(l)) return false;

    var limb_id = catalog_id;
    if (is_undefined(catalog_id) || catalog_id == "") limb_id = sprite_get_name(sprite);

    limb_loadout_init(player);
    var prev_id = player.limb_loadout[$ slot].id;
    player.limb_loadout[$ slot] = {
        sprite: sprite,
        scale: scale,
        id: limb_id,
    };
    l.equip_sprite(sprite, scale);
    l.equipped = limb_id;
    var _quiet = variable_global_exists("limb_silent") && global.limb_silent;
    if (!_quiet) limb_play(limb_id, "equip");
    var _inv = variable_global_exists("limb_inventory_paused") && global.limb_inventory_paused;
    if (!_quiet && !_inv && prev_id != limb_id && limb_id != "spr_arm_default" && limb_id != "spr_leg_default" && limb_id != "base" && limb_id != "") juice_equip_fx(l);
    limb_loop_set(player, slot, limb_id);
    limbs_limb_on_equipped_id(l, limb_id);
    if (limb_id != "spr_arm_default" && limb_id != "spr_leg_default" && limb_id != "base" && limb_id != "") {
        player.limbs_on = true;
    }
    limbs_refresh_move_speed(player);
    return true;
}

// string id -> sprite index (switch so GM always finds registered art)
function limb_catalog_sprite(sprite_name) {
    switch (sprite_name) {
        case "spr_arm_tentacle": return spr_arm_tentacle;
        case "spr_arm_gun": return spr_arm_gun;
        case "spr_arm_flower": return spr_arm_flower;
        case "spr_giant_toothpick": return spr_giant_toothpick;
        case "spr_arm_metal": return spr_arm_metal;
        case "spr_arm_shield": return spr_arm_shield;
        case "spr_arm_wizard_arm": return spr_arm_wizard_arm;
        case "spr_arm_default": return spr_arm_default;
        case "spr_leg_muscle": return spr_leg_muscle;
        case "spr_leg_goop": return spr_leg_goop;
        case "spr_leg_sonic": return spr_leg_sonic;
        case "spr_leg_spring":
        case "spr_leg_hook": return spr_leg_hook;
        case "spr_wheel": return spr_wheel;
        case "spr_leg_default": return spr_leg_default;
        default:
            var a = asset_get_index(sprite_name);
            return (a != -1 && sprite_exists(a)) ? a : -1;
    }
}

function limb_equip_named(player, slot, sprite_name, scale = undefined) {
    var s = limb_catalog_sprite(sprite_name);
    if (s == -1) { show_debug_message("limb_equip_named: no sprite called " + string(sprite_name)); return false; }
    return limb_equip(player, slot, s, scale, sprite_name);
}

// push saved loadout back onto limb instances (after P toggle etc)
function limb_loadout_apply(player) {
    limb_loadout_init(player);
    var slots = limb_all_slots();
    for (var i = 0; i < array_length(slots); i++) {
        var s = slots[i];
        var e = player.limb_loadout[$ s];
        if (e.sprite != -1 && sprite_exists(e.sprite)) {
            var cid = (e.id != "") ? e.id : undefined;
            limb_equip(player, s, e.sprite, e.scale, cid);
        }
    }
}

function limb_unequip(player, slot) {
    if (!variable_instance_exists(player, slot)) return;
    var l = variable_instance_get(player, slot);
    limb_loop_set(player, slot, "");
    if (instance_exists(l)) {
        l.unequip();
        limb_loadout_init(player);
        player.limb_loadout[$ slot] = {
            sprite: l.base_sprite,
            scale: l.base_scale,
            id: sprite_get_name(l.base_sprite),
        };
    }
}

function limb_unequip_all(player) {
    var slots = limb_all_slots();
    for (var i = 0; i < array_length(slots); i++) limb_unequip(player, slots[i]);
}

// normal game start limbs
function limb_equip_default_loadout(player) {
    limb_equip(player, "arm_l", spr_arm_default, LIMB_ARM_SCALE);
    limb_equip(player, "arm_r", spr_arm_default, LIMB_ARM_SCALE);
    limb_equip(player, "leg_l", spr_leg_default, LIMB_LEG_SCALE);
    limb_equip(player, "leg_r", spr_leg_default, LIMB_LEG_SCALE);
    player.limb_mode = "default";
}

// wild loadout for testing - hit P to swap with default
function limb_equip_prototype_loadout(player) {
    limb_equip(player, "arm_l", spr_arm_tentacle, LIMB_ARM_SCALE);
    limb_equip(player, "arm_r", spr_arm_wizard_arm, LIMB_ARM_SCALE);
    limb_equip(player, "leg_l", spr_leg_muscle, LIMB_LEG_SCALE);
    limb_equip(player, "leg_r", spr_leg_sonic, LIMB_LEG_SCALE);
    player.limb_mode = "prototype";
    limb_inventory_grant_all(player);
}

function limb_prototype_toggle(player) {
    limb_loadout_init(player);
    if (player.limb_mode == "prototype") {
        limb_equip_default_loadout(player);
    } else {
        limb_equip_prototype_loadout(player);
    }
}

// equip from shift inventory (click stash -> box)
function limb_inventory_activate(player, slot, sprite_name, scale = undefined) {
    return limb_equip_named(player, slot, sprite_name, scale);
}

function limb_ui_catalog() {
    return [
        { id: "spr_arm_tentacle", kind: "arm" },
        { id: "spr_arm_gun", kind: "arm" },
        { id: "spr_arm_flower", kind: "arm" },
        { id: "spr_giant_toothpick", kind: "arm" },
        { id: "spr_arm_metal", kind: "arm" },
        { id: "spr_arm_shield", kind: "arm" },
        { id: "spr_arm_wizard_arm", kind: "arm" },
        { id: "spr_arm_default", kind: "arm" },
        { id: "spr_leg_muscle", kind: "leg" },
        { id: "spr_leg_goop", kind: "leg" },
        { id: "spr_leg_sonic", kind: "leg" },
        { id: "spr_leg_spring", kind: "leg" },
        { id: "spr_wheel", kind: "leg" },
        { id: "spr_leg_default", kind: "leg" },
    ];
}

function limb_slot_kind(slot) {
    return (string_pos("arm", slot) > 0) ? "arm" : "leg";
}

function limb_inventory_init(player) {
    if (!variable_instance_exists(player, "limb_inventory")) player.limb_inventory = [];
}

function limb_inventory_owns(player, sprite_id) {
    limb_inventory_init(player);
    return array_contains(player.limb_inventory, sprite_id);
}

function limb_inventory_grant_all(player) {
    limb_inventory_init(player);
    player.limb_inventory = [];
    var cat = limb_ui_catalog();
    for (var i = 0; i < array_length(cat); i++) {
        if (limb_catalog_sprite(cat[i].id) == -1) continue;
        array_push(player.limb_inventory, cat[i].id);
    }
    global.limb_unlocked = variable_clone(player.limb_inventory);   // P cheat unlocks everything for the run
}

// ---------------------------------------------------------------------------------------------
// LIMB SOUNDS - just drop files in _sounds_drop/ and run  python3 _tools/import_sounds.py
// Naming (no code needed):  snd_<limb id without "spr_">_<event>
//   events: equip, use          e.g. snd_arm_tentacle_use, snd_leg_goop_equip, snd_wheel_use
// Generic fallbacks if a limb has none:  snd_limb_equip, snd_limb_use
// Missing sound = silent, never an error.
// ---------------------------------------------------------------------------------------------
#macro LIMB_SOUND_DEBUG true   // prints what every limb sound looks for into the Output window; set false when it works

function limb_sound(_id, _event) {
    var base = string_replace(string(_id), "spr_", "");
    var name = "snd_" + base + "_" + _event;
    var a = asset_get_index(name);
    if (a != -1 && audio_exists(a)) {
        if (LIMB_SOUND_DEBUG) show_debug_message("[sound] " + name + " -> playing");
        return a;
    }
    var fb = "snd_limb_" + _event;
    a = asset_get_index(fb);
    if (a != -1 && audio_exists(a)) {
        if (LIMB_SOUND_DEBUG) show_debug_message("[sound] " + name + " not found, playing fallback " + fb);
        return a;
    }
    if (LIMB_SOUND_DEBUG) show_debug_message("[sound] " + name + " not found (and no " + fb + ") - silent");
    return -1;
}

// once at startup: lists every limb sound the game can see
function limb_sound_report() {
    if (!LIMB_SOUND_DEBUG) return;
    var names = ["arm_default","arm_tentacle","arm_gun","arm_metal","arm_shield","arm_wizard_arm","leg_default","leg_muscle","leg_goop","leg_hook","leg_spring","leg_sonic","wheel","limb"];
    var events = ["use","equip","loop","hit","death"];
    var found = 0;
    for (var i = 0; i < array_length(names); i++) {
        for (var e = 0; e < array_length(events); e++) {
            var n = "snd_" + names[i] + "_" + events[e];
            var a = asset_get_index(n);
            if (a != -1 && audio_exists(a)) { found += 1; show_debug_message("[sound] found " + n); }
        }
    }
    show_debug_message("[sound] startup: " + string(found) + " limb sounds found in the project" + ((found == 0) ? " - none imported, or the names are wrong" : ""));
}

function limb_play(_id, _event, _pitch_var = 0.08) {
    var s = limb_sound(_id, _event);
    if (s == -1) return -1;
    var h = audio_play_sound(s, 5, false);
    audio_sound_pitch(h, random_range(1 - _pitch_var, 1 + _pitch_var));
    return h;
}

// looping sound while a limb is equipped: name it  <limb>_loop  (e.g. leg_sonic_loop.wav). One loop per slot.
function limb_loop_set(_player, _slot, _id) {
    if (!variable_instance_exists(_player, "limb_loops")) _player.limb_loops = {};
    var old = _player.limb_loops[$ _slot];
    if (!is_undefined(old)) {
        if (old.id == _id) return; // same limb re-applied - keep it playing
        audio_stop_sound(old.h);
        _player.limb_loops[$ _slot] = undefined;
    }
    if (_id == "") return;
    var a = asset_get_index("snd_" + string_replace(string(_id), "spr_", "") + "_loop");
    if (a == -1 || !audio_exists(a)) return;
    _player.limb_loops[$ _slot] = { id: _id, h: audio_play_sound(a, 4, true) };
}

// sound that loops only WHILE an ability is held (e.g. metal zap): name it  <limb>_hold  (arm_metal_hold.wav)
function limb_hold_start(_inst, _id) {
    if (variable_instance_exists(_inst, "hold_snd") && _inst.hold_snd != -1) return; // already playing
    var name = "snd_" + string_replace(string(_id), "spr_", "") + "_hold";
    var a = asset_get_index(name);
    if (a == -1 || !audio_exists(a)) {
        if (LIMB_SOUND_DEBUG) show_debug_message("[sound] " + name + " not found - silent");
        return;
    }
    if (LIMB_SOUND_DEBUG) show_debug_message("[sound] " + name + " -> looping");
    _inst.hold_snd = audio_play_sound(a, 6, true);
}

function limb_hold_stop(_inst) {
    if (!variable_instance_exists(_inst, "hold_snd") || _inst.hold_snd == -1) return;
    audio_stop_sound(_inst.hold_snd);
    _inst.hold_snd = -1;
}


// ---------------------------------------------------------------------------------------------
// PROGRESSION - default arm + leg only. Each cleared room unlocks two random limbs (never repeats);
// rewards favor legs (see limb_unlock_room_reward). Unlocks and loadout carry across rooms.
// ---------------------------------------------------------------------------------------------
function limb_progress_reset() {
    global.limb_unlocked = ["spr_arm_default", "spr_leg_default"];
    global.limb_saved = undefined;
    global.limb_new = [];
}

function limb_progress_init() {
    if (!variable_global_exists("limb_unlocked")) limb_progress_reset();
}

function limb_is_unlocked(_id) {
    limb_progress_init();
    return array_contains(global.limb_unlocked, _id);
}

// unlock one random limb of this kind ("arm" / "leg"); returns its id, or "" if everything is unlocked
function limb_unlock_random(kind) {
    limb_progress_init();
    var pool = [];
    var cat = limb_ui_catalog();
    for (var i = 0; i < array_length(cat); i++) {
        if (cat[i].kind != kind) continue;
        if (limb_catalog_sprite(cat[i].id) == -1) continue;
        if (array_contains(global.limb_unlocked, cat[i].id)) continue;
        array_push(pool, cat[i].id);
    }
    if (array_length(pool) == 0) return "";
    var pick = pool[irandom(array_length(pool) - 1)];
    array_push(global.limb_unlocked, pick);
    return pick;
}

// Room clear: two random unlocks, weighted toward legs. global.limb_new lists them for the banner.
function limb_unlock_room_reward() {
    limb_progress_init();
    global.limb_new = [];
    if (random(1) < 0.65) {
        var a = limb_unlock_random("arm");
        var l = limb_unlock_random("leg");
        if (a != "") array_push(global.limb_new, a);
        if (l != "") array_push(global.limb_new, l);
    } else {
        var arm = limb_unlock_random("arm");
        if (arm != "") array_push(global.limb_new, arm);
        if (random(1) < 0.7) {
            var leg = limb_unlock_random("leg");
            if (leg != "") array_push(global.limb_new, leg);
            else {
                var arm2 = limb_unlock_random("arm");
                if (arm2 != "") array_push(global.limb_new, arm2);
            }
        } else {
            var arm2 = limb_unlock_random("arm");
            if (arm2 != "") array_push(global.limb_new, arm2);
        }
    }
}

function limb_progress_save(player) {
    if (!instance_exists(player)) return;
    limb_loadout_init(player);
    global.limb_saved = {};
    var slots = limb_all_slots();
    for (var i = 0; i < array_length(slots); i++) global.limb_saved[$ slots[i]] = player.limb_loadout[$ slots[i]].id;
}

function limb_progress_restore(player) {
    limb_progress_init();
    if (!is_struct(global.limb_saved)) return;
    global.limb_silent = true;
    var slots = limb_all_slots();
    for (var i = 0; i < array_length(slots); i++) {
        var _id = global.limb_saved[$ slots[i]];
        if (is_string(_id) && _id != "" && limb_is_unlocked(_id)) limb_equip_named(player, slots[i], _id);
    }
    global.limb_silent = false;
}

// the stash (shift inventory) holds exactly what you have unlocked
function limb_inventory_sync(player) {
    limb_progress_init();
    player.limb_inventory = variable_clone(global.limb_unlocked);
}

function limb_reward_banner_dismiss() {
    if (instance_exists(obj_game)) obj_game.reward_t = 0;
    if (variable_global_exists("limb_new")) global.limb_new = [];
}

// called when a room is finished (door opens, or the N debug skip): gives the reward once
function limb_room_complete(game) {
    if (game.reward_given) return;
    game.reward_given = true;
    limb_unlock_room_reward();
    game.reward_t = 480;
}
