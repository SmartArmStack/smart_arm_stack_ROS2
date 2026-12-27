#!/bin/bash
set -e
docker buildx build -t $1 $1 --build-context sas_repo=./ --build-arg SAS_SLOW_CHECKS="${SAS_SLOW_CHECKS:-false}" --progress=plain
