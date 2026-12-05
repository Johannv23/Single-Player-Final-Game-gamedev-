// Limb game - by Johann Varghese, Owen and team

// ---------------------------------------------------------------------------------------------
// LIMB EQUIP SYSTEM - works for ANY sprite, nothing here is tied to a particular limb.
//
//   limb_equip(player, "arm_r", spr_whatever);          // put any sprite on a slot
//   limb_equip(player, "arm_r", spr_whatever, 1.5);     // ...drawn at 1.5x
//   limb_equip_named(player, "leg_l", "spr_leg_sonic"); // same, but from a sprite NAME (what a pickup would store)
//   limb_unequip(player, "arm_r");  limb_unequip_all(player);   // back to the base character
//
// Slots are the player's limb variables: "head", "arm_l", "arm_r", "leg_l", "leg_r".
// Art rules (so any future limb attaches correctly with no extra code):
//   * draw ARMS as RIGHT arms, hanging from the shoulder; put the sprite's ORIGIN on the shoulder
//   * LEGS: origin on the hip (or wherever it should attach); the left side mirrors automatically
//   * draw at final size (scale 1). The idle animation is the sprite's own frames and speed.
// The left arm / leg mirrors the same art (obj_limb flips by side), so one sprite serves both sides.
// ---------------------------------------------------------------------------------------------

/// @desc Put any sprite on one of the player's limb slots. Returns true if it was equipped.
function limb_equip(_player, _slot, _sprite, _scale = 1) {
    if (!sprite_exists(_sprite)) { show_debug_message("limb_equip: not a sprite"); return false; }
    if (!variable_instance_exists(_player, _slot)) { show_debug_message("limb_equip: no slot " + string(_slot)); return false; }
    var l = variable_instance_get(_player, _slot);
    if (!instance_exists(l)) return false;
    l.equip_sprite(_sprite, _scale);
    return true;
}

/// @desc Same as limb_equip but takes the sprite's name, e.g. "spr_arm_tentacle".
function limb_equip_named(_player, _slot, _sprite_name, _scale = 1) {
    var s = asset_get_index(_sprite_name);
    if (s == -1 || !sprite_exists(s)) { show_debug_message("limb_equip_named: no sprite called " + string(_sprite_name)); return false; }
    return limb_equip(_player, _slot, s, _scale);
}

/// @desc Back to the base limb in one slot.
function limb_unequip(_player, _slot) {
    if (!variable_instance_exists(_player, _slot)) return;
    var l = variable_instance_get(_player, _slot);
    if (instance_exists(l)) l.unequip();
}

/// @desc Back to the base character.
function limb_unequip_all(_player) {
    var slots = ["head", "arm_l", "arm_r", "leg_l", "leg_r"];
    for (var i = 0; i < array_length(slots); i++) limb_unequip(_player, slots[i]);
}
