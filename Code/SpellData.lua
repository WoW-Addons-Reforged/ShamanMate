local _, ns = ...
local Compat = ns.Compat

local SpellData = {}
ns.SpellData = SpellData

-- Standard WoW Totem slot constants (1=Fire, 2=Earth, 3=Water, 4=Air)
SpellData.SLOT_FIRE  = _G.FIRE_TOTEM_SLOT  or 1
SpellData.SLOT_EARTH = _G.EARTH_TOTEM_SLOT or 2
SpellData.SLOT_WATER = _G.WATER_TOTEM_SLOT or 3
SpellData.SLOT_AIR   = _G.AIR_TOTEM_SLOT   or 4

SpellData.ELEMENTS = {
	{ slot = SpellData.SLOT_FIRE,  key = "fire",  color = { 1.00, 0.42, 0.14, 1.0 }, fallbackIcon = "Interface\\Icons\\Spell_Fire_SearingTotem" },
	{ slot = SpellData.SLOT_EARTH, key = "earth", color = { 0.78, 0.56, 0.24, 1.0 }, fallbackIcon = "Interface\\Icons\\Spell_Nature_StoneSkinTotem" },
	{ slot = SpellData.SLOT_WATER, key = "water", color = { 0.22, 0.62, 1.00, 1.0 }, fallbackIcon = "Interface\\Icons\\INV_Spear_04" },
	{ slot = SpellData.SLOT_AIR,   key = "air",   color = { 0.45, 0.88, 1.00, 1.0 }, fallbackIcon = "Interface\\Icons\\Spell_Nature_Windfury" },
}

-- Multi-flavor Totem catalog grouped by WoW totem slot.
-- Each entry uses canonical base spellID + optional pulse interval (in seconds) and alternate IDs across expansions.
SpellData.TOTEMS = {
	[SpellData.SLOT_FIRE] = {
		{ id = 3599,   pulse = 2.2 }, -- Searing Totem
		{ id = 8190,   pulse = 2.0 }, -- Magma Totem
		{ id = 1535,   pulse = 4.0 }, -- Fire Nova Totem
		{ id = 8227 },                -- Flametongue Totem
		{ id = 8181 },                -- Frost Resistance Totem
		{ id = 30706 },               -- Totem of Wrath
		{ id = 2894 },                -- Fire Elemental Totem
		{ id = 192222, pulse = 1.0 }, -- Liquid Magma Totem (Retail)
		{ id = 444995 },              -- Surging Totem (Retail)
		{ id = 204331 },              -- Counterstrike Totem (PvP)
	},
	[SpellData.SLOT_EARTH] = {
		{ id = 8075 },                -- Strength of Earth Totem
		{ id = 8071 },                -- Stoneskin Totem (Classic)
		{ id = 383017 },              -- Stoneskin Totem (Retail)
		{ id = 8143,   pulse = 3.0 }, -- Tremor Totem
		{ id = 2484,   pulse = 3.0 }, -- Earthbind Totem
		{ id = 5730,   pulse = 2.0 }, -- Stoneclaw Totem
		{ id = 2062 },                -- Earth Elemental Totem
		{ id = 51485 },               -- Earthgrab Totem (MoP/Retail)
		{ id = 198838 },              -- Earthen Wall Totem (Retail)
		{ id = 108270 },              -- Stone Bulwark Totem
		{ id = 207399 },              -- Ancestral Protection Totem
	},
	[SpellData.SLOT_WATER] = {
		{ id = 5394,   pulse = 2.0 }, -- Healing Stream Totem
		{ id = 5675,   pulse = 2.0 }, -- Mana Spring Totem
		{ id = 16190,  pulse = 3.0 }, -- Mana Tide Totem (Classic)
		{ id = 16191,  pulse = 3.0 }, -- Mana Tide Totem (Retail)
		{ id = 8166,   pulse = 5.0 }, -- Poison Cleansing Totem (Classic)
		{ id = 8170,   pulse = 5.0 }, -- Disease Cleansing / Cleansing Totem
		{ id = 8184 },                -- Fire Resistance Totem
		{ id = 108280, pulse = 2.0 }, -- Healing Tide Totem (MoP/Retail)
		{ id = 157153 },              -- Cloudburst Totem (Retail)
		{ id = 383013, pulse = 3.0 }, -- Poison Cleansing Totem (Retail)
		{ id = 383019 },              -- Mana Spring Totem (Retail)
	},
	[SpellData.SLOT_AIR] = {
		{ id = 8512,   isWindfury = true }, -- Windfury Totem
		{ id = 8835 },                      -- Grace of Air Totem
		{ id = 3738 },                      -- Wrath of Air Totem
		{ id = 8177 },                      -- Grounding Totem (Classic)
		{ id = 204336 },                    -- Grounding Totem (PvP/Retail)
		{ id = 10595 },                     -- Nature Resistance Totem
		{ id = 25908 },                     -- Tranquil Air Totem
		{ id = 15107 },                     -- Windwall Totem
		{ id = 6495 },                      -- Sentry Totem
		{ id = 192058 },                    -- Capacitor Totem (Retail)
		{ id = 108269 },                    -- Capacitor Totem (MoP)
		{ id = 98008 },                     -- Spirit Link Totem
		{ id = 192077 },                    -- Wind Rush Totem (Retail)
		{ id = 204330 },                    -- Skyfury Totem
		{ id = 462854 },                    -- Skyfury (Midnight/TWW)
		{ id = 355580 },                    -- Static Field Totem (Retail)
	},
}

