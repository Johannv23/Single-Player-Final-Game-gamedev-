// Limb game - by Johann Varghese, Owen and team

draw_set_color(c_black);
draw_set_alpha(0.3);
var sh = 11 * max(1, image_xscale);

draw_set_alpha(1);
draw_set_color(c_white);

var spr = sprite_index;
if (spr == -1 || !sprite_exists(spr)) spr = spr_enemy_box;
draw_sprite_ext(spr, image_index, x, y, image_xscale * sq_x, image_yscale * sq_y, image_angle, c_white, 1);

draw_hitbox(c_red);
