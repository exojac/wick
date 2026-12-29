"""What stands behind and before the play: trunks, arches, roots, crags, haze and
light."""
import math;
import os;
import from scipy { ndimage as nd }
import numpy as np;

glob FAR = {
    "root": {"deep": "#0a1a2a", "mid": "#1d4a5c", "glow": "#9fe0c8", "warm": "#dff7d8"},
    "drown": {
        "deep": "#070d26",
        "mid": "#1c3272",
        "glow": "#7fb8f0",
        "warm": "#d8ecff",
    },
    "kiln": {"deep": "#130c1c", "mid": "#4c2a4a", "glow": "#ff9a4a", "warm": "#ffe2a8"},
};

def strand(
    s, pts, width, pal, seed, tone := 0.0, taper := (1, 0.5), rough := 0.5, brush := 4
) -> any;

def trunk(kind, name, seed, w := 640, h := 1500, strands := 7, hollow := False) -> any;

def arch(kind, name, seed, w := 1400, h := 900, broken := False) -> any;

def hang(kind, name, seed, w := 1100, h := 620, count := 13) -> any;

def crag(kind, name, seed, w := 1200, h := 760) -> any;

def stump(name, seed, w := 900, h := 640) -> any;

def statue(name, seed, kind := "root", w := 640, h := 1100) -> any;

def greatbell(name, seed, w := 1100, h := 820) -> any;

def far(kind, seed, w := 2048, h := 1152) -> any;

def faded(s, share := 0.16) -> any;

def light -> any;

def pillar(name, seed, w := 460, h := 1500) -> any;

def nave(name, seed, w := 1400, h := 960) -> any;

def pipes(name, seed, w := 1200, h := 1000, ruin := False) -> any;

def chimney(name, seed, w := 520, h := 1500) -> any;

def furnace(name, seed, w := 1400, h := 980) -> any;

def wheel(name, seed, n := 900) -> any;

def farther(kind, seed, w := 2048, h := 1152) -> any;

def dawn(w := 2048, h := 1152) -> any;

def `own -> any;

def run(want: list[str]);
