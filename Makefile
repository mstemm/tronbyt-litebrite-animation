PIXLET ?= pixlet
VERSION ?= $(shell git describe --tags --always --dirty 2>/dev/null || echo dev)

APP := lite_brite.star
TESTS := tests/lite_brite_test.star
DIST_FILES := $(APP) manifest.yaml LICENSE
# Tags may contain slashes; file names may not.
ZIP := dist/lite-brite-$(subst /,-,$(VERSION)).zip

# Pictures shown in the README.
PICTURES := rainbow sailboat rocket flower fish winter

.PHONY: all test dist images clean

all: test

# Pixlet allows one main() per app, so the staged copy's main() is renamed for
# the test app to call. The manifest is needed because --2x is ignored unless it
# sets supports2x.
test:
	rm -rf build/test
	mkdir -p build/test
	sed 's/^def main(/def app_main(/' $(APP) > build/test/$(APP)
	cp $(TESTS) manifest.yaml build/test/
	$(PIXLET) render build/test scale=1 -o build/test/1x.webp
	$(PIXLET) render build/test scale=2 --2x -o build/test/2x.webp

# A zip that can be uploaded to a Tronbyt server as is.
dist:
	mkdir -p dist
	rm -f "$(ZIP)"
	zip -X "$(ZIP)" $(DIST_FILES)

# Regenerates the README images; run after changing a picture.
images:
	rm -rf build/images
	mkdir -p build/images docs/images
	sed 's/^def main(/def app_main(/' $(APP) > build/images/$(APP)
	cp docs/still.star manifest.yaml build/images/
	set -e; for p in $(PICTURES); do \
		$(PIXLET) render build/images picture=$$p --2x -m 4 -o docs/images/$$p.webp; \
	done
	$(PIXLET) render . picture=rainbow --2x -m 4 -o docs/images/animation.webp

clean:
	rm -rf build dist
