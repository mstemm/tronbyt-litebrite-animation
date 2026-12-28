"""
Applet: Lite Brite
Summary: Pegs light up one by one
Description: Each showing picks one of six pictures and fills it in peg by peg, like a Lite-Brite board.
"""

load("random.star", "random")
load("render.star", "canvas", "render")
load("schema.star", "schema")

# One character per peg, 32 x 16. "." is an empty hole.
PICTURES = {
    "rainbow": [
        "................................",
        "...........RRRRRRRRRR...........",
        "........RRRRROOOOOORRRRR........",
        ".......RRROOOOOOOOOOOORRR.......",
        "......RROOOOYYYYYYYYOOOORR......",
        "....RRROOOYYYYYYYYYYYYOOORRR....",
        "....RROOYYYGGGGGGGGGGYYYOORR....",
        "...RROOYYYGGGBBBBBBGGGYYYOORR...",
        "..RROOYYYGGBBBBBBBBBBGGYYYOORR..",
        "..RROOYYGGBBBPPPPPPBBBGGYYOORR..",
        ".RROOYYGGBBPPPP..PPPPBBGGYYOORR.",
        ".RROWWWWBBPPP......PPPBBGGYWWWW.",
        ".WWWWWWWWBPP........PPBBWWWWWWWW",
        "WWWWWWWWWPP..........PPWWWWWWWWW",
        "WWWWWWWWWPP..........PPWWWWWWWWW",
        "WWWWWWWWBPP..........PPBWWWWWWWW",
    ],
    "sailboat": [
        "................W...............",
        "....YY.........WW...............",
        "...YYYY.......WWW..R............",
        "..YYYYYY.....WWWW..RR...........",
        "..YYYYYY....WWWWW..RR...........",
        "...YYYY.....WWWWW..RRR..........",
        "....YY.....WWWWWW..RRRR.........",
        "..........WWWWWWW..RRRRR........",
        ".........WWWWWWWW..RRRRR........",
        "........WWWWWWWWW..RRRRRR.......",
        ".......WWWWWWWWWW..RRRRRRR......",
        "................................",
        ".......OOOOOOOOOOOOOOOOOOOO.....",
        ".........OOOOOOOOOOOOOOOO.......",
        "BB..BB..BBOOOOOOOOOOOOOOBB..BB..",
        "..BB..BB..BBBBBBBBBBBBBB..BB..BB",
    ],
    "rocket": [
        ".......................P........",
        ".........RRR....................",
        ".P........RRR................P..",
        "..........RRRRR.................",
        "...........RRRRR...R............",
        "...........WWWWWWWWWWW..........",
        ".......OOOOWWWWWWBBWWWRRR.......",
        "..Y.YYYYOOOWWWWWBBBBWWRRRRRR....",
        "....YYYYOOOWWWWWBBBBWWRRRRRR....",
        ".......OOOOWWWWWWBBWWWRRR.......",
        "...P.......WWWWWWWWWWW..........",
        "...........RRRRR...R............",
        "..........RRRRR...............P.",
        ".....P....RRR...................",
        ".........RRR....................",
        "....................P...........",
    ],
    "flower": [
        "..............PPPP..............",
        ".............PPPPPP.........OO..",
        "..........PPPPPPPPPPPP.....OOOO.",
        ".........PPPPPYYYYPPPPP....OOOO.",
        ".........PPPPYYYYYYPPPP.....OO..",
        "..........PPPYYYYYYPPP..........",
        "..........PPPPYYYYPPP...........",
        "..........PPPPPPPPPPP...........",
        "..........PPPPPPPPPPP...........",
        "...........PPPPGPPPP............",
        "...............GG.....GGG.......",
        ".......GGG.....GG...GGGG........",
        "........GGGG...GG..GGGG.........",
        ".........GGGG..GGGG.............",
        ".............GGGG...............",
        "GGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGG",
    ],
    "fish": [
        "................................",
        "....................R........B..",
        ".................RRRR...........",
        "...R..........RRRRRRRR..........",
        "...RR.......OOOOYYOOOOOO......B.",
        "...RRRR....OOOOOYYOOOOWWO.......",
        "...RRRRR..OOOOOOYYOOOOWBOO..B...",
        "...RRRRRRROOOOOOYYOOOOOOOOO.....",
        "...RRRRRRRROOOOOYYOOOOOOOOO.....",
        "...RRRRRRROOOOOOYYOOOOOOO.......",
        "...RRRRR..OOOOOOYYOOOOOO.O......",
        "...RRRR....OOOOOYYOOOOOOO.......",
        ".G.RR.G.....OOOOYYOOOOOO....G.G.",
        ".G.R..G.......OOOOOOOO......G.G.",
        ".G....G.....................G.G.",
        "GGYYYGGYYYGGYYYGGYYYGGYYYGGYYYGG",
    ],
    "winter": [
        "..............WW................",
        "..........W...RR...............W",
        ".........WBW..RR...W............",
        ".......WWBBBWWRR.............W..",
        "......WBBBBBBBW........GGGG.....",
        ".....WBBBBBBBBBW.......GGGG.....",
        "...WWBBBBBBBBBBBWW...GGGGGGGG...",
        "..WBBBBBBBBBBBBBBBW...W.BB.W....",
        "....RYYYRRRRRYYYR.....W..O.W....",
        "....RYYYRGGGRYYYR.....WWWWW.....",
        "....RYYYRGGGRYYYR.....W....W....",
        "....RRRRRGGGRRRRR....W..B..W....",
        "....RRRRRGGGRRRRR.....W....W....",
        "SSSSSSSSSS.SSSSSSSSSSSW.B.WSSSSS",
        "SSSSSSSSS..SSSSSSSSSSSSWWWWSSSSS",
        "SSSSSSSS..SSSSSSSSSSSSSSSSSSSSSS",
    ],
}
COLORS = {
    "R": "#ff1a1a",
    "O": "#ff7a00",
    "Y": "#ffe000",
    "G": "#00e040",
    "B": "#1e6bff",
    "P": "#ff2fd0",
    "W": "#ffffff",
    "S": "#7fd4ff",
}

