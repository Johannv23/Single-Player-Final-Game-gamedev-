// limb HUD bottom-right; TAB for full inventory (stash left, boxes middle, hero right)

#macro LIMB_UI_INV_CELL 100
#macro LIMB_UI_INV_GAP 16
#macro LIMB_UI_INV_COLS 3
#macro LIMB_UI_INV_MARGIN_L 36
#macro LIMB_UI_SECTION_GAP 36
#macro LIMB_UI_LABEL_ABOVE 18
#macro LIMB_UI_LOADOUT_MARGIN_R 28
#macro LIMB_UI_EQUIP_GAP_FROM_STASH 36
#macro LIMB_UI_INVENTORY_PLAYER_COL_GAP 40
#macro LIMB_UI_INVENTORY_PLAYER_COL_FRAC 0.44
#macro LIMB_UI_INVENTORY_EQUIP_CENTER_BIAS 0.62
#macro LIMB_UI_INVENTORY_SLOT_GAP 14
#macro LIMB_UI_INVENTORY_BOX_SCALE 0.72
#macro LIMB_UI_INVENTORY_ARM_LEG_GAP 22
#macro LIMB_UI_INVENTORY_PANE_PAD 32
#macro LIMB_UI_INVENTORY_PLAYER_SCALE 1.28
#macro LIMB_UI_INVENTORY_HERO_GAP 28
#macro LIMB_UI_INVENTORY_HERO_EXTRA_Y 14
#macro LIMB_UI_DESC_GAP 14
#macro LIMB_UI_DESC_ABOVE_EQUIP_GAP 8
#macro LIMB_UI_DESC_PAD_X 12
#macro LIMB_UI_DESC_PAD_Y 10
#macro LIMB_UI_DESC_MAX_W 260
#macro LIMB_UI_DESC_TEXT_SCALE 1.12
#macro LIMB_UI_ARM_PINCH 20
#macro LIMB_UI_COMPACT_BOX_PAD 3
#macro LIMB_UI_COMPACT_BOX_SPRITE_MUL 1.18
#macro LIMB_UI_HOVER_SCALE 1.1
#macro LIMB_UI_HERO_LABEL_SCALE 1.92

function limb_ui_init(ui) {
    ui.ui_margin = 20;
    ui.ui_box_w = 44;
    ui.ui_box_h = 78;
    ui.ui_gap = 10;
    ui.ui_center_sz = 44;
    ui.ui_key_gap = 4;
    ui.ui_player_scale = 2.5;
    ui.ui_compact_scale = 1.42;
    ui.ui_inventory_scale = 2.88;
    ui.inv_layout = undefined;
    ui.hover_id = "";
    ui.hover_desc = "";
    ui.drag_active = false;
    ui.drag_id = "";
    ui.drag_kind = "";
    ui.drag_home_cx = 0;
    ui.drag_home_cy = 0;
    ui.stash_hover_kind = "";
}

function limb_ui_sync_pause_flag() {
    var ui = instance_find(obj_limb_ui, 0);
    global.limb_inventory_paused = (ui != noone && ui.inventory_open);
}

function limb_ui_set_projectiles_paused(paused) {
    with (obj_proj_wizard) {
        pause_bolt = paused;
        if (paused) {
            pause_bolt_x = x;
            pause_bolt_y = y;
        }
        speed = 0;
        hspeed = 0;
        vspeed = 0;
    }
    with (obj_proj_gun) {
        pause_bolt = paused;
        if (paused) {
            pause_bolt_x = x;
            pause_bolt_y = y;
        }
        speed = 0;
        hspeed = 0;
        vspeed = 0;
    }
}

function game_paused() {
    if (instance_exists(obj_player) && obj_player.dead) return true;
    // hit-stop / slow-mo (scr_juice)
    if (variable_global_exists("juice") && (global.juice.hitstop > 0 || global.juice.slow_skip)) return true;
    if (variable_global_exists("limb_inventory_paused") && global.limb_inventory_paused) {
        return true;
    }
    limb_ui_sync_pause_flag();
    return global.limb_inventory_paused;
}

function limb_ui_mouse_gui() {
    return { x: device_mouse_x_to_gui(0), y: device_mouse_y_to_gui(0) };
}

function limb_ui_point_in_rect(px, py, r) {
    return (px >= r.x && px <= r.x + r.w && py >= r.y && py <= r.y + r.h);
}

function limb_ui_inventory_socket_offset(slot) {
    switch (slot) {
        case "arm_l": return { sx: -8, sy: 7 };
        case "arm_r": return { sx: 8, sy: 7 };
        case "leg_l": return { sx: LIMB_LEG_SLOT_X_L, sy: LIMB_LEG_SLOT_Y };
        case "leg_r": return { sx: LIMB_LEG_SLOT_X_R, sy: LIMB_LEG_SLOT_Y };
    }
    return { sx: 0, sy: 0 };
}

