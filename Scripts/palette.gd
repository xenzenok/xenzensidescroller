class_name Palette
extends RefCounted
## Shared colours for UI text and level accents.

const INK := Color("#120b14")
const CREAM := Color("#fff3d6")
const CREAM_DIM := Color("#b8a46a")
const GOLD := Color("#dca23a")
const GOLD_LIGHT := Color("#ffe070")
const GREY := Color("#8a8694")
const DIM := Color("#2a2233")

## Essence colours in rainbow order: Red, Orange, Yellow, Green, Blue, Indigo, Violet.
const ESSENCE_NAMES := ["Red", "Orange", "Yellow", "Green", "Blue", "Indigo", "Violet"]

const ESSENCE := [
	Color("#d93a2a"), Color("#ff8a2a"), Color("#ffd848"), Color("#7ade4a"),
	Color("#3aa0f0"), Color("#6a5ae0"), Color("#d07aff"),
]


static func essence(index: int) -> Color:
	return ESSENCE[clampi(index, 0, ESSENCE.size() - 1)]