# Pegs go in one color at a time, the way you'd fill a real board.
COLOR_ORDER = ["S", "G", "B", "P", "R", "O", "Y", "W"]

FRAME_MS = 100
BUILD_FRAMES = 85  # about 8.5 s of placing pegs
HOLD_FRAMES = 45  # about 4.5 s showing the finished picture

def at(x, y, child):
    return render.Padding(pad = (x, y, 0, 0), child = child)

def peg_origin(col, row, s):
    # Alternate rows are shifted half a peg, like the real board's holes.
    return (col * 2 * s + (row % 2) * s, row * 2 * s)

def peg(col, row, color, s):
    x, y = peg_origin(col, row, s)
    if s == 1:
        return at(x, y, render.Box(width = 1, height = 1, color = color))

    # 2x: a rounded 3x3 peg
    return at(x, y, render.Stack(children = [
        at(1, 0, render.Box(width = 1, height = 3, color = color)),
        at(0, 1, render.Box(width = 3, height = 1, color = color)),
    ]))

def board(s):
    # Build one row of empty holes and reuse it.
    hole = "#1c1c24"
    line = render.Stack(children = [peg(c, 0, hole, s) for c in range(32)])
    return render.Stack(children = [
        render.Box(width = 64 * s, height = 32 * s, color = "#000000"),
    ] + [at((r % 2) * s, r * 2 * s, line) for r in range(16)])

def lit_pegs(art):
    pegs = []
    for key in COLOR_ORDER:
        # Sweep left to right, snaking up and down between columns.
        for col in range(32):
            for i in range(16):
                row = i if col % 2 == 0 else 15 - i
                if art[row][col] == key:
                    pegs.append((col, row, COLORS[key]))
    return pegs

def animate(art, s):
    pegs = lit_pegs(art)
    placed = board(s)
    frames = [placed]
    done = 0
    for f in range(1, BUILD_FRAMES + 1):
        upto = len(pegs) * f // BUILD_FRAMES
        new = pegs[done:upto]
        done = upto

        # Newest pegs flash pale for one frame, then settle into their color.
        frames.append(render.Stack(children = [placed] + [peg(c, r, "#fff6c8", s) for c, r, _ in new]))
        if new:
            placed = render.Stack(children = [placed] + [peg(c, r, color, s) for c, r, color in new])
    return frames + [placed] * HOLD_FRAMES

def main(config):
    choice = config.get("picture", "random")
    if choice not in PICTURES:
        names = list(PICTURES.keys())
        choice = names[random.number(0, len(names) - 1)]
    s = 2 if canvas.is2x() else 1
    return render.Root(
        delay = FRAME_MS,
        show_full_animation = True,
        child = render.Animation(children = animate(PICTURES[choice], s)),
    )

def get_schema():
    options = [schema.Option(display = "Random", value = "random")] + [
        schema.Option(display = name.title(), value = name)
        for name in PICTURES.keys()
    ]
    return schema.Schema(
        version = "1",
        fields = [
            schema.Dropdown(
                id = "picture",
                name = "Picture",
                desc = "Random picture each time, or always the same one.",
                icon = "lightbulb",
                default = "random",
                options = options,
            ),
        ],
    )
