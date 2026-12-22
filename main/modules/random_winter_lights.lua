table.insert(PrefabFiles, "winter_light_builder")

local RecipeUtil = require("utils/recipe2util")
local AddRecipe2 = AddRecipe2
local RemoveRecipeFromFilter = RemoveRecipeFromFilter
local SortBefore = RecipeUtil.SortBefore
GLOBAL.setfenv(1, GLOBAL)

require("prefabs/winter_ornaments")

STRINGS.NAMES.WINTER_LIGHT_BUILDER = STRINGS.NAMES.WINTER_ORNAMENTLIGHT
STRINGS.RECIPE_DESC.WINTER_LIGHT_BUILDER = STRINGS.CHARACTERS.GENERIC.DESCRIBE.WINTER_ORNAMENTLIGHT

local image = GetRandomLightWinterOrnament() .. ".tex"
local atlas = GetInventoryItemAtlas(image)
AddRecipe2("winter_light_builder", { Ingredient("fireflies", 3) }, TECH.SCIENCE_TWO, { atlas = atlas, image = image }, { "LIGHT", "REFINE" })
RemoveRecipeFromFilter("winter_light_builder", "MODS")
SortBefore("winter_light_builder", "mushroom_light", "LIGHT")
