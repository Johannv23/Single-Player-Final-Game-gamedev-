event_inherited();

if (x < last_x) face_dir = -1;
else if (x > last_x) face_dir = 1;
else if (instance_exists(obj_player))
    face_dir = (obj_player.x >= x) ? 1 : -1;

image_xscale = 2 * face_dir;
image_yscale = 2;

last_x = x;