function limb_ui_inventory_leg_bottom_y(player, pcx, pcy, psc) {
    var bottom = pcy + (LIMB_LEG_SLOT_Y + LIMB_LEG_PREVIEW_EXTENT) * psc;
    var slots = ["leg_l", "leg_r"];
    for (var i = 0; i < array_length(slots); i++) {
        var slot = slots[i];
        var equipped_id = limb_get_equipped_id(player, slot);
        if (equipped_id == "" || equipped_id == "base") continue;
        var vis = limb_ui_slot_visuals(player, slot);
        if (vis.sprite == -1 || !sprite_exists(vis.sprite)) continue;
        var off = limb_ui_inventory_socket_offset(slot);
        var gy = pcy + off.sy * psc;
        var sc = vis.scale * psc;
        var local_b = sprite_get_bbox_bottom(vis.sprite) - sprite_get_yoffset(vis.sprite);
        bottom = max(bottom, gy + local_b * sc);
    }
    return bottom;
}

function limb_ui_draw_player_limb_preview_layer(player, pcx, pcy, psc, slots) {
    for (var i = 0; i < array_length(slots); i++) {
        var slot = slots[i];
        var equipped_id = limb_get_equipped_id(player, slot);
        if (equipped_id == "" || equipped_id == "base") continue;
        var vis = limb_ui_slot_visuals(player, slot);
        if (vis.sprite == -1 || !sprite_exists(vis.sprite)) continue;
        var off = limb_ui_inventory_socket_offset(slot);
        var gx = pcx + off.sx * psc;
        var gy = pcy + off.sy * psc;
        var sc = vis.scale * psc;
        limb_draw_sprite(gx, gy, vis.sprite, vis.frame, limb_slot_side(slot), 1, sc, 0, c_white);
    }
}

function limb_ui_slot_visuals(player, slot) {
    var e = limb_loadout_get(player, slot);
    var spr = e.sprite;
    var sc = e.scale;
    var fr = 0;
    if (variable_instance_exists(player, slot)) {
        var limb = variable_instance_get(player, slot);
        if (instance_exists(limb)) {
            if (spr == -1 || !sprite_exists(spr)) spr = limb.sprite_index;
            sc = limb.arm_scale;
            fr = limb.image_index;
        }
    }
    return { sprite: spr, scale: sc, frame: fr };
}

function limb_ui_limb_display_name(equipped_id) {
    switch (equipped_id) {
        case "spr_arm_tentacle": return "Tentacle";
        case "spr_arm_wizard_arm": return "Wizard Arm";
        case "spr_arm_gun": return "Gun Arm";
        case "spr_arm_flower": return "Flower Arm";
        case "spr_giant_toothpick": return "Giant Toothpick";
        case "spr_arm_metal": return "Metal Arm";
        case "spr_arm_shield": return "Shield Arm";
        case "spr_leg_sonic": return "Sonic Leg";
        case "spr_leg_muscle": return "Muscle Leg";
        case "spr_leg_goop": return "Goop Leg";
        case "spr_wheel": return "Wheel";
        case "spr_leg_spring": return "Spring Leg";
        case "spr_leg_hook": return "Hook Leg";
        case "spr_arm_default": return "Default Arm";
        case "spr_leg_default": return "Default Leg";
        case "base":
        case "":
            return "";
        default: return "";
    }
}

function limb_ui_equipped_blurb(equipped_id) {
    switch (equipped_id) {
        case "spr_arm_tentacle": return "Melee sweep";
        case "spr_arm_wizard_arm": return "Exploding shots";
        case "spr_arm_gun": return "Full-auto";
        case "spr_arm_flower": return "Shotgun burst";
        case "spr_giant_toothpick": return "Heavy thrust";
        case "spr_arm_metal": return "Lightning tether";
        case "spr_arm_shield": return "block your foes";
        case "spr_leg_sonic": return "Run speed up";
        case "spr_leg_muscle": return "Area knockback";
        case "spr_leg_goop": return "Toxic floor ring";
        case "spr_wheel": return "Dash burst";
        case "spr_leg_spring":
        case "spr_leg_hook": return "Grapple pull";
        case "spr_arm_default": return "Melee punch";
        case "spr_leg_default":
        case "base":
        case "":
            return "Standard";
        default: return "Standard";
    }
}

function limb_ui_limb_description(equipped_id) {
    var name = limb_ui_limb_display_name(equipped_id);
    var blurb = limb_ui_equipped_blurb(equipped_id);
    if (name != "") return name + "\n" + blurb;
    return blurb;
}

