local STRINGS = GLOBAL.STRINGS

AddRecipe2("propsign", { Ingredient("log", 2) }, GLOBAL.TECH.MAGIC_THREE, { no_deconstruction = true }, { "TOOLS", "MAGIC" })
RemoveRecipeFromFilter("propsign", "MODS")
STRINGS.NAMES.PROPSIGN = "Prop Sign"
STRINGS.RECIPE_DESC.PROPSIGN = STRINGS.CHARACTERS.GENERIC.DESCRIBE.HOMESIGN.GENERIC
