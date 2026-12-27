local SortAfter = require("utils/recipe2util").SortAfter

AddCharacterRecipe("book_gardening", { Ingredient("papyrus", 2), Ingredient("seeds", 5), Ingredient("poop", 5) }, GLOBAL.TECH.SCIENCE_THREE, { builder_tag = "bookbuilder" })
SortAfter("book_gardening", "book_birds")
