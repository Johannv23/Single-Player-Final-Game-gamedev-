// Limb game - by Johann Varghese, Owen and team

event_inherited();
element = "fire";

shoot_rate = round(80 / 0.75);
shoot_cd = irandom(shoot_rate);
hold_range = 150;
shoot_range = 300;
spread_half_arc = 30;   // extra bolt: random bearing within ±this° of the aimed shot

// manual spr_enemy_fire anim (sprites face right; image_index is 0 = editor frame 1)
image_speed = 0;
image_index = 0;
face_dir = 1;
idle_anim_t = 0;
walk_anim_t = 0;
fire_pose_t = 0;
last_x = x;
last_y = y;
