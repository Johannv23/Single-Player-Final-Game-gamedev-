// Limb game - by Johann Varghese, Owen and Ben

// A limb is its own object that follows a slot on the player, so it looks like part of one body
// but is separate: it can punch, be swapped, or later get its own behaviour.
// Parent of obj_limb_head / _arm_l / _arm_r / _leg_l / _leg_r. obj_player passes {owner: id} when it creates them;
// each child sets kind ("head" / "arm" / "leg"), slot_x, slot_y, side (-1 left, 1 right) and its sprite in its own Create.
if (!variable_instance_exists(id, "owner")) owner = noone;
if (!variable_instance_exists(id, "kind")) kind = "arm";
if (!variable_instance_exists(id, "slot_x")) slot_x = 0;
if (!variable_instance_exists(id, "slot_y")) slot_y = 0;
if (!variable_instance_exists(id, "side")) side = 1;
element = "none";           // later: "fire" / "water" for the elemental shader

state = "rest";             // "rest" follows the slot, "punch" shoots out and comes back
punch_t = 0;
punch_dir = 0;
punch_hit = [];             // enemies already hit by this punch
follow = 0.4;               // 0..1, how snappily the limb catches up to its slot (1 = glued)

// ---- punch tuning (frames) ----
punch_out = 5;              // frames to reach full extension
punch_hold = 3;
punch_back = 8;
punch_reach = 28;           // pixels the arm slides out from the shoulder
punch_damage = 10;
punch_knock = 8;

shoulder_x = 0;             // where the placeholder arm / leg line starts (set in End Step)
shoulder_y = 0;

function start_punch(_dir) {
    state = "punch";
    punch_t = 0;
    punch_dir = _dir;
    punch_hit = [];
}

function is_punching() {
    return state == "punch";
}

// children call this at the end of their Create to start on their slot
function snap_to_slot() {
    if (instance_exists(owner)) { x = owner.x + slot_x * owner.side; y = owner.y + slot_y; }
}

arm_scale = 1;              // how big the arm art is drawn (1 = as drawn)

// ---- equipping (see scr_equip) ----
equipped = "base";
base_sprite = sprite_index;     // the placeholder limb this object started with
base_scale = 1;                 // children set this after choosing their scale

function equip_sprite(_sprite, _scale) {
    sprite_index = _sprite;
    image_index = 0;
    image_speed = 1;            // play the sprite's own idle animation at its own speed
    arm_scale = _scale;
    equipped = sprite_get_name(_sprite);
}

function unequip() {
    sprite_index = base_sprite;
    image_index = 0;
    arm_scale = base_scale;
    equipped = "base";
}
