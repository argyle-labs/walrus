APP_DIR := $(HOME)/Applications
RELEASE_BUILD := .build/release-variant
DEV_BUILD := .build/dev-variant
DEV_APP := $(DEV_BUILD)/Walrus Dev.app

.PHONY: build build-dev test install dev

build:
	swift build -c release --scratch-path $(RELEASE_BUILD)

build-dev:
	WALRUS_VARIANT=dev swift build --scratch-path $(DEV_BUILD)

test:
	swift test

install: build
	pkill -f "$(APP_DIR)/Walrus.app/Contents/MacOS/WalrusMenuBar" 2>/dev/null || true
	scripts/bundle.sh "$$(swift build -c release --scratch-path $(RELEASE_BUILD) --show-bin-path)/WalrusMenuBar" Bundle/Info.plist "$(APP_DIR)/Walrus.app"
	osascript -e 'tell application "System Events" to if not (exists login item "Walrus") then make login item at end with properties {path:"$(APP_DIR)/Walrus.app", hidden:true}' || echo "login item not registered; add Walrus in System Settings > General > Login Items"
	open "$(APP_DIR)/Walrus.app"

dev: build-dev
	pkill -f "$(DEV_APP)/Contents/MacOS/WalrusMenuBar" 2>/dev/null || true
	scripts/bundle.sh "$$(WALRUS_VARIANT=dev swift build --scratch-path $(DEV_BUILD) --show-bin-path)/WalrusMenuBar" Bundle/Info-Dev.plist "$(DEV_APP)"
	"$(DEV_APP)/Contents/MacOS/WalrusMenuBar"
