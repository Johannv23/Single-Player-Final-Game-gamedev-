// Lake water with slow ripples (the ground tiles draw over everything that isn't open water)
var x1 = bbox_left, y1 = bbox_top, x2 = bbox_right + 1, y2 = bbox_bottom + 1;
draw_set_color(make_color_rgb(30, 36, 58));
draw_rectangle(x1, y1, x2, y2, false);
var t = current_time / 1000;
var n = max(6, floor((x2 - x1) * (y2 - y1) / 1400));
draw_set_color(make_color_rgb(78, 98, 150));
for (var i = 0; i < n; i++) {
    var cx = x1 + ((i * 97 + 13) mod 100) / 100 * (x2 - x1);
    var cy = y1 + ((i * 53 + 29) mod 100) / 100 * (y2 - y1);
    var ph = sin(t * 0.9 + i * 1.7) * 0.5 + 0.5;
    draw_set_alpha(0.10 + 0.30 * ph);
    draw_ellipse(cx - 5 - 9 * ph, cy - 1.5, cx + 5 + 9 * ph, cy + 1.5, false);
}
draw_set_alpha(1);
draw_set_color(c_white);
