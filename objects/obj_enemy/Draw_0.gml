// Limb game - by Johann Varghese, Owen and team

draw_set_color(c_black);
draw_set_alpha(0.3);
var sh = 11 * max(1, image_xscale);
draw_ellipse(x - sh, bbox_bottom - 5, x + sh, bbox_bottom + 2, false);
draw_set_alpha(1);
draw_set_color(c_white);
draw_sprite_ext(spr_enemy_box, 0, x, y, image_xscale, image_yscale, 0, (hit_flash > 0) ? c_white : col, 1);
draw_hitbox(c_red);
