"""What grows: grass, ferns, flowers, mushrooms, roots and leaves."""
import math;
import numpy as np;

glob FLOWER: any = {
    "root": ("#7fe3ff", "#e8fbff"),
    "drown": ("#b48cff", "#f2e6ff"),
    "kiln": ("#ff9a3c", "#fff0c0"),
};

def grass(
    kind, name, seed, w := 150, h := 150, count := 46, tall := (50, 128), lean := 0.32
) -> any;

def fern(kind, name, seed, w := 300, h := 240, fronds := 7) -> any;

def bloom(kind, name, seed, w := 120, h := 210, heads := 3) -> any;

def mushroom(kind, name, seed, w := 260, h := 240, caps := 3) -> any;

def leaf(w, h, pal, r, level) -> any;

def bough(kind, name, seed, w := 900, h := 520, dark := False, leaves := 120) -> any;

def vines(kind, name, seed, w := 260, h := 760, count := 7, dark := False) -> any;

def make(kind, n) -> any;

def run(want: list[str]);