function limb_ui_bind_label(slot) {
    switch (slot) {
        case "arm_l": return "LEFT CLICK";
        case "arm_r": return "RIGHT CLICK";
        case "leg_l": return "SHIFT";
        case "leg_r": return "SPACE";
    }
    return "";
}

function limb_ui_bind_label_scale(label) {
    if (label == "LEFT CLICK" || label == "RIGHT CLICK") return 0.58;
    return 1;
}

function limb_ui_equip_slot_flash(sl, layout, mx, my, inventory_mode) {
    if (sl.slot == "arm_l") {
        if (!inventory_mode) return limb_arm_slot_key_held("arm_l");
        return mouse_check_button(mb_left) && limb_ui_equip_hit(layout, mx, my) == "arm_l";
    }
    if (sl.slot == "arm_r") {
        if (!inventory_mode) return limb_arm_slot_key_held("arm_r");
        return mouse_check_button(mb_right) && limb_ui_equip_hit(layout, mx, my) == "arm_r";
    }
    if (sl.slot == "leg_l") return limb_leg_slot_key_held("leg_l");
    if (sl.slot == "leg_r") return limb_leg_slot_key_held("leg_r");
    return false;
}

function limb_ui_draw_text_box(x, y, text, halign, valign, col, scale = 1) {
    scale *= GAME_UI_TEXT_SCALE;
    draw_set_halign(halign);
    draw_set_valign(valign);
    draw_set_alpha(1);
    draw_set_color(col);
    if (scale == 1) draw_text(x, y, text);
    else draw_text_transformed(x, y, text, scale, scale, 0);
}

function limb_ui_draw_sprite_centered(rx, ry, rw, rh, spr, frame, slot, pad, scale_mul = 1) {
    var cx = rx + rw * 0.5;
    var cy = ry + rh * 0.5;
    var sw = sprite_get_width(spr);
    var sh = sprite_get_height(spr);
    var sc = min((rw - pad * 2) / sw, (rh - pad * 2) / sh) * scale_mul;
    var side = limb_slot_side(slot);
    var bl = sprite_get_bbox_left(spr);
    var br = sprite_get_bbox_right(spr);
    var bt = sprite_get_bbox_top(spr);
    var bb = sprite_get_bbox_bottom(spr);
    var ox = sprite_get_xoffset(spr);
    var oy = sprite_get_yoffset(spr);
    var sx = side * sc;
    var local_cx = (bl + br) * 0.5 - ox;
    var local_cy = (bt + bb) * 0.5 - oy;
    var dx = cx - local_cx * sx;
    var dy = cy - local_cy * sc;
    limb_draw_sprite(dx, dy, spr, frame, side, 1, sc, 0, c_white);
}

function limb_ui_inventory_focus_kind(ui) {
    if (!ui.inventory_open) return "";
    if (ui.drag_active && ui.drag_kind != "") return ui.drag_kind;
    if (ui.stash_hover_kind != "") return ui.stash_hover_kind;
    return "";
}

// grabbing an arm? grey out leg boxes (and the other way around)
function limb_ui_equip_slot_dimmed(ui, slot, inventory_mode) {
    if (!inventory_mode) return false;
    var focus = limb_ui_inventory_focus_kind(ui);
    if (focus == "") return false;
    var slot_k = limb_slot_kind(slot);
    return focus != slot_k;
}

function limb_ui_draw_box(x, y, w, h, sprite, frame, slot, flash, drop_ok = false, inventory_mode = false, dimmed = false) {
    var y1 = y - h;
    var y2 = y;

    if (flash || drop_ok) {
        draw_set_color(drop_ok ? make_color_rgb(80, 200, 120) : c_yellow);
        draw_set_alpha(drop_ok ? 0.35 : 0.45);
        draw_rectangle(x - 2, y1 - 2, x + w + 2, y2 + 2, false);
        draw_set_alpha(0.9);
    }

    draw_set_alpha(dimmed ? 0.42 : 1);
    draw_set_color(dimmed ? make_color_rgb(14, 14, 18) : make_color_rgb(24, 24, 32));
    draw_rectangle(x, y1, x + w, y2, false);
    var border = make_color_rgb(180, 180, 200);
    if (dimmed) border = make_color_rgb(72, 72, 88);
    else if (flash) border = c_yellow;
    else if (drop_ok) border = make_color_rgb(100, 220, 140);
    draw_set_color(border);
    draw_rectangle(x, y1, x + w, y2, true);

    if (sprite != -1 && sprite_exists(sprite)) {
        var pad = inventory_mode ? 5 : LIMB_UI_COMPACT_BOX_PAD;
        var mul = inventory_mode ? 0.88 : LIMB_UI_COMPACT_BOX_SPRITE_MUL;
        var spr_a = dimmed ? 0.45 : 1;
        draw_set_alpha(spr_a);
        limb_ui_draw_sprite_centered(x, y1, w, h, sprite, frame, slot, pad, mul);
    }
    draw_set_alpha(1);
}

