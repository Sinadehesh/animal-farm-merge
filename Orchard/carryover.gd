extends RefCounted
## On the first start after the update, brings the player's farm over from the first
## Merge Keeper. That game kept its save in the app's WebView (localStorage at
## https://localhost); the Android plugin reads it. The old data is never deleted, so a
## start that can't read it simply tries again next time.

const Legacy = preload("res://legacy.gd")
const MARK = "user://carryover.json"
const KEYS = ["merge-farmstead-save-v1", "merge-farmstead-save-v1-backup", "merge-farmstead-sales-v1", "merge-farmstead-track"]
const WAIT_SECONDS = 12.0

signal _done(result)
var _finished = false
var _result = null
var outcome = "" # what happened, for analytics: imported, kept, none, retry, off

## True when this start should look for the first game's farm.
static func needed() -> bool:
    if FileAccess.file_exists(MARK): return false
    if Engine.has_singleton("MergeKeeper"): return true
    for arg in OS.get_cmdline_user_args():
        if arg.begins_with("--legacy-file="): return true
    return false

## save_path: the save campaign.gd will load.
func run(tree: SceneTree, save_path: String) -> void:
    if FileAccess.file_exists(MARK):
        outcome = "off"
        return
    var file = ""
    for arg in OS.get_cmdline_user_args():
        if arg.begins_with("--legacy-file="): file = arg.trim_prefix("--legacy-file=")
    var stored = {}
    if file:
        stored = JSON.parse_string(FileAccess.get_file_as_string(file))
    elif Engine.has_singleton("MergeKeeper"):
        stored = await read(tree, Engine.get_singleton("MergeKeeper"))
    else:
        outcome = "off"
        return
    if not stored is Dictionary:
        outcome = "retry"
        return
    if stored.is_empty():
        outcome = "none"
        mark({"result": "none"})
        return
    var db = JSON.parse_string(FileAccess.get_file_as_string("res://campaign.json"))
    var save = null
    for key in ["merge-farmstead-save-v1", "merge-farmstead-save-v1-backup"]:
        var live = JSON.parse_string(str(stored.get(key, ""))) if stored.get(key) is String else null
        if live is Dictionary:
            var sales = JSON.parse_string(str(stored.get("merge-farmstead-sales-v1", "{}")))
            var bias = int(Time.get_time_zone_from_system().get("bias", 0))
            save = Legacy.new(db).convert(live, sales if sales is Dictionary else {}, int(Time.get_unix_time_from_system()), bias)
            if stored.get("merge-farmstead-track") is String: save.track = stored["merge-farmstead-track"]
            break
    if save == null:
        outcome = "none"
        mark({"result": "unreadable"})
        return
    DirAccess.make_dir_recursive_absolute("user://legacy")
    for key in KEYS:
        if stored.get(key) is String:
            var f = FileAccess.open("user://legacy/" + key + ".json", FileAccess.WRITE)
            if f: f.store_string(stored[key])
    # A save in this game already (a first start that couldn't read the old farm, then play):
    # keep whichever has more jobs done.
    if FileAccess.file_exists(save_path):
        var mine = JSON.parse_string(FileAccess.get_file_as_string(save_path))
        if mine is Dictionary and mine.get("done") is Dictionary and mine.done.size() >= save.done.size():
            outcome = "kept"
            mark({"result": "kept", "jobs": save.done.size()})
            return
        DirAccess.copy_absolute(save_path, "user://carryover-replaced.json")
    var f = FileAccess.open(save_path + ".tmp", FileAccess.WRITE)
    if f == null:
        outcome = "retry"
        return
    f.store_string(JSON.stringify(save, "", false))
    f.flush()
    var ok = f.get_error() == OK
    f.close()
    if not ok or DirAccess.rename_absolute(save_path + ".tmp", save_path) != OK:
        outcome = "retry"
        return
    if FileAccess.file_exists(save_path + ".bak"): DirAccess.remove_absolute(save_path + ".bak")
    outcome = "imported"
    mark({"result": "imported", "jobs": save.done.size(), "level": save.level})

## Asks the plugin for the old localStorage. {} = there is no old farm; null = no answer.
func read(tree: SceneTree, plugin) -> Variant:
    plugin.connect("legacy_storage", func(json, error): _finish([json, error]), CONNECT_ONE_SHOT)
    tree.create_timer(WAIT_SECONDS).timeout.connect(func(): _finish(null))
    plugin.readLegacyStorage(",".join(KEYS))
    var got = _result if _finished else await _done
    if not got is Array or got[1] != "": return null
    var answer = JSON.parse_string(got[0])
    if not answer is Dictionary or not answer.get("origins") is Dictionary: return null
    var origins = answer.origins
    # The first game ran at https://localhost; very old builds may have used http.
    for origin in ["https://localhost", "http://localhost"]:
        var keys = origins.get(origin)
        if keys is Dictionary and keys.get(KEYS[0]) is String: return keys
    for origin in ["https://localhost", "http://localhost"]:
        var keys = origins.get(origin)
        if keys is Dictionary and keys.get(KEYS[1]) is String: return keys
    # The first game had saved something on this phone but no farm came back: ask again next start.
    if answer.get("had_storage") == true: return null
    return {}

func _finish(result):
    if _finished: return
    _finished = true
    _result = result
    _done.emit(result)

func mark(info: Dictionary):
    info.at = int(Time.get_unix_time_from_system())
    var f = FileAccess.open(MARK, FileAccess.WRITE)
    if f: f.store_string(JSON.stringify(info))
