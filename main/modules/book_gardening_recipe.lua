local RecipeUtil = require("utils/recipe2util")
local AddRecipe2 = AddRecipe2
local RemoveRecipeFromFilter = RemoveRecipeFromFilter
local SortAfter = RecipeUtil.SortAfter
GLOBAL.setfenv(1, GLOBAL)

AddRecipe2("book_gardening", { Ingredient("papyrus", 2), Ingredient("seeds", 5), Ingredient("poop", 5) }, TECH.SCIENCE_THREE, { builder_tag = "bookbuilder" }, { "CHARACTER" })
RemoveRecipeFromFilter("book_gardening", "MODS")
SortAfter("book_gardening", "book_birds")
