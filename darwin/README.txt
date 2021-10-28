-----------------------------------------------
Install Macports
-----------------------------------------------

* Install Xcode from App Store

* Install Xcode Command Line Tools:
    
    xcode-select --install

* Enable Developer Mode:

    sudo /usr/sbin/DevToolsSecurity -enable

* Accept the Xcode EULA:

    xcodebuild -license

* Download and install MacPorts from "pkg" installers

* Enable sync ports using Git ober HTTPS or SSH
  See more https://trac.macports.org/wiki/howto/SyncingWithGit

-----------------------------------------------
Packages
-----------------------------------------------

* Install packages from "portlist-requested.txt"

    for i in $(sed '1,13d' portlist-requested.txt); do
        sudo port -N install $i||echo $i failed
    done

-----------------------------------------------
Dotfiles
-----------------------------------------------

* Cloning repo with dotfiles and apply:

    chezmoi init git@github.com:judaew/dotfiles.git --apply

* Change login shell to bash:

    sudo echo "/opt/local/bin/bash" >> /etc/shells
    chsh -s /opt/local/bin/bash

* Download and install Neovim plugins:

    # Clone packer.nvim
    git clone --depth 1 https://github.com/wbthomason/packer.nvim ~/.local/share/nvim/site/pack/packer/start/packer.nvim

    # Download and install plugins
    nvim -c ":PackerInstall"

* Create command line symlinks:

    sudo ln -s /Applications/Sublime\ Merge.app/Contents/SharedSupport/bin/smerge /usr/local/bin/smerge


-----------------------------------------------
GPG keys
-----------------------------------------------

* Import GPG keys:

    gpg --import pass-key.asc

-----------------------------------------------
pass
-----------------------------------------------

* Cloning passwords repo for `pass`

    git clone git@DOMAIN.TLD:USERNAME/REPO.git ~/.local/share/password-store
