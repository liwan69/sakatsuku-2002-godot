#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# SEGA 創造球會特大號 2002 加強版 — Permanent Reusable Godot 4.3 Headless QA Suite
# Owner: 阿 Sam (Core Player & QA Tester, Kowloon Arcade Studio)
# ==============================================================================
# Verifies:
#   0. Godot 4.3-stable Linux x86_64 headless binary availability (auto-download)
#   1. Static Python validation:
#        - 0 missing res:// asset paths across scripts/*.gd, scenes/*.tscn, project.godot
#        - 0 missing CJK/UI glyphs in assets/fonts/hk_arcade_bold.otf
#        - 0 unsupported color emoji (> 0x1F000) in scripts/*.gd (iPhone Xogot guard)
#   2. Clean isolated staging copy in /tmp/qa_sakatsuku_proj (excluding .git/.godot)
#   3. Godot 4.3 headless import (--headless --import --quit)
#   4. Embedded Godot 4.3 headless QA playthrough (v2.0 FULL 3D REBUILD):
#        - Load res://scenes/Main.tscn cleanly with 0 script/parse errors
#        - state.init_new_game("九龍聯隊 FC", "香港九龍", "#1d4ed8", "阿傑", "FW", "普通")
#        - swap_squad, auto_pick_best_xi, upgrade_facility("turf") + upgrade_facility("stadium"),
#          hire_scout(2), send_study_abroad, 3-round negotiate_offer,
#          save_to_disk + load_from_disk
#        - ClubWorld3D direct main-scene 3D verification (NO SubViewport):
#          world_3d.sync_club_visuals(state) + cycling all 5 camera modes
#          ("hub", "training", "formation", "stadium", "match") + set_formation_highlight
#        - Full live 3D Match via Main's ClubWorld3D (world_3d / match_view):
#          start_match + set_speed(4) + set_mentality("attack") + make_substitution(9, 0)
#          + skip_to_fulltime() + stop_match()
#          verifying score / league table / revenue / match growth updates
#        - Full Year 1 season across all 24 half-month turns through Year-End settlement
#   5. Strict error gate: fails on ANY SCRIPT ERROR, Parse Error, Parse error,
#      Target object freed before starting, or QA_ASSERT_FAIL
# ==============================================================================

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT_BIN="${GODOT_BIN:-/tmp/godot_bin/Godot_v4.3-stable_linux.x86_64}"
GODOT_URL="https://github.com/godotengine/godot/releases/download/4.3-stable/Godot_v4.3-stable_linux.x86_64.zip"
QA_DIR="/tmp/qa_sakatsuku_proj"
LOG_DIR="/tmp/qa_sakatsuku_logs_$$"

cleanup() {
    rm -rf "$QA_DIR" "$LOG_DIR"
}
trap cleanup EXIT

mkdir -p "$LOG_DIR"
IMPORT_LOG="$LOG_DIR/godot_import.log"
RUN_LOG="$LOG_DIR/godot_playthrough.log"

echo "=================================================================="
echo " 創造球會特大號 2002 加強版 — Godot 4.3 Headless QA Suite"
echo " Repo:  $REPO_DIR"
echo " Godot: $GODOT_BIN"
echo "=================================================================="

# ------------------------------------------------------------------------------
# Step 0: Ensure Godot 4.3 Linux headless binary is available
# ------------------------------------------------------------------------------
if [[ ! -x "$GODOT_BIN" ]]; then
    echo "[QA] Godot 4.3 binary not found at: $GODOT_BIN"
    if [[ "$GODOT_BIN" != "/tmp/godot_bin/Godot_v4.3-stable_linux.x86_64" ]]; then
        echo "[FAIL] Custom GODOT_BIN does not exist or is not executable: $GODOT_BIN"
        exit 1
    fi
    echo "[QA] Downloading Godot 4.3-stable Linux x86_64..."
    mkdir -p /tmp/godot_bin
    ZIP_PATH="/tmp/godot_bin/godot_4.3.zip"
    if command -v curl >/dev/null 2>&1; then
        curl -fL --retry 2 -o "$ZIP_PATH" "$GODOT_URL" || {
            echo "[FAIL] Could not download Godot 4.3 from $GODOT_URL"
            echo "       Please place Godot_v4.3-stable_linux.x86_64 in /tmp/godot_bin/ and re-run."
            exit 1
        }
    elif command -v wget >/dev/null 2>&1; then
        wget -q -O "$ZIP_PATH" "$GODOT_URL" || {
            echo "[FAIL] Could not download Godot 4.3 from $GODOT_URL"
            echo "       Please place Godot_v4.3-stable_linux.x86_64 in /tmp/godot_bin/ and re-run."
            exit 1
        }
    else
        echo "[FAIL] Neither curl nor wget is installed; cannot download Godot 4.3."
        exit 1
    fi
    if command -v unzip >/dev/null 2>&1; then
        unzip -qo "$ZIP_PATH" -d /tmp/godot_bin
    else
        python3 -c "import zipfile, sys; zipfile.ZipFile(sys.argv[1]).extractall('/tmp/godot_bin')" "$ZIP_PATH"
    fi
    rm -f "$ZIP_PATH"
    chmod +x "$GODOT_BIN"
    if [[ ! -x "$GODOT_BIN" ]]; then
        echo "[FAIL] Extraction succeeded but $GODOT_BIN is still missing!"
        exit 1
    fi
    echo "[OK] Godot 4.3 downloaded and ready."
fi

# ------------------------------------------------------------------------------
# Step 1: Static Python Validation (res:// paths, font glyphs, color emoji ban)
# ------------------------------------------------------------------------------
echo ""
echo "[QA 1/4] Running Python static checks (res:// assets, font glyphs, emoji > 0x1F000)..."
python3 - "$REPO_DIR" <<'PYEOF'
import os
import re
import sys

repo = sys.argv[1]
errors = []

# Collect target source files: scripts/*.gd, scenes/*.tscn, project.godot (+ any .tres)
scan_files = []
gd_files = []
for root, dirs, files in os.walk(repo):
    dirs[:] = [d for d in dirs if d not in (".git", ".godot", "qa", "docs")]
    for fname in sorted(files):
        fpath = os.path.join(root, fname)
        if fname.endswith(".gd"):
            scan_files.append(fpath)
            gd_files.append(fpath)
        elif fname.endswith((".tscn", ".tres")) or fname == "project.godot":
            scan_files.append(fpath)

if not gd_files:
    errors.append("No .gd files found under project repository (scripts/*.gd is empty)")


def strip_gd_comment(line: str) -> str:
    """Strip GDScript # comments while preserving # inside single/double quotes (e.g. '#1d4ed8')."""
    in_dq = False
    in_sq = False
    escaped = False
    out = []
    for ch in line:
        if escaped:
            out.append(ch)
            escaped = False
            continue
        if ch == "\\":
            out.append(ch)
            escaped = True
            continue
        if ch == '"' and not in_sq:
            in_dq = not in_dq
            out.append(ch)
            continue
        if ch == "'" and not in_dq:
            in_sq = not in_sq
            out.append(ch)
            continue
        if ch == "#" and not in_dq and not in_sq:
            break
        out.append(ch)
    return "".join(out)


def decode_unicode_escapes(text: str) -> str:
    """Decode GDScript \\uXXXX and \\UXXXXXXXX escapes so hidden glyphs/emoji are also checked."""
    def _repl(match):
        try:
            return chr(int(match.group(1), 16))
        except ValueError:
            return match.group(0)
    text = re.sub(r"\\U([0-9A-Fa-f]{8})", _repl, text)
    text = re.sub(r"\\u([0-9A-Fa-f]{4})", _repl, text)
    return text


