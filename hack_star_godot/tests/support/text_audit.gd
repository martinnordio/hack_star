class_name TextAudit
extends RefCounted
## Collects the texts a screen shows and finds the ones that are still English in another
## language (spec 15 Step 20, D4). A text is "untranslated" when it is an English text of the
## `Strings` table that the language has translated differently; the same word in both
## languages ("Info", "Hack") is fine, and so are names and numbers (they are not in the table).

static var _english_values: Dictionary = {}
static var _language_values: Dictionary = {}
static var _language: String = ""


## The visible texts of `root`: labels, buttons (text and tooltip), the placeholder of a text
## field and the texts of a confirmation dialog (always, even closed).
static func collect(root: Node) -> Array[String]:
	var found: Array[String] = []
	_walk(root, found)
	return found


## The texts of `root` that are English texts of the table which `language_id` translates
## differently.
static func untranslated(root: Node, language_id: String) -> Array[String]:
	_prepare(language_id)
	var offenders: Array[String] = []
	for text: String in collect(root):
		if _english_values.has(text) and not _language_values.has(text):
			offenders.append(text)
	return offenders


static func _prepare(language_id: String) -> void:
	if _language == language_id and not _english_values.is_empty():
		return
	_language = language_id
	_english_values = {}
	_language_values = {}
	for key: String in Strings.all_keys():
		_english_values[Strings.in_language("en", key)] = key
		_language_values[Strings.in_language(language_id, key)] = key


static func _walk(node: Node, found: Array[String]) -> void:
	if node is ConfirmationDialog:
		var dialog: ConfirmationDialog = node
		_add(found, dialog.title)
		_add(found, dialog.dialog_text)
		_add(found, dialog.get_ok_button().text)
		_add(found, dialog.get_cancel_button().text)
		return
	if node is Control:
		var control: Control = node
		if not control.visible:
			return
		_add(found, control.tooltip_text)
		if control is Label:
			_add(found, (control as Label).text)
		elif control is Button:
			_add(found, (control as Button).text)
		elif control is LineEdit:
			_add(found, (control as LineEdit).placeholder_text)
	for child: Node in node.get_children():
		_walk(child, found)


static func _add(found: Array[String], text: String) -> void:
	var clean: String = text.strip_edges()
	if not clean.is_empty():
		found.append(clean)
