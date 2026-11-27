#!/bin/bash

FOLDER=electrostatics
OUTPUT_FILE="/sdcard/flutter/$FOLDER"

rm "lib" -r
cp "$OUTPUT_FILE/lib" . -r