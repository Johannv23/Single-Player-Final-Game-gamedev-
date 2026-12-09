// Limb game - by Johann Varghese, Owen and team

event_inherited();
element = "fire";
col = make_color_rgb(235, 110, 50);
<<<<<<< Updated upstream
=======

shoot_rate = round(80 / 0.75);
shoot_cd = irandom(shoot_rate);
hold_range = 150;
shoot_range = 300;

// spr_enemy_fire: frame 1 idle, frame 2 fire pose, frames 3–4 walk (manual; image_index is 0-based)
image_speed = 0;
image_index = 0;
fire_pose_t = 0;
walk_anim_t = 0;
last_x = x;
last_y = y;
>>>>>>> Stashed changes
