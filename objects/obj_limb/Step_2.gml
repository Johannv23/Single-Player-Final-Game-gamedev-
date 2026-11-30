// Limb game - by Johann Varghese, Owen and team

// End Step, so the limb follows after the player has moved this frame.
if (!instance_exists(owner)) { instance_destroy(); exit; }

var sx = owner.x + slot_x * owner.side;
var sy = owner.y + slot_y;

// idle / walk motion: feet swing opposite each other, hands swing opposite the feet, head bobs
var sp = point_distance(0, 0, owner.hsp, owner.vsp);
var cyc = owner.walk_t;
if (kind == "foot") {
    sx += sin(cyc) * side * 5 * (sp / owner.max_speed);
    sy -= max(0, cos(cyc) * side) * 3 * (sp / owner.max_speed);
} else if (kind == "hand") {
    sx += -sin(cyc) * side * 2.5 * (sp / owner.max_speed);
    sy += sin(owner.idle_t) * 1;
} else {
    sy += abs(sin(cyc)) * -2 * (sp / owner.max_speed) + sin(owner.idle_t) * 1;
}

shoulder_x = owner.x + slot_x * 0.5 * owner.side;
shoulder_y = owner.y + (kind == "foot" ? 6 : -6);

if (state == "rest") {
    x = lerp(x, sx, follow);
    y = lerp(y, sy, follow);
} else {
    // punch: shoot out along punch_dir from the shoulder, hold a moment, then come back
    punch_t += 1;
    var total = punch_out + punch_hold + punch_back;
    var ext;
    if (punch_t <= punch_out) ext = punch_t / punch_out;
    else if (punch_t <= punch_out + punch_hold) ext = 1;
    else ext = 1 - (punch_t - punch_out - punch_hold) / punch_back;
    ext = clamp(ext, 0, 1);
    x = shoulder_x + lengthdir_x(punch_reach * ext, punch_dir);
    y = shoulder_y + lengthdir_y(punch_reach * ext, punch_dir);

    // only the outgoing part hurts, and each enemy is hit once per punch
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
    if (punch_t >= total) { state = "rest"; }
}

// the head is drawn over the hands, feet behind everything
if (kind == "head") depth = owner.depth - 2;
else if (kind == "foot") depth = owner.depth + 1;
else depth = owner.depth - 1;
if (state == "punch") depth = owner.depth - 3;
