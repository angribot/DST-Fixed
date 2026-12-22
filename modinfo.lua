local function zheng(zh, en)
	local LOC = {
		zh = zh,
		zht = zh,
	}
	return LOC[locale] or en
end

version = "2.32.12"
name = zheng("纯净辅助", "Too Strong Fixed")
author = zheng("鸭子乐园", "Ducklantis")

local new_modules = {
	VAULT_EXPRESS = true,
}

changelog = zheng(
	[[
- 移除已由官方修复的巨大洞穴蠕虫读档后崩溃修复
- 移除已由官方修复的假人卸下霜鳍帽崩溃修复

近期更新：
- 提升代码质量
- 修复假人卸下霜鳍帽时服务器崩溃
- 【显示包裹内容】不再显示藏有生物的礼物的内容
- 【显示包裹内容】礼物和捆绑物资最多显示 8 格内容
- 【显示包裹内容】红包里的金块合并为一格
- 【拆包裹进物品栏】修复拆冬季盛宴蜡烛的礼物后物品栏残留隐形物品
- 【异世界召唤魔法】支持国王魔杖
- 【圣殿直通车】修复传送缺少音效
- 移除已由官方修复的猎犬蝙蝠游荡崩溃修复
- 修复猎犬蝙蝠游荡时洞穴崩溃的问题
- 【检查文本跟随客户端语言】支持翅铃
- 【装备耐久合并】可以修复损坏的霜鳍帽
- 【装备耐久合并】耗尽的装备不再能拿来合并
- 【拆包裹进物品栏】拆开长袜后长袜留在原位
- 【显示包裹内容】支持长袜
- 【检查文本跟随客户端语言】修复小木牌名称显示异常
- 【检查文本跟随客户端语言】支持更多对话和公告
- 修复亮茄魔杖偶尔无法免除耐久消耗的问题
- 【强化启迪之冠】月亮碎片消耗计入全部攻击倍率
- 新模块【圣殿直通车】
]],
	[[
- Remove the Great Depths Worm loading crash fix now that the game fixes it
- Remove the Mannequin Frosted Fin Cap crash fix now that the game fixes it

Recent Changes:
- Improve code quality
- Fix the server crashing when a Mannequin takes off a Frosted Fin Cap
- Show Bundle no longer reveals the contents of gifts hiding a creature
- Show Bundle shows up to 8 items in Gifts and Bundled Supplies
- Show Bundle merges Gold Nuggets in Red Pouches into one slot
- Inventory Unwrap fixes hidden items left over from Winter's Feast Candle gifts
- Isekai Summon Magic supports the King's Staff
- Sanctum Express fixes missing teleport sounds
- Remove the Hound Batilisk wander crash fix now that the game fixes it
- Fix the caves crashing when a Hound Batilisk wanders
- Enhanced Localized Description supports the Wingding
- Combinable Equipment restores a broken Frosted Fin Cap
- Combinable Equipment no longer uses depleted equipment
- Inventory Unwrap leaves the Stocking in place
- Show Bundle supports the Stocking
- Enhanced Localized Description fixes incorrect names on Mini Signs
- Enhanced Localized Description supports more dialogue and announcements
- Fix the Brightshade Staff sometimes spending durability on free uses
- Enhanced Enlightened Crown counts every damage multiplier in Moon Shard use
- New module: Sanctum Express
]]
)
description = zheng("版本: ", "Version: ") .. version .. zheng("\n\n本次更新:\n", "\n\nChange:\n") .. changelog

api_version = 10
dst_compatible = true
all_clients_require_mod = true

icon_atlas = "modicon.xml"
icon = "modicon.tex"

priority = 17

folder_name = folder_name or "workshop-"
if not folder_name:find("workshop-") then
	name = name .. " - DEV"
end

local function AddTitle(title, hover)
	return {
		name = title,
		hover = hover,
		options = { { description = "", data = false } },
		default = false,
	}
end

local boolean = {
	{ description = zheng("启用", "Yes"), data = true },
	{ description = zheng("禁用", "No"), data = false },
}