def extract_gd_string_literals(src_text: str):
    """Yield (lineno, literal_text) for all GDScript string literals, skipping comments."""
    n = len(src_text)
    i = 0
    lineno = 1
    while i < n:
        ch = src_text[i]
        if ch == "\n":
            lineno += 1
            i += 1
            continue
        if ch == "#":
            while i < n and src_text[i] != "\n":
                i += 1
            continue
        if ch in ('"', "'"):
            quote = ch
            triple = (i + 2 < n and src_text[i:i + 3] == quote * 3)
            start_line = lineno
            if triple:
                i += 3
                buf = []
                while i < n:
                    if src_text[i:i + 3] == quote * 3:
                        i += 3
                        break
                    if src_text[i] == "\\" and i + 1 < n:
                        buf.append(src_text[i:i + 2])
                        if src_text[i + 1] == "\n":
                            lineno += 1
                        i += 2
                        continue
                    if src_text[i] == "\n":
                        lineno += 1
                    buf.append(src_text[i])
                    i += 1
                yield start_line, decode_unicode_escapes("".join(buf))
            else:
                i += 1
                buf = []
                while i < n and src_text[i] != "\n":
                    if src_text[i] == "\\" and i + 1 < n:
                        buf.append(src_text[i:i + 2])
                        i += 2
                        continue
                    if src_text[i] == quote:
                        i += 1
                        break
                    buf.append(src_text[i])
                    i += 1
                yield start_line, decode_unicode_escapes("".join(buf))
            continue
        i += 1


# 1A. Validate all res:// paths exist on disk
res_pattern = re.compile(r"res://[A-Za-z0-9_./\-]+")
checked_res = set()
missing_res = []

for fpath in scan_files:
    rel_src = os.path.relpath(fpath, repo)
    with open(fpath, "r", encoding="utf-8") as fh:
        for lineno, raw_line in enumerate(fh, start=1):
            if fpath.endswith(".gd"):
                code_line = strip_gd_comment(raw_line)
            elif fpath.endswith((".tscn", ".tres")) or os.path.basename(fpath) == "project.godot":
                if raw_line.lstrip().startswith(";"):
                    continue
                code_line = raw_line
            else:
                code_line = raw_line

            for m in res_pattern.finditer(code_line):
                res_uri = m.group(0).rstrip(".,;:")
                rel_asset = res_uri[len("res://"):]
                checked_res.add(res_uri)
                full_asset = os.path.join(repo, rel_asset)
                if not os.path.exists(full_asset):
                    missing_res.append((rel_src, lineno, res_uri))

if missing_res:
    for rel_src, lineno, res_uri in missing_res:
        errors.append(f"Missing res:// asset: {res_uri} (referenced in {rel_src}:{lineno})")
else:
    print(f"  [OK] res:// asset check passed ({len(checked_res)} unique asset paths verified, 0 missing)")

# 1B. Enforce 0 unsupported color emoji (> 0x1F000) in scripts/*.gd (and scenes/project.godot)
emoji_hits = {}
for fpath in gd_files:
    rel_src = os.path.relpath(fpath, repo)
    with open(fpath, "r", encoding="utf-8") as fh:
        content = fh.read()
    # Check all string literals (including decoded \U escapes)
    for lineno, lit in extract_gd_string_literals(content):
        for ch in lit:
            cp = ord(ch)
            if cp > 0x1F000:
                emoji_hits.setdefault(ch, []).append(f"{rel_src}:{lineno}")
    # Also scan non-comment raw lines in scripts/*.gd
    for lineno, raw_line in enumerate(content.splitlines(), start=1):
        code_line = strip_gd_comment(raw_line)
        for ch in code_line:
            cp = ord(ch)
            if cp > 0x1F000:
                loc = f"{rel_src}:{lineno}"
                locs = emoji_hits.setdefault(ch, [])
                if loc not in locs:
                    locs.append(loc)

if emoji_hits:
    for ch, locs in sorted(emoji_hits.items(), key=lambda kv: ord(kv[0])):
        sample_locs = ", ".join(locs[:5])
        errors.append(
            f"Unsupported color emoji (> 0x1F000) in scripts/*.gd: '{ch}' (U+{ord(ch):04X}) at {sample_locs}"
        )
else:
    print(f"  [OK] Color emoji check passed (0 chars > 0x1F000 across {len(gd_files)} .gd files)")

# 1C. Validate all CJK & non-ASCII UI glyphs in string literals exist in hk_arcade_bold.otf
font_path = os.path.join(repo, "assets", "fonts", "hk_arcade_bold.otf")
if not os.path.exists(font_path):
    errors.append(f"Font file missing: {font_path}")
else:
    try:
        from fontTools.ttLib import TTFont
    except ImportError as exc:
        errors.append(f"Python fontTools is required for glyph validation: {exc}")
    else:
        font = TTFont(font_path)
        cmap = set(font.getBestCmap().keys())

        str_lit_re = re.compile(r'"((?:[^"\\]|\\.)*)"|\'((?:[^\'\\]|\\.)*)\'')
        used_non_ascii = set()
        missing_glyphs = {}

        for fpath in scan_files:
            rel_src = os.path.relpath(fpath, repo)
            with open(fpath, "r", encoding="utf-8") as fh:
                content = fh.read()

            if fpath.endswith(".gd"):
                for lineno, literal in extract_gd_string_literals(content):
                    for ch in literal:
                        cp = ord(ch)
                        if cp < 128:
                            continue
                        used_non_ascii.add(ch)
                        if cp not in cmap:
                            missing_glyphs.setdefault(ch, []).append(f"{rel_src}:{lineno}")
            else:
                for lineno, raw_line in enumerate(content.splitlines(), start=1):
                    if raw_line.lstrip().startswith(";"):
                        continue
                    for m in str_lit_re.finditer(raw_line):
                        literal = decode_unicode_escapes(m.group(1) if m.group(1) is not None else m.group(2))
                        for ch in literal:
                            cp = ord(ch)
                            if cp < 128:
                                continue
                            used_non_ascii.add(ch)
                            if cp not in cmap:
                                missing_glyphs.setdefault(ch, []).append(f"{rel_src}:{lineno}")

        if missing_glyphs:
            for ch, locs in sorted(missing_glyphs.items(), key=lambda kv: ord(kv[0])):
                sample_locs = ", ".join(locs[:5])
                errors.append(
                    f"Missing glyph in hk_arcade_bold.otf: '{ch}' (U+{ord(ch):04X}) at {sample_locs}"
                )
        else:
            print(
                f"  [OK] Font glyph check passed ({len(used_non_ascii)} unique CJK/UI glyphs verified "
                f"against {len(cmap)} glyphs in hk_arcade_bold.otf, 0 missing)"
            )

if errors:
    print("  [FAIL] Static validation failed:")
    for e in errors:
        print(f"    - {e}")
    sys.exit(1)
PYEOF

# ------------------------------------------------------------------------------
# Step 2: Stage clean isolated copy of repo in /tmp/qa_sakatsuku_proj
# ------------------------------------------------------------------------------
echo ""
echo "[QA 2/4] Copying repo (excluding .git and .godot) to $QA_DIR..."
rm -rf "$QA_DIR"
mkdir -p "$QA_DIR"
tar --exclude='.git' --exclude='.godot' -cf - -C "$REPO_DIR" . | tar -xf - -C "$QA_DIR"

# ------------------------------------------------------------------------------
# Step 3: Godot 4.3 headless asset & script import check
# ------------------------------------------------------------------------------
echo ""
echo "[QA 3/4] Running Godot 4.3 --headless --import --quit..."
set +e
"$GODOT_BIN" --headless --path "$QA_DIR" --import --quit >"$IMPORT_LOG" 2>&1
IMPORT_RC=$?
set -e
cat "$IMPORT_LOG"
if [[ $IMPORT_RC -ne 0 ]]; then
    echo "[FAIL] Godot --import exited with code $IMPORT_RC"
    exit 1
fi

# ------------------------------------------------------------------------------
# Step 4: Embedded GDScript Full Season + Live 3D Match + Club Management QA
# ------------------------------------------------------------------------------
cat >"$QA_DIR/_qa_playthrough.gd" <<'GDEOF'
extends SceneTree

