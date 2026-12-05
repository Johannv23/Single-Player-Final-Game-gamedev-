// Limb game - by Johann Varghese, Owen and team

// Replace the sprite on each limb object (obj_limb_head / _arm_l / _arm_r / _leg_l / _leg_r) with the real art.
// Sprites are drawn exactly as you drew them, at the limb position, with their own idle animation.
// Arms and legs flip with the player's facing. Nothing rotates.
var blend = c_white;
if (instance_exists(owner) && owner.hurt_flash > 0) blend = c_red;

var xs = 1;
if (kind == "arm") xs = side * owner.side * arm_scale;
else if (kind == "leg") xs = owner.side_face;
var ys = 1;
if (kind == "arm") ys = arm_scale;
draw_sprite_ext(sprite_index, image_index, x, y, xs, ys, 0, blend, 1);

if (kind == "arm" && state == "punch" && global.show_hitboxes) {
    draw_set_color(c_red);
    draw_circle(x, y, 9, true);
    draw_set_color(c_white);
}