function limb_ui_draw_inv_cell(rect, sprite_id, hover, ghost) {
    var cell_x = rect.x;
    var cell_y = rect.y;
    var w = rect.w;
    var h = rect.h;
    var spr = limb_catalog_sprite(sprite_id);
    if (spr == -1) return;

    draw_set_color(make_color_rgb(18, 18, 26));
    draw_rectangle(cell_x, cell_y, cell_x + w, cell_y + h, false);
    draw_set_color(hover ? make_color_rgb(220, 220, 240) : make_color_rgb(120, 120, 140));
    draw_rectangle(cell_x, cell_y, cell_x + w, cell_y + h, true);

    var slot = (string_pos("spr_arm", sprite_id) == 1) ? "arm_l" : "leg_l";
    var mul = (hover ? LIMB_UI_HOVER_SCALE : 1) * 0.95;
    draw_set_alpha(ghost ? 0.35 : 1);
    limb_ui_draw_sprite_centered(cell_x, cell_y, w, h, spr, 0, slot, 10, mul);
    draw_set_alpha(1);
}

function limb_ui_place_inv_grid(items, start_x, start_y, cell, gap, cols) {
    var out = [];
    for (var i = 0; i < array_length(items); i++) {
        var col = i mod cols;
        var row = i div cols;
        var cell_x = start_x + col * (cell + gap);
        var cell_y = start_y + row * (cell + gap);
        array_push(out, {
            id: items[i].id,
            kind: items[i].kind,
            x: cell_x, y: cell_y, w: cell, h: cell,
            cx: cell_x + cell * 0.5, cy: cell_y + cell * 0.5,
        });
    }
    return out;
}

