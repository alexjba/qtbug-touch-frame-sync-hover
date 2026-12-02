#!/bin/sh
# usage: ./run.sh <qt-prefix>...   e.g. ./run.sh ~/Qt/6.11.1/macos ~/Qt/6.12.1/macos
# Runs the test offscreen with each Qt, with the default hover interval and with it disabled (-1).
cd "$(dirname "$0")"
for qt in "$@"; do
    v=$("$qt/bin/qmake" -query QT_VERSION)
    QT_QPA_PLATFORM=offscreen "$qt/bin/qmltestrunner" -input tests > "logs/qt-$v.log" 2>&1
    QT_QUICK_FRAME_SYNCHRONOUS_HOVER_INTERVAL=-1 QT_QPA_PLATFORM=offscreen "$qt/bin/qmltestrunner" -input tests > "logs/qt-$v-interval-minus1.log" 2>&1
    echo "Qt $v:  default: $(grep Totals logs/qt-$v.log)"
    echo "Qt $v:  -1:      $(grep Totals logs/qt-$v-interval-minus1.log)"
done
