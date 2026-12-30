"""Art kept in the files of other tools: an Aseprite butterfly, a Photoshop mural and a
Spine eel."""
import json;
import struct;
import zlib;
import math;
import os;
import from PIL { Image }
import numpy as np;

glob RAW = os.path.join(OUT, "kept");

def rgba(s) -> any;

def aseprite -> any;

def packbits(row) -> any;

def psd -> any;

def spine -> any;

def run(want: list[str]);