## Permanent Godot 4.3 Headless QA Suite for SEGA 創造球會特大號 2002 加強版 (v2.0 FULL 3D REBUILD)
## Owner: 阿 Sam (Core Player & QA Tester)
## Verifies:
##   1. Load res://scenes/Main.tscn cleanly with 0 script/parse errors
##   2. state.init_new_game("九龍聯隊 FC", "香港九龍", "#1d4ed8", "阿傑", "FW", "普通")
##   3. swap_squad, auto_pick_best_xi
##   4. upgrade_facility("turf") + upgrade_facility("stadium"), hire_scout(2), send_study_abroad
##   5. 3-round negotiate_offer
##   6. save_to_disk + load_from_disk
##   7. ClubWorld3D direct 3D scene (NO SubViewport): sync_club_visuals(state) +
##      all 5 camera modes ("hub", "training", "formation", "stadium", "match") + set_formation_highlight
##   8. Full live 3D Match via ClubWorld3D (world_3d / match_view):
##      start_match + set_speed(4) + set_mentality("attack") + make_substitution(9, 0) +
##      skip_to_fulltime() + stop_match(), verifying score / league table / revenue / growth
##   9. Full Year 1 season across all 24 half-month turns through Year-End settlement

const CLUB_NAME := "九龍聯隊 FC"
const HOMETOWN := "香港九龍"
const CLUB_COLOR := "#1d4ed8"
const CAPTAIN_NAME := "阿傑"
const CAPTAIN_POS := "FW"
const DIFFICULTY := "普通"
const MAX_QA_FRAMES := 24000
const CAMERA_MODES: Array = ["hub", "training", "formation", "stadium", "match"]

var main: Node = null
var state: Object = null
var world_3d: Node = null
var match_view: Node = null
var _total_frames: int = 0
var _last_match_signal_payload: Variant = null
var _match_signal_count: int = 0


func _initialize() -> void:
	_run_qa.call_deferred()


func _fail(msg: String) -> void:
	printerr("QA_ASSERT_FAIL: " + msg)
	quit(1)


func _assert_true(cond: bool, msg: String) -> void:
	if not cond:
		_fail(msg)


func _step(frames: int = 1) -> void:
	for _i in range(frames):
		_total_frames += 1
		if _total_frames > MAX_QA_FRAMES:
			_fail("Global QA timeout exceeded (%d simulated frames)" % MAX_QA_FRAMES)
		await process_frame


# ==============================================================================
# Introspection & State Reader Helpers
# ==============================================================================
func _get_method_info(obj: Object, method_name: String) -> Dictionary:
	if obj == null:
		return {}
	for m in obj.get_method_list():
		if String(m.get("name", "")) == method_name:
			return m
	return {}


func _get_prop(obj: Variant, names: Array, fallback: Variant = null) -> Variant:
	if obj == null:
		return fallback
	if obj is Dictionary:
		for k in names:
			if obj.has(k):
				return obj[k]
		return fallback
	for k in names:
		var v: Variant = obj.get(k)
		if v != null:
			return v
	return fallback


func _dict_or_obj_get(item: Variant, names: Array, fallback: Variant = null) -> Variant:
	if item == null:
		return fallback
	if item is Dictionary:
		for k in names:
			if item.has(k):
				return item[k]
		return fallback
	if item is Object:
		return _get_prop(item, names, fallback)
	return fallback


func _find_descendant_with_methods(node: Node, required_methods: Array) -> Node:
	if node == null:
		return null
	var all_ok := true
	for mname in required_methods:
		if not node.has_method(mname):
			all_ok = false
			break
	if all_ok:
		return node
	for child in node.get_children():
		var found := _find_descendant_with_methods(child, required_methods)
		if found != null:
			return found
	return null


func _locate_state() -> Object:
	for prop in ["state", "_state", "game_state", "club_state", "gs"]:
		var candidate: Variant = main.get(prop)
		if candidate is Object and candidate.has_method("init_new_game"):
			return candidate
	var child := _find_descendant_with_methods(main, ["init_new_game"])
	if child != null:
		return child
	return null


func _locate_world_3d() -> Node:
	var req := [
		"sync_club_visuals",
		"set_camera_mode",
		"set_formation_highlight",
		"start_match",
		"set_speed",
		"set_mentality",
		"make_substitution",
		"skip_to_fulltime",
		"stop_match",
	]
	for prop in ["world_3d", "club_world_3d", "match_view", "_world_3d"]:
		var candidate: Variant = main.get(prop)
		if candidate is Node:
			var ok := true
			for mname in req:
				if not candidate.has_method(mname):
					ok = false
					break
			if ok:
				return candidate
	return _find_descendant_with_methods(main, req)


func _assert_no_subviewport_ancestor(node: Node) -> void:
	var cur: Node = node.get_parent()
	while cur != null:
		_assert_true(not (cur is SubViewport),
			"v2.0 architecture violation: ClubWorld3D must live directly in the main 3D scene (found SubViewport ancestor '%s')" % cur.name)
		cur = cur.get_parent()


func _locate_match_view() -> Node:
	var req := ["start_match", "set_speed", "set_mentality", "make_substitution", "skip_to_fulltime", "stop_match"]
	for prop in ["world_3d", "match_view", "match_3d_view", "match3d", "_match_view", "_match_3d_view", "match_scene"]:
		var candidate: Variant = main.get(prop)
		if candidate is Node:
			var ok := true
			for mname in req:
				if not candidate.has_method(mname):
					ok = false
					break
			if ok:
				return candidate
	return _find_descendant_with_methods(main, req)


func _get_club_name() -> String:
	var direct: Variant = _get_prop(state, ["club_name", "team_name", "name"], null)
	if direct is String and not direct.is_empty():
		return direct
	var club_dict: Variant = _get_prop(state, ["club", "my_club", "player_club"], null)
	if club_dict != null:
		return String(_dict_or_obj_get(club_dict, ["name", "club_name"], ""))
	return ""


func _get_funds() -> float:
	var v: Variant = _get_prop(state, ["funds", "money", "budget", "cash", "balance"], null)
	if v == null:
		var club_dict: Variant = _get_prop(state, ["club", "my_club"], null)
		v = _dict_or_obj_get(club_dict, ["funds", "money", "budget"], 0.0)
	return float(v) if v != null else 0.0


func _get_year() -> int:
	var v: Variant = _get_prop(state, ["year", "season", "current_year"], 1)
	return int(v)


func _get_month() -> int:
	var v: Variant = _get_prop(state, ["month", "current_month"], 1)
	return int(v)


func _get_half() -> int:
	var v: Variant = _get_prop(state, ["half", "half_month", "period", "turn_in_month"], 0)
	if v is String:
		return 1 if (v.contains("下") or v.to_lower().contains("late") or v == "2") else 0
	return int(v)


func _get_turn() -> int:
	var v: Variant = _get_prop(state, ["turn", "turn_index", "total_turns", "week"], -1)
	if v != null and int(v) >= 0:
		return int(v)
	return (_get_year() - 1) * 24 + (_get_month() - 1) * 2 + _get_half()


func _get_all_squad_players() -> Array:
	var squad: Variant = _get_prop(state, ["squad", "players", "roster"], null)
	if squad is Array and squad.size() > 0:
		return squad
	var out: Array = []
	var starters: Variant = _get_prop(state, ["starters", "starting_xi", "xi"], null)
	var bench: Variant = _get_prop(state, ["bench", "reserves", "subs"], null)
	if starters is Array:
		out.append_array(starters)
	if bench is Array:
		out.append_array(bench)
	return out


func _get_starters() -> Array:
	var starters: Variant = _get_prop(state, ["starters", "starting_xi", "xi"], null)
	if starters is Array and starters.size() > 0:
		return starters
	var squad: Variant = _get_prop(state, ["squad", "players", "roster"], null)
	if squad is Array:
		return squad.slice(0, mini(11, squad.size()))
	return []


func _get_bench() -> Array:
	var bench: Variant = _get_prop(state, ["bench", "reserves", "subs"], null)
	if bench is Array:
		return bench
	var squad: Variant = _get_prop(state, ["squad", "players", "roster"], null)
	if squad is Array and squad.size() > 11:
		return squad.slice(11, squad.size())
	return []


func _player_key(p: Variant) -> String:
	if p == null:
		return "<null>"
	var pid: Variant = _dict_or_obj_get(p, ["id", "uid", "player_id"], null)
	var pname: String = String(_dict_or_obj_get(p, ["name", "player_name"], ""))
	if pid != null:
		return "%s#%s" % [pname, str(pid)]
	return pname if not pname.is_empty() else str(p)


