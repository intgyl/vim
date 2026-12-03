version=`cat /etc/issue |  awk '{print$2}' | awk -F '.' '{print$1}'`
echo "ubuntu $version"

if [ $version -lt 16 ]
then
	apt="apt-get"
else
	apt="apt"
fi

sudo $apt install -y axel
sudo $apt install -y git
sudo $apt install -y gitg
sudo $apt install -y clangd

#intercept-build-14 make
sudo $apt install -y clang-tools

cd $HOME

mkdir -p $HOME/.config/gitui

ln -s $HOME/.vim/config/key_bindings.ron $HOME/.config/gitui/key_bindings.ron

ln -s $HOME/.vim/config/vimrc .vimrc
ln -s $HOME/.vim/config/gvimrc .gvimrc
ln -s $HOME/.vim/config/inputrc .inputrc
ln -s $HOME/.vim/config/tigrc .tigrc

#add my tools
echo "source $HOME/.vim/bin/source.rc" >> $HOME/.bashrc

#sudo echo "gyl ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers
#authorized_keys

#vim
sudo $apt install -y vim

#indent
sudo $apt install -y indent

sudo $apt install -y universal-ctags
sudo $apt install -y cscope

sudo cp $HOME/.vim/bin/other/vim.desktop /usr/share/applications/
if [ -f /etc/gnome/defaults.list ]; then
	sudo sed -i 's/gedit/vim/g' /etc/gnome/defaults.list
fi

#UART DEBUG
sudo $apt install -y minicom
sudo $apt install -y lrzsz

#easystroke
#sudo $apt install -y easystroke
#ln -s $HOME/.vim/soft_config/easystroke/ .easystroke

#samba
sudo $apt install -y samba
sudo $apt install -y cifs-utils

#ccache
sudo $apt install -y ccache

#ssh server
sudo $apt install -y openssh-server

#android adb fastboot
sudo $apt install -y adb
sudo $apt install -y fastboot
sudo usermod -a -G audio `whoami`

#unzip unrar 7z
sudo $apt install -y unzip unrar
sudo $apt install -y 7zip

#dos2unix
sudo $apt install -y dos2unix

#meld
sudo $apt install -y meld

#tree
sudo $apt install -y tree

#16 editor
sudo $apt install -y hexedit

#gimp
sudo $apt install -y gimp
sudo $apt install -y gparted

#PDF printer :print to pdf format. default out_dir $HOME/PDF/
sudo $apt install -y printer-driver-cups-pdf

# used to modify the notification
sudo $apt install -y mate-notification-daemon
if dpkg -s notify-osd >/dev/null 2>&1; then
	sudo $apt remove -y notify-osd
fi

sudo $apt install -y dconf-editor

#codec
sudo $apt install -y ubuntu-restricted-extras

git config --global core.editor vim
git config --global merge.tool vimdiff

sudo curl -o /usr/local/bin/imgcat -O https://raw.githubusercontent.com/gnachman/iTerm2/master/tests/imgcat && sudo chmod +x /usr/local/bin/imgcat

#Android tools
sudo $apt install -y g++
sudo $apt install -y m4
sudo $apt install -y gperf
sudo $apt install -y gnupg
sudo $apt install -y flex
sudo $apt install -y bison
sudo $apt install -y build-essential
sudo $apt install -y zip
sudo $apt install -y curl
sudo $apt install -y libc6-dev
sudo $apt install -y libncurses-dev:i386
sudo $apt install -y x11proto-core-dev
sudo $apt install -y libx11-dev:i386
sudo $apt install -y libreadline-dev:i386
# g++-multilib conflicts with cross compilers (gcc-arm-linux-gnueabi / gcc-aarch64-linux-gnu) on Ubuntu 26.04.
# sudo $apt install -y g++-multilib
sudo $apt install -y mingw-w64
sudo $apt install -y tofrodos
sudo $apt install -y python3-markdown
sudo $apt install -y libxml2-utils
sudo $apt install -y xsltproc
sudo $apt install -y libncurses-dev
sudo $apt install -y libssl-dev
sudo $apt install -y device-tree-compiler
sudo $apt install -y openssl
sudo $apt install -y texinfo
sudo $apt install -y libgmp-dev
sudo $apt install -y libcurl4-openssl-dev
sudo $apt install -y libsystemd-dev
sudo $apt install -y u-boot-tools
sudo $apt install -y libncurses6
sudo $apt install -y gawk
sudo $apt install -y lz4
sudo $apt install -y ant daemon expect htop lib32z1 \
	libdatetime-perl liblua5.2-dev libstring-approx-perl \
	libstring-shellquote-perl libswitch-perl libtext-glob-perl \
	libxml2-16:i386 libxml-parser-perl lua5.2 mysql-client \
	python3-mysqldb subversion xbindkeys xclip xmlstarlet \
	zlib1g-dev global qemu-system qemu-user \
	gcc-arm-linux-gnueabi gdb-multiarch \
	gcc-aarch64-linux-gnu trace-cmd kernelshark g++-arm-linux-gnueabi \
	g++-aarch64-linux-gnu libdw-dev systemtap xfsprogs \
	policycoreutils cflow graphviz

# Use distro packages instead of global pip install (blocked by PEP 668 on Ubuntu 26.04).
sudo $apt install -y python3 python3-pip meson ninja-build python3-pyelftools python3-pylsp

cd $HOME
source $HOME/.bashrc
