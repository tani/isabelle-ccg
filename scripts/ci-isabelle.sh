#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
# Pin the Isabelle2026 image. Some hosted runners cannot reach the university mirrors.
image=makarius/isabelle@sha256:d6e7b8995f30a7e33172b750a1db9f5d46d39d8dcd59303c2390df4fdd5dae93
if docker pull "$image"; then
  mkdir -p build
  # The container account and the hosted runner may have different numeric IDs.
  uid=$(docker run --rm --entrypoint id "$image" -u)
  sudo chown "$uid" build
  trap 'sudo chown -R "$(id -u):$(id -g)" build' EXIT
  docker run --rm --entrypoint /bin/bash -v "$PWD:/project:ro" -v "$PWD/build:/project/build" \
    "$image" -c 'export PATH=/home/isabelle/Isabelle/bin:$PATH; cd /project; isabelle version && scripts/export.sh'
  exit 0
fi

# Keep a verified native route for Docker Hub rate limits.
archive=Isabelle2026_linux.tar.gz
digest=858c995b32216b3876bf395c3be843147d1f1eee404bc6c958d7534ee335e48d
for dist in https://mirror.clarkson.edu/isabelle/dist https://www.cl.cam.ac.uk/research/hvg/Isabelle/dist https://isabelle.in.tum.de/website-Isabelle2026/dist; do
  if curl -fsSL --connect-timeout 20 --max-time 300 "$dist/$archive" -o "$RUNNER_TEMP/$archive" &&
     echo "$digest  $RUNNER_TEMP/$archive" | sha256sum --check; then
    tar -xzf "$RUNNER_TEMP/$archive" -C "$RUNNER_TEMP"
    export PATH="$RUNNER_TEMP/Isabelle2026/bin:$PATH"
    exec scripts/export.sh
  fi
done
echo "Could not obtain a verified copy of Isabelle2026" >&2
exit 1
