local AddRecipe2 = AddRecipe2
local RemoveRecipeFromFilter = RemoveRecipeFromFilter
local AddDeconstructRecipe = AddDeconstructRecipe
GLOBAL.setfenv(1, GLOBAL)

AddRecipe2("alterguardianhatshard", { Ingredient("moonglass", 160) }, TECH.LOST, { no_deconstruction = true }, { "REFINE" })
RemoveRecipeFromFilter("alterguardianhatshard", "MODS")
STRINGS.RECIPE_DESC.ALTERGUARDIANHATSHARD = STRINGS.CHARACTERS.GENERIC.DESCRIBE.ALTERGUARDIANHATSHARD

AddDeconstructRecipe("alterguardianhat", { Ingredient("alterguardianhatshard", 5), Ingredient("alterguardianhatshard_blueprint", 1) })
