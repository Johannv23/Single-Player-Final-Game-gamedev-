// Limb game - by Johann Varghese, Owen and team

// End Step, so the limb sits on its slot after the player has moved this frame.
if (!instance_exists(owner)) { instance_destroy(); exit; }

// slot = fixed offset from the player. It flips with the player's facing (side), so the limb is always
// glued on the same side of the body and moves with it. No easing, no rotation.
var sx = owner.x + slot_x * owner.side;
var sy = owner.y + slot_y + sin(owner.idle_t) * 1;     // tiny idle bob

shoulder_x = sx;
shoulder_y = sy;

if (state == "rest") {
    x = sx;
    y = sy;
} else {
    // punch (arms only): the arm slides out along punch_dir from the shoulder, holds, then comes back
    punch_t += 1;
    var total = punch_out + punch_hold + punch_back;
    var ext;
    if (punch_t <= punch_out) ext = punch_t / punch_out;
    else if (punch_t <= punch_out + punch_hold) ext = 1;
    else ext = 1 - (punch_t - punch_out - punch_hold) / punch_back;
    ext = clamp(ext, 0, 1);
    x = sx + lengthdir_x(punch_reach * ext, punch_dir);
    y = sy + lengthdir_y(punch_reach * ext, punch_dir);

    if (punch_t <= punch_out + punch_hold) {
        var hits = ds_list_create();
        collision_circle_list(x, y, 9, obj_enemy, false, true, hits, false);
        for (var i = 0; i < ds_list_size(hits); i++) {
            var e = hits[| i];
            if (array_contains(punch_hit, e)) continue;
            array_push(punch_hit, e);
            e.take_damage(punch_damage);
            if (instance_exists(e)) {
                var kx = lengthdir_x(punch_knock, punch_dir), ky = lengthdir_y(punch_knock, punch_dir);
                if (!place_meeting(e.x + kx, e.y, obj_wall)) e.x += kx;
                if (!place_meeting(e.x, e.y + ky, obj_wall)) e.y += ky;
            }
        }
        ds_list_destroy(hits);
    }
    if (punch_t >= total) state = "rest";
}

// depth: head on top, arms over the body, legs behind
if (kind == "head") depth = owner.depth - 2;
else if (kind == "leg") depth = owner.depth + 1;
else depth = owner.depth - 1;
if (state == "punch") depth = owner.depth - 3;
