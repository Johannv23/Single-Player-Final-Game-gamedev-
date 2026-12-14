// Limb game - by Johann Varghese, Owen and team

if (game_paused()) exit;
if (instance_exists(obj_game) && obj_game.wave_mode) exit;   // waves pick spawn points themselves

spawn_sec_left -= 1;
if (spawn_sec_left > 0) exit;
spawn_sec_left = spawn_tick_frames();

if (!instance_exists(obj_player)) exit;
if (point_distance(x, y, obj_player.x, obj_player.y) < spawn_min_dist) exit;

if (spawn_chance_roll(SPAWN_CHANCE_GRUNT)) {
    spawn_queue_enemy(obj_enemy_grunt);
}

if (spawn_chance_roll(SPAWN_CHANCE_FIRE)) {
    spawn_queue_enemy(obj_enemy_fire);
}
if (campaign_water_unlocked() && spawn_chance_roll(SPAWN_CHANCE_WATER)) {
    spawn_queue_enemy(obj_enemy_water);
}