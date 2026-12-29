# macOS SwiftPM app build entry points (template from MiniBrain, ~/Projects/mb).
# Copy Makefile + scripts/ into a new app repo and set APP / BUNDLE_ID.
#
#   make build | run | test | release | app | dmg | install | clean
#
# With full Xcode, `make test` uses xcodebuild; otherwise plain `swift`.
# CLT_FIX=1 turns on a sudo-free workaround for Command Line Tools installs with
# stale files (Package.swift fails on a *.private.swiftinterface, or "redefinition
# of module SwiftBridging"). See scripts/clt-workaround.sh. Off by default: a
# healthy CLT or a downloaded toolchain builds fine without it.

APP        ?= MyApp
BUNDLE_ID  ?= app.example.$(APP)
CONFIG     ?= debug
CLT_FIX    ?= 0

CLT        := /Library/Developer/CommandLineTools
TOOLS      := $(CURDIR)/.build-tools
HAS_XCODE  := $(shell xcodebuild -version >/dev/null 2>&1 && echo 1)
export APP BUNDLE_ID

ifeq ($(CLT_FIX),1)
TESTING_FW  := $(CLT)/Library/Developer/Frameworks
SWIFT_ENV   := SWIFTPM_CUSTOM_LIBS_DIR=$(TOOLS)/pm SWIFT_EXEC_MANIFEST=$(TOOLS)/swiftc-manifest
SWIFT_FLAGS := -Xswiftc -vfsoverlay -Xswiftc $(TOOLS)/overlay.yaml \
               -Xcc -ivfsoverlay -Xcc $(TOOLS)/overlay.yaml \
               -Xswiftc -F -Xswiftc $(TESTING_FW) \
               -Xswiftc -Xfrontend -Xswiftc -disable-cross-import-overlays \
               -Xlinker -F -Xlinker $(TESTING_FW) \
               -Xlinker -rpath -Xlinker $(TESTING_FW)
PREREQ      := $(TOOLS)/.ready
else
SWIFT_ENV   :=
SWIFT_FLAGS :=
PREREQ      :=
endif

ifeq ($(CONFIG),release)
SPM_CONFIG   := -c release -Xswiftc -enable-testing
XCODE_CONFIG := Release
else
SPM_CONFIG   :=
XCODE_CONFIG := Debug
endif

.PHONY: build run test test-release release app dmg install clean

build: $(PREREQ)
	$(SWIFT_ENV) swift build $(SWIFT_FLAGS)

# Debug build, run in place (no .app bundle).
run: build
	"$$($(SWIFT_ENV) swift build $(SWIFT_FLAGS) --show-bin-path)/$(APP)"

test: $(PREREQ)
ifeq ($(HAS_XCODE)$(CLT_FIX),10)
	xcodebuild test -scheme $(APP)-Package -destination 'platform=macOS' -configuration $(XCODE_CONFIG)
else
	$(SWIFT_ENV) swift test $(SPM_CONFIG) $(SWIFT_FLAGS)
endif

test-release:
	$(MAKE) test CONFIG=release

release: $(PREREQ)
	$(SWIFT_ENV) swift build -c release $(SWIFT_FLAGS) --product $(APP)

app: release
	./scripts/make-app.sh "$$($(SWIFT_ENV) swift build -c release $(SWIFT_FLAGS) --show-bin-path)"

dmg: app
	./scripts/make-dmg.sh

# Copies the fresh build to /Applications, ejects old disk images, relaunches.
install: app
	./scripts/install.sh

clean:
	rm -rf .build dist .build-tools

$(TOOLS)/.ready: scripts/clt-workaround.sh
	./scripts/clt-workaround.sh $(TOOLS)
	@touch $@
