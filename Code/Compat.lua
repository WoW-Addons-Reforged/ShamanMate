local _, ns = ...

local Compat = {}
ns.Compat = Compat

local _, _, _, tocVersion = GetBuildInfo()
Compat.tocVersion = tonumber(tocVersion) or 0
Compat.isRetail = Compat.tocVersion >= 100000
Compat.isForever = Compat.tocVersion >= 16000 and Compat.tocVersion < 20000
Compat.isClassicEra = Compat.tocVersion < 20000 and not Compat.isForever
Compat.isCleuRestricted = Compat.isForever or Compat.tocVersion >= 120000 or type(_G.issecretvalue) == "function"

-- Secret Value guards for Retail 12.x (Midnight) & WoW Forever (16001)
function Compat.IsSecretValue(val)
	if val == nil then return false end
	if type(_G.issecretvalue) == "function" then
		local ok, res = pcall(_G.issecretvalue, val)
		if ok and res then return true end
	end
	if type(val) == "number" then
		local ok = pcall(function() return val > -1 and val == val end)
		if not ok then return true end
	elseif type(val) == "string" then
		local ok = pcall(function() return val == "" end)
		if not ok then return true end
	end
	return false
end

function Compat.SafeNumber(val, fallback)
	if val == nil or Compat.IsSecretValue(val) then return fallback end
	local n = tonumber(val)
	return n or fallback
end

function Compat.SafeString(val, fallback)
	if val == nil or Compat.IsSecretValue(val) then return fallback end
	if type(val) == "string" then return val end
	return fallback
end

function Compat.SafeBool(val, fallback)
	if val == nil or Compat.IsSecretValue(val) then return fallback and true or false end
	local ok, res = pcall(function() return val and true or false end)
	if ok then return res end
	return fallback and true or false
end

-- Cross-expansion Spell APIs
function Compat.GetSpellInfo(spellID)
	if not spellID then return nil, nil end
	if C_Spell and type(C_Spell.GetSpellInfo) == "function" then
		local ok, info = pcall(C_Spell.GetSpellInfo, spellID)
		if ok and type(info) == "table" then
			return Compat.SafeString(info.name, nil), info.iconID
		end
	end
	if type(_G.GetSpellInfo) == "function" then
		local ok, name, _, icon = pcall(_G.GetSpellInfo, spellID)
		if ok then
			return Compat.SafeString(name, nil), icon
		end
	end
	return nil, nil
end

function Compat.GetSpellName(spellID)
	local name = Compat.GetSpellInfo(spellID)
	return name
end

function Compat.GetSpellTexture(spellID)
	if not spellID then return nil end
	if C_Spell and type(C_Spell.GetSpellTexture) == "function" then
		local ok, icon = pcall(C_Spell.GetSpellTexture, spellID)
		if ok and icon then return icon end
	end
	local _, icon = Compat.GetSpellInfo(spellID)
	return icon
end

function Compat.GetSpellCooldown(spellID)
	if not spellID then return 0, 0 end
	if C_Spell and type(C_Spell.GetSpellCooldown) == "function" then
		local ok, info = pcall(C_Spell.GetSpellCooldown, spellID)
		if ok and type(info) == "table" then
			local start = Compat.SafeNumber(info.startTime, nil)
			local dur = Compat.SafeNumber(info.duration, nil)
			if start and dur then
				return start, dur
			end
			return 0, 0
		end
	end
	if type(_G.GetSpellCooldown) == "function" then
		local ok, start, dur = pcall(_G.GetSpellCooldown, spellID)
		if ok then
			local s = Compat.SafeNumber(start, nil)
			local d = Compat.SafeNumber(dur, nil)
			if s and d then
				return s, d
			end
		end
	end
	return 0, 0
end

local knownSpellNameCache = nil
local knownSpellListCache = nil

function Compat.InvalidateSpellbookCache()
	knownSpellNameCache = nil
	knownSpellListCache = nil
