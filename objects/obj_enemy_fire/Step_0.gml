// Limb game - by Johann Varghese, Owen and team

event_inherited();

if (game_paused()) exit;

var moved = point_distance(x, y, last_x, last_y) > 0.05;

// mirror when moving or aiming left (art faces right)
if (moved) face_dir = sign(x - last_x);
else if (instance_exists(obj_player) && abs(obj_player.x - x) > 1)
    face_dir = sign(obj_player.x - x);

var xmag = abs(image_xscale);
if (xmag < 0.01) xmag = 1;
image_xscale = xmag * face_dir;
image_yscale = abs(image_yscale);

if (fire_pose_t > 0) fire_pose_t -= 1;

image_speed = 0;
if (fire_pose_t > 0) {
    image_index = 2; // editor frame 3 — firing
} else if (moved) {
    walk_anim_t += 1;
    image_index = 3 + (walk_anim_t div 10) mod 2; // editor frames 4 & 5
} else {
    walk_anim_t = 0;
    idle_anim_t += 1;
    image_index = (idle_anim_t div 14) mod 2; // editor frames 1 & 2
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

var _spd = 5 * 0.25;
var _d = depth - 1;
var _half = variable_instance_exists(id, "spread_half_arc") ? spread_half_arc : 30;

var proj = instance_create_depth(x, y, _d, obj_proj_wizard);
proj.direction = aim;
proj.bolt_speed = _spd;
proj.speed = 0;
proj.hspeed = 0;
proj.vspeed = 0;
proj.damage = touch_damage;
proj.target_player = true;

var proj2 = instance_create_depth(x, y, _d, obj_proj_wizard);
proj2.direction = aim + random_range(-_half, _half);
proj2.bolt_speed = _spd;
proj2.speed = 0;
proj2.hspeed = 0;
proj2.vspeed = 0;
proj2.damage = touch_damage;
proj2.target_player = true;

shoot_cd = shoot_rate;
fire_pose_t = max(18, round(shoot_rate * 0.22));