#!/bin/sh
# Mac only. Records 6 seconds from the mic, then plays Chotu's Hindi reply.
cd "$(dirname "$0")" || exit 1
set -a; . ../.env; set +a
echo "Speak after the beep, 6 seconds..."
afplay /System/Library/Sounds/Glass.aiff
ffmpeg -loglevel error -y -f avfoundation -i ":MacBook Air Microphone" -t 6 -ar 16000 -ac 1 my_question.wav || exit 1
echo "Got it, thinking..."
python3 voice_loop.py my_question.wav && afplay chotu_reply.wav