function limb_ui_compute_layout(ui) {
    var gw = display_get_gui_width();
    var gh = display_get_gui_height();
    var s = ui.ui_inventory_scale;
    var cell = LIMB_UI_INV_CELL;
    var gap = LIMB_UI_INV_GAP;
    var cols = LIMB_UI_INV_COLS;
    var inv_l = LIMB_UI_INV_MARGIN_L;
    var bw = ui.ui_box_w * s;
    var bh = ui.ui_box_h * s;
    var g = ui.ui_gap * s;
    var cs = ui.ui_center_sz * s;
    var label_h = 18 * s;

    var arms_src = [];
    var legs_src = [];
    var cat = limb_ui_catalog();
    for (var c = 0; c < array_length(cat); c++) {
        if (limb_catalog_sprite(cat[c].id) == -1) continue;
        if (!limb_is_unlocked(cat[c].id)) continue;
        if (cat[c].kind == "arm") array_push(arms_src, cat[c]);
        else array_push(legs_src, cat[c]);
    }

    var arm_count = array_length(arms_src);
    var leg_count = array_length(legs_src);
    var arm_rows = arm_count > 0 ? ceil(arm_count / cols) : 1;
    var leg_rows = leg_count > 0 ? ceil(leg_count / cols) : 1;
    var arms_block_h = arm_rows * cell + max(0, arm_rows - 1) * gap;
    var legs_block_h = leg_rows * cell + max(0, leg_rows - 1) * gap;
    var stash_h = LIMB_UI_LABEL_ABOVE + arms_block_h + LIMB_UI_SECTION_GAP + LIMB_UI_LABEL_ABOVE + legs_block_h;
    var usable_h = gh;
    var stash_top = (usable_h - stash_h) * 0.5;
    var arms_y = stash_top + LIMB_UI_LABEL_ABOVE;
    var inv_arms = limb_ui_place_inv_grid(arms_src, inv_l, arms_y, cell, gap, cols);
    var legs_y = arms_y + arms_block_h + LIMB_UI_SECTION_GAP + LIMB_UI_LABEL_ABOVE;
    var inv_legs = limb_ui_place_inv_grid(legs_src, inv_l, legs_y, cell, gap, cols);

    var stash_right = inv_l + cols * cell + (cols - 1) * gap;
    var slot_w = bw;
    var slot_h = max(32, round(bh * LIMB_UI_INVENTORY_BOX_SCALE));
    var slot_gap = LIMB_UI_INVENTORY_SLOT_GAP * (s / 2.88);
    var grid_w = 2 * slot_w + slot_gap;
    var arm_leg_gap = LIMB_UI_INVENTORY_ARM_LEG_GAP * (s / 2.88);
    var player_col_r = gw - LIMB_UI_LOADOUT_MARGIN_R;
    var mid_span = max(grid_w + 120, gw - stash_right - LIMB_UI_LOADOUT_MARGIN_R);
    var player_col_w = clamp(round(mid_span * LIMB_UI_INVENTORY_PLAYER_COL_FRAC), 140, mid_span - grid_w - 48);
    var player_col_l = player_col_r - player_col_w;

    var equip_band_l = stash_right + LIMB_UI_EQUIP_GAP_FROM_STASH;
    var equip_band_r = player_col_l - LIMB_UI_INVENTORY_PLAYER_COL_GAP;
    var equip_band_w = max(grid_w, equip_band_r - equip_band_l);
    // bias > 0.5 shoves equip grid toward the player preview column
    var equip_ox = equip_band_l + (equip_band_w - grid_w) * LIMB_UI_INVENTORY_EQUIP_CENTER_BIAS;
    var equip_right = equip_ox + grid_w;
    if (equip_right + LIMB_UI_INVENTORY_PLAYER_COL_GAP > player_col_l) {
        player_col_l = equip_right + LIMB_UI_INVENTORY_PLAYER_COL_GAP;
        player_col_w = max(64, player_col_r - player_col_l);
    }
    var player_col_cx = player_col_l + player_col_w * 0.5;

    var key_row = round(18 * GAME_UI_TEXT_SCALE);
    var hero_gap = LIMB_UI_INVENTORY_HERO_GAP * (s / 2.88);
    var hero_sc = LIMB_UI_HERO_LABEL_SCALE * GAME_UI_TEXT_SCALE;
    var hero_extra = LIMB_UI_INVENTORY_HERO_EXTRA_Y * (s / 2.88);
    var hero_line = round(string_height("BUILD YOU") * hero_sc);
    var grid_block_h = slot_h + key_row + arm_leg_gap + slot_h + key_row;
    var pane_pad = LIMB_UI_INVENTORY_PANE_PAD * (s / 2.88);

    var grid_top = (gh - grid_block_h) * 0.5;
    var arm_base = grid_top + slot_h;
    var leg_base = arm_base + key_row + arm_leg_gap + slot_h;

    var psc_target = ui.ui_player_scale * s * LIMB_UI_INVENTORY_PLAYER_SCALE;
    var spr_h = sprite_get_height(spr_player);
    var spr_w = sprite_get_width(spr_player);
    var leg_tail = LIMB_LEG_SLOT_Y + LIMB_LEG_PREVIEW_EXTENT;
    var col_stack_h = gh - pane_pad * 2;
    var psc_by_w = (spr_w > 0) ? (player_col_w * 0.92 / spr_w) : psc_target;
    var psc_by_h = (spr_h + leg_tail > 0)
        ? ((col_stack_h - hero_gap - hero_extra - hero_line) / (spr_h + leg_tail)) : psc_target;
    var player_psc = min(psc_target, psc_by_w, psc_by_h);
    var player_half_h = spr_h * player_psc * 0.5;
    var player_stack_h = player_half_h * 2 + leg_tail * player_psc + hero_gap + hero_extra + hero_line;
    var player_stack_top = (gh - player_stack_h) * 0.5;

    var cx = player_col_cx;
    var cy = player_stack_top + player_half_h;
    var hero_label_y = cy + leg_tail * player_psc + hero_gap + hero_extra;
    if (instance_exists(obj_player)) {
        hero_label_y = limb_ui_inventory_leg_bottom_y(obj_player, cx, cy, player_psc) + hero_gap + hero_extra;
    }

    var slot_meta = [
        { slot: "arm_l", col: 0, row: 0 },
        { slot: "arm_r", col: 1, row: 0 },
        { slot: "leg_l", col: 0, row: 1 },
        { slot: "leg_r", col: 1, row: 1 },
    ];
    var equip = [];
    for (var e = 0; e < array_length(slot_meta); e++) {
        var meta = slot_meta[e];
        var sx = equip_ox + meta.col * (slot_w + slot_gap);
        var base = (meta.row == 0) ? arm_base : leg_base;
        array_push(equip, {
            slot: meta.slot,
            key: limb_ui_bind_label(meta.slot),
            x: sx,
            base: base,
            key_below: true,
            w: slot_w,
            h: slot_h,
            y1: base - slot_h,
            y2: base,
        });
    }

    var arm_row_y1 = arm_base - slot_h;
    var desc_w = max(grid_w, min(LIMB_UI_DESC_MAX_W, grid_w * 2.2));
    var desc_panel = {
        x: equip_ox,
        w: grid_w,
        arm_row_y1: arm_row_y1,
        max_w: desc_w,
    };

    return {
        gw: gw, gh: gh, scale: s,
        inv_cell: cell,
        inv_arms: inv_arms,
        inv_legs: inv_legs,
        inv_margin_l: inv_l,
        arms_label_y: arms_y - 6,
        legs_label_y: legs_y - 6,
        equip: equip,
        player_cx: cx,
        player_cy: cy,
        player_psc: player_psc,
        player_r: player_half_h * 0.95,
        hero_label_y: hero_label_y,
        desc_panel: desc_panel,
    };
}

