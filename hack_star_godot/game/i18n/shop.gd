extends RefCounted
## The Shop's texts (spec 15 D2, area `shop`; Step 21). The names of the fighters and skins are
## never translated; "NEW SKIN!" is `common.newSkin`, the prices are `common.price` and
## `common.free`. The Svelte game's words are reused where they exist.

const EN: Dictionary[String, String] = {
	"shop.title": "Shop",
	"shop.skinOfTheDay": "SKIN OF THE DAY",
	"shop.discount": "{percent}% off · was {price}",
	"shop.owned": "Owned",
	"shop.wearIt": "Wear it",
	"shop.later": "Later",
}

const DE: Dictionary[String, String] = {
	"shop.title": "Shop",
	"shop.skinOfTheDay": "SKIN DES TAGES",
	"shop.discount": "{percent} % billiger · vorher {price}",
	"shop.owned": "Gekauft",
	"shop.wearIt": "Anziehen",
	"shop.later": "Später",
}

const GSW: Dictionary[String, String] = {
	"shop.title": "Shop",
	"shop.skinOfTheDay": "SKIN VOM TAG",
	"shop.discount": "{percent} % billiger · vorhär {price}",
	"shop.owned": "Gchauft",
	"shop.wearIt": "Aalegge",
	"shop.later": "Spöter",
}

const ES: Dictionary[String, String] = {
	"shop.title": "Tienda",
	"shop.skinOfTheDay": "SKIN DEL DÍA",
	"shop.discount": "{percent} % menos · antes {price}",
	"shop.owned": "Comprada",
	"shop.wearIt": "Póntela",
	"shop.later": "Luego",
}

const IT: Dictionary[String, String] = {
	"shop.title": "Negozio",
	"shop.skinOfTheDay": "SKIN DEL GIORNO",
	"shop.discount": "sconto {percent}% · prima {price}",
	"shop.owned": "Già tua",
	"shop.wearIt": "Indossala",
	"shop.later": "Dopo",
}
