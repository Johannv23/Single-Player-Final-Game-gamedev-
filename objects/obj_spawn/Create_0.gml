// Limb game - by Johann Varghese, Owen and team

// Invisible spawn point - rolls every second while the player is far enough away.
spawn_min_dist = 50;
spawn_sec_left = spawn_tick_frames();

// obj_game shows the red ring then spawns (respects enemy cap)
function spawn_queue_enemy(obj) {
    if (!instance_exists(obj_game)) return;
    if (instance_number(obj_enemy) >= obj_game.max_alive) return;
    for (var i = 0; i < array_length(obj_game.pending); i++) {
        var p = obj_game.pending[i];
        if (p.x == x && p.y == y) return;
    }
    array_push(obj_game.pending, { x: x, y: y, obj: obj, t: obj_game.warn_frames });
}