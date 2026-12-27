table.insert(PrefabFiles, "winter_light_builder")

local RecipeUtil = require("utils/recipe2util")
local SortBefore = RecipeUtil.SortBefore
local STRINGS = GLOBAL.STRINGS

require("prefabs/winter_ornaments")

STRINGS.NAMES.WINTER_LIGHT_BUILDER = STRINGS.NAMES.WINTER_ORNAMENTLIGHT
STRINGS.RECIPE_DESC.WINTER_LIGHT_BUILDER = STRINGS.CHARACTERS.GENERIC.DESCRIBE.WINTER_ORNAMENTLIGHT

local image = GLOBAL.GetRandomLightWinterOrnament() .. ".tex"
local atlas = GLOBAL.GetInventoryItemAtlas(image)
AddRecipe2("winter_light_builder", { Ingredient("fireflies", 3) }, GLOBAL.TECH.SCIENCE_TWO, { atlas = atlas, image = image }, { "LIGHT", "REFINE" })
RemoveRecipeFromFilter("winter_light_builder", "MODS")
SortBefore("winter_light_builder", "mushroom_light", "LIGHT")
