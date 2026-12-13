event_inherited();

if (x < last_x) image_xscale = -0.55;
else if (x > last_x) image_xscale = 0.55;
else if (instance_exists(obj_player))
    image_xscale = (obj_player.x >= x) ? 0.55 : -0.55;

last_x = x;