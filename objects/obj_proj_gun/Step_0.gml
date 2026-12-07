if (pause_bolt || game_paused()) {
    x = pause_bolt_x;
    y = pause_bolt_y;
    speed = 0;
    hspeed = 0;
    vspeed = 0;
    exit;
}

x += lengthdir_x(bolt_speed, direction);
y += lengthdir_y(bolt_speed, direction);
pause_bolt_x = x;
pause_bolt_y = y;
life -= 1;

if (life <= 0) instance_destroy();
if (place_meeting(x, y, obj_wall)) instance_destroy();

var hit = instance_place(x, y, obj_enemy);
if (hit != noone) {
    hit.take_damage(damage);
    instance_destroy();
}