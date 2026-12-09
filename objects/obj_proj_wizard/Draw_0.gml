draw_self();
gpu_set_blendmode(bm_add);
draw_set_color(make_color_rgb(255, 90, 40));
draw_set_alpha(0.35);
draw_circle(x, y, 9 + sin(current_time * 0.02) * 2, false);
draw_set_alpha(1);
gpu_set_blendmode(bm_normal);
draw_set_color(c_white);