function limb_ui_inv_hit(layout, mx, my) {
    var lists = [layout.inv_arms, layout.inv_legs];
    for (var L = 0; L < array_length(lists); L++) {
        var arr = lists[L];
        for (var i = 0; i < array_length(arr); i++) {
            if (limb_ui_point_in_rect(mx, my, arr[i])) return arr[i];
        }
    }
    return undefined;
}

function limb_ui_equip_hit(layout, mx, my) {
    for (var i = 0; i < array_length(layout.equip); i++) {
        var sl = layout.equip[i];
        if (mx >= sl.x && mx <= sl.x + sl.w && my >= sl.y1 && my <= sl.y2) {
            return sl.slot;
        }
    }
    return "";
}

function limb_ui_step(ui) {
    if (!ui.inventory_open || !instance_exists(obj_player)) return;

    var layout = limb_ui_compute_layout(ui);
    ui.inv_layout = layout;
    var m = limb_ui_mouse_gui();
    ui.hover_id = "";
    ui.hover_desc = "";
    ui.stash_hover_kind = "";

    if (ui.drag_active) {
        ui.hover_desc = limb_ui_limb_description(ui.drag_id);
        if (mouse_check_button_pressed(mb_left)) {
            var slot = limb_ui_equip_hit(layout, m.x, m.y);
            if (slot != "" && limb_slot_kind(slot) == ui.drag_kind) {
                limb_inventory_activate(obj_player, slot, ui.drag_id);
                ui.drag_active = false;
                ui.drag_id = "";
                ui.drag_kind = "";
            } else {
                var swap = limb_ui_inv_hit(layout, m.x, m.y);
                if (swap != undefined && swap.id != ui.drag_id) {
                    ui.drag_id = swap.id;
                    ui.drag_kind = swap.kind;
                } else {
                    ui.drag_active = false;
                    ui.drag_id = "";
                    ui.drag_kind = "";
                }
            }
        }
        return;
    }

    var inv = limb_ui_inv_hit(layout, m.x, m.y);
    if (inv != undefined) {
        ui.hover_id = inv.id;
        ui.stash_hover_kind = inv.kind;
        ui.hover_desc = limb_ui_limb_description(inv.id);
    } else {
        var slot = limb_ui_equip_hit(layout, m.x, m.y);
        if (slot != "") {
            ui.hover_id = limb_get_equipped_id(obj_player, slot);
            ui.hover_desc = limb_ui_limb_description(ui.hover_id);
        }
    }

    if (mouse_check_button_pressed(mb_left) && inv != undefined) {
        ui.drag_active = true;
        ui.drag_id = inv.id;
        ui.drag_kind = inv.kind;
        ui.drag_home_cx = inv.cx;
        ui.drag_home_cy = inv.cy;
    }
}

function limb_ui_draw_overlay() {
    var gw = display_get_gui_width();
    var gh = display_get_gui_height();
    draw_set_alpha(0.5);
    draw_set_color(c_black);
    draw_rectangle(0, 0, gw, gh, false);
    draw_set_alpha(1);
}

function limb_ui_draw_desc_panel(anchor, text) {
    if (is_undefined(anchor) || text == "") return;

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    var sc = LIMB_UI_DESC_TEXT_SCALE * GAME_UI_TEXT_SCALE;
    var panel_w = LIMB_UI_DESC_MAX_W;
    if (variable_struct_exists(anchor, "max_w")) panel_w = anchor.max_w;
    var inner_w = (panel_w - LIMB_UI_DESC_PAD_X * 2) / sc;
    var th = string_height_ext(text, -1, inner_w) * sc;
    var ph = th + LIMB_UI_DESC_PAD_Y * 2;
    var px = anchor.x;
    var py = 0;
    if (variable_struct_exists(anchor, "arm_row_y1")) {
        if (variable_struct_exists(anchor, "w")) {
            px = anchor.x + (anchor.w - panel_w) * 0.5;
        }
        py = anchor.arm_row_y1 - LIMB_UI_DESC_ABOVE_EQUIP_GAP - ph;
    } else if (variable_struct_exists(anchor, "cy")) {
        py = anchor.cy - ph * 0.5;
    } else return;

    draw_set_alpha(1);
    draw_set_color(make_color_rgb(225, 225, 238));
    draw_text_transformed(px, py + LIMB_UI_DESC_PAD_Y, text, sc, sc, 0);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}

