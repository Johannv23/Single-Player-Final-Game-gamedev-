// Limb game - by Johann Varghese, Owen and Ben

if (dead) {
    if (keyboard_check_pressed(vk_space)) {
		global.hp = global.max_hp; 
		dead = false;
		global.death_sound = false;
		player_death_restart();
	}
    exit;
}

if (instance_exists(obj_game) && obj_game.victory) {
    if (keyboard_check_pressed(vk_space)) player_death_restart();
    if (keyboard_check_pressed(vk_tab)) victory_replay_final_room();
    exit;
}

if (game_paused()) exit;

// debug: P prototype kit, O strip limbs
if (keyboard_check_pressed(ord("P")) || keyboard_check_pressed(ord("p"))) {
    limbs_prototype_grant(self);
    limb_prototype_toggle(self);
}
if (keyboard_check_pressed(ord("O"))) limb_unequip_all(self);

// legs read keys before walk (hook same frame)
limbs_legs_input(self);

// hook/spring owns movement this frame
if (limbs_hook_step(self) || limbs_spring_step(self)) {
    move_unstick_inst(self);
    if (invuln > 0) invuln -= 1;
    if (hurt_flash > 0) hurt_flash -= 1;
    depth = -bbox_bottom;
    limbs_step_abilities_only(self);
    exit;
}



// ---- input: WASD ----
var ix = keyboard_check(ord("D")) - keyboard_check(ord("A"));
var iy = keyboard_check(ord("S")) - keyboard_check(ord("W"));

// normalize so diagonals aren't faster
var len = point_distance(0, 0, ix, iy);
if (len > 0) {
    ix /= len;
    iy /= len;
    facing = round(point_direction(0, 0, ix, iy) / 45) mod 8;
}

// accelerate toward the target velocity, or apply friction when no key is held
hsp = approach(hsp, ix * max_speed, (ix != 0) ? accel : fric);
vsp = approach(vsp, iy * max_speed, (iy != 0) ? accel : fric);

move_unstick_inst(self);
move_collide();

// face left / right from horizontal input (limbs mirror their slots)
if (ix != 0) { side = sign(ix); }
var move_spd = point_distance(0, 0, hsp, vsp);
walk_t += move_spd * 0.14;

side_face = side;

if (invuln > 0) invuln -= 1;
if (hurt_flash > 0) hurt_flash -= 1;
depth = -bbox_bottom;       // above leg limbs (they use depth + 2), below arms (depth - 1)

limbs_step(self);

if (global.hp <= 0) {
    global.hp = 0;
    dead = true;
}
