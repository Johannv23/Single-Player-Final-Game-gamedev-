// Limb game - by Johann Varghese, Owen and team

var xsc = image_xscale * sq_x;
var ysc = image_yscale * sq_y;
var draw_x = x + hit_off_x;
var draw_y = y + hit_off_y;

draw_set_color(c_black);
draw_set_alpha(0.3);
<<<<<<< Updated upstream
draw_ellipse(x - 11, bbox_bottom - 5, x + 11, bbox_bottom + 2, false);
=======
var sh = 11 * max(1, abs(image_xscale) * abs(image_yscale));
draw_ellipse(draw_x - sh, bbox_bottom - 5, draw_x + sh, bbox_bottom + 2, false);
>>>>>>> Stashed changes
draw_set_alpha(1);

var spr = sprite_index;
if (spr == -1 || !sprite_exists(spr)) spr = spr_enemy_box;

var body_col = c_white;
if (element == "fire") body_col = merge_color(c_white, col, 0.1);
else if (element == "water") body_col = merge_color(c_white, col, 0.08);
if (goop_t > 0) body_col = merge_color(body_col, make_color_rgb(48, 210, 72), 0.5);
if (stun > 0) body_col = merge_color(body_col, make_color_rgb(255, 230, 60), 0.45);

var hf_max = 8;
if (hit_flash > 0) {
    var hk = hit_flash / hf_max;
    var flash_col = merge_color(hit_flash_col, c_white, 0.55);
    body_col = merge_color(body_col, flash_col, 0.35 + 0.65 * hk);
}

draw_set_color(c_white);
<<<<<<< Updated upstream
draw_sprite_ext(spr_enemy_box, 0, x, y, 1, 1, 0, (hit_flash > 0) ? c_white : col, 1);
draw_hitbox(c_red);
=======
draw_sprite_ext(spr, image_index, draw_x, draw_y, xsc, ysc, image_angle, body_col, 1);

if (hit_flash > 0) {
    var hk = hit_flash / hf_max;
    var add_col = merge_color(hit_flash_col, c_white, 0.7);
    gpu_set_blendmode(bm_add);
    draw_sprite_ext(spr, image_index, draw_x, draw_y, xsc, ysc, image_angle, add_col, hk * 0.42);
    gpu_set_blendmode(bm_normal);
}

if (stun > 0 && (stun mod 3 == 0)) {
    gpu_set_blendmode(bm_add);
    draw_sprite_ext(spr, image_index, draw_x, draw_y, xsc * 1.04, ysc * 1.04, image_angle,
        make_color_rgb(255, 240, 100), 0.22);
    gpu_set_blendmode(bm_normal);
}

draw_hitbox(c_red);
>>>>>>> Stashed changes
