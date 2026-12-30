"""Paint pictures from shapes: outlines filled, rounded, lit, brushed and grown.

Colors are given as sRGB from 0 to 1. A `Sheet` is a picture being painted: color, how
solid it is, how high it stands (which becomes its normals) and where it shines.
"""
import math;
import os;
import numpy as np;
import from PIL { Image, ImageDraw }
import from scipy { ndimage as nd }

glob ROOT: str = os.path.dirname(os.getcwd()),
     OUT: str = os.path.join(ROOT, "assets"),
     SS: int = 3;

def rng(seed) -> any;

def hexc(s) -> any;

def mix(a, b, t) -> any;

def smooth(a, b, x) -> any;

def noise(
    h, w, size, seed, octaves := 4, wrap := False, gain := 0.5, stretch := (1, 1)
) -> any;

def curve(points, closed := True, steps := 10) -> any;

def fill(h, w, outlines) -> any;

def stroke(points, width, taper := (1.0, 0.0), steps := 10) -> any;

def ramp(t, colors) -> any;

def kuwahara(rgb, r) -> any;

class Sheet {
    has w: int,
        h: int,
        rgb: np.ndarray,
        a: np.ndarray,
        z: np.ndarray,
        glow: np.ndarray;

    def init(w: float, h: float);

    def lay(mask, rgb, z := None, glow := None, raise_ := True) -> any;

    def solid(
        outline,
        colors,
        light := (-0.5, -0.8),
        round_ := 18,
        rough := 0.25,
        grain := 14,
        seed := 1,
        brush := 3,
        glow := None,
        up := 0.35,
        lift := 1.0,
        soft := 0.0,
        tone := 0.0,
        ragged := 0.0,
        stuff := "stone",
        path := None,
    ) -> any;

    def leaves(m, y0, x0, v, colors, seed) -> any;

    def light_rim(color, amount := 0.6, way := (-0.4, -1.0), width := 2.0) -> any;

    def tint(color, amount, where := None) -> any;

    def times(k) -> any;

    def put(other, x, y, flip := False) -> any;

    def turned(degrees, scale := 1.0) -> any;

    def cropped(pad := 4) -> any;

    def ink(width := 4.5, color := "#0d0812", seed := 5) -> any;

    def shaded(
        color, amount := 0.7, way := (-9, -11), soft := 2.0, where := None
    ) -> any;

    def normals(strength := 1.0) -> any;

    def save(name, normal := True, glow := None, strength := 1.0) -> any;
}

def spread(rgb, a) -> any;

def save_rgba(path, rgb, a) -> any;

def strokes(sheet, outlines, colors, height := 5.0) -> any;

def contact(names, path, back := "#24303c", cols := 4, cell := 420) -> any;
