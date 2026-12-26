cd "$(dirname "$0")/.."; timeout 170 godot --headless --path . res://tools/charge2.tscn 2>&1 | grep -A1 "SCRIPT ERROR\|SHADER ERROR\|^KO\|scripts vus" | grep -v "^--" | sort -u | head -${1:-40}
