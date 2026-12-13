limb_ui_sync_pause_flag();

if (inventory_open && inventory_needs_grant && instance_exists(obj_player)) {
    limb_inventory_sync(obj_player);
    inventory_needs_grant = false;
}

if (keyboard_check_pressed(vk_shift)) {
    inventory_open = !inventory_open;
    global.limb_inventory_paused = inventory_open;
    limb_ui_set_projectiles_paused(inventory_open);
    if (!inventory_open) limb_progress_save(obj_player);   // keep the equipped loadout for the next room
    if (inventory_open && instance_exists(obj_player)) {
        limb_inventory_sync(obj_player);
        inventory_needs_grant = false;
    }
}

if (inventory_open) {
    limb_ui_step(self);
}