-- Totemic Recall / Totemic Projection
SpellData.RECALL_SPELLS = { 36936, 108285, 108287 }

-- Weapon Imbue spells across Classic, TBC, Wrath, Cata, MoP, Forever & Retail Midnight
SpellData.WEAPON_IMBUES = {
	{ id = 8232,   altIds = { 33757 } },  -- Windfury Weapon
	{ id = 8024,   altIds = { 318038 } }, -- Flametongue Weapon
	{ id = 8017,   altIds = { 193786 } }, -- Rockbiter Weapon
	{ id = 8033,   altIds = { 196834 } }, -- Frostbrand Weapon
	{ id = 51730,  altIds = { 382021 } }, -- Earthliving Weapon
	{ id = 462757 },                      -- Thunderstrike Ward (Midnight/TWW)
	{ id = 457481 },                      -- Tidecaller's Guard (Midnight/TWW)
}

-- Shield spells (with all rank/expansion IDs for aura matching)
SpellData.SHIELDS = {
	{ id = 324,    matchIds = { 324, 325, 905, 945, 8134, 10431, 10432, 25469, 25472, 49280, 49281, 192106 } }, -- Lightning Shield
	{ id = 24398,  altIds = { 52127 }, matchIds = { 24398, 24399, 33736, 52127, 57960 } },                      -- Water Shield
	{ id = 974,    matchIds = { 974, 32593, 32594, 49283, 49284, 383648 } },                                    -- Earth Shield
}

SpellData.REINCARNATION_SPELL = 20608
SpellData.ANKH_ITEM_ID = 17030

-- Builds a lookup table of spellID -> true for all shield aura IDs
SpellData.SHIELD_AURA_SET = {}
for _, s in ipairs(SpellData.SHIELDS) do
	if s.matchIds then
		for _, mid in ipairs(s.matchIds) do
			SpellData.SHIELD_AURA_SET[mid] = true
		end
	end
end

-- Heuristic element classifier for dynamically discovered Forever / Midnight totems not yet in the static table
local function GuessTotemSlotByName(spellName)
	local s = string.lower(spellName or "")
	if string.find(s, "fire", 1, true) or string.find(s, "feuer", 1, true)
		or string.find(s, "magma", 1, true) or string.find(s, "flam", 1, true)
		or string.find(s, "searing", 1, true) or string.find(s, "verbrenn", 1, true)
		or string.find(s, "nova", 1, true) or string.find(s, "surging", 1, true)
		or string.find(s, "wogend", 1, true) or string.find(s, "wrath", 1, true)
	then
		return SpellData.SLOT_FIRE
	end
	if string.find(s, "earth", 1, true) or string.find(s, "erd", 1, true)
		or string.find(s, "stone", 1, true) or string.find(s, "stein", 1, true)
		or string.find(s, "tremor", 1, true) or string.find(s, "beben", 1, true)
		or string.find(s, "bulwark", 1, true) or string.find(s, "bollwerk", 1, true)
		or string.find(s, "ancestral", 1, true) or string.find(s, "ahnen", 1, true)
	then
		return SpellData.SLOT_EARTH
	end
	if string.find(s, "water", 1, true) or string.find(s, "wasser", 1, true)
		or string.find(s, "heal", 1, true) or string.find(s, "heil", 1, true)
		or string.find(s, "mana", 1, true) or string.find(s, "tide", 1, true)
		or string.find(s, "flut", 1, true) or string.find(s, "poison", 1, true)
		or string.find(s, "gift", 1, true) or string.find(s, "disease", 1, true)
		or string.find(s, "krank", 1, true) or string.find(s, "cleans", 1, true)
		or string.find(s, "reinig", 1, true) or string.find(s, "cloud", 1, true)
		or string.find(s, "wolken", 1, true)
	then
		return SpellData.SLOT_WATER
	end
	return SpellData.SLOT_AIR
