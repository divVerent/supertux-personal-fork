#!/bin/sh
# DO NOT SUBMIT in commit

set -ex

git_state=$(git symbolic-ref --quiet --short HEAD)
trap 'git checkout "$git_state"' EXIT

starter=$(git rev-list -1 HEAD -- "$0")
commits=$(git rev-list "$starter"^..HEAD)
echo "Will test commits: $commits"

rm -f benchmark.log
for commit in $commits; do
  git checkout "$commit"
  if ! [ -f build-"$commit"/supertux2 ]; then
    cmake -B build-"$commit" -DCMAKE_BUILD_TYPE=Release -G Ninja
    ninja -C build-"$commit"
  fi
  echo -n "$(git log -1 --pretty=oneline): " >> benchmark.log
  build-"$commit"/supertux2 --benchmark | tee /dev/stderr | grep 'Benchmark result: ' >> benchmark.log
done
cat benchmark.log
