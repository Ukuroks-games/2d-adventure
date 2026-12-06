LIBNAME = 2d-adventure

PACKAGE_NAME = $(LIBNAME)lib.zip

CP = cp -rf
MV = mv -f
RM = rm -rf

BUILD_DIR = build

RBXM_BUILD = $(LIBNAME)lib.rbxm

ROJO_PROJECTS = rojo-projects


SOURCES =	src/init.lua				\
			src/BaseCharacter.lua		\
			src/AnimatedObject.lua		\
			src/Character.lua			\
			src/player.lua				\
			src/Object2d.lua			\
			src/map.lua					\
			src/physicObject.lua		\
			src/gifInfo.lua				\
			src/ExImage.lua				\
			src/camera2d.lua			\
			src/ControlClass.lua		\
			src/ControlType.lua			\
			src/defaultControls.lua		\
			src/game.lua				\
			src/config.luau				\
			src/Calc.luau				\
			src/Control.luau			\
			src/PhysicController.luau	\
			src/Audio/Audio2dObject.luau	\
			src/Audio/AudioListener.luau	\
			src/Audio/AudioEmitter.luau	\
			src/Animations/Animation.luau

ASSETS = tests/assets
SHARED = tests/shared

TEST_SOURCES =	\
	tests/shared/player.luau	\
	tests/shared/audio.luau	\
	tests/shared/animations.luau	\
	$(SHARED)/disableCoreUI.client.luau	\
	$(ASSETS)/sounds/Stay/init.meta.json	\
	$(ASSETS)/sounds/Walk/init.meta.json	\
	$(ASSETS)/sounds/Output/init.meta.json



	

$(BUILD_DIR):
	mkdir $@	

wally.lock	./Packages	./DevPackages &:	wally.toml
	wally install

PackagesTypes:	./Packages	pre-sourcemap
	-wally-package-types --sourcemap sourcemap.json Packages
	
DevPackagesTypes:	./DevPackages	pre-sourcemap
	-wally-package-types --sourcemap sourcemap.json DevPackages

BUILD_SOURCES = $(addprefix $(BUILD_DIR)/, $(notdir $(SOURCES)))

$(BUILD_DIR)/wally.toml:	$(BUILD_DIR)	wally.toml
	$(CP) wally.toml $(BUILD_DIR)/

MV_SOURCES:	$(BUILD_DIR)	$(SOURCES)
	$(CP) src/* $(BUILD_DIR)

$(BUILD_SOURCES):	MV_SOURCES


$(PACKAGE_NAME):	$(BUILD_SOURCES)	$(BUILD_DIR)/wally.toml
	wally package --output $(PACKAGE_NAME) --project-path $(BUILD_DIR)

# Zip package
package:	clean-build	$(PACKAGE_NAME)
	
# Publish
publish:	clean-build	$(BUILD_SOURCES)	$(BUILD_DIR)/wally.toml	
	wally publish --project-path $(BUILD_DIR)

NPM_ROOT = $(shell npm root)
MOONWAVE_CMD = build

$(NPM_ROOT)/.bin/moonwave:
	npm i moonwave@latest


$(BUILD_DIR)/html: $(NPM_ROOT)/.bin/moonwave moonwave.toml $(SOURCES)
	$(NPM_ROOT)/.bin/moonwave $(MOONWAVE_CMD) --out-dir $@

docs: $(BUILD_DIR)/html

docs-dev:
	make "MOONWAVE_CMD=dev" docs

lint:
	selene src/ tests/


$(RBXM_BUILD): library.project.json
	rojo build library.project.json --output $@

library.project.json:	$(SOURCES)	./Packages
	make "GENERATE_SOURCEMAP=library" $@

## RBXL

%.rbxl: %.project.json tests/%/* tests/assets/* tests/shared/* $(SOURCES) | PackagesTypes DevPackagesTypes
	rojo build $< --output $@

ROJO_PROJECTS_PREFIX = rojo-projects
TESTS_PROJECTS_DIR = tests/$(ROJO_PROJECTS_PREFIX)
ALL_TESTS_PROJECT_FILES = $(shell ls $(TESTS_PROJECTS_DIR))
ALL_TESTS =	$(ALL_TESTS_PROJECT_FILES:.project.json=.rbxl)

.SECONDARY: $(ALL_TESTS)
### rebuild add tests
tests:$(ALL_TESTS)

### projects define

%.project.json: $(ROJO_PROJECTS_PREFIX)/%.project.json
	$(CP) $< $@

%.project.json: $(TESTS_PROJECTS_DIR)/%.project.json
	$(CP) $< $@

pre-sourcemap: defaultTests.project.json ./Packages ./DevPackages
	rojo sourcemap $< -o sourcemap.json

GENERATE_SOURCEMAP ?= defaultTests
sourcemap.json:	$(GENERATE_SOURCEMAP).project.json PackagesTypes DevPackagesTypes
	rojo sourcemap $< -o $@

# for manual run
sourcemap:	
	$(MAKE) clean-sourcemap
	$(MAKE) sourcemap.json

KEY=
publish-demo: demo.rbxl
	curl --verbose --fail-with-body --location --request POST "https://apis.roblox.com/universes/v1/8228902512/places/81880122162557/versions?versionType=Published" \
          --header "x-api-key: $(KEY)" \
          --header 'Content-Type: application/octet-stream' \
          --data-binary demo.rbxl


CLEAN_TARGETS = \
	clean-sourcemap	\
	clean-rbxm	\
	clean-tests	\
	clean-build	\
	clean-package	\
	clean-packages

clean-sourcemap:
	$(RM) *.json

clean-rbxm:
	$(RM) $(RBXM_BUILD)

clean-tests:
	$(RM) $(ALL_TESTS)

clean-build:
	$(RM) $(BUILD_DIR)/*

clean-package:
	$(RM) $(PACKAGE_NAME) 

clean-packages:
	$(RM) ./Packages ./DevPackages

clean:	$(CLEAN_TARGETS)


.PHONY:	clean	\
		$(CLEAN_TARGETS)	\
		pre-sourcemap	\
		PackagesTypes	\
		DevPackagesTypes	\
		package	\
		publish	\
		tests	\
		lint	\
		MV_SOURCES	\
