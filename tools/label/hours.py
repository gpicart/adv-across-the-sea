"""The two hours the labels are drawn at: each cartridge has its own.

An hour is the colours of everything that changes with the light. `dusk` turns
the coasts and the ship, which are painted at sunset, into those of the night.
"""
import numpy as np

from pixels import rgb

SUNSET = {
    "sky": "1d1b4b 2c2466 4a2d7c 76358a a8427f d9566a f47a55 fda457 ffcf6e",
    "stars": 0,
    "bright stars": (),
    "clouds": ("5b2f7d", "8b3b83", "c14f77"),
    "cloud edge": "ffb066",
    "disc": ("ffc062", "ffdc83", "fff3b8"),
    "craters": (),
    "water": "141a4a 1f2563 34317c 5c3b8a 914882 c95c74 f08261",
    "glints": ("ffe08a", "ffb066"),
    "waves": ("7d4a96", "3f4596", "171c50"),
    "small line": ("fff6d8 ffe6a0 ffcf6e", "ffcf6e"),
    "big line": ("ffffff fff6d8 ffeaa6 ffd36a ffb04f f98a4b", "f7b765"),
}
NIGHT = {
    "sky": "070b26 0a1033 0e1842 132455 19346b 204883 2b619c 3d7fb4 5aa0c8",
    "stars": 150,
    "bright stars": ((18, 26), (47, 9), (206, 11), (240, 31), (12, 50), (246, 52)),
    "clouds": ("16285c", "1e3a74", "2a5089"),
    "cloud edge": "6fa6cf",
    "disc": ("9cc4e0", "d3e6ef", "fdfbe8"),
    "craters": ((115, 63, 4), (141, 70, 3), (133, 58, 2)),
    "water": "060a24 0a1234 0f1d4a 152c62 1f447e 2f649b 4a88b6",
    "glints": ("f4f6e2", "8fbfdc"),
    "waves": ("356a9e", "1f3d78", "050820"),
    "small line": ("ffffff e2f0ff a9d0f2", "a9d0f2"),
    "big line": ("ffffff f2faff d4ebff a6d2f7 74b0ea 4d86d6", "9fd0f5"),
}
LAMPS = ("ffd76b", "ffb34f", "ffcf6e", "ffb84d", "ff7a4a")  # what goes on shining at night


def dusk(layer, shade, own):
    """The same layer, by moonlight: darker, with its lamps on, and blue but for a share of its own colours."""
    def draw(canvas):
        before = canvas.copy()
        layer(canvas)
        new = (canvas != before).any(2)
        for code in LAMPS:
            new &= ~(canvas == rgb(code)).all(2)
        light = canvas[new] @ np.array((.35, .45, .2))
        cold = np.stack([light * share for share in (.62, .82, 1.12)], 1)
        canvas[new] = np.clip((cold * (1 - own) + canvas[new] * own) * shade, 0, 255).astype(np.uint8)
    return draw
