# tronbyt-litebrite-animation

A Lite-Brite animation for a [Tronbyt](https://github.com/tronbyt/server) display.
Each showing starts with an empty pegboard and fills in a picture peg by peg, one
color at a time, then holds the finished picture for a few seconds.

There are six pictures: rainbow, sailboat, rocket, flower, fish and winter. The app
supports both 64x32 and 128x64 (2x) displays.

![The rainbow picture filling in peg by peg](docs/images/animation.webp)

## Pictures

| | |
| :---: | :---: |
| ![Rainbow](docs/images/rainbow.webp)<br>Rainbow | ![Sailboat](docs/images/sailboat.webp)<br>Sailboat |
| ![Rocket](docs/images/rocket.webp)<br>Rocket | ![Flower](docs/images/flower.webp)<br>Flower |
| ![Fish](docs/images/fish.webp)<br>Fish | ![Winter](docs/images/winter.webp)<br>Winter |

## Install

1. Download the `lite-brite-<version>.zip` file from the
   [latest release](https://github.com/mstemm/tronbyt-litebrite-animation/releases/latest),
   or build it with `make dist`.
2. In the Tronbyt web interface, upload the zip as a custom app.
3. Add the app to your device.

The app has one setting, **Picture**: `Random` (the default) picks a picture for
each showing, or choose one to always show it.

## Development

You need [Pixlet](https://github.com/tronbyt/pixlet) (the Tronbyt fork; CI uses
v0.56.0), `make` and `zip`. With Homebrew: `brew install pixlet`.

Preview in a browser:

```sh
pixlet serve lite_brite.star
```

Render to a file, with an optional picture and `--2x`:

```sh
pixlet render . picture=rocket --2x -o rocket.webp
```

| Command       | What it does                                         |
| ------------- | ---------------------------------------------------- |
| `make test`   | Runs the unit tests at 1x and 2x                     |
| `make dist`   | Builds `dist/lite-brite-<version>.zip` for uploading |
| `make images` | Regenerates the images in this README                |
| `make clean`  | Removes `build/` and `dist/`                         |

The version comes from `git describe`; override it with `make dist VERSION=v1.2.3`.

The tests are in [tests/lite_brite_test.star](tests/lite_brite_test.star). They
run inside Pixlet, so they check the real widgets the app produces.

### Adding a picture

Add an entry to `PICTURES` in [lite_brite.star](lite_brite.star): 16 strings of 32
characters, one character per peg. It then appears in the settings automatically.

| Character | Peg        |
| --------- | ---------- |
| `R`       | Red        |
| `O`       | Orange     |
| `Y`       | Yellow     |
| `G`       | Green      |
| `B`       | Blue       |
| `P`       | Pink       |
| `W`       | White      |
| `S`       | Light blue |
| `.`       | Empty hole |

Odd rows are drawn half a peg to the right, like the holes on a real board. Run
`make test` to check the new picture's size and colors. To show it in this README,
add its name to `PICTURES` in the [Makefile](Makefile), run `make images`, and add
it to the [Pictures](#pictures) table.

### CI

- Every pull request runs `make test`.
- Every pushed tag runs `make test`, then `make dist`, and creates a GitHub release
  with the zip attached.

## License

[Apache 2.0](LICENSE)
