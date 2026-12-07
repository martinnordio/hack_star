class_name DeveloperMode
extends RefCounted
## The developer code (spec 17 D17, S24): the same code as the QR page, kept in one place
## (`QrPassword`). Pure, so a test can call it without a scene.


## Whether `text` is the developer code: exact, upper case only, nothing trimmed.
static func accepts(text: String) -> bool:
	return QrPassword.accepts(text)
