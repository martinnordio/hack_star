class_name SampleProgress
extends RefCounted
## The progress every game starts with until matches exist (the values of the Svelte game).

const CREDITS: int = 500
const SELECTED_FIGHTER: String = "blaze"
const TROPHIES: Dictionary[String, int] = {
	"blaze": 1240,
	"rocko": 420,
	"turbo": 85,
	"frosty": 0,
	"luna": 0,
	"pixel": 0,
	"coco": 0,
	"sparky": 0,
	"clank": 0,
	"kira": 0,
	"beatbolt": 0,
	"flarekid": 0,
	"echo": 0,
	"magmax": 0,
	"beatbolt2": 0,
	"marina": 0,
	"drako": 0,
	"spectra": 0,
	"mecha": 0,
	"zeus": 0,
}
const POWER_LEVELS: Dictionary[String, int] = {
	"blaze": 7,
	"rocko": 4,
	"turbo": 2,
	"frosty": 1,
	"luna": 1,
	"pixel": 1,
	"coco": 1,
	"sparky": 1,
	"clank": 1,
	"kira": 1,
	"beatbolt": 1,
	"flarekid": 1,
	"echo": 1,
	"magmax": 1,
	"beatbolt2": 1,
	"marina": 1,
	"drako": 1,
	"spectra": 1,
	"mecha": 1,
	"zeus": 1,
}
