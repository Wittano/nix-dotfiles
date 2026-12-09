remove-invalid-backup:
	rm -r ~/.config/tint2.backup || echo "Missing tint2 backup. Skip remove"
	rm -f ~/.config/discord/settings.json.backup || echo "Missing settings.json.backup. Skip remove"

activate: remove-invalid-backup
ifneq (,$(windcard /run/current-system/sw/bin/nh))
	NIX_BUILD_CORES=$(shell nproc) sudo nixos-rebuild switch --flake .#$(PROFILE) --specialisation $(THEME_MODE)-theme || systemctl restart home-manager-$(shell whoami).service
else
	nh os switch --cores $(shell nproc) --no-update-lock-file --specialisation $(THEME_MODE)-theme .#$(PROFILE) || systemctl restart home-manager-$(shell whoami).service
endif

activate-wayland: remove-invalid-backup
ifneq (,$(windcard /run/current-system/sw/bin/nh))
		NIX_BUILD_CORES=$(shell nproc) sudo nixos-rebuild switch --flake .#$(PROFILE) --specialisation $(THEME_MODE)-theme
else
		nh os switch --cores $(shell nproc) --no-update-lock-file --specialisation $(THEME_MODE)-theme .#$(PROFILE)
endif
	rm -rf ~/.config/tint2.backup || echo "Missing expected tint2 backup"
	sudo systemctl restart display-manager.service

clean:
ifneq (,$(windcard result))
	unlink result
endif
ifneq (,$(windcard /run/current-system/sw/bin/nh))
	nix-store --gc
	nix-collect-garbage --delete-older-than 7d
endif
	nh clean all

check: xmonad-check qtile-check
	statix fix
	nix flake check --show-trace --max-jobs $(shell nproc)

unlink-labwc:
ifneq ($(wildcard labwc_rc_path),)
	unlink $(HOME).config/labwc/rc.xml
	unlink $(HOME).config/labwc/envirionment
endif

qtile_dest_path = $(HOME)/.config/qtile

qtile-test:
	unlink $(qtile_dest_path) || echo "Skip unlinking qtile configuration"
	ln -s $(NIX_DOTFILES)/nixos/desktop/qtile $(qtile_dest_path)

openbox_path = $(HOME)/.config/openbox
openbox_source = $(NIX_DOTFILES)/nixos/desktop/openbox

unlink-openbox:
	unlink $(openbox_path)/rc.xml
	unlink $(openbox_path)/menu.xml

openbox-test: unlink-openbox
	ln -s $(openbox_source)/rc.xml $(openbox_path)/rc.xml
	ln -s $(openbox_source)/menu.xml $(openbox_path)/menu.xml

labwc_path = $(HOME)/.config/labwc
labwc_source = $(NIX_DOTFILES)/nixos/desktop/labwc

unlink-labwc:
	unlink $(labwc_path)/rc.xml
	unlink $(labwc_path)/menu.xml

labwc-test: restore-home unlink-labwc
	ln -s $(labwc_source)/rc.xml $(labwc_path)/rc.xml
	ln -s $(labwc_source)/menu.xml $(labwc_path)/menu.xml

qtile-check:
	qtile check -c nixos/desktop/qtile/config.py

restore-home:
	systemctl restart home-manager-$(shell whoami).service

xmonad-check:
	cabal update
	cd ./nixos/desktop/xmonad && cabal check && cabal build && cabal test
