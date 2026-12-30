"""Every sound of the game, made from noise and tones."""
import wave;
import os;
import numpy as np;

glob SR: any = 44100;

def t_(s) -> any;

def white(s, seed := 1) -> any;

def band(x, lo, hi) -> any;

def swept(x, freqs, width) -> any;

def env(n, a, d, curve_ := 4.0) -> any;

def glide(s, f0, f1, power := 1.0) -> any;

def bell(
    s,
    f,
    partials := (
        (1, 1, 1),
        (2.0, 0.5, 0.7),
        (2.76, 0.4, 0.5),
        (4.07, 0.25, 0.35),
        (5.4, 0.18, 0.22),
    ),
    d := 0.9,
) -> any;

def room(x, wet := 0.25, s := 0.9, seed := 3) -> any;

def save(name, x, peak := 0.85) -> any;

def add(*xs as tuple) -> any;

def make -> any;

def run(want: list[str]);
