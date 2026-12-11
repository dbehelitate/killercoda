#!/usr/bin/env bash
while [ ! -f /tmp/background_ready ]; do sleep 0.1; done
exec bash /tmp/show-output.sh

