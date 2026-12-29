"""Islands, masonry, molten rock and the dark that runs along the ground."""
import math;
import os;
import from scipy { ndimage as nd }
import numpy as np;
glob BW: int = 48,
     BH: int = 32;

def island(kind, name, seed, w, h) -> any;

def slab(s, x, y, w, h, pal, r, tone, ragged := 1.6) -> any;

def masonry -> any;

def cracks -> any;

def lava -> any;

def wave -> any;

def stacks -> any;

def niche -> any;

def shock -> any;

def ends -> any;

def relics -> any;

def circle_(x, y, r) -> any;

def shade -> any;

def isles -> any;

glob ALL = {
    "isles": isles,
    "masonry": masonry,
    "cracks": cracks,
    "lava": lava,
    "wave": wave,
    "shade": shade,
    "stacks": stacks,
    "relics": relics,
    "niche": niche,
    "ends": ends,
    "shock": shock,
};

def run(want: list[str]);
