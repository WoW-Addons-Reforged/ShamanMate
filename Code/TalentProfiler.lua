local _, ns = ...
local ShamanMate = ns.addon
local Compat = ns.Compat
local UIStyle = ns.UIStyle
local L = LibStub("AceLocale-3.0"):GetLocale("ShamanMate", true)

local TalentProfiler = {}
ns.TalentProfiler = TalentProfiler

-- Curated multi-flavor Shaman talent builds (Classic/Forever/TBC/Wrath + Retail Midnight/TWW)
TalentProfiler.BUILDS = {
	-- WoW Forever (16001) builds (aligned with current Forever meta & leveling guides)
	forever_enh_leveling = {
		era = "FOREVER",
		spec = "ENHANCEMENT",
		shortLabel = "Enh Level",
		title = "Forever — Enhancement Leveling (17/34/0)",
		split = "17 / 34 / 0",
		role = "Leveling / Solo Questing",
		stats = "Weapon DPS > Strength / AP > Intellect (Mental Dexterity) > Crit",
		keyTalents = "Stormstrike (Lvl 25), Improved Stormstrike, Improved Ghost Wolf (2/2), Flurry (5/5), Mental Dexterity, Elemental Weapons (3/3), Convection, Concussion, Elemental Focus",
		guideSteps = {
			"|cffffd1001. Enhancement (34 pts — Leveling Priority):|r",
			"• 5/5 Ancestral Knowledge (or Shield Spec)",
			"• 2/2 Improved Ghost Wolf (huge travel speed boost)",
			"• 5/5 Thundering Strikes (+5% Melee Crit)",
			"• 3/3 Elemental Weapons (stronger Windfury/Flametongue)",
			"• 5/5 Flurry (+30% Attack Speed on Crit)",
			"• 1/1 Stormstrike (core ability from Lvl 25 in Forever)",
			"• Improved Stormstrike & Mental Dexterity (Int -> AP)",
			"• 1/1 Parry + Toughness / Anticipation as needed",
			"",
			"|cffffd1002. Elemental (17 pts — Mid/Late Leveling):|r",
			"• 5/5 Convection (-10% Shock/Lightning mana cost)",
			"• 5/5 Concussion (+5% Shock & Lightning damage)",
			"• 1/1 Elemental Focus (Clearcasting on Spell Crit)",
			"• 3/3 Elemental Devastation (+9% Melee Crit after Spell Crit)",
			"• 3/3 Call of Flame / Reverberation",
		},
		set = "Solo",
		talents = {
			-- Enhancement (34)
			[17485] = 5, -- Ancestral Knowledge
			[16262] = 2, -- Improved Ghost Wolf
			[16302] = 5, -- Thundering Strikes
			[16255] = 2, -- Enhancing Totems
			[16269] = 1, -- Two-Handed Axes and Maces
			[16254] = 5, -- Anticipation
			[16256] = 5, -- Flurry
			[16266] = 3, -- Elemental Weapons
			[16268] = 1, -- Parry
			[17364] = 1, -- Stormstrike
			[51525] = 2, -- Improved Stormstrike
			[51883] = 2, -- Mental Dexterity
			-- Elemental (17)
			[16039] = 5, -- Convection
			[16035] = 5, -- Concussion
			[16164] = 1, -- Elemental Focus
			[30160] = 3, -- Elemental Devastation
			[16037] = 3, -- Call of Flame
		},
		totems = { [1] = 3599, [2] = 8075, [3] = 5394, [4] = 8512 },
		imbueMH = 8232,
		imbueOH = 8024,
		shield = 24398,
		twist = true,
		maelstrom = true,
	},
	forever_enh = {
		era = "FOREVER",
		spec = "ENHANCEMENT",
		shortLabel = "Enh Raid",
		title = "Forever — Enhancement Raid / Dungeon (0/34/17)",
		split = "0 / 34 / 17",
		role = "Melee DPS / Utility",
		stats = "Hit > Strength / AP > Crit > Intellect (Mental Dexterity)",
		keyTalents = "Stormstrike, Improved Stormstrike, Flurry (5/5), Mental Dexterity, Elemental Weapons (3/3), Thundering Strikes (5/5), Totemic Focus (5/5), Tidal Focus (5/5)",
		guideSteps = {
			"|cffffd1001. Enhancement (34 pts):|r",
			"• 5/5 Ancestral Knowledge",
			"• 5/5 Thundering Strikes (+5% Crit)",
			"• 3/3 Elemental Weapons & 2/2 Imp. Weapon Totems",
			"• 5/5 Flurry (+30% Attack Speed)",
			"• 1/1 Stormstrike + Improved Stormstrike",
			"• Mental Dexterity + Dual Wield / Weapon Mastery",
			"",
			"|cffffd1002. Restoration (17 pts — Group Utility):|r",
			"• 5/5 Tidal Focus (-5% Healing mana)",
			"• 5/5 Totemic Focus (-25% Totem mana cost)",
			"• 3/3 Nature's Guidance (+3% Hit!)",
			"• 4/5 Restorative Totems",
		},
		set = "Raid",
		talents = {
			-- Enhancement (34)
			[17485] = 5, -- Ancestral Knowledge
			[16302] = 5, -- Thundering Strikes
			[16255] = 2, -- Enhancing Totems
			[16254] = 5, -- Anticipation
			[16256] = 5, -- Flurry
			[16266] = 3, -- Elemental Weapons
			[29192] = 2, -- Improved Weapon Totems
			[16268] = 1, -- Parry
			[17364] = 1, -- Stormstrike
			[51525] = 2, -- Improved Stormstrike
			[51883] = 3, -- Mental Dexterity
			-- Restoration (17)
			[16179] = 5, -- Tidal Focus
			[16173] = 5, -- Totemic Focus
			[16180] = 3, -- Nature's Guidance
			[16205] = 4, -- Restorative Totems
		},
		totems = { [1] = 3599, [2] = 8075, [3] = 5675, [4] = 8512 },
		imbueMH = 8232,
		imbueOH = 8024,
		shield = 324,
		twist = true,
		maelstrom = true,
	},
	forever_ele = {
		era = "FOREVER",
		spec = "ELEMENTAL",
		shortLabel = "Elemental",
		title = "Forever — Elemental DPS (33/7/11)",
		split = "33 / 7 / 11",
		role = "Ranged Caster DPS",
		stats = "Spell Hit > Spell Crit > Spell Power > Intellect > Spirit",
		keyTalents = "Elemental Mastery, Elemental Fury, Call of Thunder (5/5), Lightning Mastery (5/5), Elemental Focus, Ancestral Knowledge, Tidal Focus (5/5), Totemic Focus (5/5)",
		guideSteps = {
			"|cffffd1001. Elemental (33 pts):|r",
			"• 5/5 Convection & 5/5 Concussion",
			"• 3/3 Call of Flame & 1/1 Elemental Focus",
			"• 5/5 Call of Thunder (+6% Lightning Crit)",
			"• 1/1 Elemental Fury (+100% Crit Damage bonus)",
			"• 5/5 Lightning Mastery (-1s cast time)",
			"• 1/1 Elemental Mastery (guaranteed Crit + free cast)",
			"",
			"|cffffd1002. Restoration (11 pts) & Enhancement (7 pts):|r",
			"• Resto: 5/5 Tidal Focus, 5/5 Totemic Focus, 1/3 Nature's Guidance",
			"• Enh: 5/5 Ancestral Knowledge, 2/2 Imp. Ghost Wolf",
		},
		set = "Raid",
		talents = {
			-- Elemental (33)
			[16039] = 5, -- Convection
			[16035] = 5, -- Concussion
			[16037] = 3, -- Call of Flame
			[16164] = 1, -- Elemental Focus
			[16040] = 5, -- Reverberation
			[16041] = 5, -- Call of Thunder
			[28996] = 2, -- Storm Reach
			[16089] = 1, -- Elemental Fury
			[16578] = 5, -- Lightning Mastery
			[16166] = 1, -- Elemental Mastery
			-- Enhancement (7)
			[17485] = 5, -- Ancestral Knowledge
			[16262] = 2, -- Improved Ghost Wolf
			-- Restoration (11)
			[16179] = 5, -- Tidal Focus
			[16173] = 5, -- Totemic Focus
			[16180] = 1, -- Nature's Guidance
		},
		totems = { [1] = 3599, [2] = 8075, [3] = 5675, [4] = 8512 },
		imbueMH = 8024,
		imbueOH = 8024,
		shield = 24398,
		twist = false,
		maelstrom = false,
	},
	forever_resto = {
		era = "FOREVER",
		spec = "RESTORATION",
		shortLabel = "Resto",
		title = "Forever — Restoration Healer (0/5/46)",
		split = "0 / 5 / 46",
		role = "Dungeon & Raid Healer",
		stats = "Healing Power > MP5 > Intellect > Spell Crit",
		keyTalents = "Mana Tide Totem, Purification (5/5), Nature's Swiftness, Ancestral Healing, Restorative Totems (5/5), Totemic Mastery, Ancestral Knowledge (5/5)",
		guideSteps = {
			"|cffffd1001. Restoration (46 pts):|r",
			"• 5/5 Improved Healing Wave & 5/5 Tidal Focus",
			"• 5/5 Totemic Focus & 3/3 Ancestral Healing",
			"• 5/5 Restorative Totems & 1/1 Totemic Mastery",
			"• 5/5 Tidal Mastery (+5% Healing Crit)",
			"• 1/1 Nature's Swiftness (instant Emergency Heal)",
			"• 5/5 Purification (+10% Healing)",
			"• 1/1 Mana Tide Totem (party Mana CD)",
			"",
			"|cffffd1002. Enhancement (5 pts):|r",
			"• 5/5 Ancestral Knowledge (+5% Max Mana)",
		},
		set = "Raid",
		talents = {
			-- Restoration (46)
			[16182] = 5, -- Improved Healing Wave
			[16179] = 5, -- Tidal Focus
			[16184] = 2, -- Improved Reincarnation
			[16176] = 3, -- Ancestral Healing
			[16173] = 5, -- Totemic Focus
			[16181] = 5, -- Healing Focus
			[16189] = 1, -- Totemic Mastery
			[16187] = 3, -- Healing Grace
			[16205] = 5, -- Restorative Totems
			[16194] = 5, -- Tidal Mastery
			[16188] = 1, -- Nature's Swiftness
			[16178] = 5, -- Purification
			[16190] = 1, -- Mana Tide Totem
			-- Enhancement (5)
			[17485] = 5, -- Ancestral Knowledge
		},
		totems = { [1] = 8227, [2] = 8071, [3] = 16190, [4] = 25908 },
		imbueMH = 8024,
		imbueOH = 8024,
		shield = 24398,
		twist = false,
		maelstrom = false,
	},

	-- Classic / Forever / TBC / Wrath builds
	classic_ele_31_0_20 = {
		era = "CLASSIC",
		spec = "ELEMENTAL",
		title = "Elemental 31/0/20 (PvE & PvP Burst)",
		split = "31 / 0 / 20",
		role = "Ranged DPS",
		stats = "Spell Hit > Spell Crit > Spell Power > Intellect",
		keyTalents = "Elemental Mastery, Elemental Fury (1/1), Call of Thunder (5/5), Lightning Mastery (5/5), Nature's Guidance (3/3), Tidal Focus (5/5), Totemic Focus (5/5)",
		set = "Raid",
		totems = { [1] = 3599, [2] = 8075, [3] = 5675, [4] = 3738 },
		imbueMH = 8024,
		imbueOH = 8024,
		shield = 324,
		twist = false,
		maelstrom = false,
	},
	classic_enh_0_31_20 = {
		era = "CLASSIC",
		spec = "ENHANCEMENT",
		title = "Enhancement 0/31/20 (Leveling & Windfury Melee)",
		split = "0 / 31 / 20",
		role = "Melee DPS / Leveling",
		stats = "Hit > Strength / AP > Crit > Agility",
		keyTalents = "Stormstrike (1/1), Flurry (5/5), Elemental Weapons (3/3), Improved Ghost Wolf (2/2), Thundering Strikes (5/5), Parry (1/1), Totemic Focus (5/5), Tidal Focus (5/5)",
		set = "Solo",
		totems = { [1] = 3599, [2] = 8075, [3] = 5675, [4] = 8512 },
		imbueMH = 8232,
		imbueOH = 8024,
		shield = 324,
		twist = true,
		maelstrom = true,
	},
	classic_enh_0_30_21 = {
		era = "CLASSIC",
		spec = "ENHANCEMENT",
		title = "Enhancement 0/30/21 (Hybrid Nature's Swiftness)",
		split = "0 / 30 / 21",
		role = "Melee / Dungeon Hybrid",
		stats = "Hit > Strength / AP > Crit > Intellect",
		keyTalents = "Flurry (5/5), Elemental Weapons (3/3), Improved Weapon Totems (2/2), Nature's Swiftness (1/1), Restorative Totems (5/5), Totemic Focus (5/5)",
		set = "Dungeon",
		totems = { [1] = 8190, [2] = 8075, [3] = 5675, [4] = 8512 },
		imbueMH = 8232,
		imbueOH = 8024,
		shield = 324,
		twist = true,
		maelstrom = true,
	},
	classic_resto_0_5_46 = {
		era = "CLASSIC",
		spec = "RESTORATION",
		title = "Restoration 0/5/46 (Deep Raid Healer)",
		split = "0 / 5 / 46",
		role = "Raid Healer",
		stats = "Healing Power > MP5 > Intellect > Spell Crit",
		keyTalents = "Mana Tide Totem (1/1), Purification (5/5), Nature's Swiftness (1/1), Ancestral Healing (3/3), Restorative Totems (5/5), Totemic Mastery (1/1), Ancestral Knowledge (5/5)",
		set = "Raid",
		totems = { [1] = 8227, [2] = 8071, [3] = 16190, [4] = 25908 },
		imbueMH = 51730,
		imbueOH = 8024,
		shield = 24398,
		twist = false,
		maelstrom = false,
	},
	classic_resto_30_0_21 = {
		era = "CLASSIC",
		spec = "RESTORATION",
		title = "Ele/Resto 30/0/21 (PvP & Dungeon Flex)",
		split = "30 / 0 / 21",
		role = "Healer / Burst Hybrid",
		stats = "Spell Power > Intellect > Crit > Stamina",
		keyTalents = "Elemental Fury (1/1), Call of Thunder (5/5), Lightning Mastery (5/5), Nature's Swiftness (1/1), Tidal Focus (5/5), Improved Healing Wave (5/5)",
		set = "PvP",
		totems = { [1] = 3599, [2] = 8143, [3] = 5394, [4] = 8177 },
		imbueMH = 8024,
		imbueOH = 8024,
		shield = 24398,
		twist = false,
		maelstrom = false,
	},

	-- Retail Midnight (12.x) / The War Within builds
	retail_ele_stormbringer = {
		era = "RETAIL",
		spec = "ELEMENTAL",
		title = "Elemental — Stormbringer (Mythic+ & Cleave)",
		split = "Hero: Stormbringer",
		role = "Mythic+ / AoE DPS",
		stats = "Intellect > Haste > Mastery > Crit > Versatility",
		keyTalents = "Tempest, Voltaic Blaze, Purging Flames, Chain Lightning / Earthquake Cleave, Liquid Magma Totem, Capacitor Totem, Thunderstorm",
		set = "Dungeon",
		totems = { [1] = 192222, [2] = 51485, [3] = 5394, [4] = 192058 },
		imbueMH = 8024,
		imbueOH = 462757,
		shield = 324,
		twist = false,
		maelstrom = false,
	},
	retail_ele_farseer = {
		era = "RETAIL",
		spec = "ELEMENTAL",
		title = "Elemental — Farseer (Raid Single-Target)",
		split = "Hero: Farseer",
		role = "Raid Single-Target DPS",
		stats = "Intellect > Mastery > Haste > Crit > Versatility",
		keyTalents = "Call of the Ancestors, Primordial Wave, Lava Burst / Ascendance, Echo of the Elements, Liquid Magma Totem, Wind Rush Totem",
		set = "Raid",
		totems = { [1] = 192222, [2] = 8143, [3] = 5394, [4] = 192077 },
		imbueMH = 8024,
		imbueOH = 462757,
		shield = 324,
		twist = false,
		maelstrom = false,
	},
	retail_enh_stormbringer = {
		era = "RETAIL",
		spec = "ENHANCEMENT",
		title = "Enhancement — Stormbringer (Raid & M+)",
		split = "Hero: Stormbringer",
		role = "Melee DPS",
		stats = "Agility > Haste > Mastery > Crit > Versatility",
		keyTalents = "Tempest, Awakening Storms, Doom Winds, Ascendance, Crash Lightning, Overflowing Maelstrom (10 stacks), Windfury & Flametongue Weapon",
		set = "Raid",
		totems = { [1] = 444995, [2] = 8143, [3] = 5394, [4] = 192058 },
		imbueMH = 8232,
		imbueOH = 8024,
		shield = 324,
		twist = false,
		maelstrom = true,
	},
	retail_enh_totemic = {
		era = "RETAIL",
		spec = "ENHANCEMENT",
		title = "Enhancement — Totemic (Mythic+ Burst AoE)",
		split = "Hero: Totemic",
		role = "Mythic+ AoE Melee",
		stats = "Agility > Mastery > Haste > Crit > Versatility",
		keyTalents = "Surging Totem, Lashing Flames, Fire Nova / Hailstorm, Searing Volley, Totemic Projection, Capacitor Totem, Sundering",
		set = "Dungeon",
		totems = { [1] = 444995, [2] = 51485, [3] = 383013, [4] = 192058 },
		imbueMH = 8232,
		imbueOH = 8024,
		shield = 324,
		twist = false,
		maelstrom = true,
	},
	retail_resto_totemic = {
		era = "RETAIL",
		spec = "RESTORATION",
		title = "Restoration — Totemic (Mythic+ & Utility)",
		split = "Hero: Totemic",
		role = "Mythic+ Healer",
		stats = "Intellect > Crit > Versatility > Mastery > Haste",
		keyTalents = "Surging Totem, Spirit Link Totem, Healing Tide Totem, Poison Cleansing Totem, Capacitor Totem, Earthgrab Totem, Earthliving Weapon + Earth/Water Shield",
		set = "Dungeon",
		totems = { [1] = 444995, [2] = 198838, [3] = 108280, [4] = 98008 },
		imbueMH = 51730,
		imbueOH = 457481,
		shield = 974,
		twist = false,
		maelstrom = false,
	},
	retail_resto_farseer = {
		era = "RETAIL",
		spec = "RESTORATION",
		title = "Restoration — Farseer (Raid Throughput)",
		split = "Hero: Farseer",
		role = "Raid Healer",
		stats = "Intellect > Crit > Mastery > Haste > Versatility",
		keyTalents = "Ancestral Swiftness, Riptide & Chain Heal Synergies, Cloudburst Totem, Mana Tide Totem, Healing Tide Totem, Spirit Link Totem",
		set = "Raid",
		totems = { [1] = 444995, [2] = 198838, [3] = 157153, [4] = 98008 },
		imbueMH = 51730,
		imbueOH = 457481,
		shield = 24398,
		twist = false,
		maelstrom = false,
	},
}

