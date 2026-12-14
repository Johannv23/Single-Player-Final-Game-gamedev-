global.hp = min(global.hp + heal_amount, global.max_hp);//min used for heal_amount max out
audio_play_sound(snd_health_pickup, 0, false);
instance_destroy() ;