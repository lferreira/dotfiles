.PHONY: install update stow brew brew/install brew/dump brew/upgrade password-manager pre-commit sync/ai update/check nvim/update

install:
	./install.sh

update:
	./update.sh

stow:
	./scripts/stow.sh

brew: brew/install

brew/install:
	./scripts/brew-install.sh

brew/dump:
	./scripts/brew-dump.sh

brew/upgrade:
	./scripts/brew-install.sh

update/check:
	./scripts/update-check.sh

nvim/update:
	./scripts/nvim-update.sh

password-manager:
	./install_password_manager.sh

# Backwards-compatible aliases
osx/install: install
osx/update: update
osx/install/password-manager: password-manager

sync/ai:
	./scripts/sync-ai-rules.sh

pre-commit:
	pre-commit run --all-files
