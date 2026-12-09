// Limb game - by Johann Varghese, Owen and team

event_inherited();

if (game_paused()) exit;

var moved = point_distance(x, y, last_x, last_y) > 0.05;
if (fire_pose_t > 0) fire_pose_t -= 1;

image_speed = 0;
if (fire_pose_t > 0) {
    image_index = 1;
} else if (moved) {
    walk_anim_t += 1;
    image_index = 2 + (walk_anim_t div 10) mod 2;
} else {
    walk_anim_t = 0;
    image_index = 0;
}

last_x = x;
last_y = y;

if (!instance_exists(obj_player)) exit;
if (shoot_cd > 0) {
    shoot_cd -= 1;
    exit;
}

var shoot_rng = variable_instance_exists(id, "shoot_range") ? shoot_range : 300;
if (point_distance(x, y, obj_player.x, obj_player.y) > shoot_rng) exit;

var lead = 16;
var tx = obj_player.x + obj_player.hsp * lead;
var ty = obj_player.y + obj_player.vsp * lead;
var aim = point_direction(x, y, tx, ty) + random_range(-10, 10);

var proj = instance_create_depth(x, y, depth - 1, obj_proj_wizard);
proj.direction = aim;
proj.bolt_speed = 5 * 0.25;
proj.speed = 0;
proj.hspeed = 0;
proj.vspeed = 0;
proj.damage = touch_damage;
proj.target_player = true;

shoot_cd = shoot_rate;
fire_pose_t = max(18, round(shoot_rate * 0.22));