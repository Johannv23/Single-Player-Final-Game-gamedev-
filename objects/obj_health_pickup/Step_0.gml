if (!place_meeting(x, y, obj_player)) return;

with (obj_player) hp = min(hp + other.heal_amount, max_hp);
instance_destroy();