// Limb game - by Johann Varghese, Owen and team

// Placeholder art: swap spr_limb_head / spr_limb_hand / spr_limb_foot for the real sprites.
// The line from the shoulder / hip is the placeholder arm or leg (no torso is drawn).
var blend = c_white;
if (instance_exists(owner) && owner.hurt_flash > 0) blend = c_red;

if (kind != "head") {
    draw_set_color(blend);
    draw_line_width(shoulder_x, shoulder_y, x, y, 2);
    draw_set_color(c_white);
}
draw_sprite_ext(sprite_index, 0, x, y, (kind == "foot") ? owner.side_face : 1, 1, 0, blend, 1);
if (state == "punch" && global.show_hitboxes) {
    draw_set_color(c_red);
    draw_circle(x, y, 9, true);
    draw_set_color(c_white);
}