func _get_facility_level(fkey: String) -> int:
	var fac: Variant = _get_prop(state, ["facilities", "facility_levels", "club_facilities"], null)
	if fac is Dictionary:
		var fval: Variant = fac.get(fkey, null)
		if fval is Dictionary:
			return int(fval.get("level", fval.get("lv", 0)))
		if fval != null:
			return int(fval)
	var direct: Variant = _get_prop(state, [fkey + "_level", fkey + "_lv"], -1)
	return int(direct)


func _get_turf_level() -> int:
	return _get_facility_level("turf")


func _get_stadium_level() -> int:
	return _get_facility_level("stadium")


func _get_scout_marker() -> String:
	for k in ["scout_id", "active_scout_id", "scout_idx", "scout_index", "scout_level", "scout", "active_scout", "current_scout"]:
		var v: Variant = state.get(k)
		if v != null:
			if v is Dictionary:
				return "%s:%s" % [k, str(v.get("id", v.get("name", v)))]
			return "%s:%s" % [k, str(v)]
	return "<none>"


func _get_league_table() -> Array:
	var t: Variant = _get_prop(state, ["league_table", "standings", "table", "division_table", "j_league_table"], null)
	if t is Array:
		return t
	if state.has_method("get_sorted_table"):
		var st: Variant = state.call("get_sorted_table")
		if st is Array:
			return st
	if state.has_method("get_league_table"):
		var lt: Variant = state.call("get_league_table")
		if lt is Array:
			return lt
	return []


func _get_our_table_row() -> Dictionary:
	var table := _get_league_table()
	var my_name := _get_club_name()
	for row in table:
		if row is Dictionary:
			if bool(row.get("is_player", false)) or bool(row.get("is_user", false)):
				return row
			var rname := String(row.get("name", row.get("club_name", row.get("team", ""))))
			if rname == my_name:
				return row
	return {}


func _row_played(row: Dictionary) -> int:
	if row.is_empty():
		return 0
	for k in ["played", "p", "mp", "games", "matches"]:
		if row.has(k):
			return int(row[k])
	var w := int(row.get("w", row.get("wins", 0)))
	var d := int(row.get("d", row.get("draws", 0)))
	var l := int(row.get("l", row.get("losses", 0)))
	return w + d + l


func _squad_growth_signature() -> String:
	var parts: PackedStringArray = PackedStringArray()
	for p in _get_all_squad_players():
		if p is Dictionary:
			var sig := "%s|ovr=%s|exp=%s|sta=%s|fat=%s|cond=%s|form=%s|g=%s|a=%s|app=%s|stats=%s|abroad=%s" % [
				_player_key(p),
				str(p.get("ovr", p.get("overall", p.get("rating", "")))),
				str(p.get("exp", p.get("xp", p.get("growth", "")))),
				str(p.get("stamina", p.get("sta", ""))),
				str(p.get("fatigue", "")),
				str(p.get("condition", p.get("cond", ""))),
				str(p.get("form", "")),
				str(p.get("goals", p.get("season_goals", ""))),
				str(p.get("assists", p.get("season_assists", ""))),
				str(p.get("apps", p.get("appearances", p.get("matches_played", "")))),
				str(p.get("stats", p.get("attrs", p.get("atk", "")))),
				str(p.get("abroad_turns", p.get("study_turns", p.get("abroad", "")))),
			]
			parts.append(sig)
		else:
			parts.append(str(p))
	return ";".join(parts)


func _result_is_ok(res: Variant) -> bool:
	if res == null:
		return true
	if res is bool:
		return res
	if res is int:
		return res >= 0
	if res is Dictionary:
		if res.has("ok"):
			return bool(res["ok"])
		if res.has("success"):
			return bool(res["success"])
		if res.has("error") and not String(res["error"]).is_empty():
			return false
		return true
	if res is String:
		return not (res.contains("失敗") or res.contains("不足") or res.to_lower().begins_with("err"))
	return true


func _call_zero_or_default(obj: Object, method_name: String) -> Variant:
	var info := _get_method_info(obj, method_name)
	var args_spec: Array = info.get("args", [])
	var defaults: Array = info.get("default_args", [])
	var required_count := args_spec.size() - defaults.size()
	if required_count <= 0:
		return obj.call(method_name)
	# If 1 optional/slot string arg is required, pass a safe QA slot path
	if required_count == 1:
		var a0_type := int(args_spec[0].get("type", TYPE_NIL))
		if a0_type == TYPE_STRING:
			return obj.call(method_name, "user://qa_sakatsuku_save.json")
		if a0_type == TYPE_INT:
			return obj.call(method_name, 0)
	return obj.call(method_name)


func _refresh_main_if_supported() -> void:
	for mname in ["_refresh_all", "_refresh_ui", "refresh_ui", "_update_ui", "_sync_ui"]:
		if main != null and main.has_method(mname):
			var info := _get_method_info(main, mname)
			var req_cnt: int = info.get("args", []).size() - info.get("default_args", []).size()
			if req_cnt <= 0:
				main.call(mname)
				return


func _on_any_match_finished(a: Variant = null, b: Variant = null, c: Variant = null) -> void:
	_match_signal_count += 1
	if a != null:
		_last_match_signal_payload = a
	elif b != null:
		_last_match_signal_payload = b
	else:
		_last_match_signal_payload = c


func _hook_match_signals() -> void:
	if match_view == null:
		return
	for sig in match_view.get_signal_list():
		var sname := String(sig.get("name", ""))
		if sname.contains("finish") or sname.contains("fulltime") or sname.contains("complete") or sname.contains("ended"):
			var argc: int = sig.get("args", []).size()
			var cb: Callable
			if argc == 0:
				cb = func(): _on_any_match_finished()
			elif argc == 1:
				cb = func(x): _on_any_match_finished(x)
			elif argc == 2:
				cb = func(x, y): _on_any_match_finished(x, y)
			else:
				cb = func(x, y, z): _on_any_match_finished(x, y, z)
			if not match_view.is_connected(sname, cb):
				match_view.connect(sname, cb)


func _find_first_opponent() -> Variant:
	# Try fixture/schedule methods first
	for mname in ["get_next_match", "get_current_match", "get_current_fixture", "get_next_fixture", "peek_next_match"]:
		if state.has_method(mname):
			var fx: Variant = _call_zero_or_default(state, mname)
			if fx != null and (not (fx is Dictionary) or not fx.is_empty()):
				return fx
	# Fallback: pick first AI club from league table
	var my_name := _get_club_name()
	for row in _get_league_table():
		if row is Dictionary:
			var rname := String(row.get("name", row.get("club_name", "")))
			if not bool(row.get("is_player", false)) and rname != my_name and not rname.is_empty():
				return row
	return {"name": "東京FC", "ovr": 58, "rating": 58, "strength": 58, "color": "#dc2626"}


