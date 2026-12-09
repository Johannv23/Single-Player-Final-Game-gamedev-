"""Import audio from _sounds_drop/ into the GameMaker project (creates the sound resource + registers it).
Run from anywhere with GameMaker CLOSED:  python3 _tools/import_sounds.py
File name = <limb id minus spr_>_<event>.wav|ogg|mp3  ('snd_' prefix added if missing). Processed files move to _sounds_drop/done/."""
import os, re, shutil, subprocess, sys, wave
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
drop = os.path.join(root, "_sounds_drop"); done = os.path.join(drop, "done")
os.makedirs(done, exist_ok=True)
n_new = 0
for f in sorted(os.listdir(drop)):
    stem, ext = os.path.splitext(f); ext = ext.lower()
    if ext not in (".wav", ".ogg", ".mp3"): continue
    name = re.sub(r"[^a-z0-9_]", "_", stem.lower())
    if not name.startswith("snd_"): name = "snd_" + name
    d = os.path.join(root, "sounds", name); os.makedirs(d, exist_ok=True)
    shutil.copy(os.path.join(drop, f), os.path.join(d, name + ext))
    dur, ch, rate = 1.0, 1, 44100
    if ext == ".wav":
        try:
            w = wave.open(os.path.join(d, name + ext)); dur = w.getnframes() / w.getframerate(); ch = w.getnchannels(); rate = w.getframerate(); w.close()
        except Exception: pass
    yy = f'''{{
  "$GMSound":"",
  "%Name":"{name}",
  "audioGroupId":{{"name":"audiogroup_default","path":"audiogroups/audiogroup_default",}},
  "bitDepth":1,
  "bitRate":128,
  "compression":{0 if ext == ".wav" else 1},
  "conversionMode":0,
  "duration":{dur:.6f},
  "parent":{{"name":"sounds","path":"folders/sounds.yy",}},
  "resourceType":"GMSound",
  "resourceVersion":"2.0",
  "name":"{name}",
  "preload":false,
  "sampleRate":{rate},
  "soundFile":"{name}{ext}",
  "type":{0 if ch == 1 else 1},
  "volume":1.0,
}}
'''
    open(os.path.join(d, name + ".yy"), "w").write(yy)
    shutil.move(os.path.join(drop, f), os.path.join(done, f)); n_new += 1
    print("imported", name)
if n_new: subprocess.run([sys.executable, os.path.join(root, "_tools", "fix_yyp.py")], check=True)
else: print("nothing in _sounds_drop/")
