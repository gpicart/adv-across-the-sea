#!/usr/bin/env python3
"""Draws the cartridges' labels: the ship between Kanto and Hoenn.

    python3 tools/label/draw.py [<folder>]    (default: carts/)

across_the_sea sails at sunset, and across_the_sea_complete at night. Every
pixel is made here: nothing comes from a game. Needs numpy, Pillow and the
font Caladea Bold (lettering.py).
"""
import os
import sys

import numpy as np

import coasts
import lettering
import scenery
import ship
from hours import NIGHT, SUNSET, dusk
from pixels import HEIGHT, WIDTH, save

CARTS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "carts")


def title(canvas, hour):
    lettering.small_line(canvas, "A TALE", 5, hour["small line"], 37)
    lettering.big_line(canvas, hour["big line"])


def sunset(canvas):
    for layer in (scenery.sky, scenery.clouds, scenery.disc):
        layer(canvas, SUNSET)
    coasts.kanto(canvas)
    coasts.hoenn(canvas)
    scenery.sea(canvas, SUNSET)
    ship.sail(canvas)
    title(canvas, SUNSET)


def night(canvas):
    for layer in (scenery.sky, scenery.stars, scenery.clouds, scenery.disc):
        layer(canvas, NIGHT)
    dusk(coasts.kanto, .75, .05)(canvas)
    dusk(coasts.hoenn, .75, .05)(canvas)
    scenery.sea(canvas, NIGHT)
    dusk(ship.sail, .85, .5)(canvas)
    title(canvas, NIGHT)
    lettering.plate(canvas, (82, 115, 174, 128), "ffcf6e")
    lettering.small_line(canvas, "COMPLETE", 117, SUNSET["small line"], 0)


def main():
    folder = sys.argv[1] if len(sys.argv) > 1 else CARTS
    for cart, scene in (("across_the_sea", sunset), ("across_the_sea_complete", night)):
        canvas = np.zeros((HEIGHT, WIDTH, 3), np.uint8)
        scene(canvas)
        os.makedirs(os.path.join(folder, cart), exist_ok=True)
        save(canvas, os.path.join(folder, cart, "label.png"))


if __name__ == "__main__":
    main()
