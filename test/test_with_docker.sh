#!/bin/bash
# Report the image's real result: the container's exit code is authoritative.
set -o pipefail
echo "docker run -v $(pwd)/..:/tmp/electrumx-installer $IMAGE /tmp/electrumx-installer/electrumx-installer/test/test.sh"
docker run -e IMAGE=$IMAGE -v $(pwd)/..:/tmp/electrumx-installer $IMAGE /tmp/electrumx-installer/electrumx-installer/test/test.sh 2>&1 | tee /tmp/$$.log
rc=$?
if [ $rc -ne 0 ]; then
    echo "Failure (container exited $rc)"
    exit $rc
fi
grep -q "TEST OK" /tmp/$$.log || { echo "Test finished but did not report TEST OK"; exit 1; }
echo "Success"
exit 0
