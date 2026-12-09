local _, ns = ...
local ShamanMate = ns.addon
local Compat = ns.Compat
local SpellData = ns.SpellData
local L = LibStub("AceLocale-3.0"):GetLocale("ShamanMate", true)

local RaidTotems = {}
ns.RaidTotems = RaidTotems

local COMM_PREFIX = "SHAMANMATE"

local function ShortName(name)
	if type(name) ~= "string" then return "" end
	return string.match(name, "^([^%-]+)") or name
end

local function BuildTotemDropdownValues(slot)
	local out = { [0] = L["raid_none"] }
	for _, entry in ipairs(SpellData.TOTEMS[slot] or {}) do
		local name = Compat.GetSpellName(entry.id)
		if name and not out[entry.id] then
			out[entry.id] = name
		end
	end
	return out
end

function RaidTotems:GetRaidShamans()
	local shamans = {}
	local seen = {}
	local myName = ShortName(UnitName("player") or "")

	if IsInRaid and IsInRaid() and type(_G.GetNumGroupMembers) == "function" and type(_G.GetRaidRosterInfo) == "function" then
		local count = _G.GetNumGroupMembers() or 0
		for i = 1, count do
			local name, _, subgroup, _, _, classFile = _G.GetRaidRosterInfo(i)
			if name and classFile == "SHAMAN" then
				local short = ShortName(name)
				if not seen[short] then
					seen[short] = true
					shamans[#shamans + 1] = { name = short, group = subgroup or 1 }
				end
			end
		end
	elseif IsInGroup and IsInGroup() then
		if ShamanMate:IsPlayerShaman() and myName ~= "" then
			seen[myName] = true
			shamans[#shamans + 1] = { name = myName, group = 1 }
		end
		for i = 1, 4 do
			local u = "party" .. i
			if UnitExists(u) then
				local _, cls = UnitClass(u)
				if cls == "SHAMAN" then
					local short = ShortName(UnitName(u) or "")
					if short ~= "" and not seen[short] then
						seen[short] = true
						shamans[#shamans + 1] = { name = short, group = 1 }
					end
				end
			end
		end
	elseif ShamanMate:IsPlayerShaman() and myName ~= "" then
		shamans[1] = { name = myName, group = 1 }
	end

	table.sort(shamans, function(a, b)
		if a.group ~= b.group then return a.group < b.group end
		return a.name < b.name
	end)
	return shamans
end

function RaidTotems:GetAssignment(shamanName)
	local p = ShamanMate.db.profile
	p.raidAssignments = p.raidAssignments or {}
	if type(p.raidAssignments[shamanName]) ~= "table" then
		p.raidAssignments[shamanName] = { [1] = 0, [2] = 0, [3] = 0, [4] = 0 }
	end
	return p.raidAssignments[shamanName]
end

function RaidTotems:BroadcastAssignment(shamanName)
	if not (IsInGroup and IsInGroup()) then return end
	local send = (C_ChatInfo and C_ChatInfo.SendAddonMessage) or _G.SendAddonMessage
	if type(send) ~= "function" then return end
	local a = self:GetAssignment(shamanName)
	local payload = format("ASSIGN|%s|%d|%d|%d|%d", shamanName, a[1] or 0, a[2] or 0, a[3] or 0, a[4] or 0)
	local channel = (IsInRaid and IsInRaid()) and "RAID" or "PARTY"
	pcall(send, COMM_PREFIX, payload, channel)
end

function RaidTotems:ApplyMyAssignmentToRaidSet()
	local myName = ShortName(UnitName("player") or "")
	if myName == "" then return end
	local a = self:GetAssignment(myName)
	local p = ShamanMate.db.profile
	p.sets.Raid = p.sets.Raid or {}
	local applied = false
	for slot = 1, 4 do
		if a[slot] and a[slot] > 0 then
			p.sets.Raid[slot] = a[slot]
			applied = true
		end
	end
	if applied then
		ShamanMate:SelectTotemSet("Raid")
		ShamanMate:Print(L["raid_applied_self"])
	else
		ShamanMate:Print(L["raid_no_self_assign"])
	end
end

function RaidTotems:AnnounceToChat()
	local sendChat = (C_ChatInfo and C_ChatInfo.SendChatMessage) or _G.SendChatMessage
	if type(sendChat) ~= "function" then return end
	if InCombatLockdown() then
		ShamanMate:Print(L["raid_announce_combat"])
		return
	end
	local channel = (IsInRaid and IsInRaid()) and "RAID" or ((IsInGroup and IsInGroup()) and "PARTY" or nil)
	if not channel then
		ShamanMate:Print(L["raid_not_in_group"])
		return
	end
	local shamans = self:GetRaidShamans()
	pcall(sendChat, "[ShamanMate] " .. L["raid_announce_header"], channel)
	for _, sh in ipairs(shamans) do
		local a = self:GetAssignment(sh.name)
		local names = {}
		for slot = 1, 4 do
			if a[slot] and a[slot] > 0 then
				local sn = Compat.GetSpellName(a[slot])
				if sn then names[#names + 1] = sn end
			end
		end
		if #names > 0 then
			pcall(sendChat, format("G%d %s: %s", sh.group, sh.name, table.concat(names, ", ")), channel)
		end
	end
end

function RaidTotems:GetOptionsGroup()
	local args = {
		controls = {
			order = 1,
			type = "group",
			inline = true,
			name = L["section_raid_controls"],
			args = {
				desc = {
					order = 1,
					type = "description",
					fontSize = "medium",
					name = L["raid_desc"] .. "\n",
				},
				applySelf = {
					order = 2,
					type = "execute",
					width = 1.4,
					name = L["raid_apply_btn"],
					func = function() RaidTotems:ApplyMyAssignmentToRaidSet() end,
				},
				announce = {
					order = 3,
					type = "execute",
					width = 1.4,
					name = L["raid_announce_btn"],
					func = function() RaidTotems:AnnounceToChat() end,
				},
			},
		},
	}

	local shamans = self:GetRaidShamans()
	if #shamans == 0 then
		args.empty = {
			order = 10,
			type = "description",
			fontSize = "medium",
			name = "\n|cff9999a8" .. L["raid_no_shamans"] .. "|r",
		}
	else
		for idx, sh in ipairs(shamans) do
			local shName = sh.name
			args["sh_" .. idx] = {
				order = 10 + idx,
				type = "group",
				inline = true,
				name = format("|cff0070de%s|r  |cff888894(G%d)|r", shName, sh.group),
				args = {
					fire = {
						order = 1,
						type = "select",
						width = 1.35,
						name = "|cffff6b24" .. L["element_fire"] .. "|r",
						values = function() return BuildTotemDropdownValues(SpellData.SLOT_FIRE) end,
						get = function() return RaidTotems:GetAssignment(shName)[1] end,
						set = function(_, v)
							RaidTotems:GetAssignment(shName)[1] = v
							RaidTotems:BroadcastAssignment(shName)
						end,
					},
					earth = {
						order = 2,
						type = "select",
						width = 1.35,
						name = "|cffc78f3d" .. L["element_earth"] .. "|r",
						values = function() return BuildTotemDropdownValues(SpellData.SLOT_EARTH) end,
						get = function() return RaidTotems:GetAssignment(shName)[2] end,
						set = function(_, v)
							RaidTotems:GetAssignment(shName)[2] = v
							RaidTotems:BroadcastAssignment(shName)
						end,
					},
					water = {
						order = 3,
						type = "select",
						width = 1.35,
						name = "|cff389eff" .. L["element_water"] .. "|r",
						values = function() return BuildTotemDropdownValues(SpellData.SLOT_WATER) end,
						get = function() return RaidTotems:GetAssignment(shName)[3] end,
						set = function(_, v)
							RaidTotems:GetAssignment(shName)[3] = v
							RaidTotems:BroadcastAssignment(shName)
						end,
					},
					air = {
						order = 4,
						type = "select",
						width = 1.35,
						name = "|cff73e0ff" .. L["element_air"] .. "|r",
						values = function() return BuildTotemDropdownValues(SpellData.SLOT_AIR) end,
						get = function() return RaidTotems:GetAssignment(shName)[4] end,
						set = function(_, v)
							RaidTotems:GetAssignment(shName)[4] = v
							RaidTotems:BroadcastAssignment(shName)
						end,
					},
				},
			}
		end
	end

	return {
		order = 6,
		type = "group",
		name = L["group_raid"],
		args = args,
	}
end

function RaidTotems:Initialize()
	if C_ChatInfo and type(C_ChatInfo.RegisterAddonMessagePrefix) == "function" then
		pcall(C_ChatInfo.RegisterAddonMessagePrefix, COMM_PREFIX)
	end
	ShamanMate:RegisterEvent("CHAT_MSG_ADDON", function(_, prefix, msg)
		if Compat.IsSecretValue(prefix) or Compat.IsSecretValue(msg) or prefix ~= COMM_PREFIX then return end
		local kind, target, s1, s2, s3, s4 = strsplit("|", msg)
		if kind == "ASSIGN" and target and target ~= "" then
			local a = RaidTotems:GetAssignment(target)
			a[1] = tonumber(s1) or 0
			a[2] = tonumber(s2) or 0
			a[3] = tonumber(s3) or 0
			a[4] = tonumber(s4) or 0
			LibStub("AceConfigRegistry-3.0"):NotifyChange("ShamanMate Options")
		end
	end)
	ShamanMate:RegisterEvent("GROUP_ROSTER_UPDATE", function()
		LibStub("AceConfigRegistry-3.0"):NotifyChange("ShamanMate Options")
	end)
end
