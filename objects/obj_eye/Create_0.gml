// The eye: big, in the middle of the room. Enemies spawn out of it (see wave_spawn_point in scr_utility).
sprite_index = spr_eye_boss;
depth = -y;
pulse = 0;      // set to 1 by obj_game whenever it spawns something
t = random(100);
