// Limb game - by Johann Varghese, Owen and team

if (!enabled) exit;

// crystals (green) from the props obj_game made; found once
if (!lights_built) {
    lights_built = true;
    with (obj_prop) {
        if (string_pos("many_eyes", sprite_get_name(sprite_index)) > 0)
            array_push(other.lights, { x: x, y: y - 14, r: 88, col: make_color_rgb(110, 220, 145), flick: random(100) });
    }
}

var cam = view_camera[0];
var cx = camera_get_view_x(cam), cy = camera_get_view_y(cam);
var cw = camera_get_view_width(cam), ch = camera_get_view_height(cam);
if (!surface_exists(surf)) surf = surface_create(cw, ch);

// ---- build the light map (additive pools × multiply onto the world)
var b = light_boost;
surface_set_target(surf);
draw_clear(ambient);
gpu_set_blendmode(bm_add);
draw_set_circle_precision(40);

// player: warm key light
with (obj_player) {
    draw_circle_colour(x - cx, y - cy, 142 * b, make_color_rgb(235, 210, 175), c_black, false);
}

// crystals, with a slow flicker
for (var i = 0; i < array_length(lights); i++) {
    var L = lights[i];
    var k = (0.9 + 0.1 * sin(current_time / 400 + L.flick)) * b;
    draw_circle_colour(L.x - cx, L.y - cy, L.r * k, L.col, c_black, false);
}

// landmarks: fire on the left (fast orange flicker), water on the right (slow blue shimmer)
with (obj_landmark) {
    var fire = (element == "fire");
    var k = (0.95 + 0.05 * sin(current_time / 400 + x)) * b;
    var lc = other.col_water;
    if (fire) {
        k = (0.9 + 0.1 * sin(current_time / 90 + x) + 0.05 * sin(current_time / 37)) * b;
        lc = other.col_fire;
    }
    draw_circle_colour((bbox_left + bbox_right) / 2 - cx, bbox_top - 6 - cy, 158 * k, lc, c_black, false);
}

// enemies carry their element's colour
with (obj_enemy) {
    var c = make_color_rgb(130, 125, 140);
    if (element == "fire") c = other.col_fire;
    else if (element == "water") c = other.col_water;
    draw_circle_colour(x - cx, y - cy, 72 * b, c, c_black, false);
}
// health pickups — soft red glow (like enemy pools)
with (obj_health_pickup) {
    draw_circle_colour(x - cx, y - cy, 48 * other.light_boost,
        make_color_rgb(255, 110, 120), c_black, false);
}

// doors: dim red while locked, bright gold when open
with (obj_door) {
    var c = merge_color(make_color_rgb(120, 25, 25), make_color_rgb(255, 210, 120), glow);
    draw_circle_colour((x1 + x2) / 2 - cx, y2 - 14 - cy, (72 + 58 * glow) * b, c, c_black, false);
}

// spawn warnings glow red
if (instance_exists(obj_game)) {
    for (var i = 0; i < array_length(obj_game.pending); i++) {
        var p = obj_game.pending[i];
        if (p.t <= obj_game.warn_frames) {
            draw_circle_colour(p.x - cx, p.y - cy, 52 * b, make_color_rgb(210, 45, 45), c_black, false);
        }
    }
}

gpu_set_blendmode(bm_normal);
draw_set_circle_precision(24);
surface_reset_target();

// ---- multiply the world by it
gpu_set_blendmode_ext(bm_dest_colour, bm_zero);
draw_surface(surf, cx, cy);
gpu_set_blendmode(bm_normal);
