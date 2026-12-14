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
juice_burst(x, y, make_color_rgb(255, 120, 50), 2, -1, 180, 0, 0.8, 10, 3);   // fire trail

if (!target_player) {
    life -= 1;
    if (life <= 0) instance_destroy();
}
if (proj_meeting_stop_wall(x, y)) {
    if (!target_player) wizard_proj_splash(x, y, damage);
	var _snd = audio_play_sound(snd_proj_explode, 0, false);
	audio_sound_gain(_snd, 2, 0);
    instance_destroy();
    exit;
}

if (target_player) {
    var p = instance_place(x, y, obj_player);
    if (p != noone && p.invuln <= 0) {
        global.hp -= damage;
        if (global.hp <= 0) { global.hp = 0; p.dead = true; }
        p.invuln = 40;
        p.hurt_flash = 12;
		audio_play_sound(snd_player_hit, 0, false);
		var _snd = audio_play_sound(snd_proj_explode, 0, false);
		audio_sound_gain(_snd, 2, 0);
        instance_destroy();
    }
} else if (instance_place(x, y, obj_enemy) != noone) {
    wizard_proj_splash(x, y, damage);
	var _snd = audio_play_sound(snd_proj_explode, 0, false);
	audio_sound_gain(_snd, 2, 0);
    instance_destroy();
}