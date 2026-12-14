// Limb game - by Johann Varghese, Owen and Ben

if (game_paused()) exit;

if (hit_flash > 0) hit_flash -= 1;
if (goop_t > 0) goop_t -= 1;
sq_x = lerp(sq_x, 1, 0.3);   // squash pops back
sq_y = lerp(sq_y, 1, 0.3);
if (stun > 0) {              // zapped - frozen in place, jittering
    stun -= 1;
    if (stun mod 2 == 0) sq_x = 1.12;
} else if (instance_exists(obj_player)) {

var tx = obj_player.x, ty = obj_player.y;

// mp_grid path to player (~1 Hz replan)
path_t -= 1;
if (path_t <= 0 && obj_game.grid != -1) {
    path_t = 25 + irandom(10);
    path_ok = mp_grid_path(obj_game.grid, mypath, x, y, obj_player.x, obj_player.y, true);
    path_i = 1;
}
if (path_ok && path_i < path_get_number(mypath)) {
    tx = path_get_point_x(mypath, path_i);
    ty = path_get_point_y(mypath, path_i);
    if (point_distance(x, y, tx, ty) < 6) path_i += 1;
}

var hold = (variable_instance_exists(id, "hold_range")) ? hold_range : -1;
var dist_p = point_distance(x, y, obj_player.x, obj_player.y);
if (hold < 0 || dist_p > hold) {
    var dir = point_direction(x, y, tx, ty);
    var mx = lengthdir_x(move_speed, dir);
    var my = lengthdir_y(move_speed, dir);
    if (!place_meeting(x + mx, y, obj_wall)) x += mx;
    if (!place_meeting(x, y + my, obj_wall)) y += my;
}

// touch damage + brief player invuln
if (place_meeting(x, y, obj_player) && obj_player.invuln <= 0 && !game_paused()) {
    obj_player.hp -= touch_damage;
    if (obj_player.hp <= 0) { obj_player.hp = 0; obj_player.dead = true; }
    obj_player.invuln = 40;
    obj_player.hurt_flash = 12;
    audio_play_sound(snd_player_hit, 0, false);
}

} else if (!instance_exists(obj_player)) {
    enemy_eject_from_walls(self);
    depth = -bbox_bottom;
    exit;
}

enemy_eject_from_walls(self);
depth = -bbox_bottom;
