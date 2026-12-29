"""The score, as notes. One motif, E A C B, goes through all of it."""
import os;

def tune(name, tempo, voices, echo := 0.45, gain := 0.9) -> any;

def chords(rows, beats) -> any;

def arps(rows, step, order := (0, 1, 2, 3, 2, 1)) -> any;

def make -> any;

def run(want: list[str]);
