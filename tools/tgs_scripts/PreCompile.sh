set -e
set -x

original_dir=$PWD
cd "$1"
. ./dependencies.sh
cd "$original_dir"

# install cargo if needed
if ! [ -x "$HOME/.cargo/bin/rustup" ]; then
	echo "Installing rust..."
	curl https://sh.rustup.rs -sSf | sh -s -- -y --profile minimal --default-toolchain "$RUST_G_TOOLCHAIN"
	. ~/.profile
fi

# Native build dependencies for the 32-bit BYOND server.
has_sudo="$(command -v sudo || true)"
if ! ( command -v git && dpkg -s gcc-multilib zlib1g-dev:i386 pkg-config >/dev/null 2>&1 ); then
	echo "Installing apt dependencies..."
	if ! [ -x "$has_sudo" ]; then
		dpkg --add-architecture i386
		apt-get update
		apt-get install -y git gcc-multilib zlib1g-dev:i386 pkg-config
		rm -rf /var/lib/apt/lists/*
	else
		sudo dpkg --add-architecture i386
		sudo apt-get update
		sudo apt-get install -y git gcc-multilib zlib1g-dev:i386 pkg-config
		sudo rm -rf /var/lib/apt/lists/*
	fi
fi

# update rust-g
if [ ! -d "rust-g" ]; then
	echo "Cloning rust-g..."
	git clone https://github.com/tgstation/rust-g
	cd rust-g
else
	echo "Fetching rust-g..."
	cd rust-g
	git fetch
fi

echo "Deploying rust-g..."
git checkout --detach "refs/tags/$RUST_G_VERSION"
~/.cargo/bin/rustup toolchain install "$RUST_G_TOOLCHAIN" --profile minimal --target i686-unknown-linux-gnu
env PKG_CONFIG_ALLOW_CROSS=1 ~/.cargo/bin/cargo "+$RUST_G_TOOLCHAIN" build --locked --release --target=i686-unknown-linux-gnu
mv target/i686-unknown-linux-gnu/release/librust_g.so "$1/librust_g.so"
cd ..


# compile tgui
echo "Compiling tgui..."
cd "$1"
chmod +x tools/bootstrap/node  # Workaround for https://github.com/tgstation/tgstation-server/issues/1167
env TG_BOOTSTRAP_CACHE="$original_dir" TG_BOOTSTRAP_NODE_LINUX=1 CBT_BUILD_MODE="TGS" tools/bootstrap/node tools/build/build.js
