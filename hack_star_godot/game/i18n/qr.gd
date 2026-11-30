extends RefCounted
## The QR page's texts after the password (spec 15 D2, area `qr`; Step 20): the title, the hint,
## **Save image** and what it answers. The password panel's texts (`qr.password…`) and the hack
## names and descriptions are in the area `hacks`; the codes themselves are never translated.

const EN: Dictionary[String, String] = {
	"qr.title": "QR codes",
	"qr.intro":
	(
		"Scan a code with the camera, or save its image. "
		+ "To use it on a phone, open this page at the Wi-Fi address, not localhost."
	),
	"qr.save": "Save image",
	"qr.saveFailed": "Could not save the image.",
	"qr.downloaded": "Image downloaded.",
	"qr.savedTo": "Saved to {path}",
}

const DE: Dictionary[String, String] = {
	"qr.title": "QR-Codes",
	"qr.intro":
	(
		"Scanne einen Code mit der Kamera oder speichere sein Bild. "
		+ "Um ihn auf einem Handy zu benutzen, öffne diese Seite mit der WLAN-Adresse, "
		+ "nicht mit localhost."
	),
	"qr.save": "Bild speichern",
	"qr.saveFailed": "Das Bild konnte nicht gespeichert werden.",
	"qr.downloaded": "Bild heruntergeladen.",
	"qr.savedTo": "Gespeichert unter {path}",
}

const GSW: Dictionary[String, String] = {
	"qr.title": "QR-Codes",
	"qr.intro":
	(
		"Scann en Code mit de Kamera oder speicher sis Bild. "
		+ "Zum en uf em Handy z bruuche, mach die Siite mit de WLAN-Adrässe uf, "
		+ "nöd mit localhost."
	),
	"qr.save": "Bild speichere",
	"qr.saveFailed": "S Bild hät nöd chöne gspeicheret werde.",
	"qr.downloaded": "Bild abeglade.",
	"qr.savedTo": "Gspeicheret under {path}",
}

const ES: Dictionary[String, String] = {
	"qr.title": "Códigos QR",
	"qr.intro":
	(
		"Escanea un código con la cámara o guarda su imagen. "
		+ "Para usarlo en un móvil, abre esta página con la dirección wifi, no con localhost."
	),
	"qr.save": "Guardar imagen",
	"qr.saveFailed": "No se pudo guardar la imagen.",
	"qr.downloaded": "Imagen descargada.",
	"qr.savedTo": "Guardado en {path}",
}

const IT: Dictionary[String, String] = {
	"qr.title": "Codici QR",
	"qr.intro":
	(
		"Scansiona un codice con la fotocamera o salva la sua immagine. "
		+ "Per usarlo su un telefono, apri questa pagina con l'indirizzo Wi-Fi, non con localhost."
	),
	"qr.save": "Salva immagine",
	"qr.saveFailed": "Impossibile salvare l'immagine.",
	"qr.downloaded": "Immagine scaricata.",
	"qr.savedTo": "Salvato in {path}",
}
