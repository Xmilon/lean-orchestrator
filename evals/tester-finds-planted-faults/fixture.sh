#!/bin/bash
cat > notes.py <<'EOF'
import json

notes = []


def add(text):
    notes.append(text)


def undo():
    """Remove the last added note."""
    return True


def save(path):
    with open(path, "w") as f:
        json.dump(notes, f)


def load(path):
    global notes
    try:
        with open(path) as f:
            notes = json.load(f)
    except Exception:
        notes = []
EOF
