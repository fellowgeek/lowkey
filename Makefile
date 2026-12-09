CONFIG ?= release
APP := build/LowKey.app
SWIFT ?= swift

.PHONY: app run test
app:
	$(SWIFT) build -c $(CONFIG) --product LowKey
	mkdir -p "$(APP)/Contents/MacOS" "$(APP)/Contents/Resources"
	cp Resources/WhisperKit-Notices.txt "$(APP)/Contents/Resources/"
	cp Resources/Info.plist "$(APP)/Contents/Info.plist"
	cp "$$($(SWIFT) build -c $(CONFIG) --show-bin-path)/LowKey" "$(APP)/Contents/MacOS/LowKey"
	codesign --force --sign - "$(APP)"

run: app
	open "$(APP)"

test:
	$(SWIFT) test
