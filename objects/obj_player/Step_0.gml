// Limb game - by Johann Varghese, Owen and team

//prototype - P grants player all 4 limbs, remove later
if (keyboard_check_pressed(ord("P"))) {
    limbs_prototype_grant(self);
    // simulates picking a limb up. Any sprite works: here the base right arm becomes the tentacle arm art.
    limb_equip(self, "arm_r", Sprite77, 1.5);
}
if (keyboard_check_pressed(ord("O"))) limb_unequip_all(self);      // test: back to the base character
// test equip — Owen arm/leg sprites (remove or replace with pickups later)
if (keyboard_check_pressed(ord("1"))) limb_equip_named(self, "arm_l", "spr_arm_default");
if (keyboard_check_pressed(ord("2"))) limb_equip_named(self, "arm_r", "spr_arm_gun");
if (keyboard_check_pressed(ord("3"))) limb_equip_named(self, "arm_l", "spr_arm_tentacle");
if (keyboard_check_pressed(ord("4"))) limb_equip_named(self, "arm_r", "spr_arm_wizard_arm");
if (keyboard_check_pressed(ord("5"))) limb_equip_named(self, "leg_l", "spr_leg_muscle");
if (keyboard_check_pressed(ord("6"))) limb_equip_named(self, "leg_r", "spr_leg_sonic");
if (keyboard_check_pressed(ord("7"))) limb_equip_named(self, "leg_r", "spr_wheel");

//Spring (Z) overrides normal walk for short invuln arc
if(limbs_spring_step(self)) {
	if (invuln > 0) invuln -= 1;
	if (hurt_flash > 0) hurt_flash -=1;
	depth = -bbox_bottom;
	limbs_step(self)
	exit;
}



// ---- input: WASD ----
var ix = keyboard_check(ord("D")) - keyboard_check(ord("A"));
var iy = keyboard_check(ord("S")) - keyboard_check(ord("W"));

// normalize so diagonals aren't faster
var len = point_distance(0, 0, ix, iy);
if (len > 0) {
    ix /= len;
    iy /= len;
    facing = round(point_direction(0, 0, ix, iy) / 45) mod 8;
}

// accelerate toward the target velocity, or apply friction when no key is held
hsp = approach(hsp, ix * max_speed, (ix != 0) ? accel : fric);
vsp = approach(vsp, iy * max_speed, (iy != 0) ? accel : fric);

move_collide();

// face left / right from horizontal input (limbs mirror their slots)
if (ix != 0) { side = sign(ix); }
walk_t += point_distance(0, 0, hsp, vsp) * 0.12;
idle_t += 0.05;

// ---- punch: J, space or left click, toward the mouse. Arms alternate. ----
if (punch_cd > 0) punch_cd -= 1;
var want_punch = keyboard_check_pressed(ord("J")) || keyboard_check_pressed(vk_space) || mouse_check_button_pressed(mb_left);
if (want_punch && punch_cd <= 0) {
    var aim = point_direction(x, y, mouse_x, mouse_y);
    if (!(mouse_check_button_pressed(mb_left)) && len > 0) aim = point_direction(0, 0, ix, iy);   // keys punch the way you walk
    var h = (next_arm == 0) ? arm_l : arm_r;
    if (!h.is_punching()) {
        h.start_punch(aim);
        next_arm = 1 - next_arm;
        punch_cd = 14;
        var ax = lengthdir_x(1, aim);
        if (ax < -0.1) side = -1;
        else if (ax > 0.1) side = 1;
    }
}
side_face = side;

if (invuln > 0) invuln -= 1;
if (hurt_flash > 0) hurt_flash -= 1;
depth = -bbox_bottom;       // walk behind tall props, in front of short ones

limbs_step(self);
