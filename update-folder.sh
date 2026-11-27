#!/bin/bash

FOLDER=electrostatics
OUTPUT_FILE="/sdcard/flutter/$FOLDER"

rm "$1" -r
cp "$OUTPUT_FILE/$1" . -r