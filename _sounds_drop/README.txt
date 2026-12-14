Drop .wav / .ogg / .mp3 files here, then run:  python3 _tools/import_sounds.py   (GameMaker closed)

Name each file  <limb id without spr_>_<event>  ("snd_" is added for you):
  arm_tentacle_use.wav   arm_gun_use.wav   arm_metal_use.wav   arm_shield_use.wav   arm_wizard_arm_use.wav
  leg_muscle_use.wav     leg_goop_use.wav  leg_hook_use.wav    leg_spring_use.wav   wheel_use.wav
  arm_flower_use.wav	 arm_giant_toothpick_use.wav
  <anything>_equip.wav   e.g. arm_gun_equip.wav
Fallbacks for every limb without its own:  limb_use.wav, limb_equip.wav

Looping while equipped (passives like the sonic leg): <limb>_loop.wav  e.g. leg_sonic_loop.wav

Hit / kill sounds: limb_hit.wav, limb_death.wav play for any limb; per limb override: arm_gun_hit.wav, leg_goop_death.wav, ...

Held abilities (loops only while the button is held, e.g. the metal zap): arm_metal_hold.wav
