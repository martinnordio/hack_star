extends RefCounted
## The accounts (spec 15 D2, area `accounts`): the name problems, the account panel's words. The
## OK and Cancel buttons are `common.ok` and `common.cancel`. The Svelte game's German, Spanish,
## Italian and Swiss German are reused where its English is the same.

const EN: Dictionary[String, String] = {
	"accounts.title": "Account",
	"accounts.add": "Add account",
	"accounts.rename": "Rename",
	"accounts.name": "Name",
	"accounts.change": "Account {name}, change account",
	"accounts.problem.empty": "Type a name",
	"accounts.problem.long": "A name has at most {max} characters",
	"accounts.problem.taken": "That name is already used",
	"accounts.problem.full": "You can have up to {max} accounts",
}

const DE: Dictionary[String, String] = {
	"accounts.title": "Konto",
	"accounts.add": "Konto hinzufügen",
	"accounts.rename": "Umbenennen",
	"accounts.name": "Name",
	"accounts.change": "Konto {name}, Konto wechseln",
	"accounts.problem.empty": "Gib einen Namen ein",
	"accounts.problem.long": "Ein Name hat höchstens {max} Zeichen",
	"accounts.problem.taken": "Diesen Namen gibt es schon",
	"accounts.problem.full": "Du kannst höchstens {max} Konten haben",
}

const GSW: Dictionary[String, String] = {
	"accounts.title": "Konto",
	"accounts.add": "Konto dezuetue",
	"accounts.rename": "Umtaufe",
	"accounts.name": "Name",
	"accounts.change": "Konto {name}, Konto wächsle",
	"accounts.problem.empty": "Gib en Name ii",
	"accounts.problem.long": "En Name het höchschtens {max} Zeiche",
	"accounts.problem.taken": "Dä Name gits scho",
	"accounts.problem.full": "Du chasch höchschtens {max} Konte ha",
}

const ES: Dictionary[String, String] = {
	"accounts.title": "Cuenta",
	"accounts.add": "Añadir cuenta",
	"accounts.rename": "Cambiar nombre",
	"accounts.name": "Nombre",
	"accounts.change": "Cuenta {name}, cambiar de cuenta",
	"accounts.problem.empty": "Escribe un nombre",
	"accounts.problem.long": "Un nombre tiene como máximo {max} caracteres",
	"accounts.problem.taken": "Ese nombre ya existe",
	"accounts.problem.full": "Puedes tener hasta {max} cuentas",
}

const IT: Dictionary[String, String] = {
	"accounts.title": "Account",
	"accounts.add": "Aggiungi account",
	"accounts.rename": "Rinomina",
	"accounts.name": "Nome",
	"accounts.change": "Account {name}, cambia account",
	"accounts.problem.empty": "Scrivi un nome",
	"accounts.problem.long": "Un nome ha al massimo {max} caratteri",
	"accounts.problem.taken": "Questo nome è già usato",
	"accounts.problem.full": "Puoi avere al massimo {max} account",
}
