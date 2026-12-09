// Move
x += lengthdir_x(speed, direction);
y += lengthdir_y(speed, direction);
life -= 1;

if (life <= 0) instance_destroy();
if (place_meeting(x, y, obj_wall)) instance_destroy();

<<<<<<< Updated upstream
// Hit test from the PROJECTILE (not with obj_enemy)
var hit = instance_place(x, y, obj_enemy);
if (hit != noone) {
    hit.take_damage(damage);
=======
if (!target_player) {
    life -= 1;
    if (life <= 0) instance_destroy();
}
if (place_meeting(x, y, obj_wall)) {
    if (!target_player) wizard_proj_splash(x, y, damage);
    instance_destroy();
    exit;
}

if (target_player) {
    var p = instance_place(x, y, obj_player);
    if (p != noone && player_hurt(p, damage, x, y))
        instance_destroy();
} else if (instance_place(x, y, obj_enemy) != noone) {
    wizard_proj_splash(x, y, damage);
>>>>>>> Stashed changes
    instance_destroy();
}