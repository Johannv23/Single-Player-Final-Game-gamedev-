// Limb game - by Johann Varghese, Owen and Ben

var col = c_white;
if (hurt_flash > 0) col = c_red;
draw_sprite_ext(sprite_index, image_index, x, y, side_face, 1, 0, col, 1);
limbs_draw_ranged_arms_over_player(self); // guns aiming inward - drawn after torso

limbs_draw_ability_cooldowns(self);
limbs_shield_draw(self);
limbs_metal_shock_draw_all(self);
limbs_shockwave_draw(self);
limbs_hook_draw(self);

draw_hitbox(c_lime);
