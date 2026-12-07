class_name QrPassword
extends RefCounted
## The password of the QR page (spec 15 D20, S13). It keeps kids from printing the codes; it is
## public in the source, so it is no real security. Pure, so a test can call it without a scene.

const PASSWORD: String = "M6D2"


## Whether `text` is the password: exact, upper case only, nothing trimmed.
static func accepts(text: String) -> bool:
	return text == PASSWORD
