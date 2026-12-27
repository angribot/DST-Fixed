local namespace = modname .. ".localize_description"
local STRINGS = GLOBAL.STRINGS
local getmetatable = GLOBAL.getmetatable
local json = GLOBAL.json
local setfenv = GLOBAL.setfenv
local setmetatable = GLOBAL.setmetatable

local function Lookup(path)
	local value = STRINGS
	for key in path:gmatch("[^.]+") do
		if type(value) ~= "table" then
			return
		end
		value = value[GLOBAL.tonumber(key) or key]
	end
	if type(value) == "string" then
		return value
	end
end

local function NameKey(prefab)
	local key = string.upper(prefab)
	return STRINGS.NAMES[key] and "NAMES." .. key or nil
end

local function DisplayName(key, template)
	local name = Lookup(key)
	if name and template and template ~= "" then
		if template == "BLUEPRINT" then
			return name .. " " .. STRINGS.NAMES.BLUEPRINT
		end
		local fmt = STRINGS.NAMES[template]
		return fmt and GLOBAL.subfmt(fmt, { item = name, food = name }) or nil
	end
	return name
end

local function LegacyName(name)
	local payload = name and name:match("^/strcode ({.*})$")
	if not payload then
		return
	end
	local ok, data = GLOBAL.pcall(json.decode, payload)
	if not ok or type(data) ~= "table" then
		return
	end
	local content = data.content
	if type(content) == "table" then
		if type(content[1]) == "string" and content[2] == "$ " and content[3] == "NAMES.BLUEPRINT" then
			return content[1]:match("^NAMES%.[%w_]+$"), "BLUEPRINT"
		end
	else
		local template = type(content) == "string" and content:match("^NAMES%.([%w_]+)$")
		if not template then
			return
		end
		if data.strtype == "subfmt" and type(data.params) == "table" then
			local arg = data.params.item or data.params.food
			return type(arg) == "string" and arg:match("^/strcode (NAMES%.[%w_]+)$"), template
		end
		local generic = content .. "_SCRAPBOOK"
		return Lookup(generic) and generic or content
	end
end

local function RestoreName(prefab, data)
	if data and data.name and not data.name_author_netid then
		if data.fixed_name_key then
			data.name = Lookup(data.fixed_name_key) or data.name
			return data.fixed_name_key
		elseif prefab == "blueprint" or prefab == "sketch" or prefab == "tacklesketch" then
			local key, template = LegacyName(data.name)
			if key then
				data.name = DisplayName(key, template) or STRINGS.NAMES.UNKNOWN
			end
		end
	end
end

local function RestoreDrawing(data)
	local label = data.fixed_drawing
	if label == nil then
		if not data.imagename then
			return NameKey(data.drawable.image)
		end
		local key, template = LegacyName(data.imagename)
		if not key then
			return
		end
		label = { key = key, template = template }
		data.fixed_drawing = label
		data.imagename = nil
	end
	if label then
		data.imagename = DisplayName(label.key, label.template) or data.imagename or STRINGS.NAMES.UNKNOWN
		return label.key, label.template
	end
end

local function RecipeName(inst)
	if inst.prefab == "blueprint" then
		return NameKey(inst.recipetouse) or "NAMES.UNKNOWN", inst.is_rare and "BLUEPRINT_RARE" or "BLUEPRINT"
	elseif inst.prefab == "sketch" or inst.prefab == "tacklesketch" then
		return NameKey(inst:GetRecipeName()), string.upper(inst.prefab)
	elseif inst.recipe_name and inst.cooker_name then
		return NameKey(inst.recipe_name), "COOKINGRECIPECARD"
	end
end

local name_lists = {}
for key, list in pairs(STRINGS) do
	if key:match("NAMES$") and type(list) == "table" and #list > 0 then
		name_lists[list] = key .. "."
	end
end

local function NameList(list)
	if list then
		if name_lists[list] then
			return name_lists[list]
		end
		for _, prefix in ipairs({ "MOOSE", "MOOSEEGG", "MOOSENEST" }) do
			if list[1] == STRINGS.NAMES[prefix .. "1"] and list[2] == STRINGS.NAMES[prefix .. "2"] then
				return "NAMES." .. prefix
			end
		end
	end
end

local Named = require("components/named")
local PickNewName = Named.PickNewName

