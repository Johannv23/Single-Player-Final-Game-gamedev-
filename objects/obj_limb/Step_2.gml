// Limb game - by Johann Varghese, Owen and team

// End Step, so the limb sits on its slot after the player has moved this frame.
if (!instance_exists(owner)) { instance_destroy(); exit; }
if (game_paused()) exit;

// left sockets use negative slot_x - doesn't flip when player turns
var sx = owner.x + slot_x;
var sy = owner.y + slot_y;

if (kind == "leg") {
    var move = point_distance(0, 0, owner.hsp, owner.vsp);
    if (move > 0.1) {
        var leg_phase = owner.walk_t + (side < 0 ? 0 : pi);
        sy += sin(leg_phase) * 3;
    }
}

shoulder_x = sx;
shoulder_y = sy;

var toothpick = (kind == "arm" && equipped == "spr_giant_toothpick");

if (state == "rest") {
    x = sx;
    y = sy;
} else if (toothpick) {
    punch_t += 1;
    x = sx;
    y = sy;
    var ext = limbs_toothpick_punch_extent(self);
    if (punch_t <= punch_out + punch_hold) {
        var tip_x = owner.x + lengthdir_x(punch_reach * ext, punch_dir);
        var tip_y = owner.y + lengthdir_y(punch_reach * ext, punch_dir);
        var hits = ds_list_create();
        collision_circle_list(tip_x, tip_y, TOOTHPICK_HIT_RADIUS, obj_enemy, false, true, hits, false);
        for (var i = 0; i < ds_list_size(hits); i++) {
            var e = hits[| i];
            if (array_contains(punch_hit, e)) continue;
            array_push(punch_hit, e);
            if (punch_knock > 0 && instance_exists(e)) {
                var kx = lengthdir_x(punch_knock, punch_dir);
                var ky = lengthdir_y(punch_knock, punch_dir);
                if (!place_meeting(e.x + kx, e.y, obj_wall)) e.x += kx;
                if (!place_meeting(e.x, e.y + ky, obj_wall)) e.y += ky;
            }
            e.take_damage(punch_damage, TOOTHPICK_HIT_COL, punch_dir, "spr_giant_toothpick");
            juice_burst(tip_x, tip_y, TOOTHPICK_HIT_COL, 12, punch_dir + 180, 40, 2, 5, 14, 2.5);
            juice_shake(0.35);
            juice_hitstop(4);
        }
        ds_list_destroy(hits);
    }
    if (punch_t >= punch_out + punch_hold + punch_back) state = "rest";
} else {
    // punch (arms only): the arm slides out along punch_dir from the shoulder, holds, then comes back
    punch_t += 1;
    var total = punch_out + punch_hold + punch_back;
    var ext;
    if (punch_t <= punch_out) ext = punch_t / punch_out;
    else if (punch_t <= punch_out + punch_hold) ext = 1;
    else ext = 1 - (punch_t - punch_out - punch_hold) / punch_back;
    ext = clamp(ext, 0, 1);
    x = sx + lengthdir_x(punch_reach * ext, punch_dir);
    y = sy + lengthdir_y(punch_reach * ext, punch_dir);
    if (ext > 0.15 && ext < 1) juice_ghost(sprite_index, image_index, x, y, limb_draw_xscale(side, 1, arm_scale), arm_scale, 0, c_white, 7, false, true);

    if (punch_t <= punch_out + punch_hold) {
        var hits = ds_list_create();
        collision_circle_list(x, y, 9, obj_enemy, false, true, hits, false);
        for (var i = 0; i < ds_list_size(hits); i++) {
            var e = hits[| i];
            if (array_contains(punch_hit, e)) continue;
            array_push(punch_hit, e);
            e.take_damage(punch_damage, c_white, punch_dir, "spr_arm_default");
            juice_shake(0.22);
            juice_hitstop(2);
            if (instance_exists(e)) {
                var kx = lengthdir_x(punch_knock, punch_dir), ky = lengthdir_y(punch_knock, punch_dir);
                if (!place_meeting(e.x + kx, e.y, obj_wall)) e.x += kx;
                if (!place_meeting(e.x, e.y + ky, obj_wall)) e.y += ky;
            }
        }
        ds_list_destroy(hits);
    }
    if (punch_t >= total) state = "rest";
}

if (kind == "arm" && limbs_gun_arm_slot(self) != "") {
    limbs_gun_anim_step(self);
}

if (kind == "arm" && limb_arm_uses_aim_pose(self)) {
    ranged_weapon_pose = limb_ranged_weapon_solve(shoulder_x, shoulder_y, sprite_index, arm_scale, ranged_flip_y);
    ranged_flip_y = ranged_weapon_pose.flip_y;
}

// draw order - legs tuck behind, ranged arms can jump in front when aiming across
if (kind == "leg") depth = owner.depth + 6;
else if (kind == "arm" && limb_arm_uses_aim_pose(self)) {
    depth = limb_ranged_draw_depth(owner, self);
} else if (kind == "arm") {
    depth = owner.depth + 3;
    if (state == "punch") depth = owner.depth + 2;
} else {
    depth = owner.depth + 3;
}
