"""What the ground is made of, in each kingdom: its inside, its brim, what grows on
it."""
import math;
import numpy as np;

glob KINDS = {
    "root": {
        "rock": ["#0b1420", "#14222f", "#22384a", "#38566a", "#587e8c"],
        "moss": ["#0c2a2c", "#17494a", "#2a7566", "#58a878", "#a9dc94"],
        "soil": "#0d1722",
    },
    "drown": {
        "rock": ["#0a1024", "#121e3d", "#20335c", "#365688", "#5f8ab4"],
        "moss": ["#0b2142", "#144070", "#1f6c98", "#46a5bd", "#a2e2dc"],
        "soil": "#0a1228",
    },
    "kiln": {
        "rock": ["#170c12", "#2c161a", "#4c2623", "#7a4030", "#b06a45"],
        "moss": ["#2a1416", "#54261f", "#8a4428", "#cf7b36", "#ffcf7a"],
        "soil": "#1a0d12",
    },
};

def inside(kind, seed) -> any;

def shelves(s, rock, dark, seed, w, line, much := 1.0) -> any;

def brim(kind, seed, w := 2560, h := 256) -> any;

def flank(kind, seed, w := 2048, h := 288) -> any;

def run(want: list[str]);
