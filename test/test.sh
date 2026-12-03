#!/bin/sh
# Fails loudly: every step below must succeed for the image to be reported green.
set -e

cd /tmp/electrumx-installer/electrumx-installer

if [ -e "./test/preinstall/$IMAGE" ]; then
    "./test/preinstall/$IMAGE"
fi

# Ubuntu 22.04/24.04 cannot run the 2018-era electrumx-lnc tree (it pins
# Python 3.6/3.7 and aiohttp 3.7.4), so those images install a current
# ElectrumX instead. Older images keep the default source.
EXTRA=""
case "$IMAGE" in
    ubuntu:22.04|ubuntu:24.04)
        EXTRA="--electrumx-git-url https://github.com/spesmilo/electrumx"
        ;;
esac

echo "=== install ==="
./install.sh $EXTRA

# The installer picks its own interpreter; resolve the same one here rather than
# relying on an inherited $python (it is not exported to this script).
PY=python3
if [ -x /opt/electrumx-venv/bin/python ]; then
    PY=/opt/electrumx-venv/bin/python
elif command -v python3.7 > /dev/null 2>&1; then
    PY=python3.7
fi

echo "=== entry points exist ==="
# electrumx_server and electrumx_rpc exist in both the 1.x and 2.x trees.
# electrumx_compact_history only exists in 1.x (removed in the 2.x rewrite),
# so require it only when the installed tree provides it.
for bin in electrumx_server electrumx_rpc; do
    command -v "$bin" > /dev/null || { echo "MISSING BINARY: $bin"; exit 1; }
done
if [ -e /tmp/electrumx/electrumx_compact_history ]; then
    command -v electrumx_compact_history > /dev/null \
        || { echo "MISSING BINARY: electrumx_compact_history (source tree provides it)"; exit 1; }
fi
"$PY" -c "import electrumx" || { echo "electrumx is not importable with $PY"; exit 1; }

echo "=== server starts far enough to demand configuration ==="
# With no config the server must exit complaining about a required envvar:
# that proves the package, its dependencies and the entry point all work.
out=$(electrumx_server 2>&1 || true)
echo "$out" | tail -3
echo "$out" | grep -q "required envvar" || { echo "SERVER DID NOT START CLEANLY"; exit 1; }

# A second run with --update must succeed and must NOT rebuild the virtualenv:
# that is the whole point of reusing /opt/electrumx-venv on 22.04/24.04.
if [ -x /opt/electrumx-venv/bin/python ]; then
    echo "=== update run ==="
    before=$(stat -c %i /opt/electrumx-venv/bin/python)
    ./install.sh --update $EXTRA
    after=$(stat -c %i /opt/electrumx-venv/bin/python)
    if [ "$before" != "$after" ]; then
        echo "UPDATE REBUILT THE VIRTUALENV (inode $before -> $after)"
        exit 1
    fi
    echo "UPDATE REUSED THE VIRTUALENV (inode $after)"
    /opt/electrumx-venv/bin/python -c "import electrumx" \
        || { echo "electrumx not importable after update"; exit 1; }
fi

echo "TEST OK"