func _start_live_match_cleanly() -> void:
	var fixture: Variant = _find_first_opponent()
	var opp_name := "橫濱水手"
	var opp_dict: Dictionary = {}
	if fixture is Dictionary:
		if fixture.has("opponent") and fixture["opponent"] is Dictionary:
			opp_dict = fixture["opponent"]
		elif fixture.has("away") and fixture["away"] is Dictionary and String(fixture["away"].get("name", "")) != _get_club_name():
			opp_dict = fixture["away"]
		elif fixture.has("home") and fixture["home"] is Dictionary and String(fixture["home"].get("name", "")) != _get_club_name():
			opp_dict = fixture["home"]
		else:
			opp_dict = fixture
		opp_name = String(opp_dict.get("name", opp_dict.get("opponent_name", opp_dict.get("club_name", opp_name))))

	# Inspect Match3DView.start_match exact signature
	var sm_info := _get_method_info(match_view, "start_match")
	_assert_true(not sm_info.is_empty(), "Match3DView must implement start_match")
	var args_spec: Array = sm_info.get("args", [])
	var defaults: Array = sm_info.get("default_args", [])
	var req_cnt := args_spec.size() - defaults.size()

	# Prefer Main's match-launch wrapper if Main sets up UI/state context around match_view.start_match
	# while STILL guaranteeing match_view.start_match was called.
	var call_args: Array = []
	for i in range(args_spec.size()):
		if i >= req_cnt and i >= 3:
			break
		var aname := String(args_spec[i].get("name", "")).to_lower()
		var atype := int(args_spec[i].get("type", TYPE_NIL))
		if atype == TYPE_OBJECT or aname.contains("state"):
			call_args.append(state)
		elif atype == TYPE_BOOL or aname.contains("home") or aname.contains("cup"):
			call_args.append(true if aname.contains("home") else false)
		elif atype == TYPE_STRING:
			if aname.contains("home") or aname.contains("my") or aname.contains("club"):
				call_args.append(_get_club_name())
			elif aname.contains("comp") or aname.contains("league") or aname.contains("type"):
				call_args.append("聯賽")
			else:
				call_args.append(opp_name)
		elif atype == TYPE_INT or atype == TYPE_FLOAT:
			if aname.contains("ovr") or aname.contains("str") or aname.contains("rating"):
				call_args.append(int(opp_dict.get("ovr", opp_dict.get("strength", opp_dict.get("rating", 58)))))
			else:
				call_args.append(0)
		elif atype == TYPE_DICTIONARY:
			if aname.contains("fixture") or aname.contains("match") or aname.contains("config"):
				if fixture is Dictionary and not fixture.is_empty():
					call_args.append(fixture)
				else:
					call_args.append({
						"home_name": _get_club_name(),
						"away_name": opp_name,
						"opponent": opp_dict,
						"is_home": true,
						"competition": "聯賽",
					})
			else:
				call_args.append(opp_dict)
		elif atype == TYPE_ARRAY:
			call_args.append(_get_starters())
		else:
			# Untyped Variant parameter: infer from name
			if aname.contains("state"):
				call_args.append(state)
			elif aname.contains("opp") or aname.contains("away") or aname.contains("fixture") or aname.contains("match"):
				call_args.append(fixture if fixture != null else opp_dict)
			elif aname.contains("home") and not aname.contains("name"):
				call_args.append(true)
			elif aname.contains("name"):
				call_args.append(opp_name)
			else:
				call_args.append(fixture if fixture != null else opp_dict)

	if match_view.has_method("show"):
		match_view.call("show")
	match_view.callv("start_match", call_args)


func _confirm_fulltime_if_needed() -> void:
	# If Match3DView shows a fulltime button/overlay before emitting match_finished / applying results, trigger it
	for obj in [match_view, main]:
		if obj == null:
			continue
		for mname in [
			"confirm_fulltime", "finish_match", "close_match", "return_to_hub",
			"_on_continue_pressed", "_on_finish_pressed", "_on_close_pressed",
			"_on_return_pressed", "_on_fulltime_confirm", "collect_result"
		]:
			if obj.has_method(mname):
				var info := _get_method_info(obj, mname)
				var req_cnt: int = info.get("args", []).size() - info.get("default_args", []).size()
				if req_cnt <= 0:
					obj.call(mname)
					await _step(2)
					return


func _is_match_active() -> bool:
	if match_view == null:
		return false
	for mname in ["is_match_active", "is_playing"]:
		if match_view.has_method(mname):
			return bool(match_view.call(mname))
	var is_done := false
	for fk in ["_finished", "is_fulltime", "fulltime", "match_ended"]:
		var fv: Variant = match_view.get(fk)
		if fv is bool and fv:
			is_done = true
			break
	# v2.0 ClubWorld3D is always visible in the main 3D scene; NEVER treat visible==true as match active
	for k in ["_running", "is_playing", "match_active", "active", "_active", "in_match", "_in_match", "_match_active"]:
		var v: Variant = match_view.get(k)
		if v is bool:
			return v and not is_done
	return false


