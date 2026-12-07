// Limb game - by Johann Varghese, Owen and team

event_inherited();

if (game_paused()) exit;

if (!instance_exists(obj_player)) exit;
if (shoot_cd > 0) {
    shoot_cd -= 1;
    exit;
}

var shoot_rng = variable_instance_exists(id, "shoot_range") ? shoot_range : 300;
if (point_distance(x, y, obj_player.x, obj_player.y) > shoot_rng) exit;

// aim slightly ahead of player movement + a little jitter
var lead = 16;
var tx = obj_player.x + obj_player.hsp * lead;
var ty = obj_player.y + obj_player.vsp * lead;
var aim = point_direction(x, y, tx, ty) + random_range(-10, 10);

var proj = instance_create_depth(x, y, depth - 1, obj_proj_wizard);
proj.direction = aim;
proj.bolt_speed = 5 * 0.25; // way slower than player wizard bolts
proj.speed = 0;
proj.hspeed = 0;
proj.vspeed = 0;
proj.damage = touch_damage;
proj.target_player = true;

shoot_cd = shoot_rate;