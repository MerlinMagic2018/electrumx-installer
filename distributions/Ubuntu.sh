if [ "$VERSION_ID" != "16.04" ] && [ "$VERSION_ID" != "18.04" ] && [ "$VERSION_ID" != "22.04" ] && [ "$VERSION_ID" != "24.04" ]; then
	_warning "Supported: Ubuntu 16.04, 18.04, 22.04 and 24.04 (this will probably work)"
fi

. distributions/base.sh
. distributions/base-systemd.sh
. distributions/base-debianoid.sh
. distributions/base-compile-rocksdb.sh

if [ $(ver "$VERSION_ID") -ge $(ver "18.04") ]; then
        newer_rocksdb=1
fi

has_rocksdb_binary=1

# Ubuntu 22.04/24.04 ship Python >= 3.10 but mark it as externally managed
# (PEP 668), so packages cannot be installed into it directly. Use a virtualenv
# instead of building Python 3.7 from deadsnakes, which no longer has packages
# for these releases.
function prepare_python {
	local sys_version
	# Minimal images (e.g. ubuntu:24.04 docker) ship no python3 at all.
	if ! command -v "$python" > /dev/null 2>&1; then
		_info "Installing python3"
		$APT install -y python3 || _error "Could not install python3" 1
		python=python3
	fi
	sys_version=$($python -c 'import sys; print("%d.%d" % sys.version_info[:2])' 2>/dev/null || echo "0.0")
	if [ "$(ver "$VERSION_ID")" -ge "$(ver "22.04")" ] && [ "$(ver "$sys_version")" -ge "$(ver "3.10")" ]; then
		# Reuse a working virtualenv instead of recreating it, so --update keeps
		# the existing environment (and any local patches) intact.
		if [ -x /opt/electrumx-venv/bin/python ] \
		   && /opt/electrumx-venv/bin/python -c 'import sys' > /dev/null 2>&1; then
			_info "Reusing the existing virtualenv at /opt/electrumx-venv"
			python=/opt/electrumx-venv/bin/python
			USE_VENV=1
			return 0
		fi
		_info "Ubuntu $VERSION_ID with Python $sys_version: installing into a virtualenv"
		if declare -f install_compiler > /dev/null; then
			install_compiler
		fi
		$APT install -y python3-venv python3-dev || _error "Could not install python3-venv" 1
		rm -rf /opt/electrumx-venv
		$python -m venv /opt/electrumx-venv || _error "Could not create the virtualenv" 1
		python=/opt/electrumx-venv/bin/python
		USE_VENV=1
	else
		python=python3.7
		install_python37
		if [[ $($python -V 2>&1) != *"Python 3.7"* ]]; then
			_error "Unable to install Python 3.7" 4
		fi
		USE_VENV=0
	fi
}

function install_python37 {
	$APT install -y software-properties-common || _error "Could not install package" 5
	add-apt-repository -y ppa:deadsnakes/ppa
	$APT update
	packages="python3.7 python3.7-dev python3.7-distutils"
	$APT install -y $packages || _error "Could not install package python3.7" 1
}

function binary_install_rocksdb {
	$APT install -y librocksdb-dev liblz4-dev build-essential libsnappy-dev zlib1g-dev libbz2-dev libgflags-dev || _error "Could not install packages" 1
}

function binary_uninstall_rocksdb {
    $APT remove  -y librocksdb-dev || _error "Could not remove rocksdb" 1
}

function install_leveldb {
	$APT install -y libleveldb-dev || _error "Could not install packages" 1
}
