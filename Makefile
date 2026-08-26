.PHONY: build install uninstall release clean

APP_NAME     := CaffeinateToggle
INSTALL_DIR  := $(HOME)/Applications
APP_PATH     := $(INSTALL_DIR)/$(APP_NAME).app

build:
	swift build -c release

install: build
	./install.sh

uninstall:
	./uninstall.sh

release: build
	@echo "==> Packaging release zip..."
	@STAGE=/tmp/$(APP_NAME)-release; \
	rm -rf "$$STAGE"; \
	mkdir -p "$$STAGE/$(APP_NAME).app/Contents/MacOS" \
	         "$$STAGE/$(APP_NAME).app/Contents/Resources"; \
	cp .build/release/$(APP_NAME) "$$STAGE/$(APP_NAME).app/Contents/MacOS/"; \
	cp CaffeinateToggle.app/Contents/Info.plist "$$STAGE/$(APP_NAME).app/Contents/"; \
	if [ -f CaffeinateToggle.app/Contents/Resources/AppIcon.icns ]; then \
	  cp CaffeinateToggle.app/Contents/Resources/AppIcon.icns "$$STAGE/$(APP_NAME).app/Contents/Resources/"; \
	fi; \
	cd "$$STAGE" && zip -qr $(APP_NAME).zip $(APP_NAME).app; \
	mv "$$STAGE/$(APP_NAME).zip" "$(CURDIR)/"; \
	rm -rf "$$STAGE"
	@echo "==> Created $(APP_NAME).zip"
	@shasum -a 256 $(APP_NAME).zip

clean:
	swift package clean
	rm -rf .build
	rm -f $(APP_NAME).zip
