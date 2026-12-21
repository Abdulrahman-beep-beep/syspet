#!/bin/bash
# usage: ./guard/sample/make_events.sh ports high "test event"
mkdir -p "${DATA_DIR:-./data}"
echo "$(date +%s)|${1:-ports}|${2:-high}|${3:-test event}" >> "${DATA_DIR:-./data}/events.log"
