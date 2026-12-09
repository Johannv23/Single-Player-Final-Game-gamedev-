// obj_camera - fixed zoom, player centered, clamped at room edges.

function camera_init(o) {
    o.cam_view = 0;
    o.cam_target = obj_player;
    o.cam_offset_x = 0;
    o.cam_offset_y = 0;

    // Display size (default matches project rooms: 640x352 at 2x scale).
    o.cam_port_w = 1280;
    o.cam_port_h = 704;

    // Tune zoom with cam_view_w only - height is derived so nothing stretches.
    o.cam_view_w = 700;
    camera_sync_view_aspect(o);
}

/// @desc Match cam_view_h to cam_port aspect (same as 640x352 / 1280x704).
function camera_sync_view_aspect(o) {
    o.cam_view_h = round(o.cam_view_w * o.cam_port_h / o.cam_port_w);
}

function camera_setup_view(o) {
    camera_sync_view_aspect(o);
    view_enabled = true;
    var vi = o.cam_view;
    var cam = view_camera[vi];
    if (cam == -1) {
        cam = camera_create();
        view_camera[vi] = cam;
    }
    camera_set_view_size(cam, o.cam_view_w, o.cam_view_h);
    view_wport[vi] = o.cam_port_w;
    view_hport[vi] = o.cam_port_h;
    view_visible[vi] = true;
}

function camera_update(o) {
    var cam = view_camera[o.cam_view];
    if (cam == -1) {
        camera_setup_view(o);
        cam = view_camera[o.cam_view];
    }

    var vw = camera_get_view_width(cam);
    var vh = camera_get_view_height(cam);

    var tx = o.x;
    var ty = o.y;
    if (o.cam_target != noone && instance_exists(o.cam_target)) {
        tx = o.cam_target.x + o.cam_offset_x;
        ty = o.cam_target.y + o.cam_offset_y;
    }

    var view_x = tx - vw * 0.5;
    var view_y = ty - vh * 0.5;
    var max_x = room_width - vw;
    var max_y = room_height - vh;

    if (max_x < 0) view_x = max_x * 0.5;
    else view_x = clamp(view_x, 0, max_x);

    if (max_y < 0) view_y = max_y * 0.5;
    else view_y = clamp(view_y, 0, max_y);

    // screen shake (scr_juice)
    if (variable_global_exists("juice")) {
        view_x += global.juice.shake_x;
        view_y += global.juice.shake_y;
    }

    camera_set_view_pos(cam, view_x, view_y);
}