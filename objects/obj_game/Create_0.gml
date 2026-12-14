// Limb game - by Johann Varghese, Owen and team

// Room controller: props, pathfinding grid, spawning, door, debug keys.

// Props are painted as sprites on the "Props" asset layer by _tools/build_room.py.
// At room start each one becomes a solid-footprint, depth-sorted obj_prop (same trick as the sword game).
var lay = layer_get_id("Props");
if (lay != -1) {
    var els = layer_get_all_elements(lay);
    for (var i = 0; i < array_length(els); i++) {
        var el = els[i];
        if (layer_get_element_type(el) != layerelementtype_sprite) continue;
        // the struct sets these before obj_prop's Create runs, so its depth uses the right mask
        instance_create_layer(layer_sprite_get_x(el), layer_sprite_get_y(el), "Instances", obj_prop, {
            sprite_index: layer_sprite_get_sprite(el),
            image_index:  layer_sprite_get_index(el),
            image_xscale: layer_sprite_get_xscale(el),
            image_yscale: layer_sprite_get_yscale(el),
            image_blend:  layer_sprite_get_blend(el)
        });
        layer_sprite_destroy(el);
    }
}

first_frame = true;     // other objects don't exist yet during Create, so room setup waits for the first Step
grid = -1;              // pathfinding grid for enemies

warn_frames = 45;       // red warning ring before an enemy appears
pending = [];           // { x, y, obj, t }
wizard_splash_fx = [];  // { x, y, t } wizard arm blast rings
goop_rings = [];        // goop leg - { x, y, life, tick } puddles on the floor
max_alive = waves_max_alive(room);
hp_mult = waves_hp_mult(room);     // enemies get tougher as you collect limbs
reward_given = false;
reward_t = 0;                      // frames the "new limbs" banner stays up
if (room == room_intro) limb_progress_reset();   // fresh run (death also resets then room_goto here)
limb_progress_init();
cleared = false;

// waves (see waves_for_room in scr_utility); rooms without a table keep the endless random spawns
var _w = waves_for_room(room);
wave_mode = is_array(_w);
waves = wave_mode ? _w : [];
wave_total = array_length(waves);
wave_i = -1;            // index of the wave being fought (-1 = not started)
wave_queue = [];        // enemies of the current wave still to spawn
inter_delay = waves_inter_delay(room);
intra_gap = waves_intra_gap(room);
wave_delay = inter_delay;   // frames of calm before the next wave
wave_gap = 0;               // frames between spawns inside a wave
difficulty_sec = 0;
difficulty_tick = 0;

// juice (shake / particles / numbers) - above the lighting overlay
if (!instance_exists(obj_juice)) instance_create_depth(0, 0, -16000, obj_juice);

// lighting overlay (created last)
instance_create_depth(0, 0, -15000, obj_lighting);

if (!instance_exists(obj_crosshair)) instance_create_depth(0, 0, -9999, obj_crosshair);
if (!instance_exists(obj_limb_ui)) instance_create_depth(0, 0, 0, obj_limb_ui);
