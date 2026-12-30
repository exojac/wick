"""The Dimmed: creatures of soot, and the Snuffer who made them."""
import math;
import os;
import from scipy { ndimage as nd }
import numpy as np;

glob SOOT = [hexc(c) for c in ("#07060d", "#14111f", "#282338", "#463e5c", "#75688f")],
     ASH = [hexc(c) for c in ("#2a2735", "#5a5468", "#9c94a6", "#dcd3dc", "#fffaf4")],
     BRASS = [hexc(c) for c in ("#1f1518", "#4d3524", "#8f6a35", "#d2a958", "#fff0b8")],
     ROBE = [hexc(c) for c in ("#0a0713", "#1a1029", "#331a45", "#5a2c66", "#9a5a98")],
     WEED = [hexc(c) for c in ("#0a1214", "#17282a", "#2c4745", "#4d736c", "#93bcae")],
     EYE = hexc("#d07cff"),
     RIM = hexc("#a9b8ff"),
     HOT = hexc("#ff9a3a");

def circle(x, y, r, ry := None, n := 14, turn := 0.0) -> any;

def eye(s, x, y, r, color := EYE, ry := None) -> any;

glob EASES = {"smooth": "both", "linear": "linear", "hold": "hold"};

class Doll {
    has name: str,
        dots: int,
        out: list[str],
        moves: any;

    def init(name: str, dots: int);

    def bone(name, up, x, y, turn := 0) -> any;

    def part(
        name, bone, image, at := (0, 0), pivot := (0.5, 0.5), turn := 0, **more
    ) -> any;

    def box(name, bone, at, clip := "", start := None, stop := None) -> any;

    def clip(name, time, loop := True, ease := "flow", marks := None, **tracks) -> any;

    def write -> any;
}

def moves(name, start, acts, turns) -> any;

def mite -> any;

def moth -> any;

def bulb -> any;

def acolyte -> any;

def chime -> any;

def cinder -> any;

def snuffer -> any;

glob ALL = {
    "mite": mite,
    "moth": moth,
    "bulb": bulb,
    "acolyte": acolyte,
    "chime": chime,
    "cinder": cinder,
    "snuffer": snuffer,
};

def run(want: list[str]);
