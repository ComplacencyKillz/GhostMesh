#!/bin/sh

# Default image version
IMAGE="ghcr.io/inti-cmnb/kicad9_auto_full:dev"

# Parse the optional -v flag
while getopts "v:" opt; do
    case "$opt" in
        v)
            case "$OPTARG" in
                8|9) IMAGE="ghcr.io/inti-cmnb/kicad${OPTARG}_auto_full:dev" ;;
                *)
                    echo "Unsupported version: $OPTARG" >&2
                    exit 1
                    ;;
            esac
            ;;
        *)
            echo "Usage: $0 [-v 8|9]" >&2
            exit 1
            ;;
    esac
done

# Rootless Docker maps container root to the host user, so root here has only
# your own permissions and creates files owned by you. With regular (rootful)
# Docker this would be real root and leave root-owned files in $HOME.
docker run --rm -it \
    --user 0:0 \
    --env NO_AT_BRIDGE=1 \
    --env DISPLAY="$DISPLAY" \
    --env HOME="$HOME" \
    --workdir="$HOME" \
    --volume=/tmp/.X11-unix:/tmp/.X11-unix \
    --volume="$HOME:$HOME:rw" \
    -p 8000:8000 \
    --entrypoint /bin/bash \
    "$IMAGE" -l
