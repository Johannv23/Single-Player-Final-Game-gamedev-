// Limb game - by Johann Varghese, Owen and team

if (game_paused()) exit;

glow = lerp(glow, is_open ? 1 : 0, 0.08);

if (instance_exists(obj_game) && obj_game.victory) exit;

// walk into an open door -> next room (last room: restart)
if (is_open && collision_rectangle(x1, y1, x2, y2 - 8, obj_player, false, true) != noone) {
    limb_progress_save(obj_player);
    if (room_next(room) != -1) room_goto_next(); else room_restart();
}
