import os, re, shutil
root = os.getcwd()
def rd(p): return open(os.path.join(root,p)).read()
def wr(p,s):
    os.makedirs(os.path.dirname(os.path.join(root,p)), exist_ok=True)
    open(os.path.join(root,p),"w").write(s)
def rep(p, a, b, count=1):
    s = rd(p)
    assert s.count(a)==count, (p, a, s.count(a))
    wr(p, s.replace(a,b))

assert os.path.exists(os.path.join(root,"scripts/scr_juice/scr_juice.gml"))
wr("scripts/scr_juice/scr_juice.yy", rd("scripts/scr_camera/scr_camera.yy").replace("scr_camera","scr_juice"))
yy = rd("objects/obj_game/obj_game.yy").replace("obj_game","obj_juice")
wr("objects/obj_juice/obj_juice.yy", yy)
wr("objects/obj_juice/Create_0.gml", "// Limb game - by Johann Varghese, Owen and team\n\n// Juice controller: owns the effects state, ticks it and draws it above everything (below the GUI).\njuice_init();\n")
wr("objects/obj_juice/Step_0.gml", "// runs even while the game is hit-stopped (it is what counts the hit-stop down)\njuice_step();\n")
wr("objects/obj_juice/Draw_0.gml", "juice_draw();\n")
wr("objects/obj_juice/Draw_64.gml", "juice_draw_gui();\n")
rep("objects/obj_game/Create_0.gml", "// lighting overlay (created last)",
    "// juice (shake / particles / numbers) - above the lighting overlay\nif (!instance_exists(obj_juice)) instance_create_depth(0, 0, -16000, obj_juice);\n\n// lighting overlay (created last)")

# ---- pause hook + camera shake ----
rep("scripts/scr_limb_ui/scr_limb_ui.gml", "function game_paused() {\n",
    "function game_paused() {\n    // hit-stop / slow-mo (scr_juice)\n    if (variable_global_exists(\"juice\") && (global.juice.hitstop > 0 || global.juice.slow_skip)) return true;\n")
rep("scripts/scr_camera/scr_camera.gml", "    camera_set_view_pos(cam, view_x, view_y);\n}",
    "    // screen shake (scr_juice)\n    if (variable_global_exists(\"juice\")) {\n        view_x += global.juice.shake_x;\n        view_y += global.juice.shake_y;\n    }\n\n    camera_set_view_pos(cam, view_x, view_y);\n}")

# ---- enemy ----
rep("objects/obj_enemy/Create_0.gml", "hit_flash = 0;\n", "hit_flash = 0;\nsq_x = 1;                           // squash & stretch on hit (juice)\nsq_y = 1;\nstun = 0;                           // frames frozen (metal zap)\ngoop_t = 0;                         // green tint while standing in goop\n")
rep("objects/obj_enemy/Create_0.gml", "function take_damage(d) {\n    hp -= d;\n    hit_flash = 6;\n    if (hp <= 0) instance_destroy();\n}",
"""// _col / _dir / _src are juice info: hit colour, direction the hit travels (-1 = none), limb id for the hit sound
function take_damage(d, _col = c_white, _dir = -1, _src = "limb") {
    if (hp <= 0) return; // already dying this frame
    hp -= d;
    hit_flash = 6;
    juice_hit(self, d, _col, _dir);
    juice_shake(0.05);
    limb_play(_src, "hit", 0.12);
    if (hp <= 0) {
        juice_enemy_death(self, _col, _dir);
        limb_play(_src, "death", 0.1);
        instance_destroy();
    }
}""")
rep("objects/obj_enemy/Step_0.gml", "if (hit_flash > 0) hit_flash -= 1;\n",
"""if (hit_flash > 0) hit_flash -= 1;
if (goop_t > 0) goop_t -= 1;
sq_x = lerp(sq_x, 1, 0.3);   // squash pops back
sq_y = lerp(sq_y, 1, 0.3);
if (stun > 0) {              // zapped - frozen in place, jittering
    stun -= 1;
    if (stun mod 2 == 0) sq_x = 1.12;
    exit;
}
""")
rep("objects/obj_enemy/Draw_0.gml", "draw_sprite_ext(spr_enemy_box, 0, x, y, image_xscale, image_yscale, 0, (hit_flash > 0) ? c_white : col, 1);",
"""var body_col = col;
if (goop_t > 0) body_col = merge_color(col, make_color_rgb(48, 210, 72), 0.55);
if (stun > 0) body_col = merge_color(col, make_color_rgb(255, 230, 60), 0.5);
if (hit_flash > 0) body_col = c_white;
draw_sprite_ext(spr_enemy_box, 0, x, y, image_xscale * sq_x, image_yscale * sq_y, 0, body_col, 1);""")

