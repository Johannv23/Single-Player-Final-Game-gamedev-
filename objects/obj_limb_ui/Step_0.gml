// TAB inventory pause + UI step

limb_ui_sync_pause_flag();

if (inventory_open && inventory_needs_grant && instance_exists(obj_player)) {
    limb_inventory_sync(obj_player);
    inventory_needs_grant = false;
}

if (keyboard_check_pressed(vk_tab) && !(instance_exists(obj_game) && obj_game.victory)) {
    inventory_open = !inventory_open;
    global.limb_inventory_paused = inventory_open;
    limb_ui_set_projectiles_paused(inventory_open);
    if (!inventory_open) limb_progress_save(obj_player);   // stash loadout for next room
    if (inventory_open) {
        if (instance_exists(obj_player)) {
            limb_inventory_sync(obj_player);
            inventory_needs_grant = false;
        }
        limb_reward_banner_dismiss();
    }
}

if (inventory_open) {
    limb_ui_step(self);
}