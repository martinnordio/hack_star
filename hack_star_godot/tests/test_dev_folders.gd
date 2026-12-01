extends GutTest
## The two folders that are English only and exempt from the no-hard-text test (spec 17 D19; S29):
## their files are listed here, so a screen that players see cannot hide in them.

const GAME_FOLDER: String = "res://game/dev"
const SCENES_FOLDER: String = "res://scenes/dev"
const GAME_FILES: Array[String] = ["music_request.gd", "music_tools.gd"]
const SCENE_FILES: Array[String] = [
	"dev_page.gd",
	"dev_page.tscn",
	"music_row.gd",
	"music_section.gd",
]
## The only files outside the two folders that name the page.
const MENTIONING: Array[String] = [
	"res://scenes/autoload/screens.gd",
	"res://scenes/settings.gd",
	"res://scenes/home.gd",
]


func _files(folder: String) -> Array[String]:
	var found: Array[String] = []
	if not DirAccess.dir_exists_absolute(folder):
		return found
	for file: String in DirAccess.get_files_at(folder):
		if not file.ends_with(".uid") and not file.ends_with(".import"):
			found.append(file)
	for sub: String in DirAccess.get_directories_at(folder):
		for file: String in _files(folder.path_join(sub)):
			found.append(sub.path_join(file))
	found.sort()
	return found


func _all_sources(folder: String, found: Array[String]) -> void:
	for sub: String in DirAccess.get_directories_at(folder):
		_all_sources(folder.path_join(sub), found)
	for file: String in DirAccess.get_files_at(folder):
		if file.ends_with(".gd") or file.ends_with(".tscn"):
			found.append(folder.path_join(file))


func test_the_game_folder_has_only_the_known_files() -> void:
	assert_eq(_files(GAME_FOLDER), GAME_FILES)


func test_the_scenes_folder_has_only_the_known_files() -> void:
	assert_eq(_files(SCENES_FOLDER), SCENE_FILES)


func test_no_strings_area_is_in_those_folders() -> void:
	for area: GDScript in Strings.AREAS:
		assert_false(area.resource_path.begins_with(GAME_FOLDER), area.resource_path)
		assert_false(area.resource_path.begins_with(SCENES_FOLDER), area.resource_path)


func test_only_the_known_files_mention_the_page() -> void:
	var sources: Array[String] = []
	_all_sources("res://game", sources)
	_all_sources("res://scenes", sources)
	for path: String in sources:
		if path.begins_with(GAME_FOLDER) or path.begins_with(SCENES_FOLDER):
			continue
		var text: String = FileAccess.get_file_as_string(path)
		var mentions: bool = (
			text.contains("scenes/dev/dev_page.tscn") or text.contains("Screens.DEV")
		)
		if mentions:
			assert_true(MENTIONING.has(path), "%s names the developer page" % path)