# ---- importer / README ----
rep("_tools/import_sounds.py", 'EVENTS = ["use","equip","loop"]', 'EVENTS = ["use","equip","loop","hit","death"]')
wr("_sounds_drop/README.txt", rd("_sounds_drop/README.txt") + "\nHit / kill sounds: limb_hit.wav, limb_death.wav play for any limb; per limb override: arm_gun_hit.wav, leg_goop_death.wav, ...\n")

# ---- equip fx ----
rep("scripts/scr_equip/scr_equip.gml", "    limb_loadout_init(player);\n    player.limb_loadout[$ slot] = {\n        sprite: sprite,",
    "    limb_loadout_init(player);\n    var prev_id = player.limb_loadout[$ slot].id;\n    player.limb_loadout[$ slot] = {\n        sprite: sprite,")
rep("scripts/scr_equip/scr_equip.gml", '    limb_play(limb_id, "equip");\n',
    '    limb_play(limb_id, "equip");\n    if (prev_id != limb_id && limb_id != "spr_arm_default" && limb_id != "spr_leg_default" && limb_id != "base" && limb_id != "") juice_equip_fx(l);\n')

# ---- punch ----
rep("objects/obj_limb/Step_2.gml", "            e.take_damage(punch_damage);\n",
    "            e.take_damage(punch_damage, c_white, punch_dir, \"spr_arm_default\");\n            juice_shake(0.22);\n            juice_hitstop(2);\n")
rep("objects/obj_limb/Step_2.gml", "    y = sy + lengthdir_y(punch_reach * ext, punch_dir);\n",
    "    y = sy + lengthdir_y(punch_reach * ext, punch_dir);\n    if (ext > 0.15 && ext < 1) juice_ghost(sprite_index, image_index, x, y, limb_draw_xscale(side, 1, arm_scale), arm_scale, 0, c_white, 7, false, true);\n")

# ---- projectiles ----
rep("objects/obj_proj_gun/Step_0.gml", "pause_bolt_y = y;\n", "pause_bolt_y = y;\njuice_burst(x, y, make_color_rgb(255, 220, 110), 1, -1, 180, 0, 0.4, 6, 2);   // bullet trail\n")
rep("objects/obj_proj_gun/Step_0.gml", "if (place_meeting(x, y, obj_wall)) instance_destroy();",
    "if (place_meeting(x, y, obj_wall)) {\n    juice_burst(x, y, make_color_rgb(255, 220, 110), 6, direction + 180, 60, 1, 3, 10, 2);\n    instance_destroy();\n}")
rep("objects/obj_proj_gun/Step_0.gml", "    hit.take_damage(damage);\n",
    "    juice_burst(x, y, make_color_rgb(255, 220, 110), 6, direction + 180, 60, 1, 3.5, 12, 2);\n    juice_shake(0.1);\n    hit.take_damage(damage, make_color_rgb(255, 220, 110), direction, \"spr_arm_gun\");\n")
rep("objects/obj_proj_wizard/Step_0.gml", "pause_bolt_y = y;\n", "pause_bolt_y = y;\njuice_burst(x, y, make_color_rgb(255, 120, 50), 2, -1, 180, 0, 0.8, 10, 3);   // fire trail\n")
rep("objects/obj_proj_wizard/Draw_0.gml", "draw_self();",
"""draw_self();
gpu_set_blendmode(bm_add);
draw_set_color(make_color_rgb(255, 90, 40));
draw_set_alpha(0.35);
draw_circle(x, y, 9 + sin(current_time * 0.02) * 2, false);
draw_set_alpha(1);
gpu_set_blendmode(bm_normal);
draw_set_color(c_white);""")

# ---- scr_limbs ----
L = "scripts/scr_limbs/scr_limbs.gml"
rep(L, "    limb_ranged_spawn_projectile(p, gun, obj_proj_gun, GUN_BULLET_SPEED, GUN_BULLET_DMG);\n",
        "    limb_ranged_spawn_projectile(p, gun, obj_proj_gun, GUN_BULLET_SPEED, GUN_BULLET_DMG);\n    limbs_gun_fire_juice(gun);\n")
