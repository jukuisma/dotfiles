PWD = $(shell pwd)
USER = $(shell whoami)

SW_COMMON = vim neovim htop strace tree make gcc gdb \
	    fzf ripgrep fish wget curl bat
SW_DEBIAN = ${SW_COMMON} fd-find xxd universal-ctags \
	    bc libssl-dev libelf-dev libncurses-dev flex bison
SW_FEDORA = ${SW_COMMON} fd-find xxd ctags diff-so-fancy
SW_RHEL = ${SW_COMMON} fd-find util-linux-user ctags diff-so-fancy
SW_SLES = ${SW_COMMON} fd ctags diff-so-fancy

all: vim neovim fish chsh git tmux radare2 gdb alacritty bin bat

.PHONY: vim neovim fish chsh git tmux dconf radare2 gdb alacritty ghostty bin \
	share bat gpg hypr background debian fedora rhel nixos

vim:
	cp vim/vimrc ~/.vimrc

neovim:
	cp neovim/nvimrc ~/.nvimrc
	mkdir -p ~/.config/nvim
	cp neovim/init.vim ~/.config/nvim/
	cp neovim/plugins.vim ~/.config/nvim/

fish:
	mkdir -p ~/.config/fish/conf.d/
	cp fish/* ~/.config/fish/conf.d/

chsh:
	sudo chsh -s /usr/bin/fish ${USER}

git:
	cp git/gitconfig ~/.gitconfig

tmux:
	cp tmux/tmux.conf ~/.tmux.conf

dconf:
	cat dconf/keybindings | \
		dconf load /org/gnome/desktop/wm/keybindings/
	cat dconf/media-keys | \
		dconf load /org/gnome/settings-daemon/plugins/media-keys/
	cat dconf/character-repeat-speed | \
		dconf load /org/gnome/desktop/peripherals/keyboard/
	cat dconf/desktop-interface | \
		dconf load /org/gnome/desktop/interface/
	cat dconf/app-switcher | \
		dconf load /org/gnome/shell/app/switcher/
	cat dconf/mutter | \
		dconf load /org/gnome/mutter/
	cat dconf/workspaces | \
		dconf load /org/gnome/desktop/wm/preferences/
	cat dconf/input-sources | \
		dconf load /org/gnome/desktop/input-sources/
	cat dconf/event-sounds | \
		dconf load /org/gnome/desktop/sound/

radare2:
	cp radare2/radare2rc ~/.radare2rc

gdb:
	cp gdb/gdbinit ~/.gdbinit
	cp gdb/gdbearlyinit ~/.gdbearlyinit

alacritty:
	mkdir -p ~/.config/alacritty/
	cp alacritty/* ~/.config/alacritty/

ghostty:
	mkdir -p ~/.config/ghostty/
	cp ghostty/* ~/.config/ghostty/

bin: share
	mkdir -p ~/.local/bin/
	cp bin/* ~/.local/bin/

share:
	mkdir -p ~/.local/share/debian/
	cp share/debian/* ~/.local/share/debian/

bat:
	mkdir -p ~/.config/bat/themes/
	wget -nc -P \
		~/.config/bat/themes/ \
		https://github.com/catppuccin/bat/raw/main/themes/Catppuccin%20Mocha.tmTheme
	cp bat/config ~/.config/bat/
	bat cache --build || batcat cache --build

gpg:
	mkdir -p ~/.gnupg/
	chmod 700 ~/.gnupg/
	cp gpg/gpg.conf ~/.gnupg/gpg.conf

hypr:
	mkdir -p ~/.config/hypr/
	cp hypr/* ~/.config/hypr/
	sed -i 's/vagrant/${USER}/g' ~/.config/hypr/hyprlock.conf

background:
	curl \
		-o ~/Pictures/background.png \
		https://raw.githubusercontent.com/GixoXYZ/LunarLobsterWallpapers/d5ce768b547231e68a5a40790e749701d217a834/Wallpapers/lunar-lobster-16-bit.png

debian:
	sudo apt-get -y install ${SW_DEBIAN}
	mkdir -p ~/.local/bin
	ln -sf /usr/bin/batcat ~/.local/bin/bat
	ln -sf /usr/bin/fdfind ~/.local/bin/fd

fedora:
	sudo dnf -y install ${SW_FEDORA}

rhel:
	sudo dnf -y install epel-release
	sudo dnf -y install ${SW_RHEL}

sles:
	sudo SUSEConnect -p PackageHub/16.0/x86_64
	sudo zypper install -y ${SW_SLES}

nixos: all
	sudo nixos-rebuild switch --upgrade