end

-- Returns known totems for a given element slot (static catalog + dynamic spellbook auto-discovery for Forever/Midnight)
function SpellData.GetKnownTotems(slot)
	local entries = SpellData.TOTEMS[slot] or {}
	local known = {}
	local seenNames = {}
	for _, entry in ipairs(entries) do
		local name, icon = Compat.GetSpellInfo(entry.id)
		if name and not seenNames[name] and Compat.IsSpellKnown(entry.id) then
			seenNames[name] = true
			known[#known + 1] = {
				id = entry.id,
				name = name,
				icon = icon,
				pulse = entry.pulse,
				isWindfury = entry.isWindfury,
			}
		end
	end

	-- Dynamic discovery: include any active non-passive spell containing "Totem" in the player's spellbook
	for _, sb in ipairs(Compat.GetKnownSpellbookEntries()) do
		if sb.name and not seenNames[sb.name] and string.find(string.lower(sb.name), "totem", 1, true) then
			if not SpellData.IsRecallSpell(sb.id) then
				local catalogSlot = SpellData.FindTotemBySpell(sb.id, sb.name)
				local targetSlot = catalogSlot or GuessTotemSlotByName(sb.name)
				if targetSlot == slot then
					seenNames[sb.name] = true
					known[#known + 1] = {
						id = sb.id,
						name = sb.name,
						icon = sb.icon,
						pulse = SpellData.GetPulseForTotemName(sb.name),
						isWindfury = SpellData.IsWindfuryTotemName(sb.name),
					}
				end
			end
		end
	end
	return known
end

function SpellData.GetPulseForTotemName(totemName)
	if not totemName or totemName == "" then return nil end
	for _, list in pairs(SpellData.TOTEMS) do
		for _, entry in ipairs(list) do
			if entry.pulse then
				local sName = Compat.GetSpellName(entry.id)
				if sName and sName == totemName then
					return entry.pulse
				end
			end
		end
	end
	return nil
end

function SpellData.IsWindfuryTotemName(totemName)
	if not totemName or totemName == "" then return false end
	local wfName = Compat.GetSpellName(8512)
	return wfName ~= nil and totemName == wfName
end

-- Looks up a totem entry by spellID or localized spell name (returns slot, entry)
function SpellData.FindTotemBySpell(spellID, spellName)
	local lookupName = spellName or (spellID and Compat.GetSpellName(spellID))
	for slot, list in pairs(SpellData.TOTEMS) do
		for _, entry in ipairs(list) do
			if spellID and entry.id == spellID then
				return slot, entry
			end
			if lookupName then
				local sName = Compat.GetSpellName(entry.id)
				if sName and sName == lookupName then
					return slot, entry
				end
			end
		end
	end
	return nil, nil
end

function SpellData.IsRecallSpell(spellID)
	if not spellID then return false end
	for _, sid in ipairs(SpellData.RECALL_SPELLS) do
		if sid == spellID then return true end
	end
	return false
end

function SpellData.GetKnownRecallSpell()
	for _, sid in ipairs(SpellData.RECALL_SPELLS) do
		if Compat.IsSpellKnown(sid) then
			local name, icon = Compat.GetSpellInfo(sid)
			if name then
				return sid, name, icon
			end
		end
	end
	return nil, nil, nil
end

function SpellData.GetKnownWeaponImbues()
	local known = {}
	local seen = {}
	for _, entry in ipairs(SpellData.WEAPON_IMBUES) do
		local candidates = { entry.id }
		if entry.altIds then
			for _, aid in ipairs(entry.altIds) do
				candidates[#candidates + 1] = aid
			end
		end
		for _, sid in ipairs(candidates) do
			if Compat.IsSpellKnown(sid) then
				local name, icon = Compat.GetSpellInfo(sid)
				if name and not seen[name] then
					seen[name] = true
					known[#known + 1] = { id = sid, name = name, icon = icon }
					break
				end
			end
		end
	end
	return known
end

function SpellData.GetKnownShields()
	local known = {}
	local seen = {}
	for _, entry in ipairs(SpellData.SHIELDS) do
		local candidates = { entry.id }
		if entry.altIds then
			for _, aid in ipairs(entry.altIds) do
				candidates[#candidates + 1] = aid
			end
		end
		for _, sid in ipairs(candidates) do
			if Compat.IsSpellKnown(sid) then
				local name, icon = Compat.GetSpellInfo(sid)
				if name and not seen[name] then
					seen[name] = true
					known[#known + 1] = { id = sid, name = name, icon = icon }
					break
				end
			end
		end
	end
	return known
end