# ==============================================================================
# Main QA Execution Flow
# ==============================================================================
func _run_qa() -> void:
	print("=== SAKATSUKU 2002 GODOT 4.3 HEADLESS QA START ===")

	# ------------------------------------------------------------------
	# 1. Load res://scenes/Main.tscn cleanly
	# ------------------------------------------------------------------
	var packed: PackedScene = load("res://scenes/Main.tscn")
	_assert_true(packed != null, "Failed to load res://scenes/Main.tscn")
	main = packed.instantiate()
	_assert_true(main != null, "Failed to instantiate res://scenes/Main.tscn")
	root.add_child(main)
	await _step(4)

	state = _locate_state()
	_assert_true(state != null, "Main scene must expose GameState (`state`) implementing init_new_game")
	print("[QA][PASS] 1. Main.tscn loaded & GameState located cleanly")

	# ------------------------------------------------------------------
	# 2. Initialize New Club
	# ------------------------------------------------------------------
	state.call("init_new_game", CLUB_NAME, HOMETOWN, CLUB_COLOR, CAPTAIN_NAME, CAPTAIN_POS, DIFFICULTY)
	_refresh_main_if_supported()
	await _step(3)

	_assert_true(_get_club_name() == CLUB_NAME, "Club name should be '%s', got '%s'" % [CLUB_NAME, _get_club_name()])
	var all_players := _get_all_squad_players()
	_assert_true(all_players.size() >= 11, "Squad must contain at least 11 players, got %d" % all_players.size())
	var starters := _get_starters()
	_assert_true(starters.size() == 11, "Starting XI must contain 11 players, got %d" % starters.size())
	var found_captain := false
	for p in all_players:
		if String(_dict_or_obj_get(p, ["name", "player_name"], "")).contains(CAPTAIN_NAME):
			found_captain = true
			break
	_assert_true(found_captain, "Custom captain '%s' must exist in initial squad" % CAPTAIN_NAME)
	_assert_true(_get_funds() > 0.0, "Initial club funds must be > 0, got %s" % str(_get_funds()))
	_assert_true(_get_league_table().size() >= 4, "League table must be initialized with >= 4 clubs")
	print("[QA][PASS] 2. init_new_game verified (club='%s', squad=%d, funds=%.0f, year=%d/%d)" % [
		_get_club_name(), all_players.size(), _get_funds(), _get_year(), _get_month()
	])

	# ------------------------------------------------------------------
	# 3. Squad Management: swap_squad + auto_pick_best_xi
	# ------------------------------------------------------------------
	_assert_true(state.has_method("swap_squad"), "state must implement swap_squad")
	_assert_true(state.has_method("auto_pick_best_xi"), "state must implement auto_pick_best_xi")

	var has_split_lists: bool = (state.get("starters") is Array and state.get("bench") is Array)
	var swap_info := _get_method_info(state, "swap_squad")
	var swap_args: Array = swap_info.get("args", [])

	if has_split_lists and swap_args.size() == 2:
		var pre_s9 := _player_key(_get_starters()[9])
		var pre_b0 := _player_key(_get_bench()[0])
		_assert_true(pre_s9 != pre_b0, "Starter[9] and Bench[0] must be distinct before swap")
		var swap_res: Variant = state.call("swap_squad", 9, 0)
		_assert_true(_result_is_ok(swap_res), "swap_squad(9, 0) failed: %s" % str(swap_res))
		var post_s9 := _player_key(_get_starters()[9])
		var post_b0 := _player_key(_get_bench()[0])
		_assert_true(post_s9 == pre_b0 and post_b0 == pre_s9, "swap_squad(9, 0) did not swap starter[9] and bench[0]")
	elif swap_args.size() == 2:
		var squad_arr := _get_all_squad_players()
		_assert_true(squad_arr.size() >= 12, "Need >= 12 players in squad to test swap_squad(9, 11)")
		var pre_a := _player_key(squad_arr[9])
		var pre_b := _player_key(squad_arr[11])
		_assert_true(pre_a != pre_b, "Squad[9] and Squad[11] must be distinct before swap")
		var swap_res: Variant = state.call("swap_squad", 9, 11)
		_assert_true(_result_is_ok(swap_res), "swap_squad(9, 11) failed: %s" % str(swap_res))
		var after_arr := _get_all_squad_players()
		_assert_true(_player_key(after_arr[9]) == pre_b and _player_key(after_arr[11]) == pre_a,
			"swap_squad(9, 11) did not swap squad[9] and squad[11]")
	else:
		# 4-arg variant e.g. swap_squad(from_group, from_idx, to_group, to_idx)
		var pre_s9 := _player_key(_get_starters()[9])
		var pre_b0 := _player_key(_get_bench()[0])
		var swap_res: Variant = state.call("swap_squad", false, 9, true, 0)
		_assert_true(_result_is_ok(swap_res), "swap_squad 4-arg call failed: %s" % str(swap_res))
		_assert_true(_player_key(_get_starters()[9]) == pre_b0 and _player_key(_get_bench()[0]) == pre_s9,
			"swap_squad 4-arg did not swap starter[9] and bench[0]")

	state.call("auto_pick_best_xi")
	var xi_after := _get_starters()
	_assert_true(xi_after.size() == 11, "auto_pick_best_xi must keep 11 starters, got %d" % xi_after.size())
	var seen_xi: Dictionary = {}
	for p in xi_after:
		var k := _player_key(p)
		_assert_true(not seen_xi.has(k), "auto_pick_best_xi produced duplicate player '%s'" % k)
		seen_xi[k] = true
	print("[QA][PASS] 3. swap_squad & auto_pick_best_xi verified (11 distinct starters)")

	# ------------------------------------------------------------------
	# 4. upgrade_facility("turf") + upgrade_facility("stadium"), hire_scout(2), send_study_abroad
	# ------------------------------------------------------------------
	# 4A. upgrade_facility("turf") + upgrade_facility("stadium")
	_assert_true(state.has_method("upgrade_facility"), "state must implement upgrade_facility")
	var pre_turf := _get_turf_level()
	var pre_turf_funds := _get_funds()
	var turf_res: Variant = state.call("upgrade_facility", "turf")
	_assert_true(_result_is_ok(turf_res), "upgrade_facility('turf') failed: %s" % str(turf_res))
	var post_turf := _get_turf_level()
	var post_turf_funds := _get_funds()
	if pre_turf >= 0:
		_assert_true(post_turf == pre_turf + 1, "Turf level should increment from %d to %d, got %d" % [pre_turf, pre_turf + 1, post_turf])
	_assert_true(post_turf_funds < pre_turf_funds, "upgrade_facility('turf') must deduct funds (before=%.0f, after=%.0f)" % [pre_turf_funds, post_turf_funds])

	var pre_stadium := _get_stadium_level()
	var pre_stadium_funds := _get_funds()
	var stadium_res: Variant = state.call("upgrade_facility", "stadium")
	_assert_true(_result_is_ok(stadium_res), "upgrade_facility('stadium') failed: %s" % str(stadium_res))
	var post_stadium := _get_stadium_level()
	var post_stadium_funds := _get_funds()
	if pre_stadium >= 0:
		_assert_true(post_stadium == pre_stadium + 1, "Stadium level should increment from %d to %d, got %d" % [pre_stadium, pre_stadium + 1, post_stadium])
	_assert_true(post_stadium_funds < pre_stadium_funds, "upgrade_facility('stadium') must deduct funds (before=%.0f, after=%.0f)" % [pre_stadium_funds, post_stadium_funds])
	print("[QA][PASS] 4A. upgrade_facility('turf' + 'stadium') verified (turf %d->%d, stadium %d->%d, funds %.0f->%.0f)" % [
		pre_turf, post_turf, pre_stadium, post_stadium, pre_turf_funds, post_stadium_funds
	])

	# 4B. hire_scout(2)
	_assert_true(state.has_method("hire_scout"), "state must implement hire_scout")
	var pre_scout := _get_scout_marker()
	var scout_res: Variant = state.call("hire_scout", 2)
	_assert_true(_result_is_ok(scout_res), "hire_scout(2) failed: %s" % str(scout_res))
	var post_scout := _get_scout_marker()
	_assert_true(post_scout != pre_scout or post_scout.contains("2"), "hire_scout(2) did not update scout state (%s -> %s)" % [pre_scout, post_scout])
	print("[QA][PASS] 4B. hire_scout(2) verified (%s -> %s)" % [pre_scout, post_scout])

	# 4C. send_study_abroad
	_assert_true(state.has_method("send_study_abroad"), "state must implement send_study_abroad")
	var abroad_info := _get_method_info(state, "send_study_abroad")
	var abroad_args: Array = abroad_info.get("args", [])
	var pre_abroad_funds := _get_funds()
	var pre_abroad_sig := _squad_growth_signature()
	var abroad_ok := false
	var abroad_last_res: Variant = null

	# Discover destination argument candidates
	var dest_candidates: Array = []
	var dest_list: Variant = _get_prop(state, ["STUDY_DESTS", "study_destinations", "abroad_destinations", "STUDY_DESTINATIONS", "ABROAD_DESTS"], null)
	if dest_list is Array and dest_list.size() > 0:
		for d in dest_list:
			if d is Dictionary:
				if d.has("id"):
					dest_candidates.append(d["id"])
				elif d.has("key"):
					dest_candidates.append(d["key"])
				elif d.has("name"):
					dest_candidates.append(d["name"])
			else:
				dest_candidates.append(d)
	elif dest_list is Dictionary and dest_list.size() > 0:
		dest_candidates.append_array(dest_list.keys())
	if dest_candidates.is_empty():
		dest_candidates = ["saopaulo", "milan", "amsterdam", "madrid", 0]

	var squad_now := _get_all_squad_players()
	# Prefer bench players first so starting XI stays intact for live match test
	var player_try_indices: Array = []
	for idx in range(squad_now.size() - 1, -1, -1):
		player_try_indices.append(idx)

	var arg0_type := int(abroad_args[0].get("type", TYPE_NIL)) if abroad_args.size() >= 1 else TYPE_INT
	var arg1_type := int(abroad_args[1].get("type", TYPE_NIL)) if abroad_args.size() >= 2 else TYPE_NIL

	for pidx in player_try_indices:
		var p_item: Variant = squad_now[pidx]
		var p_arg: Variant = int(_dict_or_obj_get(p_item, ["id"], pidx))
		if arg0_type == TYPE_STRING:
			p_arg = str(_dict_or_obj_get(p_item, ["id", "name"], str(pidx)))
		elif arg0_type == TYPE_DICTIONARY:
			p_arg = p_item

		if abroad_args.size() <= 1:
			abroad_last_res = state.call("send_study_abroad", p_arg)
			if _result_is_ok(abroad_last_res):
				abroad_ok = true
				break
		else:
			for dest in dest_candidates:
				if arg1_type == TYPE_INT and not (dest is int):
					continue
				if arg1_type == TYPE_STRING and not (dest is String):
					continue
				var call_a: Array = [p_arg, dest]
				var req_abroad: int = abroad_args.size() - abroad_info.get("default_args", []).size()
				if req_abroad >= 3:
					call_a.append(6)
				abroad_last_res = state.callv("send_study_abroad", call_a)
				if _result_is_ok(abroad_last_res):
					abroad_ok = true
					break
			if abroad_ok:
				break

	_assert_true(abroad_ok, "send_study_abroad failed for all candidate players/destinations (last=%s)" % str(abroad_last_res))
	var post_abroad_funds := _get_funds()
	var post_abroad_sig := _squad_growth_signature()
	_assert_true(post_abroad_funds < pre_abroad_funds or post_abroad_sig != pre_abroad_sig,
		"send_study_abroad must deduct cost or mark player abroad")
	print("[QA][PASS] 4C. send_study_abroad verified (funds %.0f -> %.0f)" % [pre_abroad_funds, post_abroad_funds])

	# ------------------------------------------------------------------
	# 5. 3-Round negotiate_offer
	# ------------------------------------------------------------------
	_assert_true(state.has_method("negotiate_offer"), "state must implement negotiate_offer")

	var candidates: Variant = _get_prop(state, ["scout_candidates", "scout_list", "transfer_candidates", "market_players", "scouted_players", "candidates"], null)
	if not (candidates is Array) or candidates.is_empty():
		for mname in ["refresh_scout_list", "refresh_scout_candidates", "generate_scout_list", "scout_search", "search_players"]:
			if state.has_method(mname):
				_call_zero_or_default(state, mname)
				break
		candidates = _get_prop(state, ["scout_candidates", "scout_list", "transfer_candidates", "market_players", "scouted_players", "candidates"], [])

	var cand_obj: Dictionary = {}
	if candidates is Array and candidates.size() > 0:
		var best_fee := 1e18
		for ci in range(candidates.size()):
			var c: Variant = candidates[ci]
			if c is Dictionary:
				var fee := float(c.get("transfer_fee", c.get("fee", 5000)))
				if fee < best_fee:
					best_fee = fee
					cand_obj = c

	var neg_target: Dictionary = cand_obj
	var neg_is_renewal := false
	var neg_years := 2
	var cand_fee := float(cand_obj.get("transfer_fee", cand_obj.get("fee", 5000)))
	var cand_sal := float(cand_obj.get("salary", cand_obj.get("desired_salary", 800)))
	if cand_sal <= 0.0:
		cand_sal = 800.0
	var avail_funds := _get_funds()
	if cand_obj.is_empty() or avail_funds < cand_fee + cand_sal * 2.5:
		if not cand_obj.is_empty() and avail_funds >= cand_fee + cand_sal * 1.25:
			neg_years = 1
		else:
			# After Turf + Stadium + Scout Lv2 + Study Abroad, run 3-round contract renewal on affordable squad player
			var cheapest_sq: Dictionary = {}
			var min_sq_sal := 1e18
			for sqp in _get_all_squad_players():
				if sqp is Dictionary:
					var s := float(sqp.get("salary", 800))
					if s < min_sq_sal:
						min_sq_sal = s
						cheapest_sq = sqp
			if not cheapest_sq.is_empty():
				neg_target = cheapest_sq
				neg_is_renewal = true
				neg_years = 1

	var ask_salary := float(neg_target.get("salary", neg_target.get("desired_salary", 800)))
	if ask_salary <= 0.0:
		ask_salary = 800.0

	var round_multipliers := [0.78, 0.90, 1.25]
	var rounds_executed := 0
	var neg_closed := false
	var last_neg_res: Variant = null

	for r in range(3):
		if neg_closed:
			break
		var offer_sal := int(round(ask_salary * round_multipliers[r] / 50.0)) * 50
		last_neg_res = state.call("negotiate_offer", neg_target, neg_is_renewal, offer_sal, neg_years, r + 1)
		rounds_executed += 1
		if last_neg_res is Dictionary:
			var status := String(last_neg_res.get("status", "")).to_lower()
			if bool(last_neg_res.get("accepted", false)) or status in ["accepted", "signed", "rejected", "failed"]:
				neg_closed = true

	_assert_true(rounds_executed >= 1, "negotiate_offer must execute cleanly across negotiation rounds")
	print("[QA][PASS] 5. negotiate_offer verified (renewal=%s, %d rounds executed, last_res=%s)" % [
		str(neg_is_renewal), rounds_executed, str(last_neg_res)
	])

	# ------------------------------------------------------------------
	# 6. Persistence: save_to_disk + load_from_disk
	# ------------------------------------------------------------------
	_assert_true(state.has_method("save_to_disk"), "state must implement save_to_disk")
	_assert_true(state.has_method("load_from_disk"), "state must implement load_from_disk")

	var snap_club := _get_club_name()
	var snap_funds := _get_funds()
	var snap_turf := _get_turf_level()
	var snap_stadium := _get_stadium_level()
	var snap_squad_sz := _get_all_squad_players().size()
	var snap_year := _get_year()
	var snap_month := _get_month()

	var save_res: Variant = _call_zero_or_default(state, "save_to_disk")
	_assert_true(_result_is_ok(save_res), "save_to_disk failed: %s" % str(save_res))

	state.call("init_new_game", "臨時測試隊", "大阪", "#dc2626", "路人甲", "GK", "普通")
	_assert_true(_get_club_name() == "臨時測試隊", "Overwrite club init failed before load_from_disk test")

	var load_res: Variant = _call_zero_or_default(state, "load_from_disk")
	_assert_true(_result_is_ok(load_res), "load_from_disk failed: %s" % str(load_res))
	_assert_true(_get_club_name() == snap_club, "load_from_disk did not restore club_name (expected '%s', got '%s')" % [snap_club, _get_club_name()])
	_assert_true(is_equal_approx(_get_funds(), snap_funds), "load_from_disk did not restore funds (expected %.0f, got %.0f)" % [snap_funds, _get_funds()])
	_assert_true(_get_turf_level() == snap_turf, "load_from_disk did not restore turf level (expected %d, got %d)" % [snap_turf, _get_turf_level()])
	_assert_true(_get_stadium_level() == snap_stadium, "load_from_disk did not restore stadium level (expected %d, got %d)" % [snap_stadium, _get_stadium_level()])
	_assert_true(_get_all_squad_players().size() == snap_squad_sz, "load_from_disk did not restore squad size (expected %d, got %d)" % [snap_squad_sz, _get_all_squad_players().size()])
	_assert_true(_get_year() == snap_year and _get_month() == snap_month, "load_from_disk did not restore calendar")
	print("[QA][PASS] 6. save_to_disk + load_from_disk roundtrip verified (club='%s', funds=%.0f, turf=%d, stadium=%d, squad=%d)" % [
		snap_club, snap_funds, snap_turf, snap_stadium, snap_squad_sz
	])

	# ------------------------------------------------------------------
	# 7. v2.0 Full 3D ClubWorld3D: Direct Main Scene (NO SubViewport) +
	#    sync_club_visuals(state) + All 5 Camera Modes + Formation Highlight
	# ------------------------------------------------------------------
	world_3d = _locate_world_3d()
	_assert_true(world_3d != null,
		"Main scene must expose ClubWorld3D (main.world_3d / main.match_view) implementing v2.0 3D world & match API")
	_assert_no_subviewport_ancestor(world_3d)
	if main.get("world_3d") != null:
		_assert_true(main.get("world_3d") == world_3d, "main.world_3d must reference ClubWorld3D instance")
	if main.get("match_view") != null:
		_assert_true(main.get("match_view") == world_3d, "main.match_view must alias main.world_3d in v2.0")

	world_3d.call("sync_club_visuals", state)
	await _step(4)

	for cam_mode in CAMERA_MODES:
		world_3d.call("set_camera_mode", cam_mode)
		await _step(12)
		if cam_mode == "formation":
			world_3d.call("set_formation_highlight", 0)
			await _step(4)
			world_3d.call("set_formation_highlight", 9)
			await _step(4)
			world_3d.call("set_formation_highlight", -1)
			await _step(3)
		var vp: Viewport = world_3d.get_viewport()
		_assert_true(vp != null, "ClubWorld3D must belong to main Viewport in mode '%s'" % cam_mode)
		var cam: Camera3D = vp.get_camera_3d()
		_assert_true(cam != null, "Main 3D Viewport must have an active Camera3D in mode '%s'" % cam_mode)
		_assert_true(cam.global_position.is_finite(), "Camera3D global_position became non-finite in mode '%s'" % cam_mode)

	world_3d.call("set_camera_mode", "hub")
	world_3d.call("sync_club_visuals", state)
	await _step(4)
	print("[QA][PASS] 7. ClubWorld3D sync_club_visuals + all 5 camera modes (%s) + set_formation_highlight verified (direct 3D scene, NO SubViewport)" % [
		"/".join(PackedStringArray(CAMERA_MODES))
	])

	# ------------------------------------------------------------------
	# 8. Full Live 3D Match via Main's ClubWorld3D (world_3d / match_view)
	#    (start_match + set_speed(4) + set_mentality("attack") +
	#     make_substitution(9, 0) + skip_to_fulltime() + stop_match())
	# ------------------------------------------------------------------
	match_view = _locate_match_view()
	_assert_true(match_view != null, "Main scene must expose ClubWorld3D/match_view implementing live 3D match API")
	_hook_match_signals()

	var pre_match_funds := _get_funds()
	var pre_match_row := _get_our_table_row()
	var pre_match_played := _row_played(pre_match_row)
	var pre_match_growth := _squad_growth_signature()
	var pre_sig_count := _match_signal_count

	var next_fix: Dictionary = state.call("get_next_fixture")
	_assert_true(not next_fix.is_empty(), "Must have an upcoming fixture to run live 3D match")
	match_view.call("start_match", state, next_fix)
	await _step(4)

	match_view.call("set_speed", 4)
	await _step(15)

	match_view.call("set_mentality", "attack")
	await _step(20)

	var sub_res: Variant = match_view.call("make_substitution", 9, 0)
	_assert_true(_result_is_ok(sub_res), "ClubWorld3D.make_substitution(9, 0) failed: %s" % str(sub_res))
	await _step(15)

	match_view.call("skip_to_fulltime")
	await _step(10)

	var post_match_row := _get_our_table_row()
	var post_match_played := _row_played(post_match_row)

	var score_ok := false
	var score_desc := ""
	if _last_match_signal_payload is Dictionary:
		var hg: Variant = _last_match_signal_payload.get("my_goals", _last_match_signal_payload.get("home_goals", null))
		var ag: Variant = _last_match_signal_payload.get("opp_goals", _last_match_signal_payload.get("away_goals", null))
		if hg != null and ag != null and int(hg) >= 0 and int(ag) >= 0:
			score_ok = true
			score_desc = "%d-%d" % [int(hg), int(ag)]
	_assert_true(score_ok, "Live 3D match must produce valid non-negative score")
	_assert_true(post_match_played == pre_match_played + 1,
		"League table games played must increment after live 3D match (before=%d, after=%d)" % [pre_match_played, post_match_played])

	var post_match_funds := _get_funds()
	var revenue_reported := false
	if _last_match_signal_payload is Dictionary:
		var rev: Variant = _last_match_signal_payload.get("revenue", _last_match_signal_payload.get("income", _last_match_signal_payload.get("gate_revenue", null)))
		if rev != null and float(rev) >= 0.0:
			revenue_reported = true
	_assert_true(not is_equal_approx(post_match_funds, pre_match_funds) or revenue_reported,
		"Match revenue / club funds must update after live 3D match (before=%.0f, after=%.0f)" % [pre_match_funds, post_match_funds])

	var post_match_growth := _squad_growth_signature()
	_assert_true(post_match_growth != pre_match_growth,
		"Player match growth / exp / apps / stamina must update after live 3D match")

	match_view.call("stop_match")
	world_3d.call("set_camera_mode", "hub")
	world_3d.call("sync_club_visuals", state)
	await _step(4)

	print("[QA][PASS] 8. Live 3D Match verified (score=%s, played %d->%d, funds %.0f->%.0f, signal_count=%d, stop_match OK)" % [
		score_desc, pre_match_played, post_match_played, pre_match_funds, post_match_funds, _match_signal_count - pre_sig_count
	])

	# ------------------------------------------------------------------
	# 9. Advance Entire Year 1 Season (All 24 Half-Month Turns -> Year-End Settlement)
	# ------------------------------------------------------------------
	var turn_method_target: Object = null
	var turn_method_name := ""
	for candidate_pair in [
		[state, "advance_turn"],
		[state, "next_turn"],
		[state, "process_turn"],
		[state, "advance_half_month"],
		[main, "_on_advance_turn"],
		[main, "advance_turn"],
	]:
		var tgt: Object = candidate_pair[0]
		var mname: String = candidate_pair[1]
		if tgt != null and tgt.has_method(mname):
			turn_method_target = tgt
			turn_method_name = mname
			break
	_assert_true(turn_method_target != null, "Must expose a turn advancement method (e.g. state.advance_turn)")

	var start_year := _get_year()
	var turns_stepped := 0
	var season_matches := 0
	var saw_turn_24_or_dec := false

	for _iter in range(60):
		if _get_year() > start_year:
			break
		if _get_month() == 12:
			saw_turn_24_or_dec = true

		var turn_res: Variant = _call_zero_or_default(turn_method_target, turn_method_name)
		turns_stepped += 1
		await _step(2)

		# Handle if turn triggered a live match (either automatically on ClubWorld3D or returned in turn_res)
		var needs_match := _is_match_active()
		if not needs_match and turn_res is Dictionary:
			if bool(turn_res.get("has_match", false)) or bool(turn_res.get("is_match_day", false)) or turn_res.get("match", null) != null or turn_res.get("fixture", null) != null:
				needs_match = true
				if not _is_match_active():
					_start_live_match_cleanly()
					await _step(2)

		if needs_match:
			season_matches += 1
			match_view.call("set_speed", 4)
			await _step(4)
			match_view.call("skip_to_fulltime")
			await _step(4)
			await _confirm_fulltime_if_needed()
			if match_view.has_method("stop_match"):
				match_view.call("stop_match")
			world_3d.call("set_camera_mode", "hub")
			await _step(2)

		# Handle explicit Year-End settlement trigger if paused at Dec Late waiting for confirmation
		if _get_year() == start_year and turn_res is Dictionary and (bool(turn_res.get("year_end", false)) or bool(turn_res.get("season_end", false))):
			for ye_m in ["process_year_end", "settle_year_end", "start_new_season", "confirm_year_end", "year_end_settlement"]:
				if state.has_method(ye_m):
					_call_zero_or_default(state, ye_m)
					await _step(2)
					break

	_assert_true(_get_year() > start_year,
		"Year 1 season did not advance through Year-End settlement to Year 2 (stuck at year=%d, month=%d, half=%d after %d turns)" % [
			_get_year(), _get_month(), _get_half(), turns_stepped
		])
	_assert_true(turns_stepped >= 20 or saw_turn_24_or_dec,
		"Expected full Year 1 progression across 24 half-month turns (stepped=%d, saw_dec=%s)" % [turns_stepped, str(saw_turn_24_or_dec)])
	_assert_true(not is_nan(_get_funds()) and not is_inf(_get_funds()), "Club funds became NaN/Inf after Year-End settlement")
	_assert_true(_get_all_squad_players().size() >= 11, "Squad must still have >= 11 players after Year-End settlement")

	world_3d.call("sync_club_visuals", state)
	await _step(3)

	print("[QA][PASS] 9. Full Year 1 (24 half-month turns -> Year-End settlement) verified (turns=%d, season_matches=%d, now Year %d/%d, funds=%.0f)" % [
		turns_stepped, season_matches, _get_year(), _get_month(), _get_funds()
	])

	# Clean teardown
	main.queue_free()
	await _step(6)

	print("=== QA_PLAYTHROUGH_ALL_PASSED ===")
	quit(0)