rep(L, "        limb_ranged_spawn_projectile(p, limb, obj_proj_wizard, 5, WIZARD_PROJ_DMG);\n",
        "        limb_ranged_spawn_projectile(p, limb, obj_proj_wizard, 5, WIZARD_PROJ_DMG);\n        limbs_wizard_fire_juice(limb);\n")
rep(L, "    wizard_proj_splash_vfx(x, y);\n",
"""    wizard_proj_splash_vfx(x, y);
    var wcol = make_color_rgb(255, 90, 40);
    juice_burst(x, y, wcol, 28, -1, 180, 1.5, 5.5, 24, 3);
    juice_burst(x, y, make_color_rgb(255, 220, 120), 12, -1, 180, 1, 4, 16, 2);
    juice_ring(x, y, 6, WIZARD_SPLASH_RADIUS, 16, make_color_rgb(255, 120, 50), 3);
    juice_flash(make_color_rgb(255, 140, 60), 0.18);
    juice_shake(0.4);
    juice_hitstop(2);
""")
rep(L, "        e.take_damage(max(1, round(damage * falloff)));\n",
        "        e.take_damage(max(1, round(damage * falloff)), wcol, point_direction(x, y, e.x, e.y), \"spr_arm_wizard_arm\");\n")
# tentacle
rep(L, "        arm.tentacle_active = TENTACLE_SWING_LEN;\n        limb_play(\"spr_arm_tentacle\", \"use\");\n",
        "        arm.tentacle_active = TENTACLE_SWING_LEN;\n        limb_play(\"spr_arm_tentacle\", \"use\");\n        juice_shake(0.12);\n")
rep(L, "    if (!variable_instance_exists(limb, \"tentacle_hit\")) limb.tentacle_hit = [];\n    var pose = limbs_tentacle_swing_pose_limb(p, limb, frames_left);\n",
"""    if (!variable_instance_exists(limb, "tentacle_hit")) limb.tentacle_hit = [];
    var pose = limbs_tentacle_swing_pose_limb(p, limb, frames_left);
    var tcol = make_color_rgb(190, 90, 255);
    juice_ghost(spr_arm_tentacle, 0, pose.draw_x, pose.draw_y, pose.scale, pose.scale, pose.angle, tcol, 9, false, true);
    juice_burst(pose.tip_x, pose.tip_y, tcol, 1, -1, 180, 0.3, 1.2, 12, 2.5);
""")
rep(L, "        e.take_damage(TENTACLE_SWING_DAMAGE);\n",
        "        e.take_damage(TENTACLE_SWING_DAMAGE, tcol, point_direction(pose.socket_x, pose.socket_y, e.x, e.y), \"spr_arm_tentacle\");\n        juice_shake(0.35);\n        juice_hitstop(3);\n")
# metal
rep(L, "    enemy.take_damage(METAL_SHOCK_DAMAGE);\n",
"""    enemy.take_damage(METAL_SHOCK_DAMAGE, METAL_SHOCK_COL, -1, "spr_arm_metal");
    if (instance_exists(enemy)) {
        enemy.stun = 14;
        juice_burst(enemy.x, enemy.y, METAL_SHOCK_COL, 10, -1, 180, 1.5, 4, 12, 2);
        juice_ring(enemy.x, enemy.y, 3, 22, 8, METAL_SHOCK_COL, 1);
    }
    juice_shake(0.2);
    juice_hitstop(2);
""")
rep(L, "    if (!limb.metal_active) return;\n    limbs_metal_shock_cds_tick(limb);\n",
        "    if (!limb.metal_active) return;\n    limbs_metal_shock_cds_tick(limb);\n    if (irandom(1) == 0) juice_burst(x1, y1, METAL_SHOCK_COL, 2, -1, 180, 0.8, 2.5, 8, 2);\n")
