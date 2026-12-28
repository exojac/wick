"""Streams and bursts of particles."""
import os
from paint import OUT

FX = {
    "hurt": dict(rate=0.0, burst=36, life=0.55, speed=9.0, vary=0.7, spread=180.0, drag=5.0, size=0.10, sizes=[1.0, 0.6, 0.1], color=[1.0, 0.55, 0.22], glow=5.0, stretch=0.05),
    "snuffed": dict(rate=0.0, burst=70, life=1.6, speed=4.0, vary=0.8, spread=180.0, drag=2.4, pull=[0.0, 2.4, 0.0], size=0.09, sizes=[1.0, 0.8, 0.2], color=[1.0, 0.5, 0.18], glow=4.0),
    "splash": dict(rate=0.0, burst=34, life=0.75, speed=6.0, vary=0.7, spread=48.0, pull=[0.0, -16.0, 0.0], size=0.07, sizes=[1.0, 0.9, 0.4], color=[0.6, 0.92, 1.0], alpha=0.8, stretch=0.03),
    "draft": dict(rate=0.0, burst=3, life=0.34, speed=1.2, vary=0.8, spread=180.0, radius=0.35, drag=2.0, size=0.13, sizes=[1.0, 0.6, 0.0], color=[1.0, 0.72, 0.36], glow=1.6),
    "dust": dict(rate=0.0, burst=9, life=0.55, speed=1.7, vary=0.7, spread=85.0, drag=3.2, size=0.20, sizes=[0.5, 1.0, 1.3], color=[0.50, 0.60, 0.62], alpha=0.34),
    "updraft": dict(rate=0.0, burst=24, life=0.5, speed=5.0, vary=0.6, spread=70.0, drag=3.6, pull=[0.0, -7.0, 0.0], size=0.11, sizes=[1.0, 0.7, 0.0], color=[1.0, 0.76, 0.4], glow=2.6),
    "gather": dict(rate=0.0, burst=2, life=0.5, speed=0.6, vary=0.7, spread=180.0, radius=0.8, pull=[0.0, 2.0, 0.0], size=0.06, sizes=[0.2, 1.0, 0.0], color=[1.0, 0.8, 0.45], glow=3.0),
    "healed": dict(rate=0.0, burst=46, life=1.0, speed=3.4, vary=0.7, spread=180.0, drag=2.2, pull=[0.0, 2.6, 0.0], size=0.08, sizes=[1.0, 0.8, 0.0], color=[1.0, 0.82, 0.5], glow=3.5),
    "blow": dict(rate=0.0, burst=22, life=0.28, speed=15.0, vary=0.8, spread=26.0, drag=7.0, size=0.07, sizes=[1.0, 0.7, 0.1], color=[1.0, 0.94, 0.8], glow=6.0, stretch=0.05),
    "soot": dict(rate=0.0, burst=26, life=1.0, speed=2.6, vary=0.8, spread=180.0, radius=0.3, drag=2.2, pull=[0.0, 0.9, 0.0], size=0.34, sizes=[0.6, 1.0, 1.5], color=[0.10, 0.07, 0.15], alpha=0.55),
    "wisp": dict(rate=0.0, burst=22, life=1.3, speed=2.2, vary=0.9, spread=180.0, radius=0.3, drag=1.2, pull=[0.0, 1.6, 0.0], size=0.06, sizes=[1.0, 0.8, 0.0], color=[0.85, 0.45, 1.0], glow=3.5),
    "toll": dict(rate=0.0, burst=48, life=0.7, speed=6.2, vary=0.1, spread=180.0, drag=1.6, size=0.06, sizes=[1.0, 0.8, 0.0], color=[0.6, 0.9, 1.0], glow=3.0),
    "burst": dict(rate=0.0, burst=64, life=0.7, speed=9.0, vary=0.8, spread=180.0, drag=3.6, pull=[0.0, -5.0, 0.0], size=0.15, sizes=[1.0, 0.7, 0.1], color=[1.0, 0.46, 0.14], glow=5.0, stretch=0.02),
    "fizz": dict(rate=0.0, burst=12, life=0.35, speed=3.4, vary=0.8, spread=180.0, drag=3.0, size=0.07, sizes=[1.0, 0.0], color=[0.8, 0.4, 1.0], glow=3.5),
    "glint": dict(rate=0.0, burst=7, life=0.35, speed=2.0, vary=0.7, spread=180.0, drag=3.0, size=0.05, sizes=[1.0, 0.0], color=[1.0, 0.76, 0.36], glow=4.0),
    "shards": dict(rate=0.0, burst=13, life=0.9, speed=5.4, vary=0.6, spread=70.0, pull=[0.0, -18.0, 0.0], size=0.10, sizes=[1.0, 1.0, 0.5], spin=9.0, color=[1.0, 1.0, 1.0], material="shard"),
    "slam": dict(rate=0.0, burst=46, life=0.8, speed=9.0, vary=0.7, spread=80.0, drag=4.0, pull=[0.0, -6.0, 0.0], size=0.24, sizes=[0.6, 1.0, 1.2], color=[0.42, 0.34, 0.52], alpha=0.5),
    "omen": dict(rate=0.0, burst=1, life=0.5, speed=2.6, vary=0.6, spread=6.0, radius=0.25, size=0.05, sizes=[1.0, 0.8, 0.0], color=[0.85, 0.45, 1.0], glow=3.0, stretch=0.04),
    "clang": dict(rate=0.0, burst=14, life=0.24, speed=8.0, vary=0.8, spread=60.0, drag=4.0, size=0.04, sizes=[1.0, 0.2], color=[0.9, 0.96, 1.0], glow=5.0, stretch=0.04),
    "turf": dict(rate=0.0, burst=30, life=1.1, speed=9.5, vary=0.7, spread=46.0, radius=0.9, pull=[0.0, -20.0, 0.0], size=0.15, sizes=[1.0, 1.0, 0.8, 0.3], spin=12.0, color=[0.16, 0.34, 0.27], material="shard"),
    "heave": dict(rate=0.0, burst=34, life=1.3, speed=6.0, vary=0.8, spread=88.0, radius=0.6, drag=2.6, pull=[0.0, 0.5, 0.0], size=0.75, sizes=[0.4, 1.0, 1.7], color=[0.36, 0.28, 0.48], alpha=0.34),
    "chunks": dict(rate=0.0, burst=11, life=0.8, speed=6.4, vary=0.5, spread=110.0, pull=[0.0, -19.0, 0.0], size=0.17, sizes=[1.0, 1.0, 0.7, 0.2], spin=10.0, color=[0.16, 0.12, 0.22], material="shard"),
    "embers": dict(rate=0.0, burst=18, life=0.75, speed=7.0, vary=0.8, spread=180.0, drag=3.4, pull=[0.0, 2.0, 0.0], size=0.07, sizes=[1.0, 0.7, 0.0], color=[1.0, 0.62, 0.28], glow=5.0, stretch=0.04),
    "star": dict(rate=0.0, burst=1, life=0.10, speed=0.0, vary=0.0, spread=0.0, size=1.15, sizes=[0.7, 1.2, 0.1], color=[1.0, 0.93, 0.78], glow=4.5),
    "kicked": dict(rate=0.0, burst=3, life=0.6, speed=3.4, vary=0.8, spread=55.0, pull=[0.0, -9.0, 0.0], drag=1.4, size=0.09, sizes=[1.0, 0.8, 0.2], color=[0.46, 0.34, 0.6], alpha=0.8),
    "dawn": dict(rate=0.0, burst=150, life=2.4, speed=7.0, vary=0.9, spread=180.0, drag=1.7, pull=[0.0, 1.2, 0.0], size=0.09, sizes=[1.0, 0.9, 0.0], color=[1.0, 0.8, 0.42], glow=5.0),
}


def val(v):
    if isinstance(v, str):
        return f'"{v}"'
    return str(v)


if __name__ == "__main__":
    for n, f in FX.items():
        open(os.path.join(OUT, "fx", n + ".effect"), "w").write("format = 1\n" + "".join(f"{k} = {val(v)}\n" for k, v in f.items()))
    open(os.path.join(OUT, "shard.material"), "w").write('format = 1\nbase = "props/shard"\n')