function limb_ui_draw_inv_list(ui, arr, mx, my) {
    for (var i = 0; i < array_length(arr); i++) {
        var it = arr[i];
        var hover = !ui.drag_active && limb_ui_point_in_rect(mx, my, it);
        var dragging = ui.drag_active && ui.drag_id == it.id;
        if (dragging) limb_ui_draw_inv_cell(it, it.id, false, true);
        else limb_ui_draw_inv_cell(it, it.id, hover, false);
    }
}

function limb_ui_draw_inventory_stash(ui, layout) {
    var m = limb_ui_mouse_gui();
    var label_col = make_color_rgb(200, 200, 220);
    limb_ui_draw_text_box(layout.inv_margin_l, layout.arms_label_y, "ARMS", fa_left, fa_bottom, label_col);
    limb_ui_draw_text_box(layout.inv_margin_l, layout.legs_label_y, "LEGS", fa_left, fa_bottom, label_col);

    limb_ui_draw_inv_list(ui, layout.inv_arms, m.x, m.y);
    limb_ui_draw_inv_list(ui, layout.inv_legs, m.x, m.y);
}

function limb_ui_draw_equip_cluster(ui, layout, inventory_mode) {
    if (!instance_exists(obj_player)) return;
    var p = obj_player;
    limb_loadout_init(p);
    var s = layout.scale;
    var m = ui.ui_margin * (inventory_mode ? 1.2 : 1);
    var kg = ui.ui_key_gap * (inventory_mode ? 1.5 : 1);
    var mous = limb_ui_mouse_gui();
    var drop_slot = "";
    if (ui.drag_active) drop_slot = limb_ui_equip_hit(layout, mous.x, mous.y);

    draw_set_alpha(0.9);
    draw_set_color(c_white);
    draw_set_halign(fa_center);

    for (var i = 0; i < array_length(layout.equip); i++) {
        var sl = layout.equip[i];
        var vis = limb_ui_slot_visuals(p, sl.slot);
        var kx = sl.x + sl.w * 0.5;
        var flash = limb_ui_equip_slot_flash(sl, layout, mous.x, mous.y, inventory_mode);
        var ok = ui.drag_active && drop_slot == sl.slot && limb_slot_kind(sl.slot) == ui.drag_kind;

        var dim = limb_ui_equip_slot_dimmed(ui, sl.slot, inventory_mode);
        var key_col = dim ? make_color_rgb(110, 110, 128) : (flash ? c_yellow : c_white);
        var ks = limb_ui_bind_label_scale(sl.key);
        if (sl.key_below) {
            limb_ui_draw_box(sl.x, sl.base, sl.w, sl.h, vis.sprite, vis.frame, sl.slot, flash, ok, inventory_mode, dim);
            draw_set_alpha(dim ? 0.5 : 1);
            limb_ui_draw_text_box(kx, sl.base + kg, sl.key, fa_center, fa_top, key_col, ks);
            draw_set_alpha(1);
        } else {
            draw_set_alpha(dim ? 0.5 : 1);
            limb_ui_draw_text_box(kx, sl.y1 - kg, sl.key, fa_center, fa_bottom, key_col, ks);
            draw_set_alpha(1);
            limb_ui_draw_box(sl.x, sl.base, sl.w, sl.h, vis.sprite, vis.frame, sl.slot, flash, ok, inventory_mode, dim);
        }
    }

    var psc = inventory_mode && variable_struct_exists(layout, "player_psc")
        ? layout.player_psc
        : ui.ui_player_scale * (inventory_mode ? s * 1.02 : 1);

    if (inventory_mode) {
        limb_ui_draw_player_limb_preview_layer(p, layout.player_cx, layout.player_cy, psc, ["leg_l", "leg_r"]);
        limb_ui_draw_player_limb_preview_layer(p, layout.player_cx, layout.player_cy, psc, ["arm_l", "arm_r"]);
        draw_sprite_ext(p.sprite_index, p.image_index, layout.player_cx, layout.player_cy, psc, psc, 0, c_white, 1);
        var hero_y = variable_struct_exists(layout, "hero_label_y")
            ? layout.hero_label_y
            : limb_ui_inventory_leg_bottom_y(p, layout.player_cx, layout.player_cy, psc)
                + LIMB_UI_INVENTORY_HERO_GAP + LIMB_UI_INVENTORY_HERO_EXTRA_Y;
        limb_ui_draw_text_box(layout.player_cx, hero_y, "BUILD YOU",
            fa_center, fa_top, make_color_rgb(225, 225, 238), LIMB_UI_HERO_LABEL_SCALE);
    } else {
        draw_set_color(make_color_rgb(200, 200, 220));
        draw_circle(layout.player_cx, layout.player_cy, layout.player_r, true);
        limb_ui_draw_player_limb_preview_layer(p, layout.player_cx, layout.player_cy, psc, ["leg_l", "leg_r"]);
        draw_sprite_ext(p.sprite_index, p.image_index, layout.player_cx, layout.player_cy, psc, psc, 0, c_white, 1);
        limb_ui_draw_player_limb_preview_layer(p, layout.player_cx, layout.player_cy, psc, ["arm_l", "arm_r"]);
    }
    draw_set_alpha(1);

    draw_set_alpha(1);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}