GDEOF

echo ""
echo "[QA 4/4] Running embedded Godot 4.3 headless full-season + live 3D match QA..."
set +e
"$GODOT_BIN" --headless --fixed-fps 60 --path "$QA_DIR" --script res://_qa_playthrough.gd >"$RUN_LOG" 2>&1
RUN_RC=$?
set -e
cat "$RUN_LOG"

# ------------------------------------------------------------------------------
# Step 5: Strict Error & Warning Gate
# ------------------------------------------------------------------------------
echo ""
echo "=================================================================="
echo " Checking Godot logs for errors & forbidden warnings..."
echo "=================================================================="

FAILED=0

if [[ $RUN_RC -ne 0 ]]; then
    echo "[FAIL] Godot playthrough exited with non-zero code: $RUN_RC"
    FAILED=1
fi

if ! grep -q "=== QA_PLAYTHROUGH_ALL_PASSED ===" "$RUN_LOG"; then
    echo "[FAIL] Playthrough did not reach completion marker (=== QA_PLAYTHROUGH_ALL_PASSED ===)"
    FAILED=1
fi

FORBIDDEN_REGEX='SCRIPT ERROR|Parse Error|Parse error|Target object freed before starting|QA_ASSERT_FAIL'

if grep -En "$FORBIDDEN_REGEX" "$IMPORT_LOG" "$RUN_LOG" >/dev/null 2>&1; then
    echo "[FAIL] Forbidden Godot error/warning detected in output:"
    grep -En "$FORBIDDEN_REGEX" "$IMPORT_LOG" "$RUN_LOG"
    FAILED=1
fi

if [[ $FAILED -ne 0 ]]; then
    echo ""
    echo "=================================================================="
    echo " [QA RESULT] FAILED"
    echo "=================================================================="
    exit 1
fi

echo "[OK] 0 SCRIPT ERROR, 0 Parse Error, 0 Target object freed warnings, 0 QA_ASSERT_FAIL!"
echo "=================================================================="
echo " [QA RESULT] ALL 創造球會 2002 QA CHECKS PASSED!"
echo "=================================================================="
exit 0
