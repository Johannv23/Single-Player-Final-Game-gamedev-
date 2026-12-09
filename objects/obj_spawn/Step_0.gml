// Limb game - by Johann Varghese, Owen and team

if (game_paused()) exit;

spawn_sec_left -= 1;
if (spawn_sec_left > 0) exit;
spawn_sec_left = spawn_tick_frames();

if (!instance_exists(obj_player)) exit;
if (point_distance(x, y, obj_player.x, obj_player.y) < spawn_min_dist) exit;

// one enemy per tick per spawner (queue blocks duplicate x/y — do not roll grunt then fire then water)
if (spawn_chance_roll(SPAWN_CHANCE_GRUNT)) {
    spawn_queue_enemy(obj_enemy_grunt);
} else if (spawn_chance_roll(SPAWN_CHANCE_ELEMENT)) {
    if (random(1) < SPAWN_ELEMENT_FIRE_CHANCE)
        spawn_queue_enemy(obj_enemy_fire);
    else
        spawn_queue_enemy(obj_enemy_water);
}