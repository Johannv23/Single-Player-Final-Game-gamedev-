// Limb game - by Johann Varghese, Owen and team

// shadow on the ground. No torso is drawn: the head, hands and feet are obj_limb instances.
draw_set_color(c_black);
draw_set_alpha(0.3);
draw_ellipse(x - 14, bbox_bottom - 6, x + 14, bbox_bottom + 2, false);
draw_set_alpha(1);
draw_set_color(c_white);
draw_hitbox(c_lime);

limbs_tentacle_swing(self, true, tentacle_draw);
