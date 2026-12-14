// Limb game - by Johann Varghese, Owen and Ben

// Health bar (GUI layer).
var bx = 14;
var by = 14;
var bw = 280;
var bh = 22;
var pad = 3;

draw_set_color(c_black);
draw_rectangle(bx, by, bx + bw, by + bh, false);
draw_set_color(make_color_rgb(200, 50, 50));
draw_rectangle(bx + pad, by + pad, bx + pad + (bw - pad * 2) * (global.hp / global.max_hp), by + bh - pad, false);
draw_set_color(c_white);