"""
Renders the finished board for one picture, for the README. `make images` stages
it next to lite_brite.star the same way `make test` stages the unit tests.
"""

load("lite_brite.star", "PICTURES", "animate")
load("render.star", "canvas", "render")

def main(config):
    s = 2 if canvas.is2x() else 1
    return render.Root(child = animate(PICTURES[config.get("picture")], s)[-1])
