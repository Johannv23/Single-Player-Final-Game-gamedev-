// Limb game - by Johann Varghese, Owen and team

draw_set_color(c_black);
draw_set_alpha(0.3);
var sh = 11 * max(1, image_xscale);
draw_ellipse(x - sh, bbox_bottom - 5, x + sh, bbox_bottom + 2, false);
draw_set_alpha(1);
draw_set_color(c_white);
var body_col = col;
if (goop_t > 0) body_col = merge_color(col, make_color_rgb(48, 210, 72), 0.55);
if (stun > 0) body_col = merge_color(col, make_color_rgb(255, 230, 60), 0.5);
if (hit_flash > 0) body_col = c_white;
draw_sprite_ext(spr_enemy_box, 0, x, y, image_xscale * sq_x, image_yscale * sq_y, 0, body_col, 1);
draw_hitbox(c_red);
