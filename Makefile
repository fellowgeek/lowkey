CONFIG ?= release
APP := build/LowKey.app
SWIFT ?= swift

# Xcode supplies SwiftUI compiler plug-ins missing from the standalone tools.
ifeq ($(shell xcode-select -p),/Library/Developer/CommandLineTools)
ifneq ($(wildcard /Applications/Xcode.app/Contents/Developer),)
export DEVELOPER_DIR ?= /Applications/Xcode.app/Contents/Developer
endif
endif

.PHONY: app run test
app:
	$(SWIFT) build -c $(CONFIG) --product LowKey
	mkdir -p "$(APP)/Contents/MacOS" "$(APP)/Contents/Resources"
	python3 Scripts/build_app_icon.py Resources/Assets.xcassets/AppIcon.appiconset "$(APP)/Contents/Resources/AppIcon.icns"
	cp Resources/WhisperKit-Notices.txt "$(APP)/Contents/Resources/"
	cp Resources/Info.plist "$(APP)/Contents/Info.plist"
	cp "$$($(SWIFT) build -c $(CONFIG) --show-bin-path)/LowKey" "$(APP)/Contents/MacOS/LowKey"
	codesign --force --sign - "$(APP)"
	touch "$(APP)"

run: app
	open "$(APP)"

test:
	$(SWIFT) test
