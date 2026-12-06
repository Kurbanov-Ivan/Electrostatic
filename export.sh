#!/bin/bash

FOLDER=electrostatics
OUTPUT_FILE="/sdcard/flutter/$FOLDER"

rm "$OUTPUT_FILE/" -r
cp . "$OUTPUT_FILE/" -r