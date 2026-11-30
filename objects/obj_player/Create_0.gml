// Limb game - by Johann Varghese, Owen and team

// ---- tuning (the camera shows 640x352 at 2x, so 1 world pixel = 2 screen pixels) ----
max_speed = 2.5;        // pixels per frame at full speed
accel     = 0.4;        // how fast we speed up (~6 frames to full speed)
fric      = 0.35;       // how fast we slow down with no input

// ---- state ----
hsp = 0;                // horizontal speed
vsp = 0;                // vertical speed
x_rem = 0;              // sub-pixel remainders carried by move_collide()
y_rem = 0;
facing = 6;             // 0-7, one step per 45 degrees: 0 right, 2 up, 4 left, 6 down

max_hp = 100;
hp = max_hp;
invuln = 0;             // frames of grace after a hit
hurt_flash = 0;

// the 32x32 box is only the collision mask: the character has no torso, so it is not drawn
mask_index = spr_box;

// ---- limbs (head, two hands, two feet) ----
side = 1;               // 1 = facing right, -1 = facing left: mirrors the limb slots
side_face = 1;
walk_t = 0;             // walk cycle clock, runs with speed
idle_t = 0;             // slow breathing clock
punch_cd = 0;
next_hand = 0;          // alternate left / right hand
limbs = [];
function add_limb(_kind, _sx, _sy, _side) {
    var l = instance_create_depth(x, y, depth, obj_limb, {owner: id, kind: _kind, slot_x: _sx, slot_y: _sy, side: _side});
    array_push(limbs, l);
    return l;
}
head   = add_limb("head", 0, -14, 1);
hand_l = add_limb("hand", -17, -1, -1);
hand_r = add_limb("hand", 17, -1, 1);
foot_l = add_limb("foot", -7, 13, -1);
foot_r = add_limb("foot", 7, 13, 1);


//limb prototype (no body visuals yet)
limbs_init(self);
