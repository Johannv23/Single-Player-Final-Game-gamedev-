// red glow under the eye, brighter while it is spawning
var bob = 1 + 0.015 * sin(t * 0.05);
var s = bob + 0.08 * pulse;
gpu_set_blendmode(bm_add);
draw_set_color(make_color_rgb(150, 20, 20));
draw_set_alpha(0.20 + 0.35 * pulse);
draw_ellipse(x - 80, y - 28, x + 80, y + 14, false);
gpu_set_blendmode(bm_normal);
draw_set_alpha(1);
draw_set_color(c_white);
draw_sprite_ext(sprite_index, 0, x, y, s, s, 0, merge_color(c_white, make_color_rgb(255, 150, 150), pulse), 1);
