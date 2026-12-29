"""What is met and used: lights, jars, gates, thorns, lifts, bricks, and what is drawn
over the picture."""
import math;
import os;
import from PIL { Image }
import from scipy { ndimage as nd }
import numpy as np;

glob IRON = [hexc(c) for c in ("#0b0d14", "#1b2029", "#333c49", "#5d6b79", "#a2b1ba")],
     WAX = [hexc(c) for c in ("#7e6f7f", "#c2ae9f", "#efdfc4", "#fff8e6")],
     CLAY = [hexc(c) for c in ("#22161c", "#4a2c30", "#84503f", "#bb8056", "#eec48c")];

def candle(s, x, y, w, h, seed := 1) -> any;

def perch -> any;

def lantern -> any;

def jar -> any;

def ember -> any;

def gift -> any;

def gate -> any;

def thorns -> any;

def lift -> any;

def arc -> any;

def plain -> any;

def flame_mark(s, cx, foot, tall, wide) -> any;

def shown -> any;

glob ALL = {
    "perch": perch,
    "lantern": lantern,
    "jar": jar,
    "ember": ember,
    "gift": gift,
    "gate": gate,
    "thorns": thorns,
    "lift": lift,
    "arc": arc,
    "shown": shown,
};

def run(want: list[str]);
