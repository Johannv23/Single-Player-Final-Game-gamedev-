// Limb game - by Johann Varghese, Owen and team

// A limb is its own object that follows a slot on the player, so it looks like part of one body
// but is separate: it can punch, be swapped, or later get its own behaviour.
// obj_player sets these before Create: owner, kind ("head" / "hand" / "foot"), slot_x, slot_y, side (-1 left, 1 right)
if (!variable_instance_exists(id, "owner")) owner = noone;
if (!variable_instance_exists(id, "kind")) kind = "hand";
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
punch_reach = 28;           // pixels from the shoulder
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

if (sprite_index == spr_limb_hand) {
    if (kind == "head") sprite_index = spr_limb_head;
    else if (kind == "foot") sprite_index = spr_limb_foot;
}
if (instance_exists(owner)) { x = owner.x + slot_x; y = owner.y + slot_y; }
