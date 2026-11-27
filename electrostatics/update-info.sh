#!/bin/bash

FOLDER=electrostatics
OUTPUT_FILE="/sdcard/flutter/$FOLDER"

rm "pubspec.yaml"
cp "$OUTPUT_FILE/pubspec.yaml" .