// Limb game - by Johann Varghese, Owen and team

// Base enemy. Movement is the sword game's: chase the player along an mp_grid path so enemies
// don't get stuck behind walls. Children (fire / water) only change element and colour.
move_speed = 1.0;
max_hp = 30;
hp = max_hp;
dead = false;
element = "none";                   // "fire" or "water": obj_lighting gives each its own glow
col = c_white;                      // body colour (the sprite is white and tinted)
hit_flash = 0;
<<<<<<< Updated upstream
=======
hit_flash_col = c_white;            // attack colour for hit flash (was obvious on tinted boxes)
hit_off_x = 0;
hit_off_y = 0;
sq_x = 1;                           // squash & stretch on hit (juice)
sq_y = 1;
stun = 0;                           // frames frozen (metal zap)
goop_t = 0;                         // green tint while standing in goop
>>>>>>> Stashed changes
touch_damage = 10;
drops_health_pickup = true;         // grunts override to false
face_dir = 1;                       // sprites face right; -1 mirrors left

mask_index = (sprite_index != -1 && sprite_exists(sprite_index)) ? sprite_index : spr_enemy_box;

// path following (grid is built by obj_game on its first frame)
mypath = path_add();
path_ok = false;
path_i = 1;
path_t = irandom(20);

<<<<<<< Updated upstream
function take_damage(_d) {
    hp -= _d;
    hit_flash = 6;
    if (hp <= 0) instance_destroy();
=======
// _col / _dir / _src are juice info: hit colour, direction the hit travels (-1 = none), limb id for the hit sound
function take_damage(d, _col = c_white, _dir = -1, _src = "limb") {
    if (hp <= 0) return; // already dying this frame
    hp -= d;
    hit_flash = 8;
    hit_flash_col = _col;
    juice_hit(self, d, _col, _dir);
    limb_play(_src, "hit", 0.12);
    if (hp <= 0) {
        juice_enemy_death(self, _col, _dir);
        limb_play(_src, "death", 0.1);
        if (drops_health_pickup && random(1) < 0.25)
            instance_create_depth(x, y, depth - 1, obj_health_pickup);
        instance_destroy();
    }
>>>>>>> Stashed changes
}
