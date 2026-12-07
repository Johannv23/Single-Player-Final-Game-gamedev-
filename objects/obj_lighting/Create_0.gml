// Limb game - by Johann Varghese, Owen and team

// Lighting: the room is drawn, then multiplied by a light map.
// The light map is the ambient colour plus soft additive circles (player, landmarks, enemies, crystals, doors).
// Created by obj_game. Press L to toggle.
depth = -15000;                                // after every world object, before the GUI
surf = -1;
enabled = true;
// Base tint for multiply pass - brighter than before so the room stays readable.
ambient = make_color_rgb(132, 126, 142);
light_boost = 1.35;

col_fire  = make_color_rgb(255, 150, 60);
col_water = make_color_rgb(90, 170, 255);

lights_built = false;                          // props are found on the first Draw, once they all exist
lights = [];                                   // { x, y, r, col, flick }