end

function Compat.IsSpellPassive(spellID)
	if not spellID then return false end
	if C_Spell and type(C_Spell.IsSpellPassive) == "function" then
		local ok, passive = pcall(C_Spell.IsSpellPassive, spellID)
		if ok then return Compat.SafeBool(passive, false) end
	end
	if type(_G.IsPassiveSpell) == "function" then
		local ok, passive = pcall(_G.IsPassiveSpell, spellID)
		if ok then return Compat.SafeBool(passive, false) end
	end
	return false
end

local function BuildSpellbookCache()
	local nameMap = {}
	local list = {}
	local seen = {}

	local function addSpell(spellID, sName, sIcon)
		if not sName or sName == "" or seen[sName] then return end
		if spellID and Compat.IsSpellPassive(spellID) then return end
		seen[sName] = true
		nameMap[sName] = spellID or true
		list[#list + 1] = {
			id = spellID,
			name = sName,
			icon = sIcon or (spellID and Compat.GetSpellTexture(spellID)),
		}
	end

	if C_SpellBook and type(C_SpellBook.GetNumSpellBookSkillLines) == "function"
		and type(C_SpellBook.GetSpellBookSkillLineInfo) == "function"
		and type(C_SpellBook.GetSpellBookItemInfo) == "function"
	then
		local numLines = C_SpellBook.GetNumSpellBookSkillLines() or 0
		local bank = (Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player) or 0
		for i = 1, numLines do
			local okLine, info = pcall(C_SpellBook.GetSpellBookSkillLineInfo, i)
			if okLine and type(info) == "table" and not info.offSpecID then
				local offset = info.itemIndexOffset or 0
				local count = info.numSpellBookItems or 0
				for slot = offset + 1, offset + count do
					local okItem, item = pcall(C_SpellBook.GetSpellBookItemInfo, slot, bank)
					if okItem and type(item) == "table" and item.spellID and not item.isPassive then
						local sid = Compat.SafeNumber(item.spellID, nil)
						if sid then
							local sName, sIcon = Compat.GetSpellInfo(sid)
							addSpell(sid, sName, item.iconID or sIcon)
						end
					end
				end
			end
		end
	elseif type(_G.GetNumSpellTabs) == "function" and type(_G.GetSpellTabInfo) == "function" then
		local numTabs = _G.GetNumSpellTabs() or 0
		local bookType = _G.BOOKTYPE_SPELL or "spell"
		for t = 1, numTabs do
			local _, _, offset, numSlots = _G.GetSpellTabInfo(t)
			if offset and numSlots then
				for slot = offset + 1, offset + numSlots do
					local sName
					if type(_G.GetSpellBookItemName) == "function" then
						sName = Compat.SafeString(_G.GetSpellBookItemName(slot, bookType), nil)
					end
					if sName and sName ~= "" then
						local spellID
						if type(_G.GetSpellBookItemInfo) == "function" then
							local spellType, sid = _G.GetSpellBookItemInfo(slot, bookType)
							if spellType == "SPELL" then
								spellID = Compat.SafeNumber(sid, nil)
							end
						end
						if spellID then
							addSpell(spellID, sName, Compat.GetSpellTexture(spellID))
						end
					end
				end
			end
		end
	end

	knownSpellNameCache = nameMap
	knownSpellListCache = list
	return nameMap
end

function Compat.GetKnownSpellbookEntries()
	if not knownSpellListCache then
		BuildSpellbookCache()
	end
	return knownSpellListCache or {}
end

function Compat.IsSpellNameKnown(spellName)
	if not spellName or spellName == "" then return false end
	local cache = knownSpellNameCache or BuildSpellbookCache()
	return cache[spellName] ~= nil
end

