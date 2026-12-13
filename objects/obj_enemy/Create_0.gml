// Limb game - by Johann Varghese, Owen and team

// Base enemy: chase the player along an mp_grid path. Children set element, stats, and behaviour.
move_speed = 1.0;
max_hp = 60;
hp = max_hp;
element = "none";                   // "fire" or "water": obj_lighting gives each its own glow
col = c_white;                      // juice death bursts only (not used on sprite draw)
hit_flash = 0;
sq_x = 1;                           // squash & stretch on hit (juice)
sq_y = 1;
stun = 0;                           // frames frozen (metal zap)
goop_t = 0;                         // green tint while standing in goop
touch_damage = 10;

mask_index = spr_enemy_box;

// path following (grid is built by obj_game on its first frame)
mypath = path_add();
path_ok = false;
path_i = 1;
path_t = irandom(20);

// _col / _dir / _src are juice info: hit colour, direction the hit travels (-1 = none), limb id for the hit sound
function take_damage(d, _col = c_white, _dir = -1, _src = "limb") {
    if (hp <= 0) return; // already dying this frame
    hp -= d;
    hit_flash = 6;
    juice_hit(self, d, _col, _dir);
    limb_play(_src, "hit", 0.12);
    if (hp <= 0) {
        juice_enemy_death(self, _col, _dir);
        limb_play(_src, "death", 0.1);
		if (random(1) < 0.1)  // 10% chance
			instance_create_depth(x, y, depth - 1, obj_health_pickup);
        instance_destroy();
    }
}
