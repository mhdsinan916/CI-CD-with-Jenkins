#!/usr/bin/env bash

set -Eeuo pipefail

IMAGE="${1:?Image is required}"
CONTAINER="${2:?Container name is required}"
PORT="${3:?Port is required}"
VERSION="${4:?Version is required}"

PREVIOUS_IMAGE=$(docker inspect \
    --format '{{.Config.Image}}' \
    "$CONTAINER" 2>/dev/null || true)

PREVIOUS_VERSION=$(docker inspect \
    --format '{{range .Config.Env}}{{println .}}{{end}}' \
    "$CONTAINER" 2>/dev/null | \
    sed -n 's/^APP_VERSION=//p' || true)

health_check() {

    for attempt in $(seq 1 30); do

        if curl -fsS --max-time 3 \
            "http://localhost:${PORT}/actuator/health" \
            > /dev/null; then

            return 0

        fi

        sleep 5

    done

    return 1
}

run_container() {

    docker run -d \
        --name "$CONTAINER" \
        --restart unless-stopped \
        -p "${PORT}:8080" \
        -e "APP_VERSION=$2" \
        "$1"
}

echo "Pulling image: $IMAGE"

docker pull "$IMAGE"

echo "Previous image: ${PREVIOUS_IMAGE:-none}"

docker rm -f "$CONTAINER" 2>/dev/null || true

if run_container "$IMAGE" "$VERSION" && health_check; then

    echo "Deployment successful"

else

    echo "Deployment failed. Initiating rollback."

    docker logs "$CONTAINER" 2>/dev/null || true

    docker rm -f "$CONTAINER" 2>/dev/null || true

    if [[ -n "$PREVIOUS_IMAGE" ]]; then

        if run_container \
            "$PREVIOUS_IMAGE" \
            "${PREVIOUS_VERSION:-unknown}" && health_check; then

            echo "Rollback successful"

        else

            echo "Rollback failed. Manual intervention required."

        fi

    else

        echo "No previous deployment available."

    fi

    exit 1

fi