function Compat.IsSpellKnown(spellID)
	if not spellID then return false end
	if C_SpellBook and type(C_SpellBook.IsSpellKnown) == "function" then
		local ok, known = pcall(C_SpellBook.IsSpellKnown, spellID)
		if ok and known then return true end
	end
	if type(_G.IsPlayerSpell) == "function" then
		local ok, known = pcall(_G.IsPlayerSpell, spellID)
		if ok and known then return true end
	end
	if type(_G.IsSpellKnown) == "function" then
		local ok, known = pcall(_G.IsSpellKnown, spellID)
		if ok and known then return true end
	end
	local spellName = Compat.GetSpellName(spellID)
	if spellName and Compat.IsSpellNameKnown(spellName) then
		return true
	end
	return false
end

function Compat.GetItemCount(itemID)
	if not itemID then return 0 end
	if C_Item and type(C_Item.GetItemCount) == "function" then
		local ok, count = pcall(C_Item.GetItemCount, itemID)
		if ok then return Compat.SafeNumber(count, 0) or 0 end
	end
	if type(_G.GetItemCount) == "function" then
		local ok, count = pcall(_G.GetItemCount, itemID)
		if ok then return Compat.SafeNumber(count, 0) or 0 end
	end
	return 0
end

function Compat.GetAddOnVersion(addonName)
	local ver = ""
	if C_AddOns and type(C_AddOns.GetAddOnMetadata) == "function" then
		ver = C_AddOns.GetAddOnMetadata(addonName, "Version") or ""
	elseif type(_G.GetAddOnMetadata) == "function" then
		ver = _G.GetAddOnMetadata(addonName, "Version") or ""
	end
	if ver == "" or string.find(ver, "@", 1, true) then
		return "1.0.0"
	end
	return ver
end

-- Cross-expansion Buff lookup on a unit (matches by spellIDSet OR localized spellNameSet for Forever/Classic ranks)
function Compat.FindPlayerBuffBySpellIDs(unit, spellIDSet, spellNameSet)
	if not unit or (not spellIDSet and not spellNameSet) then return nil end
	if C_UnitAuras and type(C_UnitAuras.GetAuraDataByIndex) == "function" then
		for i = 1, 40 do
			local ok, aura = pcall(C_UnitAuras.GetAuraDataByIndex, unit, i, "HELPFUL")
			if not ok or not aura then break end
			local sid = Compat.SafeNumber(aura.spellId, nil)
			local sname = Compat.SafeString(aura.name, "")
			if (sid and spellIDSet and spellIDSet[sid]) or (sname ~= "" and spellNameSet and spellNameSet[sname]) then
				return sname,
					aura.icon,
					Compat.SafeNumber(aura.applications, 0) or 0,
					Compat.SafeNumber(aura.duration, 0) or 0,
					Compat.SafeNumber(aura.expirationTime, 0) or 0,
					sid
			end
		end
		return nil
	end
	if type(_G.UnitBuff) == "function" then
		for i = 1, 40 do
			local ok, name, icon, count, _, duration, expirationTime, _, _, _, sid = pcall(_G.UnitBuff, unit, i)
			if not ok or not name then break end
			local cleanSid = Compat.SafeNumber(sid, nil)
			local cleanName = Compat.SafeString(name, "")
			if (cleanSid and spellIDSet and spellIDSet[cleanSid]) or (cleanName ~= "" and spellNameSet and spellNameSet[cleanName]) then
				return cleanName,
					icon,
					Compat.SafeNumber(count, 0) or 0,
					Compat.SafeNumber(duration, 0) or 0,
					Compat.SafeNumber(expirationTime, 0) or 0,
					cleanSid
			end
		end
	end
	return nil
end

function Compat.FormatTime(seconds)
	if not seconds or seconds <= 0 then return "" end
	if seconds >= 3600 then
		return format("%dh", math.floor(seconds / 3600 + 0.5))
	elseif seconds >= 60 then
		return format("%dm", math.floor(seconds / 60 + 0.5))
	elseif seconds >= 10 then
		return format("%d", math.floor(seconds + 0.5))
	else
		return format("%.1f", seconds)
	end
end
