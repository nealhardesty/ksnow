# Snowfall — KDE Plasma 6 wallpaper plugin
#
# This plugin is pure QML/JS; there is no compile step. The Makefile drives
# packaging, validation, install/uninstall against the local Plasma session,
# and live-reloading of plasmashell while iterating.

PACKAGE_ID   := com.github.nealhardesty.snow
PACKAGE_DIR  := package
INSTALL_DIR  := $(HOME)/.local/share/plasma/wallpapers/$(PACKAGE_ID)
DIST_DIR     := dist
PLASMOID_PKG := $(DIST_DIR)/$(PACKAGE_ID).plasmoid

QML_FILES    := $(PACKAGE_DIR)/contents/ui/main.qml \
                $(PACKAGE_DIR)/contents/ui/config.qml
META_FILE    := $(PACKAGE_DIR)/metadata.json
KCFG_FILE    := $(PACKAGE_DIR)/contents/config/main.xml

.DEFAULT_GOAL := help

.PHONY: help build test install uninstall reinstall reload run package clean push

help: ## Show available targets
	@echo "Snowfall wallpaper plugin"
	@echo ""
	@echo "Targets:"
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  \033[1m%-12s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)
	@echo ""
	@echo "Install path: $(INSTALL_DIR)"

build: ## Validate the package structure (no compile step)
	@test -f $(META_FILE)  || { echo "ERROR: $(META_FILE) missing";  exit 1; }
	@test -f $(KCFG_FILE)  || { echo "ERROR: $(KCFG_FILE) missing";  exit 1; }
	@for f in $(QML_FILES); do \
	    test -f $$f || { echo "ERROR: $$f missing"; exit 1; }; \
	done
	@echo "Package layout OK."

test: build ## Lint metadata.json, the KConfig XML, and the QML files
	@echo "→ metadata.json"
	@python3 -c "import json,sys; json.load(open('$(META_FILE)')); print('  valid JSON')"
	@echo "→ main.xml"
	@if command -v xmllint >/dev/null 2>&1; then \
	    xmllint --noout $(KCFG_FILE) && echo "  valid XML"; \
	else \
	    echo "  (xmllint not installed; skipping)"; \
	fi
	@echo "→ qmllint"
	@QMLLINT=""; \
	for c in qmllint qmllint-qt6 /usr/lib/qt6/bin/qmllint /usr/lib64/qt6/bin/qmllint; do \
	    if command -v $$c >/dev/null 2>&1 || [ -x $$c ]; then QMLLINT=$$c; break; fi; \
	done; \
	if [ -n "$$QMLLINT" ]; then \
	    $$QMLLINT $(QML_FILES) || echo "  qmllint reported issues (Plasma context properties produce expected warnings)"; \
	else \
	    echo "  (qmllint not installed; skipping)"; \
	fi

install: build ## Install the plugin into ~/.local/share/plasma/wallpapers
	@mkdir -p $(INSTALL_DIR)
	@cp -r $(PACKAGE_DIR)/. $(INSTALL_DIR)/
	@echo "Installed: $(INSTALL_DIR)"

uninstall: ## Remove the plugin from ~/.local/share/plasma/wallpapers
	@rm -rf $(INSTALL_DIR)
	@echo "Removed: $(INSTALL_DIR)"

reinstall: uninstall install ## Uninstall + install (clean copy)

reload: install ## Install and restart Plasma shell so the plugin reloads
	@echo "Restarting plasmashell (will detach)…"
	@-kquitapp6 plasmashell >/dev/null 2>&1 || true
	@-(setsid kstart plasmashell >/dev/null 2>&1 &) || \
	  (setsid plasmashell >/dev/null 2>&1 &)
	@echo "Done. Right-click the desktop → Configure Desktop and Wallpaper → Snowfall."

run: reload ## Alias for 'reload'

package: build ## Bundle the plugin as a .plasmoid zip in dist/
	@mkdir -p $(DIST_DIR)
	@rm -f $(PLASMOID_PKG)
	@if command -v zip >/dev/null 2>&1; then \
	    (cd $(PACKAGE_DIR) && zip -r ../$(PLASMOID_PKG) . >/dev/null); \
	else \
	    python3 -c "import zipfile, os; \
zf = zipfile.ZipFile('$(PLASMOID_PKG)', 'w', zipfile.ZIP_DEFLATED); \
[zf.write(os.path.join(r, f), os.path.relpath(os.path.join(r, f), '$(PACKAGE_DIR)')) \
 for r, _, fs in os.walk('$(PACKAGE_DIR)') for f in fs]; \
zf.close()"; \
	fi
	@echo "Packaged: $(PLASMOID_PKG)"

clean: ## Remove build artefacts
	@rm -rf $(DIST_DIR)
	@echo "Cleaned."

push: ## Placeholder — wire up release flow when a git remote exists
	@echo "make push: not yet wired up (no git remote configured)."
	@echo "Implement version bump → git commit → git tag → git push when ready."