configuration_options = {
	AddTitle(zheng("默认开启", "Default On")),
	{
		name = "BUNDLE",
		label = zheng("显示包裹内容", "Show Bundle"),
		hover = zheng("鼠标放在包裹上时显示里面的内容", "Show bundles and gifts' content on mouse hover."),
		options = boolean,
		default = true,
	},
	AddTitle(zheng("玩家相关", "The Player")),
	{
		name = "ATKSPEED",
		label = zheng("解除玩家攻速限制", "Enable Quick Attack"),
		hover = zheng("含吹箭和嚎弹炮", "Includes darts and the Howlitzer."),
		options = boolean,
		default = false,
	},
	{
		name = "SMARTUNWRAP",
		label = zheng("拆包裹进物品栏", "Inventory Unwrap"),
		hover = zheng("拆开包裹会进物品栏或箱子而不是掉落在地上"),
		options = boolean,
		default = false,
	},
	{
		name = "CHECKSKINOWNERSHIP",
		label = zheng("皮肤套用优化", "Extended Player Skins"),
		hover = zheng("玩家可以套用其他角色的皮肤", "Players can use other characters' skin"),
		options = boolean,
		default = false,
	},
	{
		name = "SITEMOTE",
		label = zheng("固定坐下表情", "Static Sit Emote"),
		hover = zheng("输入/sit时一定会坐下", "Static anim for /sit"),
		options = boolean,
		default = false,
	},
	{
		name = "SCRATCHEMOTE",
		label = zheng("挠头表情", "Scratch Emote"),
		options = boolean,
		default = false,
	},

	{
		name = "NOGHOSTHOUNDED",
		label = zheng("禁用灵魂来狗", "Disable Ghost Hounded"),
		hover = zheng("灵魂状态的玩家在猎犬袭击开始时不会被统计进去", "Ghost players won't be stat on hounds-attack start."),
		options = boolean,
		default = false,
	},
	{
		name = "LOCALIZEDESC",
		label = zheng("检查文本跟随客户端语言", "Enhanced Localized Description"),
		hover = zheng(
			"检查文本、动作失败提示和部分对话、公告、名称随客户端语言显示",
			"Localize inspections, action failures, and some dialogue, announcements, and names."
		),
		options = boolean,
		default = false,
	},
	{
		name = "WORTOXTIMETRAVEL",
		label = zheng("沃托克斯时间旅行", "Wortox the Time Traveler"),
		options = boolean,
		default = false,
	},
	{
		name = "EVERYONEMAGICHAT",
		label = zheng("人人皆是魔术师", "Magic Hat for Everyone"),
		hover = zheng("所有玩家都可以使用魔术帽", ""),
		options = boolean,
		default = false,
	},
	{
		name = "FTKMEMES",
		label = zheng("为了吾王经典台词", "FTK Memes"),
		hover = zheng("FTK 阴间笑话", "Replace some strings with FTK strings."),
		options = boolean,
		default = false,
	},

	AddTitle(zheng("装备相关", "The Equipment")),
	{
		name = "BLINK_MAP",
		label = zheng("橙杖地图传送", "Orange Staff Map Blink"),
		hover = zheng(
			"懒人魔杖和插入橙宝石的国王魔杖可以使用地图传送",
			"The Lazy Explorer and the King's Staff socketed with an Orange Gem can teleport via the map."
		),
		options = boolean,
		default = false,
	},
	{
		name = "EQUIPMENT",
		label = zheng("装备耐久合并", "Combinable Equipment"),
		hover = zheng("同类装备可以互相合并耐久", "Enable equipment combination."),
		options = boolean,
		default = false,
	},
	{
		name = "HIDELUNARCROWN",
		label = zheng("隐藏未激活启迪之冠", "Hide Inactive Enlightened Crown"),
		options = boolean,
		default = false,
	},
	{
		name = "LUNARCROWN",
		label = zheng("强化启迪之冠", "Enhanced Enlightened Crown"),
		hover = zheng(
			"启迪之冠可放入月亮碎片代替攻击时的精神消耗\n月灵被替换为另一种特效，且可以享受玩家的倍率（不会小于1倍率）和增益加成",
			"Moon Shard into Enlightened Crown"
		),
		options = boolean,
		default = false,
	},
	{
		name = "HOWLITZER",
		label = zheng("强化嚎弹炮", "Enhanced Howlitzer"),
		hover = zheng("嚎弹炮可以放入月亮碎片", "Moon Shard into Howlitzer"),
		options = boolean,
		default = false,
	},
	{
		name = "BOOKMOON",
		label = zheng("强化月之魔典", "Enhanced Lunar Grimoire"),
		hover = zheng("月之魔典在月圆的时候读会月黑", "Read Lunar Grimoire on full moon will change it to new moon"),
		options = boolean,
		default = false,
	},
	{
		name = "SANDSTONE",
		label = zheng("强化沙之石", "Enhanced Sand Stone"),
		hover = zheng("右键使用沙之石生成一次性临时沙塔", "Use Sand stone in inventory to generate a temp Lazy Deserter."),
		options = boolean,
		default = false,
	},
	{
		name = "NAMEABLE_WATCHES",
		label = zheng("表可以命名", "Nameable Backtrek Watch"),
		hover = zheng("旺达的溯源表和裂缝表可以用羽毛笔命名"),
		options = boolean,
		default = false,
	},
	{
		name = "SHORT_BACKTREK_WATCH_COOLDOWN",
		label = zheng("溯源表冷却缩短", "Short Backtrek Watch Cooldown"),
		hover = zheng("溯源表的冷却时间缩短至1分钟", "Reduce the Backtrek Watch cooldown to 1 minute"),
		options = boolean,
		default = false,
	},
	{
		name = "NODARTWASTE",
		label = zheng("吹箭不浪费", "No Blow Dart Waste"),
		hover = zheng("吹箭打在无效目标上面时会掉落而不是消失", "No blow dart waste when hitting a dead target"),
		options = boolean,
		default = false,
	},
	{
		name = "POCKETRESKIN",
		label = zheng("物品栏换皮肤", "Reskin From Inventory"),
		hover = zheng(
			"扫把可以对物品栏内的物品使用（手杖、国王魔杖和橙杖除外）",
			"Clean Sweeper can sweep inventory items (Cane, King's Staff, and Orange Staff excluded)"
		),
		options = boolean,
		default = false,
	},
	{
		name = "BEEQUEENHAT",
		label = zheng("禁用蜂王冠鞠躬", "No bowing for Bee Queen Crown"),
		hover = zheng("玩家不会对其他戴着蜂王冠的玩家鞠躬"),
		options = boolean,
		default = false,
	},
	{
		name = "MHATS",
		label = zheng("蘑菇帽可以发光", "Glowing Mushroom Hats"),
		options = boolean,
		default = false,
	},
	{
		name = "DOUBLE_VBOOMERANG_PROJECTILES",
		label = zheng("强化阴郁回旋镖", "Enhanced Gloomerang"),
		hover = zheng("阴郁回旋镖不再限制同时飞出的数量", "Remove the Gloomerang's active projectile limit."),
		options = boolean,
		default = false,
	},
	{
		name = "HORSESHOE_STACKS",
		label = zheng("幸运马蹄铁更大堆叠", "Horseshoe More Stacks"),
		hover = zheng("幸运马蹄铁的堆叠上限提高至40", "Increase the Horseshoe stack limit to 40."),
		options = boolean,
		default = false,
	},
	{
		name = "REPAIR_KIT_STACKS",
		label = zheng("修补套件更大堆叠", "Repair Kit More Stacks"),
		hover = zheng(
			"亮茄修补套件、虚空修补套件和自动修理机的堆叠上限提高至40",
			"Increase the Brightshade Repair Kit, Void Repair Kit, and Auto-Mat-O-Chanic stack limit to 40."
		),
		options = boolean,
		default = false,
	},
	AddTitle(zheng("建筑相关", "The Builder")),
	{
		name = "SHADOW_STORAGE",
		label = zheng("暗影空间扩容", "Expanded Shadow Storage"),
		hover = zheng("暗影空间扩容至20格", "Expand shadow storage to 20 slots."),
		options = boolean,
		default = false,
	},
	{
		name = "ICKER_PRESERVE",
		label = zheng("强化恶液储存箱", "Enhanced Icker Preserve"),
		hover = zheng("恶液储存箱可用弹性空间制造器升级", "Allow the Icker Preserve to be upgraded with an Elastispacer."),
		options = boolean,
		default = false,
	},
	{
		name = "FIREFLIES",
		label = zheng("萤火虫放进蘑菇灯", "Fireflies in lamps"),
		hover = zheng("萤火虫可以放进萤菇灯与炽菇灯实现永亮", "Enable fireflies into lamps"),
		options = boolean,
		default = false,
	},
	{
		name = "SISTURN",
		label = zheng("魔改姐妹骨灰盒", "Enhanced Sisturn"),
		hover = zheng("姐妹骨灰盒可以放骨片或哀悼荣耀", "Allows bone shards and Mourning glory into Sisturn."),
		options = boolean,
		default = false,
	},
	{
		name = "GLOMMER",
		label = zheng("可修复格罗姆雕像", "Glommer Statue Repairing"),
		hover = zheng("可以用大理石修复格罗姆雕像", "Enable Glommer Statue repairing with marbles."),
		options = boolean,
		default = false,
	},
	{
		name = "COOKPOT",
		label = zheng("红锅不便携", "No Dismantle Crockpots"),
		hover = zheng("厨师的红锅只能用锤子敲", "Disable Portable Crockpot's Dismantle(Hammers only)."),
		options = boolean,
		default = false,
	},
	{
		name = "LUREPLANT",
		label = zheng("食人花无间距", "Classic Lure Plants"),
		hover = zheng('恢复旧版食人花的放置距离为 "无限制放置"'),
		options = boolean,
		default = false,
	},
	{
		name = "ENDTABLE",
		label = zheng("漂浮的烧毁茶几", "Floating burnt End Table"),
		hover = zheng("移除茶几烧毁动画（参考旧版本龙蝇皮肤茶几）"),
		options = boolean,
		default = false,
	},
	{
		name = "FIREPITCHARCOAL",
		label = zheng("火堆不掉木炭", "No Firepit Charcoal"),
		options = boolean,
		default = false,
	},

	AddTitle(zheng("生物相关", "The Mob")),
	{
		name = "BIRD",
		label = zheng("鸟晚上不睡觉", "Birds no sleeping"),
		options = boolean,
		default = false,
	},
	{
		name = "BLOCKABLEPOOPING",
		label = zheng("橡胶塞堵住牛屁股", "Block Pooping With a Bung"),
		hover = zheng("橡胶塞可以堵住牛屁股使其不拉屎"),
		options = boolean,
		default = false,
	},
	{
		name = "TENTACLE",
		label = zheng("大触手无掉落物", "Tentacle Pillars no Looting"),
		hover = zheng("大触手不再掉落任何东西（减少垃圾产生）", "Removes Tentacle pillar's loottable"),
		options = boolean,
		default = false,
	},
	{
		name = "PARASITELOOT",
		label = zheng("附身生物只掉纯粹恐惧", "Inthralled Drop Only Pure Horror"),
		hover = zheng(
			"被虚空面具附身的生物死亡时只掉落纯粹恐惧，不再掉落面具和原有战利品；身上携带的物品照常掉落",
			"Creatures possessed by a Void Masque drop only Pure Horror on death, without masques or their regular loot. Carried items still drop."
		),
		options = boolean,
		default = false,
	},
	{
		name = "BEEQUEENGIFTWRAP",
		label = zheng("蜂后掉落彩纸蓝图", "Bee Queen Extra Drops"),
		hover = zheng("杀死蜂后掉落彩纸的蓝图", "Bee Queen drops Giftwrap Blueprint"),
		options = boolean,
		default = false,
	},
	{
		name = "FIXMINOTAURCHESTLOOTS",
		label = zheng("固定远古守卫者掉落", "Fix Guardian's Loot"),
		hover = zheng("远古守卫者箱子掉落物固定种类", "Fix chest loots from the Large Ornate Chest"),
		options = boolean,
		default = false,
	},
	{
		name = "WORMBOSSOFFSCREEN",
		label = zheng("巨大洞穴蠕虫延迟消失", "Delayed Great Depths Worm Despawn"),
		hover = zheng(
			"巨大洞穴蠕虫和枯萎洞穴巨虫远离所有玩家约5分钟后才会消失，原版为30秒",
			"Great Depths Worms and Blighted Great Depths Worms disappear after about 5 minutes away from all players instead of 30 seconds."
		),
		options = boolean,
		default = false,
	},
	AddTitle(zheng("世界相关", "The World")),
	{
		name = "CAVEMIGRATIONQUEUE",
		label = zheng("洞穴迁移排队", "Cave Migration Queue"),
		hover = zheng(
			"跨世界迁移排队，规避多人同时进出洞穴时无限加载的问题。请勿与 No More Cave Bug 同时启用。",
			"Queue shard migrations to avoid infinite loading when players enter or leave caves together. Do not enable alongside No More Cave Bug."
		),
		options = boolean,
		default = false,
	},
	{
		name = "SEED",
		label = zheng("普通种子腐烂后消失", "Seeds Disappear on Perished"),
		hover = zheng("【仅】普通种子在腐烂的时候消失而不是生成腐烂食物", "Normal seeds disappear on perished."),
		options = boolean,
		default = false,
	},
	{
		name = "FLOWER",
		label = zheng("保护恶魔花", "No Picking Evil Flowers"),
		hover = zheng("恶魔花不能摘只能用铲子铲起来", "Disable Evil Flowers picking(DIG instead)."),
		options = boolean,
		default = false,
	},
	{
		name = "NOOCEANTREESTRIKEDROP",
		label = zheng("巨树被劈无掉落", "No Ocean Tree Strike Drops"),
		hover = zheng("人工种植的巨树被雷劈后不会掉落草和树枝", "Ocean Tress won't drop cutgrass, twigs on thunder strike."),
		options = boolean,
		default = false,
	},
	{
		name = "SUMMONMAGIC",
		label = zheng("异世界召唤魔法", "Isekai Summon Magic"),
		hover = "https://www.bilibili.com/video/BV1bo4y1S736",
		options = boolean,
		default = false,
	},
	{
		name = "HONORMOUND",
		label = zheng("哀悼荣耀填坟", "Mourning Glory into Dug Grave"),
		hover = zheng("哀悼荣耀可以恢复被挖掉的坟"),
		options = boolean,
		default = false,
	},
	{
		name = "BAT",
		label = zheng("眼球塔增强", "Enhanced Eyeturrets"),
		hover = zheng("眼球塔主动攻击蝙蝠", "Eyeturrets target bats."),
		options = boolean,
		default = false,
	},
	{
		name = "GATHERMOONGLASS",
		label = zheng("月相盘在出生门掉落", "Gather Moon Dial's Glass"),
		hover = zheng("风暴事件结束时月相盘在出生门处掉落玻璃碎片", "Moon Shard dropped from Moon Dials will be teleported to Celestial Portal."),
		options = boolean,
		default = false,
	},
	{
		name = "HALLOWEEN",
		label = zheng("禁用万圣夜糖果生成", "No Halloween Candies"),
		hover = zheng(
			"万圣夜期间猪王、鱼人之王、落叶堆、科学怪猪、吸血兔和鱼人木乃伊不再产出糖果（减少垃圾产生）",
			"Pig King, King of the Merms, Leaf Piles, Frankenswine, Vamphares and Mermummies no longer produce Halloween candies."
		),
		options = boolean,
		default = false,
	},
	{
		name = "WINTERSFEASTLOOTS",
		label = zheng("减少冬季盛宴掉落", "Less Loots in Winter's Feast"),
		hover = zheng(
			"禁用冬季盛宴期间小玩意儿和零食的掉落，但不影响BOSS的挂饰（减少垃圾产生）",
			"Disable most loots in Winter's Feast, eipcs not included."
		),
		options = boolean,
		default = false,
	},
	{
		name = "TRAPFUMAROLEOFFSCREEN",
		label = zheng("煤炭离屏降频", "Offscreen Coals Throttling"),
		hover = zheng(
			"远离所有玩家时，撒开的煤炭每2.5秒检测一次目标，煤炭上的灼烧目标每2.5秒更新一次（原版分别为0.5秒和每帧），减轻堆满掉落物的煤炭农场造成的卡顿。生物和即将起火的可燃物仍每帧更新。",
			"While away from all players, scattered Coals look for targets every 2.5 seconds instead of 0.5, and targets burning on them update every 2.5 seconds instead of every frame, reducing lag from Coals farms piled with loot. Creatures and burnables about to catch fire still update every frame."
		),
		options = boolean,
		default = false,
	},
	{
		name = "VAULT_EXPRESS",
		label = zheng("圣殿直通车", "Sanctum Express"),
		hover = zheng(
			"装备路标导航仪时，可以消耗一个传送宝珠直接传送到圣殿最里面的房间",
			"With a Waymark Compass equipped, spend a Portation Orb to teleport straight to the Sanctum's innermost room."
		),
		options = boolean,
		default = false,
	},
	AddTitle(zheng("配方相关", "The Crafting")),
	{
		name = "RANDOMLIGHTS",
		label = zheng("随机彩灯合成", "Random Winter Lights"),
		hover = zheng("【照明栏解锁】新增彩灯配方, 合成时会随机给一种款式的彩灯", "Enable recipe for RANDOM winter lights"),
		options = boolean,
		default = false,
	},
	{
		name = "CROWNFRAGMENT",
		label = zheng("启迪之冠碎片", "Enlightened Crown Shard"),
		hover = zheng("【合成栏解锁】新增启迪之冠碎片的合成配方"),
		options = boolean,
		default = false,
	},
	{
		name = "PROPSIGN",
		label = zheng("拍人小木牌", "Prop Sign"),
		hover = zheng("【魔法栏解锁】新增拍人小木拍配方"),
		options = boolean,
		default = false,
	},
	{
		name = "CLASSICBOOKGARDENING",
		label = zheng("经典园艺学", "Classic Applied Horticulture"),
		hover = zheng("经典园艺学，但是新版配方", "Classic Applied Horticulture, butt new recipe"),
		options = boolean,
		default = false,
	},
	AddTitle(zheng("已弃用", "Deprecated")),
	{
		name = "CUSTOMFAILSTR",
		label = zheng("个性化动作失败台词", "Custom Action Fail String"),
		hover = zheng(
			'每个角色都会使用自己的动作失败台词而不是威尔逊的 "我做不到。"',
			'Characters use theis own actionfail strings instead of "I can\'t do that."'
		),
		options = boolean,
		default = false,
	},
	{
		name = "NOFORESTRESOURCEREGEN",
		label = zheng("禁用森林资源再生", "Disable Forest Resouces Regen"),
		hover = zheng("使草、树枝、浆果丛等不会再生"),
		options = boolean,
		default = false,
	},
	{
		name = "BETTERFOSSIL",
		label = zheng("修骨架必定成功", "Better Fossil Repairing"),
		options = boolean,
		default = false,
	},
}

local NEWSTR = zheng("（新）", " (New)")
for i = 1, #configuration_options do
	if configuration_options[i].name and new_modules[configuration_options[i].name] and configuration_options[i].label then
		configuration_options[i].label = configuration_options[i].label .. NEWSTR
	end
end
