	// art faces right, origin on shoulder/hip; (x,y) is the socket

if (!instance_exists(owner)) exit;
if (limbs_limb_hook_hidden(owner, self)) exit;

var slot = (side < 0) ? "arm_l" : "arm_r";
if (kind == "arm" && tentacle_active > 0 && limb_slot_has(owner, slot, "spr_arm_tentacle")) {
    limbs_tentacle_swing_draw_limb(owner, self, tentacle_active);
    exit;
}

var blend = c_white;
if (owner.hurt_flash > 0) blend = c_red;

if (kind == "arm" && equipped == "spr_giant_toothpick" && state == "punch") {
    limb_draw_sprite(x, y, sprite_index, image_index, side, 1, arm_scale, 0, blend);
    limbs_toothpick_draw(owner, self);
    exit;
}

if (kind == "arm" && limb_arm_uses_aim_pose(self)) {
    // cross-body arms draw again on obj_player so they sit on top of torso
    if (!limb_ranged_aim_crosses_player(owner, self)) {
        limb_draw_ranged_limb(self, blend);
    }
} else {
    limb_draw_sprite(x, y, sprite_index, image_index, side, 1, arm_scale, 0, blend);
}

if (kind == "arm" && state == "punch" && global.show_hitboxes) {
    draw_set_color(c_red);
    draw_circle(x, y, 9, true);
    draw_set_color(c_white);
}