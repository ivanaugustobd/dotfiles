#!/bin/sh

services_dir="$(dirname "$0")/sync.d"

for service in "$services_dir"/*; do
  [ -x "$service" ] || continue
  "$service"
done
