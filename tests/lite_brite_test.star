"""
Unit tests for lite_brite.star.

This is itself a small Pixlet app. `make test` stages it next to a copy of
lite_brite.star whose main() is renamed to app_main() (Pixlet allows only one
main() per app), then renders it at 1x and 2x. A failed check fails the render.
"""

load("lite_brite.star", "BUILD_FRAMES", "COLORS", "COLOR_ORDER", "FRAME_MS", "HOLD_FRAMES", "PICTURES", "animate", "app_main", "get_schema", "lit_pegs", "peg_origin")
load("render.star", "canvas", "render")

COLS = 32
ROWS = 16
TOTAL_FRAMES = 1 + BUILD_FRAMES + HOLD_FRAMES

# Pixlet cuts animations off after this long by default.
MAX_DURATION_MS = 15000

def expect_eq(got, want, what):
    if got != want:
        fail("%s: got %s, want %s" % (what, got, want))

def expect(ok, what):
    if not ok:
        fail(what)

def pixels(frame):
    """Flattens a frame into {(x, y): color}, later widgets on top."""
    out = {}
    todo = [(0, 0, frame)]

    # Starlark has no while loop or recursion, so walk an explicit stack.
    for _ in range(100000):
        if not todo:
            return out
        x, y, widget = todo.pop()
        kind = type(widget)
        if kind == "Padding":
            todo.append((x + widget.pad[0], y + widget.pad[1], widget.child))
        elif kind == "Stack":
            # Reversed so that the first child is popped, and painted, first.
            todo.extend([(x, y, c) for c in reversed(widget.children)])
        elif kind == "Box":
            for dx in range(widget.width):
                for dy in range(widget.height):
                    out[(x + dx, y + dy)] = widget.color
        else:
            fail("unexpected widget: " + kind)
    fail("frame has too many widgets")

def peg_pixel(col, row, s):
    """A pixel that is always part of the peg: its center at 2x."""
    x, y = peg_origin(col, row, s)
    return (x + s - 1, y + s - 1)

def test_pictures_are_well_formed(_):
    for name, art in PICTURES.items():
        expect_eq(len(art), ROWS, name + " row count")
        for i, line in enumerate(art):
            expect_eq(len(line), COLS, "%s row %d width" % (name, i))
            for char in line.elems():
                expect(char == "." or char in COLORS, "%s row %d: unknown peg %r" % (name, i, char))

def test_color_order_covers_every_color(_):
    # A color missing from COLOR_ORDER would silently never be placed.
    expect_eq(sorted(COLOR_ORDER), sorted(COLORS.keys()), "COLOR_ORDER")

def test_peg_origin(_):
    expect_eq(peg_origin(0, 0, 1), (0, 0), "first peg")
    expect_eq(peg_origin(3, 2, 1), (6, 4), "even row")
    expect_eq(peg_origin(3, 1, 1), (7, 2), "odd row is shifted half a peg")
    expect_eq(peg_origin(3, 1, 2), (14, 4), "odd row at 2x")

def test_lit_pegs_order(_):
    art = ["." * COLS for _ in range(ROWS)]
    art[0] = "RR" + "." * (COLS - 2)
    art[5] = "RRG" + "." * (COLS - 3)
    red = COLORS["R"]
    want = [(2, 5, COLORS["G"]), (0, 0, red), (0, 5, red), (1, 5, red), (1, 0, red)]
    expect_eq(lit_pegs(art), want, "green first, then red down column 0 and up column 1")

def test_lit_pegs_places_each_peg_once(_):
    for name, art in PICTURES.items():
        want = {}
        for row in range(ROWS):
            for col in range(COLS):
                if art[row][col] != ".":
                    want[(col, row)] = COLORS[art[row][col]]
        pegs = lit_pegs(art)
        expect_eq(len(pegs), len(want), name + " peg count")
        expect({(c, r): color for c, r, color in pegs} == want, name + " pegs differ from the picture")

def test_animation(s):
    for name, art in PICTURES.items():
        frames = animate(art, s)
        expect_eq(len(frames), TOTAL_FRAMES, name + " frame count")

        first = pixels(frames[0])
        last = pixels(frames[-1])
        hole = first[peg_pixel(0, 0, s)]
        expect(hole not in COLORS.values(), "an empty hole looks like a lit peg")
        for row in range(ROWS):
            for col in range(COLS):
                where = "%s peg (%d, %d)" % (name, col, row)
                char = art[row][col]
                at = peg_pixel(col, row, s)
                expect_eq(first.get(at), hole, where + " in the first frame")
                expect_eq(last.get(at), COLORS.get(char, hole), where + " in the last frame")

def test_new_pegs_flash_then_settle(s):
    art = ["." * COLS for _ in range(ROWS)]
    art[0] = "R" + "." * (COLS - 1)
    frames = animate(art, s)
    at = peg_pixel(0, 0, s)

    # The only peg is placed in the last build frame.
    flash = pixels(frames[BUILD_FRAMES])[at]
    expect(flash not in COLORS.values(), "a new peg should flash before it settles")
    expect_eq(pixels(frames[BUILD_FRAMES + 1])[at], COLORS["R"], "settled peg")

def test_main(s):
    expect(FRAME_MS * TOTAL_FRAMES <= MAX_DURATION_MS, "animation is longer than Pixlet's limit")

    finished = {name: pixels(animate(art, s)[-1]) for name, art in PICTURES.items()}
    for name in PICTURES:
        root = app_main({"picture": name})
        expect_eq(root.delay, FRAME_MS, "delay")
        expect(root.show_full_animation, "show_full_animation should be set")
        expect(pixels(root.child.children[-1]) == finished[name], name + " config shows another picture")

    # Unset, "random" and unknown names all fall back to some picture.
    for config in [{}, {"picture": "random"}, {"picture": "no-such-picture"}]:
        shown = pixels(app_main(config).child.children[-1])
        expect(shown in finished.values(), "%s should show one of the pictures" % config)

def test_schema(_):
    fields = get_schema().fields
    expect_eq([f.id for f in fields], ["picture"], "schema fields")
    expect_eq(fields[0].default, "random", "default picture")
    expect_eq([o.value for o in fields[0].options], ["random"] + PICTURES.keys(), "picture options")

TESTS = [
    test_pictures_are_well_formed,
    test_color_order_covers_every_color,
    test_peg_origin,
    test_lit_pegs_order,
    test_lit_pegs_places_each_peg_once,
    test_animation,
    test_new_pegs_flash_then_settle,
    test_main,
    test_schema,
]

def main(config):
    s = 2 if canvas.is2x() else 1

    # Guards against a run that was meant to be 2x silently testing 1x.
    expect_eq(str(s), config.get("scale"), "canvas scale")
    for test in TESTS:
        test(s)
        print("ok", test)
    return render.Root(child = render.Box())
