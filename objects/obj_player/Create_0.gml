// Limb game - by Johann Varghese, Owen and Ben

// ---- tuning (scr_camera: cam_view_w 700 -> ~700×385 world, 1280×704 port, no stretch) ----
max_speed = 2.5;        // pixels per frame at full speed
accel     = 0.4;        // how fast we speed up (~6 frames to full speed)
fric      = 0.35;       // how fast we slow down with no input

// ---- state ----
hsp = 0;                // horizontal speed
vsp = 0;                // vertical speed
x_rem = 0;              // sub-pixel remainders carried by move_collide()
y_rem = 0;
facing = 6;             // 0-7, one step per 45 degrees: 0 right, 2 up, 4 left, 6 down

//max_hp = global.max_hp;
//hp = global.hp;
dead = false;
invuln = 0;             // frames of grace after a hit
hurt_flash = 0;

mask_index = spr_box;
sprite_index = spr_player;
image_speed = 1;

// ---- limbs (left/right arm, left/right leg); torso is spr_player on obj_player ----
side = 1;               // 1 = facing right, -1 = facing left: mirrors the limb slots
side_face = 1;
walk_t = 0;             // walk cycle clock, runs with speed
idle_t = 0;             // slow breathing clock
limbs = [];
function add_limb(obj) {
    var l = instance_create_depth(x, y, depth, obj, {owner: id});
    array_push(limbs, l);
    return l;
}
arm_l = add_limb(obj_limb_arm_l);
arm_r = add_limb(obj_limb_arm_r);
leg_l  = add_limb(obj_limb_leg_l);
leg_r  = add_limb(obj_limb_leg_r);

limbs_init(self);
limb_loadout_init(self);
limb_equip_default_loadout(self);
limb_progress_restore(self);   // unlocked limbs + loadout carry over from the previous room
limbs_refresh_move_speed(self);
