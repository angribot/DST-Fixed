local AddRecipe2 = AddRecipe2
local RemoveRecipeFromFilter = RemoveRecipeFromFilter
GLOBAL.setfenv(1, GLOBAL)

AddRecipe2("propsign", { Ingredient("log", 2) }, TECH.MAGIC_THREE, { no_deconstruction = true }, { "TOOLS", "MAGIC" })
RemoveRecipeFromFilter("propsign", "MODS")
STRINGS.NAMES.PROPSIGN = "Prop Sign"
STRINGS.RECIPE_DESC.PROPSIGN = STRINGS.CHARACTERS.GENERIC.DESCRIBE.HOMESIGN.GENERIC
