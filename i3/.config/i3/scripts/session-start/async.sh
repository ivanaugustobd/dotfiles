#!/bin/sh

services_dir="$(dirname "$0")/async.d"

for service in "$services_dir"/*; do
  [ -x "$service" ] || continue
  sleep 1
  "$service"
done
