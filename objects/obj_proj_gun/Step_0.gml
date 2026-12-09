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
juice_burst(x, y, make_color_rgb(255, 220, 110), 1, -1, 180, 0, 0.4, 6, 2);   // bullet trail
life -= 1;

if (life <= 0) instance_destroy();
if (place_meeting(x, y, obj_wall)) {
    juice_burst(x, y, make_color_rgb(255, 220, 110), 6, direction + 180, 60, 1, 3, 10, 2);
    instance_destroy();
}

var hit = instance_place(x, y, obj_enemy);
if (hit != noone) {
    juice_burst(x, y, make_color_rgb(255, 220, 110), 6, direction + 180, 60, 1, 3.5, 12, 2);
    juice_shake(0.1);
    hit.take_damage(damage, make_color_rgb(255, 220, 110), direction, "spr_arm_gun");
    instance_destroy();
}