// hold position while paused (inventory / hit-stop)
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
if (!flower_seed)
    juice_burst(x, y, hit_col, 1, -1, 180, 0, 0.4, 6, 2);
life -= 1;

if (life <= 0) instance_destroy();
if (proj_meeting_stop_wall(x, y)) {
    juice_burst(x, y, hit_col, flower_seed ? 4 : 6, direction + 180, 60, 1, 3, 10, 2);
    instance_destroy();
}

var hit = instance_place(x, y, obj_enemy);
if (hit != noone) {
    juice_burst(x, y, hit_col, flower_seed ? 5 : 6, direction + 180, 60, 1, 3.5, 12, 2);
    juice_shake(flower_seed ? 0.08 : 0.1);
    if (knockback > 0) {
        var kx = lengthdir_x(knockback, direction);
        var ky = lengthdir_y(knockback, direction);
        if (!place_meeting(hit.x + kx, hit.y, obj_wall)) hit.x += kx;
        if (!place_meeting(hit.x, hit.y + ky, obj_wall)) hit.y += ky;
    }
    hit.take_damage(damage, hit_col, direction, limb_src);
    instance_destroy();
}