TalentProfiler.BUILD_ORDER = {
	"forever_enh_leveling",
	"forever_enh",
	"forever_ele",
	"forever_resto",
	"classic_ele_31_0_20",
	"classic_enh_0_31_20",
	"classic_enh_0_30_21",
	"classic_resto_0_5_46",
	"classic_resto_30_0_21",
	"retail_ele_stormbringer",
	"retail_ele_farseer",
	"retail_enh_stormbringer",
	"retail_enh_totemic",
	"retail_resto_totemic",
	"retail_resto_farseer",
}

local function ReadTalentTabSummary(getTabInfoFn, numTabs)
	local parts = {}
	local points = {}
	for i = 1, numTabs do
		local ok, r1, r2, r3, _, r5 = pcall(getTabInfoFn, i)
		if ok then
			local name, pts
			if type(r1) == "string" and type(r3) == "number" then
				-- Classic Era / TBC / Wrath signature: name, icon, pointsSpent, fileName
				name, pts = r1, r3
			elseif type(r2) == "string" and type(r5) == "number" then
				-- Cataclysm / MoP / Forever signature: id, name, description, icon, pointsSpent
				name, pts = r2, r5
			elseif type(r1) == "string" then
				name, pts = r1, Compat.SafeNumber(r3, 0) or 0
			elseif type(r2) == "string" then
				name, pts = r2, Compat.SafeNumber(r5, 0) or 0
			end
			if name then
				local n = Compat.SafeNumber(pts, 0) or 0
				parts[#parts + 1] = Compat.SafeString(name, "Tree " .. i) .. ": " .. n
				points[#points + 1] = tostring(n)
			end
		end
	end
	if #parts > 0 then
		return table.concat(parts, " • ") .. " (" .. table.concat(points, "/") .. ")"
	end
	return nil
end

function TalentProfiler:GetLiveTalentSummary()
	-- Modern Retail / C_ClassTalents
	if type(_G.GetSpecialization) == "function" and type(_G.GetSpecializationInfo) == "function" then
		local okSpec, specIdx = pcall(_G.GetSpecialization)
		if okSpec and specIdx then
			local _, specName = pcall(_G.GetSpecializationInfo, specIdx)
			local exportStr = ""
			if C_ClassTalents and C_Traits and type(C_ClassTalents.GetActiveConfigID) == "function"
				and type(C_Traits.GenerateImportString) == "function"
			then
				local okId, cfgId = pcall(C_ClassTalents.GetActiveConfigID)
				if okId and cfgId then
					local okStr, str = pcall(C_Traits.GenerateImportString, cfgId)
					if okStr and type(str) == "string" then
						exportStr = str
					end
				end
			end
			return Compat.SafeString(specName, L["tp_unknown_spec"]), exportStr
		end
	end

	-- Classic / Forever / TBC / Wrath / Cata talent trees
	if type(_G.GetNumTalentTabs) == "function" and type(_G.GetTalentTabInfo) == "function" then
		local numTabs = Compat.SafeNumber(_G.GetNumTalentTabs(), 0) or 0
		if numTabs > 0 then
			local summary = ReadTalentTabSummary(_G.GetTalentTabInfo, numTabs)
			if summary then return summary, "" end
		end
	end

	local specInfo = _G.C_SpecializationInfo
	if specInfo and type(specInfo.GetNumTalentTabs) == "function"
		and type(specInfo.GetTalentTabInfo) == "function"
	then
		local numTabs = Compat.SafeNumber(specInfo.GetNumTalentTabs(), 0) or 0
		if numTabs > 0 then
			local summary = ReadTalentTabSummary(specInfo.GetTalentTabInfo, numTabs)
			if summary then return summary, "" end
		end
	end

	-- Fallback: sum spent ranks via C_Traits active config if available (Forever 16001 / Dragonflight+)
	if C_Traits and type(C_Traits.GetConfigInfo) == "function" then
		local cfgId = (C_ClassTalents and type(C_ClassTalents.GetActiveConfigID) == "function" and C_ClassTalents.GetActiveConfigID())
			or (type(C_Traits.GetConfigsByType) == "function" and (C_Traits.GetConfigsByType(1) or {})[1])
		if cfgId and type(C_Traits.GetTreeNodes) == "function" then
			local okCfg, cfgInfo = pcall(C_Traits.GetConfigInfo, cfgId)
			if okCfg and type(cfgInfo) == "table" and type(cfgInfo.treeIDs) == "table" then
				local total = 0
				for _, treeID in ipairs(cfgInfo.treeIDs) do
					local okN, nodes = pcall(C_Traits.GetTreeNodes, treeID)
					if okN and type(nodes) == "table" then
						for _, nodeID in ipairs(nodes) do
							local okI, ni = pcall(C_Traits.GetNodeInfo, cfgId, nodeID)
							if okI and type(ni) == "table" and ni.ranksPurchased and ni.ranksPurchased > 0 then
								total = total + ni.ranksPurchased
							end
						end
					end
				end
				if total > 0 then
					return L["tp_points_spent"] .. ": " .. total, ""
				end
			end
		end
	end

	return L["tp_unknown_spec"], ""
end

function TalentProfiler:GetFilteredBuildChoices()
	local p = ShamanMate.db.profile
	local defaultEra = Compat.isForever and "FOREVER" or (Compat.isRetail and "RETAIL" or "CLASSIC")
	local eraFilter = p.tpEraFilter or defaultEra
	local specFilter = p.tpSpecFilter or "ALL"
	local choices = {}
	for _, key in ipairs(self.BUILD_ORDER) do
		local b = self.BUILDS[key]
		if b and (eraFilter == "ALL" or b.era == eraFilter) and (specFilter == "ALL" or b.spec == specFilter) then
			choices[key] = b.title
		end
	end
	return choices
end

function TalentProfiler:GetSelectedBuild()
	local p = ShamanMate.db.profile
	local key = p.tpSelectedBuild
	local choices = self:GetFilteredBuildChoices()
	if not key or not choices[key] then
		for _, k in ipairs(self.BUILD_ORDER) do
			if choices[k] then
				key = k
				p.tpSelectedBuild = k
				break
			end
		end
	end
	return key, self.BUILDS[key]
end

function TalentProfiler:GetSelectedBuildDetails()
	local _, b = self:GetSelectedBuild()
	if not b then return L["tp_no_build"] end

	local totemNames = {}
	for slot = 1, 4 do
		local tid = b.totems and b.totems[slot]
		local tName = tid and Compat.GetSpellName(tid) or "-"
		totemNames[#totemNames + 1] = tName
	end
	local mhName = b.imbueMH and Compat.GetSpellName(b.imbueMH) or "-"
	local ohName = b.imbueOH and Compat.GetSpellName(b.imbueOH) or "-"
	local shName = b.shield and Compat.GetSpellName(b.shield) or "-"

	return "|cffffd100" .. b.title .. "|r\n"
		.. "|cff9999a8" .. L["tp_role"] .. ":|r " .. b.role .. "   |cff666674•|r   |cff73e0ff" .. b.split .. "|r\n\n"
		.. "|cffffd100" .. L["tp_key_talents"] .. ":|r\n" .. b.keyTalents .. "\n\n"
		.. "|cffffd100" .. L["tp_stat_prio"] .. ":|r\n" .. b.stats .. "\n\n"
		.. "|cffffd100" .. L["tp_recommended_setup"] .. ":|r\n"
		.. "• " .. L["group_totem_bar"] .. " (" .. b.set .. "): " .. table.concat(totemNames, ", ") .. "\n"
		.. "• " .. L["imbueMHSpell"] .. ": " .. mhName .. "   •   " .. L["imbueOHSpell"] .. ": " .. ohName .. "\n"
		.. "• " .. L["shieldSpell"] .. ": " .. shName
end

function TalentProfiler:ApplySelectedBuild()
	local _, b = self:GetSelectedBuild()
	if not b or not ShamanMate.db or not ShamanMate.db.profile then return end
	local p = ShamanMate.db.profile
	local setName = b.set or "Solo"
	p.sets[setName] = p.sets[setName] or {}
	for slot = 1, 4 do
		if b.totems and b.totems[slot] then
			p.sets[setName][slot] = b.totems[slot]
		end
	end
	p.activeSet = setName
	p.totemBar.showTwistTimer = b.twist and true or false
	p.trackerBar.showMaelstrom = b.maelstrom and true or false
	if b.imbueMH then p.trackerBar.imbueMHSpellID = b.imbueMH end
	if b.imbueOH then p.trackerBar.imbueOHSpellID = b.imbueOH end
	if b.shield then p.trackerBar.shieldSpellID = b.shield end

	ShamanMate:RefreshAllBars()
	ShamanMate:Print(L["tp_applied"]:format(b.title))
end

function TalentProfiler:SaveCustomProfile(profileName, notesOrString)
	local clean = strtrim and strtrim(profileName or "") or (profileName or "")
	if clean == "" then return end
	local p = ShamanMate.db.profile
	p.customTalentProfiles = p.customTalentProfiles or {}
	local summary, liveStr = self:GetLiveTalentSummary()
	local savedStr = (notesOrString and notesOrString ~= "") and notesOrString or liveStr
	p.customTalentProfiles[clean] = {
		summary = summary,
		loadout = savedStr or "",
		activeSet = p.activeSet or "Solo",
		imbueMH = p.trackerBar.imbueMHSpellID,
		imbueOH = p.trackerBar.imbueOHSpellID,
		shield = p.trackerBar.shieldSpellID,
	}
	p.tpSelectedCustom = clean
	ShamanMate:Print(L["tp_saved_custom"]:format(clean))
	LibStub("AceConfigRegistry-3.0"):NotifyChange("ShamanMate Options")
end

function TalentProfiler:ApplyCustomProfile(profileName)
	local p = ShamanMate.db.profile
	local entry = p.customTalentProfiles and p.customTalentProfiles[profileName]
	if not entry then return end
	if entry.activeSet then p.activeSet = entry.activeSet end
	if entry.imbueMH then p.trackerBar.imbueMHSpellID = entry.imbueMH end
	if entry.imbueOH then p.trackerBar.imbueOHSpellID = entry.imbueOH end
	if entry.shield then p.trackerBar.shieldSpellID = entry.shield end
	ShamanMate:RefreshAllBars()
	ShamanMate:Print(L["tp_applied"]:format(profileName))
end

function TalentProfiler:DeleteCustomProfile(profileName)
	local p = ShamanMate.db.profile
	if p.customTalentProfiles and p.customTalentProfiles[profileName] then
		p.customTalentProfiles[profileName] = nil
		p.tpSelectedCustom = nil
		LibStub("AceConfigRegistry-3.0"):NotifyChange("ShamanMate Options")
	end
end

function TalentProfiler:GetOptionsGroup()
	return {
		order = 5,
		type = "group",
		name = L["group_talents"],
		args = {
			live = {
				order = 1,
				type = "group",
				inline = true,
				name = L["section_tp_live"],
				args = {
					activeSpec = {
						order = 1,
						type = "description",
						fontSize = "medium",
						name = function()
							local summary = TalentProfiler:GetLiveTalentSummary()
							return "|cffc8c8d0" .. L["tp_current_spec"] .. ":|r  |cffffd100" .. summary .. "|r"
						end,
					},
					liveExport = {
						order = 2,
						type = "input",
						width = "full",
						name = L["tp_live_export"],
						desc = L["tp_live_export_desc"],
						hidden = function()
							local _, str = TalentProfiler:GetLiveTalentSummary()
							return not str or str == ""
						end,
						get = function()
							local _, str = TalentProfiler:GetLiveTalentSummary()
							return str or ""
						end,
						set = function() end,
					},
					showTalentGuide = {
						order = 3,
						type = "toggle",
						width = "full",
						name = L["tp_show_guide"],
						desc = L["tp_show_guide_desc"],
						get = function() return ShamanMate.db.profile.tpShowTalentGuide ~= false end,
						set = function(_, v)
							ShamanMate.db.profile.tpShowTalentGuide = v
							TalentProfiler:RefreshGuideVisibility()
						end,
					},
					showButtonOverlay = {
						order = 4,
						type = "toggle",
						width = "full",
						name = L["tp_show_overlay"],
						desc = L["tp_show_overlay_desc"],
						get = function() return ShamanMate.db.profile.tpShowButtonOverlay ~= false end,
						set = function(_, v)
							ShamanMate.db.profile.tpShowButtonOverlay = v
							TalentProfiler:UpdateTalentOverlays()
							TalentProfiler:RefreshGuideVisibility()
						end,
					},
					openGuideBtn = {
						order = 5,
						type = "execute",
						width = 1.6,
						name = L["tp_open_guide_btn"],
						func = function() TalentProfiler:ToggleStandaloneGuide() end,
					},
				},
			},
			presets = {
				order = 2,
				type = "group",
				inline = true,
				name = L["section_tp_presets"],
				args = {
					eraFilter = {
						order = 1,
						type = "select",
						width = 1.3,
						name = L["tp_era_filter"],
						values = {
							FOREVER = L["tp_era_forever"],
							CLASSIC = L["tp_era_classic"],
							RETAIL = L["tp_era_retail"],
							ALL = L["tp_filter_all"],
						},
						get = function()
							local defaultEra = Compat.isForever and "FOREVER" or (Compat.isRetail and "RETAIL" or "CLASSIC")
							return ShamanMate.db.profile.tpEraFilter or defaultEra
						end,
						set = function(_, v)
							ShamanMate.db.profile.tpEraFilter = v
							ShamanMate.db.profile.tpSelectedBuild = nil
						end,
					},
					specFilter = {
						order = 2,
						type = "select",
						width = 1.3,
						name = L["tp_spec_filter"],
						values = {
							ALL = L["tp_filter_all"],
							ELEMENTAL = "Elemental",
							ENHANCEMENT = "Enhancement",
							RESTORATION = "Restoration",
						},
						get = function() return ShamanMate.db.profile.tpSpecFilter or "ALL" end,
						set = function(_, v)
							ShamanMate.db.profile.tpSpecFilter = v
							ShamanMate.db.profile.tpSelectedBuild = nil
						end,
					},
					buildSelect = {
						order = 3,
						type = "select",
						width = "full",
						name = L["tp_select_build"],
						values = function() return TalentProfiler:GetFilteredBuildChoices() end,
						get = function()
							local key = TalentProfiler:GetSelectedBuild()
							return key
						end,
						set = function(_, v) ShamanMate.db.profile.tpSelectedBuild = v end,
					},
					details = {
						order = 4,
						type = "description",
						fontSize = "medium",
						name = function() return "\n" .. TalentProfiler:GetSelectedBuildDetails() .. "\n" end,
					},
					applyBtn = {
						order = 5,
						type = "execute",
						width = 1.8,
						name = L["tp_apply_build"],
						desc = L["tp_apply_build_desc"],
						func = function() TalentProfiler:ApplySelectedBuild() end,
					},
				},
			},
			custom = {
				order = 3,
				type = "group",
				inline = true,
				name = L["section_tp_custom"],
				args = {
					newName = {
						order = 1,
						type = "input",
						width = 1.5,
						name = L["tp_custom_name"],
						get = function() return ShamanMate.db.profile.tpDraftName or "" end,
						set = function(_, v) ShamanMate.db.profile.tpDraftName = v end,
					},
					saveBtn = {
						order = 2,
						type = "execute",
						width = 1.3,
						name = L["tp_save_custom"],
						func = function()
							TalentProfiler:SaveCustomProfile(ShamanMate.db.profile.tpDraftName, ShamanMate.db.profile.tpDraftNotes)
							ShamanMate.db.profile.tpDraftName = ""
						end,
					},
					savedList = {
						order = 3,
						type = "select",
						width = 1.5,
						name = L["tp_saved_list"],
						values = function()
							local out = {}
							for k in pairs(ShamanMate.db.profile.customTalentProfiles or {}) do
								out[k] = k
							end
							return out
						end,
						get = function() return ShamanMate.db.profile.tpSelectedCustom end,
						set = function(_, v) ShamanMate.db.profile.tpSelectedCustom = v end,
					},
					applyCustom = {
						order = 4,
						type = "execute",
						width = 0.75,
						name = L["tp_load_btn"],
						disabled = function() return not ShamanMate.db.profile.tpSelectedCustom end,
						func = function() TalentProfiler:ApplyCustomProfile(ShamanMate.db.profile.tpSelectedCustom) end,
					},
					deleteCustom = {
						order = 5,
						type = "execute",
						width = 0.75,
						name = L["tp_delete_btn"],
						disabled = function() return not ShamanMate.db.profile.tpSelectedCustom end,
						func = function() TalentProfiler:DeleteCustomProfile(ShamanMate.db.profile.tpSelectedCustom) end,
					},
					savedLoadout = {
						order = 6,
						type = "input",
						width = "full",
						name = L["tp_saved_loadout"],
						hidden = function()
							local k = ShamanMate.db.profile.tpSelectedCustom
							local e = k and ShamanMate.db.profile.customTalentProfiles and ShamanMate.db.profile.customTalentProfiles[k]
							return not (e and e.loadout and e.loadout ~= "")
						end,
						get = function()
							local k = ShamanMate.db.profile.tpSelectedCustom
							local e = k and ShamanMate.db.profile.customTalentProfiles and ShamanMate.db.profile.customTalentProfiles[k]
							return (e and e.loadout) or ""
						end,
						set = function() end,
					},
				},
			},
		},
	}
end

-- =========================================================================
-- Docked Talent Frame Guide Panel (for WoW Forever / Classic / Retail)
-- =========================================================================
local guideFrame
local topStrip
local topStripButtons = {}
local topOverlayBtn
local topGuideBtn
local dockedParent
local guideLiveText
local guideBodyText
local guideScrollChild
local guideBuildButtons = {}
local hookedTalentFrames = {}
local buttonOverlays = {}
local standaloneOpen = false

local TALENT_FRAME_NAMES = {
	"PlayerTalentFrame",
	"PlayerSpellsFrame",
	"ClassTalentFrame",
	"TalentFrame",
	"ClassicTalentFrame",
}

local function GetUnspentPointsCount()
	if type(_G.GetUnspentTalentPoints) == "function" then
		local ok, pts = pcall(_G.GetUnspentTalentPoints)
		if ok then
			return Compat.SafeNumber(pts, 0) or 0
		end
	end
	if type(_G.UnitCharacterPoints) == "function" then
		local ok, pts = pcall(_G.UnitCharacterPoints, "player")
		if ok then
			return Compat.SafeNumber(pts, 0) or 0
		end
	end
	return 0
end

local function GetEraBuildKeys()
	local defaultEra = Compat.isForever and "FOREVER" or (Compat.isRetail and "RETAIL" or "CLASSIC")
	local era = (ShamanMate.db and ShamanMate.db.profile and ShamanMate.db.profile.tpEraFilter) or defaultEra
	local out = {}
	for _, key in ipairs(TalentProfiler.BUILD_ORDER) do
		local b = TalentProfiler.BUILDS[key]
		if b and (era == "ALL" or b.era == era) then
			out[#out + 1] = key
		end
	end
	return out
end

local function BuildTargetLookup(build)
	local byId = {}
	local byName = {}
	if not build or type(build.talents) ~= "table" then
		return byId, byName
	end
	for sid, targetRank in pairs(build.talents) do
		byId[sid] = targetRank
		local sName = Compat.GetSpellName(sid)
		if sName and sName ~= "" then
			byName[sName] = targetRank
		end
	end
	return byId, byName
end

local function GetOrCreateButtonOverlay(btn)
	local ov = buttonOverlays[btn]
	if ov then return ov end

	ov = CreateFrame("Frame", nil, btn)
	ov:SetAllPoints(btn)
	ov:SetFrameLevel((btn:GetFrameLevel() or 1) + 8)
	ov:EnableMouse(false)

	-- Soft native Blizzard-style additive halo glow hugging the rounded talent button
	local glow = ov:CreateTexture(nil, "OVERLAY")
	glow:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
	glow:SetBlendMode("ADD")
	glow:SetPoint("CENTER", ov, "CENTER", 0, 0)
	local bw, bh = btn:GetSize()
	glow:SetSize((bw or 36) * 1.68, (bh or 36) * 1.68)
	ov.glow = glow

	-- Subtle inner highlight rim
	local rim = ov:CreateTexture(nil, "ARTWORK")
	rim:SetTexture("Interface\\Buttons\\CheckButtonHilight")
	rim:SetBlendMode("ADD")
	rim:SetPoint("TOPLEFT", -2, 2)
	rim:SetPoint("BOTTOMRIGHT", 2, -2)
	rim:SetAlpha(0.35)
	ov.rim = rim

	-- Smooth pulse animation for talents still needing points
	local pulse = glow:CreateAnimationGroup()
	pulse:SetLooping("BOUNCE")
	local a1 = pulse:CreateAnimation("Alpha")
	a1:SetFromAlpha(0.45)
	a1:SetToAlpha(0.95)
	a1:SetDuration(0.95)
	a1:SetSmoothing("IN_OUT")
	ov.pulse = pulse

	-- Sleek pill badge tucked neatly at the top-right corner (mirroring Blizzard's bottom-right rank badge)
	local badge = CreateFrame("Frame", nil, ov, BackdropTemplateMixin and "BackdropTemplate" or nil)
	badge:SetSize(28, 15)
	badge:SetPoint("TOPRIGHT", ov, "TOPRIGHT", 5, 5)
	badge:SetFrameLevel(ov:GetFrameLevel() + 2)
	badge:EnableMouse(false)
	UIStyle.ApplyBox(badge, { 0.05, 0.05, 0.07, 0.94 }, UIStyle.COLORS.goldMuted)
	ov.badge = badge

	local txt = badge:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
	txt:SetPoint("CENTER", 0, 0)
	txt:SetFont(_G.STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", 11, "OUTLINE")
	txt:SetShadowOffset(1, -1)
	txt:SetShadowColor(0, 0, 0, 0.9)
	ov.text = txt

	local check = badge:CreateTexture(nil, "OVERLAY")
	check:SetSize(11, 11)
	check:SetPoint("CENTER", 0, 0)
	check:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
	check:Hide()
	ov.check = check

	ov:Hide()
	buttonOverlays[btn] = ov
	return ov
end

local function ResolveTraitButtonInfo(btn, configID)
	local spellID, spellName
	local curRank, maxRank = 0, 0

	local nodeInfo = (type(btn.GetNodeInfo) == "function" and btn:GetNodeInfo()) or btn.nodeInfo
	if type(nodeInfo) == "table" then
		curRank = Compat.SafeNumber(nodeInfo.currentRank or nodeInfo.ranksPurchased, 0) or 0
		maxRank = Compat.SafeNumber(nodeInfo.maxRanks, 0) or 0
		if C_Traits and configID then
			local entryID = (nodeInfo.activeEntry and nodeInfo.activeEntry.entryID)
				or (type(nodeInfo.entryIDs) == "table" and nodeInfo.entryIDs[1])
			if entryID and type(C_Traits.GetEntryInfo) == "function" then
				local okE, entryInfo = pcall(C_Traits.GetEntryInfo, configID, entryID)
				if okE and type(entryInfo) == "table" and entryInfo.definitionID and type(C_Traits.GetDefinitionInfo) == "function" then
					local okD, defInfo = pcall(C_Traits.GetDefinitionInfo, entryInfo.definitionID)
					if okD and type(defInfo) == "table" then
						spellID = defInfo.spellID or defInfo.overriddenSpellID
					end
				end
			end
		end
	end

	if not spellID and type(btn.GetSpellID) == "function" then
		local okS, sid = pcall(btn.GetSpellID, btn)
		if okS and sid then spellID = sid end
	end
	if not spellID and btn.spellID then
		spellID = btn.spellID
	end
	if spellID then
		spellName = Compat.GetSpellName(spellID)
	end
	return spellID, spellName, curRank, maxRank
end

local function ReadClassicTalentInfo(tabIdx, talentIdx)
	if type(_G.GetTalentInfo) ~= "function" then return nil, 0, 0 end
	local ok, r1, r2, _, _, r5, r6 = pcall(_G.GetTalentInfo, tabIdx, talentIdx)
	if not ok then return nil, 0, 0 end
	if type(r1) == "string" and type(r5) == "number" then
		-- Classic / TBC / Wrath / Cata: name, iconTexture, tier, column, rank, maxRank
		return r1, r5, Compat.SafeNumber(r6, 0) or 0
	elseif type(r2) == "string" then
		return r2, Compat.SafeNumber(r5, 0) or 0, Compat.SafeNumber(r6, 0) or 0
	end
	return nil, 0, 0
end

local function CollectTalentButtons(rootFrame)
	local results = {}
	if not rootFrame or not rootFrame:IsShown() then return results end

	-- 1. Modern TalentFrameBaseTemplate / C_Traits (Forever 16001 & Retail 12.x)
	local traitsHost = nil
	if type(rootFrame.EnumerateAllTalentButtons) == "function" then
		traitsHost = rootFrame
	elseif rootFrame.TalentsFrame and type(rootFrame.TalentsFrame.EnumerateAllTalentButtons) == "function" then
		traitsHost = rootFrame.TalentsFrame
	end
	if traitsHost then
		local cfgID = (type(traitsHost.GetConfigID) == "function" and traitsHost:GetConfigID())
			or (C_ClassTalents and type(C_ClassTalents.GetActiveConfigID) == "function" and C_ClassTalents.GetActiveConfigID())
		local okEnum, iter, state, init = pcall(traitsHost.EnumerateAllTalentButtons, traitsHost)
		if okEnum and iter then
			for btn in iter, state, init do
				if btn and btn:IsShown() then
					local sid, sName, cur, mx = ResolveTraitButtonInfo(btn, cfgID)
					if sid or sName then
						results[#results + 1] = { btn = btn, spellID = sid, spellName = sName, curRank = cur, maxRank = mx }
					end
				end
			end
		end
		if #results > 0 then return results end
	end

	-- 2. Cataclysm / 3-Panel PlayerTalentFramePanel1..3
	for panelIdx = 1, 3 do
		for tIdx = 1, 28 do
			local btn = _G["PlayerTalentFramePanel" .. panelIdx .. "Talent" .. tIdx]
			if btn and btn:IsShown() then
				local sName, cur, mx = ReadClassicTalentInfo(panelIdx, tIdx)
				if sName then
					results[#results + 1] = { btn = btn, spellID = nil, spellName = sName, curRank = cur, maxRank = mx }
				end
			end
		end
	end
	if #results > 0 then return results end

	-- 3. Classic Era / TBC / Wrath single-panel PlayerTalentFrameTalent1..28
	local selectedTab = (_G.PanelTemplates_GetSelectedTab and _G.PlayerTalentFrame and _G.PanelTemplates_GetSelectedTab(_G.PlayerTalentFrame)) or 1
	for tIdx = 1, 28 do
		local btn = _G["PlayerTalentFrameTalent" .. tIdx]
		if btn and btn:IsShown() then
			local sName, cur, mx = ReadClassicTalentInfo(selectedTab, tIdx)
			if sName then
				results[#results + 1] = { btn = btn, spellID = nil, spellName = sName, curRank = cur, maxRank = mx }
			end
		end
	end
	if #results > 0 then return results end

	-- 4. Generic recursive scan fallback (catches custom Forever talent button pools)
	local cfgID = C_ClassTalents and type(C_ClassTalents.GetActiveConfigID) == "function" and C_ClassTalents.GetActiveConfigID()
	local function ScanChildren(frame, depth)
		if not frame or depth > 4 or type(frame.GetChildren) ~= "function" then return end
		local children = { frame:GetChildren() }
		for _, child in ipairs(children) do
			if child and child:IsShown() then
				if child.nodeInfo or type(child.GetNodeInfo) == "function" or type(child.GetSpellID) == "function" or child.spellID then
					local sid, sName, cur, mx = ResolveTraitButtonInfo(child, cfgID)
					if sid or sName then
						results[#results + 1] = { btn = child, spellID = sid, spellName = sName, curRank = cur, maxRank = mx }
					end
				else
					ScanChildren(child, depth + 1)
				end
			end
		end
	end
	ScanChildren(rootFrame, 1)
	return results
end

function TalentProfiler:HideAllOverlays()
	for _, ov in pairs(buttonOverlays) do
		if ov then ov:Hide() end
	end
end

function TalentProfiler:UpdateTalentOverlays()
	self:HideAllOverlays()
	if not ShamanMate.db or not ShamanMate.db.profile then return end
	local p = ShamanMate.db.profile
	local allowedClass = ShamanMate:IsPlayerShaman() or not p.onlyShaman
	if not allowedClass or p.tpShowButtonOverlay == false then return end
	if not dockedParent or not dockedParent:IsShown() then return end

	local _, selectedBuild = self:GetSelectedBuild()
	if not selectedBuild or not selectedBuild.talents then return end

	local byId, byName = BuildTargetLookup(selectedBuild)
	local collected = CollectTalentButtons(dockedParent)
	for _, entry in ipairs(collected) do
		local targetRank = (entry.spellID and byId[entry.spellID]) or (entry.spellName and byName[entry.spellName])
		if targetRank and targetRank > 0 then
			local ov = GetOrCreateButtonOverlay(entry.btn)
			local done = (entry.curRank or 0) >= targetRank
			if done then
				ov.glow:SetVertexColor(0.20, 0.92, 0.38, 0.70)
				ov.rim:SetVertexColor(0.25, 0.95, 0.40)
				ov.rim:SetAlpha(0.22)
				if ov.pulse and ov.pulse:IsPlaying() then ov.pulse:Stop() end
				ov.badge:SetSize(16, 15)
				UIStyle.ApplyBox(ov.badge, { 0.04, 0.14, 0.06, 0.95 }, { 0.22, 0.85, 0.35, 0.90 })
				ov.text:Hide()
				ov.check:Show()
			else
				ov.glow:SetVertexColor(1.00, 0.80, 0.12, 0.90)
				ov.rim:SetVertexColor(1.00, 0.84, 0.20)
				ov.rim:SetAlpha(0.32)
				if ov.pulse and not ov.pulse:IsPlaying() then ov.pulse:Play() end
				ov.badge:SetSize(28, 15)
				UIStyle.ApplyBox(ov.badge, { 0.07, 0.06, 0.03, 0.95 }, UIStyle.COLORS.goldMuted)
				ov.check:Hide()
				ov.text:SetTextColor(1.0, 0.90, 0.30)
				ov.text:SetText((entry.curRank or 0) .. "/" .. targetRank)
				ov.text:Show()
			end
			ov:Show()
		end
	end
end

local function BuildGuideBodyText(b)
	if not b then return L["tp_no_build"] end
	local lines = {}
	lines[#lines + 1] = "|cffffd100" .. b.title .. "|r"
	lines[#lines + 1] = "|cff9999a8" .. L["tp_role"] .. ":|r " .. b.role .. "  |cff666674•|r  |cff73e0ff" .. b.split .. "|r"
	lines[#lines + 1] = ""

	if type(b.guideSteps) == "table" and #b.guideSteps > 0 then
		lines[#lines + 1] = "|cff73e0ff" .. L["tp_guide_steps"] .. ":|r"
		for _, step in ipairs(b.guideSteps) do
			lines[#lines + 1] = step
		end
		lines[#lines + 1] = ""
	end

	lines[#lines + 1] = "|cffffd100" .. L["tp_key_talents"] .. ":|r"
	lines[#lines + 1] = b.keyTalents
	lines[#lines + 1] = ""
	lines[#lines + 1] = "|cffffd100" .. L["tp_stat_prio"] .. ":|r"
	lines[#lines + 1] = b.stats
	lines[#lines + 1] = ""

	local totemNames = {}
	for slot = 1, 4 do
		local tid = b.totems and b.totems[slot]
		totemNames[#totemNames + 1] = (tid and Compat.GetSpellName(tid)) or "-"
	end
	local mhName = (b.imbueMH and Compat.GetSpellName(b.imbueMH)) or "-"
	local ohName = (b.imbueOH and Compat.GetSpellName(b.imbueOH)) or "-"
	local shName = (b.shield and Compat.GetSpellName(b.shield)) or "-"

	lines[#lines + 1] = "|cffffd100" .. L["tp_recommended_setup"] .. ":|r"
	lines[#lines + 1] = "• " .. L["group_totem_bar"] .. " (" .. (b.set or "Solo") .. "): " .. table.concat(totemNames, ", ")
	lines[#lines + 1] = "• " .. L["imbueMHSpell"] .. ": " .. mhName
	lines[#lines + 1] = "• " .. L["imbueOHSpell"] .. ": " .. ohName
	lines[#lines + 1] = "• " .. L["shieldSpell"] .. ": " .. shName

	return table.concat(lines, "\n")
end

local function CreateTopStrip()
	if topStrip then return topStrip end

	topStrip = CreateFrame("Frame", "ShamanMateTalentStrip", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
	topStrip:SetSize(458, 24)
	topStrip:SetFrameStrata("HIGH")
	UIStyle.ApplyBox(topStrip, { 0.06, 0.05, 0.04, 0.82 }, { 0.45, 0.36, 0.15, 0.70 })
	topStrip:Hide()

	local brandIcon = topStrip:CreateTexture(nil, "ARTWORK")
	brandIcon:SetSize(16, 16)
	brandIcon:SetPoint("LEFT", 5, 0)
	brandIcon:SetTexture("Interface\\Icons\\Spell_Nature_StoneClawTotem")
	local tc = UIStyle.GetTexCoords()
	brandIcon:SetTexCoord(tc[1], tc[2], tc[3], tc[4])

	for i = 1, 4 do
		local btn = UIStyle.CreateButton(topStrip, "", 72, 18)
		btn:SetPoint("LEFT", 26 + (i - 1) * 74, 0)
		if btn.text then UIStyle.ApplyFont(btn.text, 11) end
		btn:Hide()
		topStripButtons[i] = btn
	end

	local sep = topStrip:CreateTexture(nil, "ARTWORK")
	sep:SetSize(1, 14)
	sep:SetPoint("RIGHT", -129, 0)
	sep:SetColorTexture(0.55, 0.45, 0.20, 0.55)

	topOverlayBtn = UIStyle.CreateButton(topStrip, L["tp_overlay_btn"], 60, 18)
	topOverlayBtn:SetPoint("RIGHT", -65, 0)
	if topOverlayBtn.text then UIStyle.ApplyFont(topOverlayBtn.text, 11) end
	topOverlayBtn:SetScript("OnClick", function()
		local cur = ShamanMate.db.profile.tpShowButtonOverlay ~= false
		ShamanMate.db.profile.tpShowButtonOverlay = not cur
		TalentProfiler:UpdateTalentOverlays()
		TalentProfiler:RefreshGuideVisibility()
	end)

	topGuideBtn = UIStyle.CreateButton(topStrip, L["tp_guide_expand"], 58, 18)
	topGuideBtn:SetPoint("RIGHT", -4, 0)
	if topGuideBtn.text then UIStyle.ApplyFont(topGuideBtn.text, 11) end
	topGuideBtn:SetScript("OnClick", function()
		ShamanMate.db.profile.tpGuideCollapsed = not ShamanMate.db.profile.tpGuideCollapsed
		TalentProfiler:RefreshGuideVisibility()
	end)

	return topStrip
end

local function CreateGuidePanel()
	if guideFrame then return guideFrame end

	guideFrame = CreateFrame("Frame", "ShamanMateTalentGuideFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
	guideFrame:SetSize(316, 520)
	guideFrame:SetFrameStrata("DIALOG")
	guideFrame:SetClampedToScreen(true)
	guideFrame:SetMovable(true)
	guideFrame:EnableMouse(true)
	UIStyle.ApplyElvUIWindowSkin(guideFrame)
	guideFrame:Hide()

	-- Header
	local header = CreateFrame("Frame", nil, guideFrame, BackdropTemplateMixin and "BackdropTemplate" or nil)
	header:SetPoint("TOPLEFT", 1, -1)
	header:SetPoint("TOPRIGHT", -1, -1)
	header:SetHeight(42)
	UIStyle.ApplyBox(header, UIStyle.COLORS.headerBg, UIStyle.COLORS.mainBorder)
	header:EnableMouse(true)
	header:RegisterForDrag("LeftButton")
	header:SetScript("OnDragStart", function() guideFrame:StartMoving() end)
	header:SetScript("OnDragStop", function() guideFrame:StopMovingOrSizing() end)

	local btnCollapse = UIStyle.CreateButton(header, "×", 24, 24)
	btnCollapse:SetPoint("RIGHT", -8, 0)
	btnCollapse:SetScript("OnClick", function()
		if dockedParent then
			ShamanMate.db.profile.tpGuideCollapsed = true
			TalentProfiler:RefreshGuideVisibility()
		else
			standaloneOpen = false
			guideFrame:Hide()
		end
	end)

	local icon = header:CreateTexture(nil, "ARTWORK")
	icon:SetSize(24, 24)
	icon:SetPoint("LEFT", 10, 0)
	icon:SetTexture("Interface\\Icons\\Spell_Nature_StoneClawTotem")
	local tc = UIStyle.GetTexCoords()
	icon:SetTexCoord(tc[1], tc[2], tc[3], tc[4])

	local titleFS = header:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	titleFS:SetPoint("TOPLEFT", icon, "TOPRIGHT", 8, 2)
	titleFS:SetPoint("RIGHT", btnCollapse, "LEFT", -6, 0)
	titleFS:SetJustifyH("LEFT")
	titleFS:SetTextColor(1, 0.82, 0)
	titleFS:SetText(L["tp_guide_title"])
	UIStyle.ApplyFont(titleFS, 13, "OUTLINE")

	local subFS = header:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	subFS:SetPoint("BOTTOMLEFT", icon, "BOTTOMRIGHT", 8, -2)
	subFS:SetPoint("RIGHT", btnCollapse, "LEFT", -6, 0)
	subFS:SetJustifyH("LEFT")
	subFS:SetTextColor(0.68, 0.68, 0.74)
	subFS:SetText(L["tp_guide_subtitle"])
	UIStyle.ApplyFont(subFS, 10)

	-- Live status box
	local liveBox = CreateFrame("Frame", nil, guideFrame, BackdropTemplateMixin and "BackdropTemplate" or nil)
	liveBox:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 8, -6)
	liveBox:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", -8, -6)
	liveBox:SetHeight(38)
	UIStyle.ApplyBox(liveBox, UIStyle.COLORS.boxBg, UIStyle.COLORS.boxBorder)

	guideLiveText = liveBox:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	guideLiveText:SetPoint("TOPLEFT", 8, -5)
	guideLiveText:SetPoint("BOTTOMRIGHT", -8, 5)
	guideLiveText:SetJustifyH("LEFT")
	guideLiveText:SetJustifyV("MIDDLE")
	guideLiveText:SetWordWrap(true)
	UIStyle.ApplyFont(guideLiveText, 11)

	-- Build switcher strip (up to 4 quick buttons)
	local strip = CreateFrame("Frame", nil, guideFrame)
	strip:SetPoint("TOPLEFT", liveBox, "BOTTOMLEFT", 0, -6)
	strip:SetPoint("TOPRIGHT", liveBox, "BOTTOMRIGHT", 0, -6)
	strip:SetHeight(26)

	for i = 1, 4 do
		local bBtn = UIStyle.CreateButton(strip, "", 71, 24)
		bBtn:SetPoint("LEFT", (i - 1) * 75, 0)
		bBtn:Hide()
		guideBuildButtons[i] = bBtn
	end

	-- Footer
	local footer = CreateFrame("Frame", nil, guideFrame, BackdropTemplateMixin and "BackdropTemplate" or nil)
	footer:SetPoint("BOTTOMLEFT", 1, 1)
	footer:SetPoint("BOTTOMRIGHT", -1, 1)
	footer:SetHeight(36)
	UIStyle.ApplyBox(footer, UIStyle.COLORS.footerBg, UIStyle.COLORS.mainBorder)

	local btnApply = UIStyle.CreateButton(footer, L["tp_guide_apply_short"], 196, 24)
	btnApply:SetPoint("LEFT", 8, 0)
	btnApply:SetScript("OnClick", function()
		TalentProfiler:ApplySelectedBuild()
	end)

	local btnOpts = UIStyle.CreateButton(footer, L["tp_guide_config_short"], 96, 24)
	btnOpts:SetPoint("RIGHT", -8, 0)
	btnOpts:SetScript("OnClick", function()
		ShamanMate:OpenConfig("talents")
	end)

	-- Scrollable Guide Body
	local bodyBox = CreateFrame("Frame", nil, guideFrame, BackdropTemplateMixin and "BackdropTemplate" or nil)
	bodyBox:SetPoint("TOPLEFT", strip, "BOTTOMLEFT", 0, -6)
	bodyBox:SetPoint("BOTTOMRIGHT", footer, "TOPRIGHT", -8, 6)
	UIStyle.ApplyBox(bodyBox, UIStyle.COLORS.sidebarBg, UIStyle.COLORS.boxBorder)

	local scroll = CreateFrame("ScrollFrame", "ShamanMateTalentGuideScroll", bodyBox, "UIPanelScrollFrameTemplate")
	scroll:SetPoint("TOPLEFT", 8, -8)
	scroll:SetPoint("BOTTOMRIGHT", -26, 8)

	guideScrollChild = CreateFrame("Frame", nil, scroll)
	guideScrollChild:SetWidth(262)
	guideScrollChild:SetHeight(400)
	scroll:SetScrollChild(guideScrollChild)

	guideBodyText = guideScrollChild:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	guideBodyText:SetPoint("TOPLEFT", 2, -2)
	guideBodyText:SetWidth(258)
	guideBodyText:SetJustifyH("LEFT")
	guideBodyText:SetJustifyV("TOP")
	guideBodyText:SetWordWrap(true)
	guideBodyText:SetSpacing(2)
	UIStyle.ApplyFont(guideBodyText, 11)

	return guideFrame
end

local function RefreshBuildButtons(buttons, keys, selectedKey, totalWidth)
	local count = math.min(#keys, 4)
	local btnW = count > 0 and math.floor((totalWidth - ((count - 1) * 4)) / count) or 70
	local leftPad = (buttons == topStripButtons) and 26 or 0
	for i = 1, 4 do
		local bBtn = buttons[i]
		local key = keys[i]
		if bBtn and key and TalentProfiler.BUILDS[key] then
			local b = TalentProfiler.BUILDS[key]
			bBtn:SetWidth(btnW)
			bBtn:ClearAllPoints()
			bBtn:SetPoint("LEFT", leftPad + (i - 1) * (btnW + 4), 0)
			if bBtn.text then
				bBtn.text:SetText(b.shortLabel or b.spec or key)
				UIStyle.ApplyFont(bBtn.text, 11)
			end
			bBtn:SetActiveState(key == selectedKey)
			bBtn:SetScript("OnClick", function()
				ShamanMate.db.profile.tpSelectedBuild = key
				TalentProfiler:RefreshGuideContent()
				TalentProfiler:UpdateTalentOverlays()
				LibStub("AceConfigRegistry-3.0"):NotifyChange("ShamanMate Options")
			end)
			bBtn:Show()
		elseif bBtn then
			bBtn:Hide()
		end
	end
end

function TalentProfiler:RefreshGuideContent()
	local selectedKey, selectedBuild = self:GetSelectedBuild()
	local keys = GetEraBuildKeys()

	if topStrip then
		RefreshBuildButtons(topStripButtons, keys, selectedKey, 292)
		if topOverlayBtn then
			topOverlayBtn:SetActiveState(ShamanMate.db.profile.tpShowButtonOverlay ~= false)
		end
		if topGuideBtn then
			topGuideBtn:SetActiveState(not ShamanMate.db.profile.tpGuideCollapsed)
		end
	end

	if not guideFrame then return end

	local summary = self:GetLiveTalentSummary()
	if summary == L["tp_unknown_spec"] and dockedParent and dockedParent:IsShown() then
		local collected = CollectTalentButtons(dockedParent)
		local totalPts = 0
		for _, entry in ipairs(collected) do
			totalPts = totalPts + (entry.curRank or 0)
		end
		if totalPts > 0 then
			summary = L["tp_points_spent"] .. ": " .. totalPts
		end
	end
	local unspent = GetUnspentPointsCount()
	if guideLiveText then
		local txt = "|cffc8c8d0" .. summary .. "|r"
		if unspent > 0 then
			txt = txt .. "\n|cff33ff66" .. L["tp_guide_unspent"] .. ": " .. unspent .. "|r"
		end
		guideLiveText:SetText(txt)
	end

	RefreshBuildButtons(guideBuildButtons, keys, selectedKey, 300)

	if guideBodyText then
		guideBodyText:SetText(BuildGuideBodyText(selectedBuild))
		local h = math.max(360, (guideBodyText:GetStringHeight() or 360) + 24)
		guideScrollChild:SetHeight(h)
	end
end

local function PositionGuideNextTo(parentFrame)
	if not parentFrame then return end
	if topStrip then
		topStrip:ClearAllPoints()
		topStrip:SetPoint("TOP", parentFrame, "TOP", 26, -34)
	end
	if guideFrame then
		local parentH = parentFrame:GetHeight() or 520
		guideFrame:SetHeight(math.max(460, math.min(600, parentH)))
		local uiRight = UIParent:GetRight() or 1280
		local frameRight = parentFrame:GetRight() or 0
		local frameLeft = parentFrame:GetLeft() or 0
		guideFrame:ClearAllPoints()
		if (frameRight + 336) <= uiRight then
			guideFrame:SetPoint("TOPLEFT", parentFrame, "TOPRIGHT", 6, 0)
		elseif frameLeft >= 326 then
			guideFrame:SetPoint("TOPRIGHT", parentFrame, "TOPLEFT", -6, 0)
		else
			guideFrame:SetPoint("TOPRIGHT", parentFrame, "TOPRIGHT", -10, -64)
		end
	end
end

function TalentProfiler:RefreshGuideVisibility()
	if not ShamanMate.db or not ShamanMate.db.profile then return end
	local p = ShamanMate.db.profile
	local allowedClass = ShamanMate:IsPlayerShaman() or not p.onlyShaman

	local talentsVisible = dockedParent and dockedParent:IsShown()
	if talentsVisible and dockedParent.TalentsFrame and not dockedParent.TalentsFrame:IsShown() then
		talentsVisible = false
	end
	if talentsVisible and dockedParent.SpellBookFrame and dockedParent.SpellBookFrame:IsShown() then
		talentsVisible = false
	end

	if talentsVisible and p.tpShowTalentGuide ~= false and allowedClass then
		CreateTopStrip()
		CreateGuidePanel()
		PositionGuideNextTo(dockedParent)
		self:RefreshGuideContent()
		topStrip:Show()
		if p.tpGuideCollapsed then
			guideFrame:Hide()
		else
			guideFrame:Show()
		end
		self:UpdateTalentOverlays()
		if C_Timer and C_Timer.After then
			C_Timer.After(0.15, function() TalentProfiler:UpdateTalentOverlays() end)
		end
		return
	end

	if topStrip then topStrip:Hide() end
	self:HideAllOverlays()

	if standaloneOpen then
		CreateGuidePanel()
		guideFrame:ClearAllPoints()
		guideFrame:SetPoint("CENTER", UIParent, "CENTER", 260, 0)
		self:RefreshGuideContent()
		guideFrame:Show()
	elseif guideFrame then
		guideFrame:Hide()
	end
end

function TalentProfiler:ToggleStandaloneGuide()
	CreateGuidePanel()
	if dockedParent and dockedParent:IsShown() then
		ShamanMate.db.profile.tpShowTalentGuide = true
		ShamanMate.db.profile.tpGuideCollapsed = not ShamanMate.db.profile.tpGuideCollapsed
		self:RefreshGuideVisibility()
		return
	end
	standaloneOpen = not (guideFrame:IsShown())
	self:RefreshGuideVisibility()
end

local function HookTalentFrame(frame)
	if not frame or hookedTalentFrames[frame] then return end
	hookedTalentFrames[frame] = true

	-- Combined PlayerSpellsFrame (Forever 16001 & Retail 11.x/12.x) holds both Spellbook and Talents:
	-- hook TalentsFrame specifically so the strip & guide never appear over the Spellbook tab.
	if frame.TalentsFrame and type(frame.TalentsFrame.HookScript) == "function" then
		local tf = frame.TalentsFrame
		tf:HookScript("OnShow", function()
			dockedParent = frame
			TalentProfiler:RefreshGuideVisibility()
		end)
		tf:HookScript("OnHide", function()
			if dockedParent == frame then
				TalentProfiler:RefreshGuideVisibility()
			end
		end)
	end

	if frame.SpellBookFrame and type(frame.SpellBookFrame.HookScript) == "function" then
		frame.SpellBookFrame:HookScript("OnShow", function()
			if dockedParent == frame then
				TalentProfiler:RefreshGuideVisibility()
			end
		end)
		frame.SpellBookFrame:HookScript("OnHide", function()
			if dockedParent == frame then
				TalentProfiler:RefreshGuideVisibility()
			end
		end)
	end

	frame:HookScript("OnShow", function(selfFrame)
		dockedParent = selfFrame
		TalentProfiler:RefreshGuideVisibility()
	end)
	frame:HookScript("OnHide", function(selfFrame)
		if dockedParent == selfFrame then
			dockedParent = nil
		end
		TalentProfiler:RefreshGuideVisibility()
	end)

	if frame:IsShown() then
		dockedParent = frame
		TalentProfiler:RefreshGuideVisibility()
	end
end

local function ScanTalentFrames()
	for _, name in ipairs(TALENT_FRAME_NAMES) do
		local f = _G[name]
		if f and type(f) == "table" and f.HookScript then
			HookTalentFrame(f)
		end
	end
end

function TalentProfiler:Initialize()
	ScanTalentFrames()

	ShamanMate:RegisterEvent("ADDON_LOADED", function(_, addonName)
		if addonName == "Blizzard_TalentUI" or addonName == "Blizzard_PlayerSpells" or addonName == "Blizzard_ClassTalentUI" then
			ScanTalentFrames()
		end
	end)

	if type(_G.hooksecurefunc) == "function" then
		if type(_G.ToggleTalentFrame) == "function" then
			_G.hooksecurefunc("ToggleTalentFrame", ScanTalentFrames)
		end
		if type(_G.TogglePlayerSpellsFrame) == "function" then
			_G.hooksecurefunc("TogglePlayerSpellsFrame", ScanTalentFrames)
		end
	end

	local function OnTalentUpdate()
		if (guideFrame and guideFrame:IsShown()) or (dockedParent and dockedParent:IsShown()) then
			TalentProfiler:RefreshGuideContent()
			TalentProfiler:UpdateTalentOverlays()
		end
	end

	ShamanMate:RegisterEvent("PLAYER_TALENT_UPDATE", OnTalentUpdate)
	ShamanMate:RegisterEvent("CHARACTER_POINTS_CHANGED", OnTalentUpdate)
	ShamanMate:RegisterEvent("SPELLS_CHANGED", OnTalentUpdate)
	if C_Traits then
		ShamanMate:RegisterEvent("TRAIT_CONFIG_UPDATED", OnTalentUpdate)
	end
	if Compat.isRetail then
		ShamanMate:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED", OnTalentUpdate)
	end
end