-- Vanilla components/named.lua:Named:PickNewName (765779): keep the selected index even if several names have the same translation
function Named:PickNewName()
	local list = self.possiblenames
	local prefix = NameList(list)
	if not prefix then
		return PickNewName(self)
	end
	local index = math.random(#list)
	self.fixed_name_key = prefix .. index
	self:SetName(list[index])
end

local NamedSave = Named.OnSave
function Named:OnSave()
	local data = NamedSave(self)
	if data then
		data.fixed_name_key = self.fixed_name_key
	end
	return data
end

local NamedLoad = Named.OnLoad
function Named:OnLoad(data)
	self.fixed_name_key = RestoreName(self.inst.prefab, data)
	return NamedLoad(self, data)
end

local function NameForReplica(inst, name, author)
	local named = inst.components.named
	if author ~= "" or name == "" or named.nameformat then
		named.fixed_name_key = nil
		return
	end
	if named.fixed_name_key and Lookup(named.fixed_name_key) == name then
		return named.fixed_name_key
	end
	named.fixed_name_key = nil
	local prefix = NameList(named.possiblenames)
	if prefix then
		for i, possible in ipairs(named.possiblenames) do
			if name == possible then
				named.fixed_name_key = prefix .. i
				return named.fixed_name_key
			end
		end
	end
	local key, template = RecipeName(inst)
	if key and DisplayName(key, template) == name then
		return key, template
	end
end

local function AddLabel(inst, field, event)
	return {
		key = GLOBAL.net_string(inst.GUID, field .. ".key", event),
		template = GLOBAL.net_string(inst.GUID, field .. ".template", event),
	}
end

local function SetLabel(label, key, template)
	label.key:set(key or "")
	label.template:set(template or "")
end

local function ReadLabel(label)
	return DisplayName(label.key:value(), label.template:value())
end

-- Vanilla components/named.lua:DoSetName (765779): generated names and loaded names both pass through the replica
local NamedReplica = require("components/named_replica")
local SetName = NamedReplica.SetName
function NamedReplica:SetName(name, author)
	if GLOBAL.TheWorld.ismastersim then
		SetLabel(self.fixed_label, NameForReplica(self.inst, name, author))
	end
	return SetName(self, name, author)
end

local function OnNameDirty(inst)
	local name = ReadLabel(inst.replica.named.fixed_label)
	if name then
		inst.name = name
	end
end

AddClassPostConstruct("components/named_replica", function(self, inst)
	self.fixed_label = AddLabel(inst, "fixed.name", "namedirty")
	if not GLOBAL.TheWorld.ismastersim then
		inst:ListenForEvent("namedirty", OnNameDirty)
	end
end)

local function DrawingName(src, image, name)
	if src.name_author_netid then
		return
	elseif src.drawnameoverride == STRINGS.NAMES.DECOR_PICTUREFRAME_DRAWING then
		return "NAMES.DECOR_PICTUREFRAME_DRAWING"
	elseif src:HasTag("spicedfood") then
		return NameKey(src.food_basename), src.components.edible.spice .. "_FOOD"
	elseif src.replica.named then
		local label = src.replica.named.fixed_label
		if ReadLabel(label) == name then
			return label.key:value(), label.template:value()
		end
	end
	local key = NameKey(src.nameoverride or src.prefab)
	if key and Lookup(key) == name then
		return key
	end
	local imagekey = NameKey(image)
	if imagekey and Lookup(imagekey) == name then
		return imagekey
	end
end

local function CopyDrawing(from, to)
	local label = from.fixed_drawing
	SetLabel(to.fixed_drawing, label.key:value(), label.template:value())
end

local function DrawingPostInit(inst)
	inst.fixed_drawing = AddLabel(inst, "fixed.drawing")
	local displaynamefn = inst.displaynamefn
	inst.displaynamefn = function(inst)
		local item = ReadLabel(inst.fixed_drawing)
		if item then
			local template = inst.prefab == "decor_pictureframe" and STRINGS.NAMES.DECOR_PICTUREFRAME_DRAWN or STRINGS.NAMES.MINISIGN_DRAWN
			return GLOBAL.subfmt(template, { item = item })
		end
		return displaynamefn(inst)
	end
	if not GLOBAL.TheWorld.ismastersim then
		return
	end

	local drawable = inst.components.drawable
	local ondrawn = drawable.ondrawnfn
	drawable:SetOnDrawnFn(function(inst, image, src, ...)
		ondrawn(inst, image, src, ...)
		if src then
			SetLabel(inst.fixed_drawing, DrawingName(src, image, inst._imagename:value()))
		elseif not image then
			SetLabel(inst.fixed_drawing)
		end
	end)

	local save, load = inst.OnSave, inst.OnLoad
	inst.OnSave = function(inst, data, ...)
		local refs = save(inst, data, ...)
		local label = inst.fixed_drawing
		if label.key:value() ~= "" then
			data.fixed_drawing = { key = label.key:value(), template = label.template:value() }
		elseif inst.components.drawable:GetImage() then
			data.fixed_drawing = false
			data.imagename = inst._imagename:value()
		end
		return refs
	end
	inst.OnLoad = function(inst, data, ...)
		if data and data.drawable then
			SetLabel(inst.fixed_drawing, RestoreDrawing(data))
		end
		return load(inst, data, ...)
	end

	if inst.prefab == "minisign" then
		-- Vanilla prefabs/minisign.lua:dig_up (765779): the sign drops minisign_drawn before copying the image
		inst:ListenForEvent("loot_prefab_spawned", function(inst, data)
			if data.loot.prefab == "minisign_drawn" then
				CopyDrawing(inst, data.loot)
			end
		end)
	elseif inst.prefab == "minisign_drawn" then
		-- Vanilla prefabs/minisign.lua:ondeploy (765779): spawns a sign synchronously and removes the drawn item
		local deployable = inst.components.deployable
		local ondeploy = deployable.ondeploy
		deployable.ondeploy = function(inst, ...)
			local function OnSpawn(_, sign)
				if sign.prefab == "minisign" then
					inst:RemoveEventCallback("entity_spawned", OnSpawn, GLOBAL.TheWorld)
					CopyDrawing(inst, sign)
				end
			end
			inst:ListenForEvent("entity_spawned", OnSpawn, GLOBAL.TheWorld)
			return ondeploy(inst, ...)
		end
	end
end

for _, prefab in ipairs({ "minisign", "minisign_drawn", "decor_pictureframe" }) do
	AddPrefabPostInit(prefab, DrawingPostInit)
end

local text_mt = {}
function text_mt.__concat(left, right)
	return setmetatable({ left, right }, text_mt)
end

local function Key(path)
	return setmetatable({ key = path }, text_mt)
end

local function Format(template, ...)
	return setmetatable({ fmt = template, args = { ... } }, text_mt)
end

local function Substitute(template, args)
	return setmetatable({ sub = template, args = args }, text_mt)
end

local function Render(text)
	if type(text) ~= "table" then
		return text
	elseif text.key then
		return Lookup(text.key)
	elseif text.choices then
		local message = Lookup(text.choices[1])
		for i = 2, #text.choices do
			if Lookup(text.choices[i]) ~= message then
				return
			end
		end
		return message
	elseif text.args then
		local template = Render(text.fmt or text.sub)
		if not template then
			return
		end
		local args = {}
		for key, value in pairs(text.args) do
			args[key] = Render(value)
			if args[key] == nil then
				return
			end
		end
		if text.fmt then
			return string.format(template, GLOBAL.unpack(args))
		end
		return GLOBAL.subfmt(template, args)
	end
	local left, right = Render(text[1]), Render(text[2])
	if left and right then
		return left .. right
	end
end

local function ReadMessage(payload)
	local data = json.decode(payload)
	local ok, message = GLOBAL.pcall(Render, data.text)
	return ok and message or data.fallback, data
end

-- Vanilla networking.lua:Networking_Talk (765779): calls Say without rebroadcasting, but discards noanim and force
AddClientModRPCHandler(namespace, "Speech", function(inst, payload)
	if inst and inst.components.talker and not GLOBAL.TheWorld.ismastersim then
		local message, data = ReadMessage(payload)
		inst.components.talker:Say(message, data.duration, data.noanim, data.force, true, nil, data.context)
	end
end)

local function ShowAnnouncement(payload)
	local message, data = ReadMessage(payload)
	GLOBAL.Networking_Announcement(message, data.colour, data.category)
end

AddClientModRPCHandler(namespace, "Announcement", function(payload)
	if not GLOBAL.TheWorld.ismastersim then
		ShowAnnouncement(payload)
	end
end)

local function AnnounceHere(payload)
	if not GLOBAL.TheNet:IsDedicated() then
		ShowAnnouncement(payload)
	end
	GLOBAL.SendModRPCToClient(GLOBAL.GetClientModRPC(namespace, "Announcement"), nil, payload)
end

AddShardModRPCHandler(namespace, "Announcement", function(shard, payload)
	if tostring(shard) ~= GLOBAL.TheShard:GetShardId() then
		AnnounceHere(payload)
	end
end)

if not GLOBAL.TheNet:GetIsServer() then
	return
end

-- Vanilla components/unwrappable.lua:Unwrappable:OnLoad (765779): previews, saves and unwrapping reuse the same item records
local Unwrappable = require("components/unwrappable")
local UnwrappableLoad = Unwrappable.OnLoad
function Unwrappable:OnLoad(data, ...)
	for _, item in ipairs(data.items or {}) do
		if item.data then
			RestoreName(item.prefab, item.data.named)
			if item.data.drawable then
				RestoreDrawing(item.data)
			end
		end
	end
	return UnwrappableLoad(self, data, ...)
end

local function Announce(text, message, colour, category)
	local payload = json.encode({ text = text, fallback = message, colour = colour, category = category })
	AnnounceHere(payload)
	GLOBAL.SendModRPCToShard(GLOBAL.GetShardModRPC(namespace, "Announcement"), nil, payload)
end

local function KeyTree(strings, prefix)
	local function field(_, key)
		local value = strings[key]
		if type(value) == "table" then
			return KeyTree(value, prefix .. key .. ".")
		elseif type(value) == "string" then
			return Key(prefix .. key)
		end
		return value
	end
	local tree = {}
	for i = 1, #strings do
		tree[i] = field(nil, i)
	end
	return setmetatable(tree, { __index = field, source = strings })
end

-- Vanilla stringutil.lua:getcharacterstring (765779): distinguishes single lines from tables of choices by type
local function TextType(value)
	return getmetatable(value) == text_mt and "string" or type(value)
end

-- Vanilla stringutil.lua:GetDescription_AddSpecialCases (765779): appends the selected lines with table.concat
local function Join(lines, separator)
	local text = lines[1]
	for i = 2, #lines do
		text = text .. separator .. lines[i]
	end
	return text
end

local speech = setmetatable({
	STRINGS = KeyTree(STRINGS, ""),
	type = TextType,
	table = setmetatable({ concat = Join }, { __index = table }),
}, { __index = GLOBAL })
setfenv(GLOBAL.loadfile("scripts/stringutil.lua"), speech)()
speech.GetSpecialCharacterString = GLOBAL.GetSpecialCharacterString
speech.subfmt = Substitute
speech.string = setmetatable({ format = Format }, { __index = string })

local function Speakable(inst, text, ...)
	if getmetatable(text) == text_mt then
		local message = Render(text)
		local talker = type(inst) == "table" and inst.components.talker
		if talker and message then
			local tick = GLOBAL.GetTick()
			if talker.fixed_tick ~= tick then
				talker.fixed_tick = tick
				talker.fixed_lines = {}
			end
			talker.fixed_lines[message] = text
		end
		return message, ...
	end
	local mt = type(text) == "table" and getmetatable(text)
	return mt and mt.source or text, ...
end

function GLOBAL.GetString(inst, ...)
	return Speakable(inst, speech.GetString(inst, ...))
end

function GLOBAL.GetDescription(inst, ...)
	return Speakable(inst, speech.GetDescription(inst, ...))
end

function GLOBAL.GetActionFailString(inst, ...)
	return Speakable(inst, speech.GetActionFailString(inst, ...))
end

local function Inspect(fn)
	setfenv(fn, speech)
	return function(inst, viewer, ...)
		return Speakable(viewer, fn(inst, viewer, ...))
	end
end

GLOBAL.GetPlayerDeathDescription = Inspect(GLOBAL.GetPlayerDeathDescription)

local function InspectPostInit(inst)
	local inspectable = inst.components.inspectable
	if inspectable then
		if inspectable.getspecialdescription then
			inspectable.getspecialdescription = Inspect(inspectable.getspecialdescription)
		elseif inspectable.descriptionfn then
			inspectable.descriptionfn = Inspect(inspectable.descriptionfn)
		end
	end
end

for _, prefab in ipairs({
	"singingshell_octave3",
	"singingshell_octave4",
	"singingshell_octave5",
	"singingshell_wintersfeastbug",
	"trophyscale_fish",
	"trophyscale_oversizedveggies",
	"yotc_carrat_race_finish",
	"cookingrecipecard",
	"farm_plant_randomseed",
	"mermwatchtower",
	"wortox_decoy",
	"wx78_backupbody",
	"archive_rune_statue",
	"atrium_overgrowth",
	"nightmaregrowth",
	"vault_rune",
}) do
	AddPrefabPostInit(prefab, InspectPostInit)
end

-- Vanilla prefabs/player_common.lua:TryCharStrings (765779): player inspections fall back to DESCRIBE.PLAYER before trying another character
local function DescribePlayer(character, target, modifier)
	local strings = speech.STRINGS.CHARACTERS[character]
	if strings then
		local function Line(topic)
			return topic and (TextType(topic) == "string" and topic or topic[modifier] or topic.GENERIC)
		end
		return Line(strings.DESCRIBE[target]) or Line(strings.DESCRIBE.PLAYER)
	end
end

local function PlayerDescription(inst, viewer)
	local target = string.upper(inst.prefab)
	local status = inst.components.inspectable:GetStatus(viewer) or "GENERIC"
	local template = DescribePlayer(string.upper(viewer.prefab), target, status) or DescribePlayer("GENERIC", target, status)
	return Speakable(viewer, Format(template, inst:GetDisplayName()))
end

-- Vanilla prefabs/player_common_extensions.lua:OnRespawnFromGhost (765779): rezsource may be an item name or the name of the player who helped
local function RememberReviver(inst, data)
	local source = data and data.source
	if source and not source:HasTag("reviver") and not source:HasTag("player") then
		inst.fixed_reviver = NameKey(source.nameoverride or source.prefab)
	elseif data and data.user then
		inst.fixed_reviver = false
	else
		inst.fixed_reviver = "NAMES.SHENANIGANS"
	end
end

AddPlayerPostInit(function(inst)
	if inst.components.inspectable then
		inst.components.inspectable.getspecialdescription = PlayerDescription
	end
	inst:ListenForEvent("respawnfromghost", RememberReviver)
	inst:ListenForEvent("respawnfromcorpse", RememberReviver)
end)

local function MatchTemplate(template, message)
	local value = Render(template)
	if not value then
		return
	end
	local first, last, arg = value:find("{([%w_]+)}")
	if not first then
		first, last = value:find("%s", 1, true)
	end
	if first and (first > 1 or last < #value) then
		local before, after = value:sub(1, first - 1), value:sub(last + 1)
		if #message >= #before + #after and message:sub(1, #before) == before and message:sub(#message - #after + 1) == after then
			local param = message:sub(first, #message - #after)
			return arg and Substitute(template, { [arg] = param }) or Format(template, param)
		end
	end
end

local lines, templates = {}, {}
local function IndexLines(strings, path)
	if type(strings) == "table" then
		for key, value in pairs(strings) do
			IndexLines(value, path .. "." .. key)
		end
	elseif type(strings) == "string" and strings ~= "" then
		lines[strings] = lines[strings] or {}
		table.insert(lines[strings], path)
		if strings:find("{weight}", 1, true) or strings:find("%s", 1, true) then
			templates[#templates + 1] = Key(path)
		end
	end
end

AddSimPostInit(function()
	local groups = {
		ANNOUNCE = true,
		CARNIVAL = true,
		COZY = true,
		EPITAPHS = true,
		HECKLERS = true,
		HERMITCRAB = true,
		MESSAGEBOTTLE = true,
		MONKEY = true,
		RABBIT = true,
		SONGS = true,
		STAGEACTOR = true,
		STORYTELLER = true,
		WAGSTAFF = true,
		YOTB = true,
	}
	for key, strings in pairs(STRINGS) do
		if groups[key:match("^[^_]+")] or key:find("_TALK", 1, true) or key == "TEMP_BETA_MSG" then
			IndexLines(strings, key)
		end
	end
end)

local function Dialogue(inst, paths)
	if #paths == 1 then
		return Key(paths[1])
	end
	local prefix = string.upper(inst.prefab) .. "_"
	local matches = {}
	for _, path in ipairs(paths) do
		if path:sub(1, #prefix) == prefix then
			table.insert(matches, path)
		end
	end
	return { choices = #matches > 0 and matches or paths }
end

-- Vanilla components/talker.lua:Talker:Say (765779): starts a thread for accepted scripts, which can contain several lines
local Talker = require("components/talker")
local Say = Talker.Say
function Talker:Say(script, time, noanim, force, ...)
	local previous = self.task
	local pending = self.fixed_lines
	local result = Say(self, script, time, noanim, force, ...)
	if self.task and self.task ~= previous then
		self.task.fixed_lines = pending
		self.task.fixed_noanim = noanim
		self.task.fixed_force = force
		self.fixed_tick = nil
	end
	return result
end

local function SpokenText(talker, message)
	local pending = talker.task and talker.task.fixed_lines or talker.fixed_lines
	if pending then
		if pending[message] then
			return pending[message]
		end
		for _, template in pairs(pending) do
			local formatted = MatchTemplate(template, message)
			if formatted then
				return formatted
			end
		end
	end
	if lines[message] then
		return Dialogue(talker.inst, lines[message])
	end
	for _, template in ipairs(templates) do
		local formatted = MatchTemplate(template, message)
		if formatted then
			return formatted
		end
	end
end

local NetworkProxy = GLOBAL.NetworkProxy

-- Vanilla components/talker.lua:sayfn (765779): only broadcasts accepted lines, after choosing their duration and before the local word filter
local NetTalker = NetworkProxy.Talker
function NetworkProxy:Talker(message, entity, duration, context, author)
	if not author and (not context or context == GLOBAL.TEXT_FILTER_CTX_GAME or context == GLOBAL.TEXT_FILTER_CTX_UNKNOWN) then
		local inst = GLOBAL.Ents[entity:GetGUID()]
		local talker = inst and inst.components.talker
		local text = talker and SpokenText(talker, message)
		if text then
			local task = talker.task
			local payload = json.encode({
				text = text,
				fallback = message,
				duration = duration,
				context = context,
				noanim = task and task.fixed_noanim,
				force = task and task.fixed_force,
			})
			GLOBAL.SendModRPCToClient(GLOBAL.GetClientModRPC(namespace, "Speech"), nil, inst, payload)
			return
		end
	end
	return NetTalker(self, message, entity, duration, context, author)
end

require("widgets/eventannouncer")
local Death = setfenv(GLOBAL.GetNewDeathAnnouncementString, speech)
local Resurrection = setfenv(GLOBAL.GetNewRezAnnouncementString, speech)

local function PrepareAnnouncement(inst, text)
	if getmetatable(text) ~= text_mt then
		return text
	end
	local message = Render(text)
	inst.fixed_announcement = { text = text, message = message }
	return message
end

function GLOBAL.GetNewDeathAnnouncementString(inst, ...)
	return PrepareAnnouncement(inst, Death(inst, ...))
end

function GLOBAL.GetNewRezAnnouncementString(inst, source)
	if not inst or not source then
		return ""
	end
	local key = inst.fixed_reviver
	inst.fixed_reviver = nil
	if key == nil and source == STRINGS.NAMES.CHARLIE then
		key = "NAMES.CHARLIE"
	end
	local reviver = key and (Lookup(key) == source and Key(key) or MatchTemplate(Key(key .. "_NAMED"), source))
	return PrepareAnnouncement(inst, Resurrection(inst, reviver or source))
end

local function PlayerAnnouncement(original, category)
	return function(self, message, entity, ...)
		local inst = GLOBAL.Ents[entity:GetGUID()]
		local pending = inst and inst.fixed_announcement
		if pending and pending.message == message then
			inst.fixed_announcement = nil
			return Announce(pending.text, message, inst.playercolour, category)
		end
		return original(self, message, entity, ...)
	end
end

NetworkProxy.AnnounceDeath = PlayerAnnouncement(NetworkProxy.AnnounceDeath, "death")
NetworkProxy.AnnounceResurrect = PlayerAnnouncement(NetworkProxy.AnnounceResurrect, "resurrect")

local announcements = {
	"EYEOFTERROR_CANCEL",
	"EYEOFTERROR_COMING",
	"TWINS_COMING",
	"EYEOFTERROR_TARGET",
	"TWINS_TARGET",
	"UI.HUD.RETROFITTING_ANNOUNCEMENT",
	"UI.HUD.RETROFITTING_ANNOUNCEMENT_NOW",
	"UI.HUD.REPORT_RESULT_ANNOUCEMENT",
}
local NetAnnounce = NetworkProxy.Announce
function NetworkProxy:Announce(message, ...)
	if GLOBAL.select("#", ...) == 0 then
		for _, path in ipairs(announcements) do
			local text = Lookup(path) == message and Key(path) or MatchTemplate(Key(path), message)
			if text then
				return Announce(text, message)
			end
		end
	end
	return NetAnnounce(self, message, ...)
end