rep(L, "            if (!arm.metal_active) limb_play(\"spr_arm_metal\", \"use\");\n            arm.metal_active = true;\n            arm.metal_hold += 1;\n",
"""            if (!arm.metal_active) { limb_play("spr_arm_metal", "use"); juice_flash(METAL_SHOCK_COL, 0.15); juice_shake(0.15); }
            arm.metal_active = true;
            arm.metal_hold += 1;
            juice_shake(0.025);
            if (irandom(5) == 0) juice_flash(METAL_SHOCK_COL, 0.05);
""")
rep(L, "        limbs_metal_shock_draw_zap(pose.muzzle_x, pose.muzzle_y, shock_end.x, shock_end.y, arm.metal_draw_seed, frame + i * 17);\n",
"""        limbs_metal_shock_draw_zap(pose.muzzle_x, pose.muzzle_y, shock_end.x, shock_end.y, arm.metal_draw_seed, frame + i * 17);
        gpu_set_blendmode(bm_add);   // flickering glow at the muzzle
        draw_set_color(METAL_SHOCK_COL);
        draw_set_alpha(0.25 + random(0.25));
        draw_circle(pose.muzzle_x, pose.muzzle_y, 6 + random(4), false);
        draw_set_alpha(1);
        gpu_set_blendmode(bm_normal);
        draw_set_color(c_white);
""")
# shield
rep(L, "        if (dist < r) {\n            limbs_shield_place_on_ring(p, e, r + 6);\n        }\n",
"""        if (irandom(3) == 0) {   // ripple where the enemy hits the bubble
            var rx = p.x + lengthdir_x(r, dir), ry = p.y + lengthdir_y(r, dir);
            juice_ring(rx, ry, 2, 10, 8, c_white, 1);
            juice_burst(rx, ry, c_white, 2, dir, 40, 1, 2.5, 8, 2);
        }
        if (dist < r) {
            limbs_shield_place_on_ring(p, e, r + 6);
        }
""")
rep(L, "                limbs_shield_eject_inside(p, SHIELD_RADIUS); // first frame - kick anyone already inside\n",
"""                limbs_shield_eject_inside(p, SHIELD_RADIUS); // first frame - kick anyone already inside
                juice_ring(p.x, p.y, 8, SHIELD_RADIUS + 6, 14, c_white, 2);
                juice_burst(p.x, p.y, c_white, 14, -1, 180, 1.5, 3.5, 14, 2);
                juice_shake(0.12);
""")
rep(L, "            if (arm.shield_use_total >= SHIELD_MAX_USE) {\n",
"""            if (arm.shield_use_total >= SHIELD_MAX_USE) {
                juice_burst(p.x, p.y, c_white, 24, -1, 180, 2, 5, 20, 2.5);   // bubble pops
                juice_ring(p.x, p.y, SHIELD_RADIUS, SHIELD_RADIUS + 24, 12, c_white, 2);
                juice_flash(c_white, 0.15);
                juice_shake(0.25);
""")
# shockwave
rep(L, "    p.shockwave_hit = [];\n}\n",
"""    p.shockwave_hit = [];
    juice_shake(0.5);
    juice_flash(c_white, 0.2);
    juice_dust(p.x, p.y + 8, 16, 14);
    juice_ring(p.x, p.y, 6, p.shockwave_radius_max, 30, make_color_rgb(255, 170, 70), 3);
}
""")
rep(L, "    if (p.shockwave_radius >= p.shockwave_radius_max) p.shockwave_timer = 0;\n",
"""    if (p.shockwave_radius >= p.shockwave_radius_max) p.shockwave_timer = 0;
    for (var di = 0; di < 2; di++) {   // dust kicked up along the ring edge
        var da = random(360);
        juice_part(p.shockwave_x + lengthdir_x(p.shockwave_radius, da), p.shockwave_y + lengthdir_y(p.shockwave_radius, da),
            lengthdir_x(0.6, da), lengthdir_y(0.6, da) - 0.3, make_color_rgb(190, 180, 165), 20, 3, 0.9, 0, false);
    }
""")
rep(L, "        e.take_damage(SHOCKWAVE_DAMAGE);\n",
"""        e.take_damage(SHOCKWAVE_DAMAGE, make_color_rgb(255, 170, 70), point_direction(p.shockwave_x, p.shockwave_y, e.x, e.y), "spr_leg_muscle");
        juice_shake(0.25);
        juice_hitstop(2);
""")
# goop
s = rd(L)
a = s.index("function goop_rings_step() {")
b = s.index("function goop_rings_draw()")
new_goop = '''function goop_rings_step() {
    if (!instance_exists(obj_game)) return;
    var rings = obj_game.goop_rings;
    var gcol = GOOP_RING_COL;
    for (var i = array_length(rings) - 1; i >= 0; i--) {
        var r = rings[i];
        r.life -= 1;
        if (r.life <= 0) {
            juice_burst(r.x, r.y, gcol, 10, -1, 180, 0.5, 2, 20, 2.5);
            array_delete(rings, i, 1);
            continue;
        }
        if (irandom(3) == 0) {   // bubbles rising out of the puddle
            var ba = random(360);
            var bd = sqrt(random(1)) * GOOP_RING_RADIUS;
            juice_part(r.x + lengthdir_x(bd, ba), r.y + lengthdir_y(bd, ba) * 0.8, random_range(-0.15, 0.15),
                random_range(-0.6, -0.25), gcol, random_range(22, 36), random_range(2, 3.5), 0.99, 0, true);
        }
        r.tick -= 1;
        var ticking = (r.tick <= 0);
        if (ticking) r.tick = GOOP_RING_TICK_FRAMES; // ~once per second while enemy stands in it
        var list = ds_list_create();
        collision_circle_list(r.x, r.y, GOOP_RING_RADIUS, obj_enemy, false, true, list, false);
        for (var j = 0; j < ds_list_size(list); j++) {
            var e = list[| j];
            if (!instance_exists(e)) continue;
            e.goop_t = 6;   // green tint while standing in it
            if (ticking) e.take_damage(GUN_BULLET_DMG, gcol, -1, "spr_leg_goop");
        }
        ds_list_destroy(list);
    }
}

'''
s = s[:a] + new_goop + s[b:]
wr(L, s)
rep(L, "    limb_play(\"spr_leg_goop\", \"use\");\n",
        "    limb_play(\"spr_leg_goop\", \"use\");\n    juice_burst(x, y, GOOP_RING_COL, 16, -1, 180, 1, 3.5, 20, 3);\n    juice_ring(x, y, 4, GOOP_RING_RADIUS, 18, GOOP_RING_COL, 2);\n    juice_shake(0.12);\n")
