#!/bin/bash

FOLDER=electrostatics
OUTPUT_FILE="/sdcard/flutter/$FOLDER-build/"

flutter build apk --debug

rm "$OUTPUT_FILE" -r
mkdir "$OUTPUT_FILE"
cp "build/app/outputs/flutter-apk/app-debug.apk" "$OUTPUT_FILE/"