"""Lay the world out: writes `world.scene` and the kingdoms' scenes."""
import json;
import math;
import os;

def val(v) -> any;

class Scene {
    has path: str,
        rows: list[str],
        count: dict[str, int];

    def init(path: str);

    def add(
        id, at := (0, 0, 0), turn := None, size := None, name := None, **parts
    ) -> any;

    def write -> any;
}

def z_of(more) -> any;

def pts(*xy as tuple) -> any;

def bank(
    s, id, kind, points, z := 0.0, solid := True, grows := True, art := True, **more
) -> any;

glob KIND_AIR = {
    "root": {
        "ray": [0.62, 1.0, 0.85],
        "fog": [0.24, 0.47, 0.5],
        "mote": [0.75, 1.0, 0.8],
        "lamp": [0.45, 0.85, 1.0],
    },
    "drown": {
        "ray": [0.55, 0.72, 1.0],
        "fog": [0.14, 0.22, 0.5],
        "mote": [0.6, 0.8, 1.0],
        "lamp": [0.72, 0.5, 1.0],
    },
    "kiln": {
        "ray": [1.0, 0.55, 0.36],
        "fog": [0.27, 0.13, 0.22],
        "mote": [1.0, 0.55, 0.2],
        "lamp": [1.0, 0.55, 0.2],
    },
    "hall": {
        "ray": [0.72, 0.55, 1.0],
        "fog": [0.18, 0.1, 0.3],
        "mote": [0.8, 0.6, 1.0],
        "lamp": [0.8, 0.5, 1.0],
    },
};

class World(Scene) {
    def back(land, id, at, turn := None, **sprite) -> any;

    def deep(
        land, x0, x1, y, seed, art := None, far_y := None, tall := 76.0, density := 1.0
    ) -> any;

    def ground(id, kind, line, deep := 12.0, **more) -> any;

    def roof(id, kind, line, high := 10.0, **more) -> any;

    def isle(id, kind, x, y, wide, thick := 1.0, seed := 0, **more) -> any;

    def plant(kind, x, y, what, size := 1.0, z := 0.3, lamp := None) -> any;

    def lantern(x, y, drop := 1.0, power := 16.0) -> any;

    def jar(x, y, embers := 3, kind := 1) -> any;

    def foe(kind, x, y, roam := 4.0, id := None) -> any;

    def thorns(kind, x, y, wide, turn := None, tall := 0.95) -> any;

    def gate(id, x, y, opens, tall := 3.2) -> any;

    def perch(id, x, y, land) -> any;

    def gift(id, x, y, skill, title, words) -> any;

    def sign(x, y, words, reach := 3.2) -> any;

    def region(name, x0, x1, y0, y1) -> any;

    def frame(x0, x1, y0, y1, away := 0.0) -> any;

    def motes(land, x, y, wide := 11.0) -> any;

    def near(
        kind, x, y, what := "near1", z := -2.7, size := 1.0, mirror := False
    ) -> any;

    def lift(id, x, y, path, wide := 2.8) -> any;

    def plank(x, y, wide := 2.8) -> any;
}

def flutter(s, x, y, roam := 2.2, z := -0.15, size := 0.5) -> any;

def `root(s) -> any;

def drown(s) -> any;

def tiles(s, id, x, y, rows, deep := 2.0) -> any;

def caps(s, x, y, rows) -> any;

def wall(s, x, y, z, across, down, seed) -> any;

def landmarks(s) -> any;

def kiln(s) -> any;

def hall(s) -> any;

def fore(s) -> any;

def build -> any;

def run(want: list[str]);