# hook
rep(L, "    p.hook_ty = t.y;\n", "    p.hook_ty = t.y;\n    juice_burst(p.hook_tx, p.hook_ty, make_color_rgb(200, 205, 215), 10, -1, 180, 1, 3.5, 14, 2);\n    juice_ring(p.hook_tx, p.hook_ty, 2, 14, 10, make_color_rgb(200, 205, 215), 2);\n    juice_shake(0.1);\n")
rep(L, "    p.invuln = max(p.invuln, 2);\n    var remain",
        "    p.invuln = max(p.invuln, 2);\n    juice_ghost(p.sprite_index, p.image_index, p.x, p.y, p.side_face, 1, 0, make_color_rgb(150, 220, 255), 8, false, true);\n    var remain")
rep(L, "        move_unstick_inst(p); // don't stay glued to wall at end of pull\n",
        "        move_unstick_inst(p); // don't stay glued to wall at end of pull\n        juice_dust(p.x, p.y + 8, 8, 10);\n        juice_shake(0.12);\n")
# wheel
rep(L, "    p.invuln = max(p.invuln, p.spring_timer);\n",
        "    p.invuln = max(p.invuln, p.spring_timer);\n    juice_ghost(p.sprite_index, p.image_index, p.x, p.y, p.side_face, 1, 0, c_white, 9, false, true);\n    juice_dust(p.x, p.y + 8, 1, 4);\n")
rep(L, "    limb_play(\"spr_wheel\", \"use\");\n", "    limb_play(\"spr_wheel\", \"use\");\n    juice_dust(p.x, p.y + 8, 10, 10);\n    juice_shake(0.08);\n")

# ---- appended helpers ----
s = rd(L) + '''
// ---------------- juice helpers ----------------

function limbs_gun_fire_juice(gun) {
    var pose = gun.ranged_weapon_pose;
    if (is_undefined(pose)) return;
    var d = pose.aim;
    var gcol = make_color_rgb(255, 220, 110);
    juice_burst(pose.muzzle_x, pose.muzzle_y, gcol, 6, d, 22, 1.5, 4, 8, 2.5);
    juice_burst(pose.muzzle_x, pose.muzzle_y, c_white, 2, d, 10, 2, 4, 6, 3);
    juice_ring(pose.muzzle_x, pose.muzzle_y, 2, 9, 6, gcol, 1);
    juice_shell(pose.muzzle_x, pose.muzzle_y, d);
    juice_shake(0.07);
}

function limbs_wizard_fire_juice(limb) {
    var pose = limb.ranged_weapon_pose;
    if (is_undefined(pose)) return;
    var wcol = make_color_rgb(255, 90, 40);
    juice_burst(pose.muzzle_x, pose.muzzle_y, wcol, 12, pose.aim, 50, 1, 3.5, 16, 3);
    juice_ring(pose.muzzle_x, pose.muzzle_y, 2, 16, 10, wcol, 2);
    juice_flash(wcol, 0.05);
    juice_shake(0.1);
}
'''
wr(L, s)
print("patched")