function limb_ui_draw_dragged(ui) {
    if (!ui.drag_active || ui.drag_id == "") return;
    var spr = limb_catalog_sprite(ui.drag_id);
    if (spr == -1) return;
    var m = limb_ui_mouse_gui();
    var sw = sprite_get_width(spr);
    var sh = sprite_get_height(spr);
    var cell = LIMB_UI_INV_CELL;
    if (!is_undefined(ui.inv_layout) && variable_struct_exists(ui.inv_layout, "inv_cell")) {
        cell = ui.inv_layout.inv_cell;
    }
    var sc = min(cell / sw, cell / sh) * LIMB_UI_HOVER_SCALE;
    draw_sprite_ext(spr, 0, m.x, m.y, sc, sc, 0, c_white, 0.95);
}

function limb_ui_draw_panel_compact(ui) {
    if (!instance_exists(obj_player)) return;
    var gw = display_get_gui_width();
    var gh = display_get_gui_height();
    var s = ui.ui_compact_scale;
    var m = ui.ui_margin;
    var bw = ui.ui_box_w * s;
    var bh = ui.ui_box_h * s;
    var g = ui.ui_gap * s;
    var cs = ui.ui_center_sz * s;
    var label_h = 18 * s;
    var layout_w = bw + g + cs + g + bw;
    var stack_h = bh + g + cs + g + bh + label_h;
    var ox = gw - m - layout_w;
    var leg_base = gh - m - label_h;
    var col_l = ox;
    var col_r = ox + bw + g + cs + g;
    var arm_pinch = LIMB_UI_ARM_PINCH * s * 0.75;
    var cx = ox + bw + g + cs * 0.5;
    var center_top = leg_base - bh - g;
    var center_bot = center_top - cs;
    var arm_base = center_bot - g;
    var cy = (center_top + center_bot) * 0.5;

    var layout = {
        gw: gw, gh: gh, scale: s,
        equip: [
            { slot: "arm_l", key: limb_ui_bind_label("arm_l"), x: col_l + arm_pinch, base: arm_base, key_below: false, w: bw, h: bh, y1: arm_base - bh, y2: arm_base },
            { slot: "arm_r", key: limb_ui_bind_label("arm_r"), x: col_r - arm_pinch, base: arm_base, key_below: false, w: bw, h: bh, y1: arm_base - bh, y2: arm_base },
            { slot: "leg_l", key: limb_ui_bind_label("leg_l"), x: col_l, base: leg_base, key_below: true, w: bw, h: bh, y1: leg_base - bh, y2: leg_base },
            { slot: "leg_r", key: limb_ui_bind_label("leg_r"), x: col_r, base: leg_base, key_below: true, w: bw, h: bh, y1: leg_base - bh, y2: leg_base },
        ],
        player_cx: cx, player_cy: cy, player_r: cs * 0.52,
    };
    limb_ui_draw_equip_cluster(ui, layout, false);
}

function limb_ui_draw_corner_hint(text) {
    var gh = display_get_gui_height();
    limb_ui_draw_text_box(18, gh - 12, text, fa_left, fa_bottom, make_color_rgb(165, 165, 185));
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}

function limb_ui_draw_shift_hint() {
    limb_ui_draw_corner_hint("TAB for INVENTORY");
}

function limb_ui_draw(ui) {
    game_set_font();
    if (ui.inventory_open) {
        limb_ui_draw_overlay();
        var layout = limb_ui_compute_layout(ui);
        ui.inv_layout = layout;
        limb_ui_draw_inventory_stash(ui, layout);
        limb_ui_draw_equip_cluster(ui, layout, true);
        limb_ui_draw_dragged(ui);
        limb_ui_draw_desc_panel(layout.desc_panel, ui.hover_desc);
        limb_ui_draw_corner_hint("TAB to EXIT");
    } else {
        limb_ui_draw_panel_compact(ui);
        limb_ui_draw_shift_hint();
    }
}