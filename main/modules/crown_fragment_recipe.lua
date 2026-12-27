AddRecipe2("alterguardianhatshard", { Ingredient("moonglass", 160) }, GLOBAL.TECH.LOST, { no_deconstruction = true }, { "REFINE" })
RemoveRecipeFromFilter("alterguardianhatshard", "MODS")
GLOBAL.STRINGS.RECIPE_DESC.ALTERGUARDIANHATSHARD = GLOBAL.STRINGS.CHARACTERS.GENERIC.DESCRIBE.ALTERGUARDIANHATSHARD

AddDeconstructRecipe("alterguardianhat", { Ingredient("alterguardianhatshard", 5), Ingredient("alterguardianhatshard_blueprint", 1) })
