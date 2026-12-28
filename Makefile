PIXLET ?= pixlet
VERSION ?= $(shell git describe --tags --always --dirty 2>/dev/null || echo dev)

APP := lite_brite.star
TESTS := tests/lite_brite_test.star
DIST_FILES := $(APP) manifest.yaml LICENSE
# Tags may contain slashes; file names may not.
ZIP := dist/lite-brite-$(subst /,-,$(VERSION)).zip

.PHONY: all test dist clean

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

clean:
	rm -rf build dist
