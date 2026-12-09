local _, ns = ...
local ShamanMate = ns.addon
local Compat = ns.Compat
local UIStyle = ns.UIStyle
local L = LibStub("AceLocale-3.0"):GetLocale("ShamanMate", true)

local HudAlerts = {}
ns.HudAlerts = HudAlerts

local MAELSTROM_AURA_SET = { [53817] = true, [344179] = true }

-- Core Shaman cooldowns tracked on the HUD (filtered dynamically to known spells)
local HUD_COOLDOWNS = {
	{ id = 17364,  key = "stormstrike" }, -- Stormstrike
	{ id = 51505,  key = "lavaburst" },   -- Lava Burst
	{ id = 8050,   altIds = { 188389 }, key = "flameshock" }, -- Flame Shock
	{ id = 8042,   key = "earthshock" },  -- Earth Shock
	{ id = 16166,  key = "elemastery" },  -- Elemental Mastery
	{ id = 16188,  altIds = { 378081 }, key = "ns" }, -- Nature's Swiftness
}

local anchorFrame
local dragOverlay
local maelstromBox
local maelstromText
local maelstromPips = {}
local cdButtons = {}
local lastMaxStackSound = 0

local function SavePos(frame)
	if not ShamanMate.db or not ShamanMate.db.profile then return end
	local point, _, relPoint, x, y = frame:GetPoint(1)
	if point and relPoint then
		ShamanMate.db.profile.hud.pos = {
			point = point,
			relPoint = relPoint,
			x = math.floor((x or 0) + 0.5),
			y = math.floor((y or 0) + 0.5),
		}
	end
end

local function RestorePos(frame)
	local pos = ShamanMate.db and ShamanMate.db.profile and ShamanMate.db.profile.hud.pos
	frame:ClearAllPoints()
	if type(pos) == "table" and pos.point and pos.relPoint then
		frame:SetPoint(pos.point, UIParent, pos.relPoint, pos.x or 0, pos.y or 0)
	else
		frame:SetPoint("CENTER", UIParent, "CENTER", 0, -95)
	end
end

local function ResolveKnownCooldowns()
	local list = {}
	for _, entry in ipairs(HUD_COOLDOWNS) do
		local candidates = { entry.id }
		if entry.altIds then
			for _, aid in ipairs(entry.altIds) do
				candidates[#candidates + 1] = aid
			end
		end
		for _, sid in ipairs(candidates) do
			if Compat.IsSpellKnown(sid) then
				local name, icon = Compat.GetSpellInfo(sid)
				if name then
					list[#list + 1] = { id = sid, name = name, icon = icon }
					break
				end
			end
		end
	end
	return list
end

function HudAlerts:SetLocked(locked)
	if dragOverlay then dragOverlay:SetShown(not locked) end
end

local function UpdateHud()
	if not anchorFrame or not anchorFrame:IsShown() then return end
	local cfg = ShamanMate.db.profile.hud
	local now = GetTime()

	-- 1. Maelstrom Weapon Overlay
	if maelstromBox then
		if cfg.showMaelstromHud then
			local stacks = 0
			if ShamanMate.testMode then
				stacks = (math.floor(now * 2) % 6)
			else
				local mName, _, mStacks = Compat.FindPlayerBuffBySpellIDs("player", MAELSTROM_AURA_SET)
				if mName and mStacks then stacks = mStacks end
			end
			if stacks > 0 or ShamanMate.testMode then
				local capped = math.min(5, stacks)
				local isMax = stacks >= 5
				for i = 1, 5 do
					if i <= capped then
						if isMax then
							maelstromPips[i]:SetColorTexture(1.0, 0.85, 0.15, 1.0)
						else
							maelstromPips[i]:SetColorTexture(0.25, 0.85, 1.0, 0.95)
						end
					else
						maelstromPips[i]:SetColorTexture(0.12, 0.13, 0.16, 0.85)
					end
				end
				maelstromText:SetText(isMax and ("|cffffd100" .. stacks .. "★|r") or tostring(stacks))
				maelstromBox:Show()
				if isMax and cfg.maelstromSound and not ShamanMate.testMode and (now - lastMaxStackSound) > 4 then
					lastMaxStackSound = now
					if type(_G.PlaySound) == "function" and _G.SOUNDKIT and _G.SOUNDKIT.READY_CHECK then
						pcall(_G.PlaySound, _G.SOUNDKIT.READY_CHECK, "Master")
					end
				end
			else
				maelstromBox:Hide()
			end
		else
			maelstromBox:Hide()
		end
	end

	-- 2. Core Cooldown Ready Icons
	for _, btn in ipairs(cdButtons) do
		if btn:IsShown() and btn.spellID then
			if ShamanMate.testMode then
				btn.icon:SetDesaturated(false)
				btn.timer:SetText("")
				btn.readyGlow:Show()
			else
				local start, dur = Compat.GetSpellCooldown(btn.spellID)
				local rem = (dur and dur > 1.5) and (start + dur - now) or 0
				if rem > 0 then
					btn.icon:SetDesaturated(true)
					btn.timer:SetText(Compat.FormatTime(rem))
					btn.readyGlow:Hide()
				else
					btn.icon:SetDesaturated(false)
					btn.timer:SetText("")
					btn.readyGlow:SetShown(InCombatLockdown())
				end
			end
		end
	end
end

function HudAlerts:Layout()
	if not anchorFrame then return end
	local cfg = ShamanMate.db.profile.hud
	local size = cfg.iconSize or 32
	local spacing = 5

	for _, b in ipairs(cdButtons) do b:Hide() end

	local list = {}
	if cfg.showCooldowns then
		list = ResolveKnownCooldowns()
		if #list == 0 and ShamanMate.testMode then
			list = {
				{ id = 17364, icon = "Interface\\Icons\\Ability_Shaman_Stormstrike" },
				{ id = 8050,  icon = "Interface\\Icons\\Spell_Fire_FlameShock" },
				{ id = 51505, icon = "Interface\\Icons\\Spell_Shaman_LavaBurst" },
			}
		end
	end

	local count = #list
	local barW = math.max(150, count > 0 and (count * size + (count - 1) * spacing) or 150)
	anchorFrame:SetSize(barW, size + 22)

	maelstromBox:SetSize(barW, 16)
	maelstromBox:ClearAllPoints()
	maelstromBox:SetPoint("TOP", anchorFrame, "TOP", 0, 0)
	local pipW = (barW - 30 - 4 * 3) / 5
	for i = 1, 5 do
		local pip = maelstromPips[i]
		pip:SetSize(math.max(10, pipW), 10)
		pip:ClearAllPoints()
		pip:SetPoint("LEFT", maelstromBox, "LEFT", 4 + (i - 1) * (math.max(10, pipW) + 3), 0)
	end

	local startX = (barW - (count * size + math.max(0, count - 1) * spacing)) / 2
	for i, item in ipairs(list) do
		local btn = cdButtons[i]
		if not btn then
			btn = CreateFrame("Frame", nil, anchorFrame, BackdropTemplateMixin and "BackdropTemplate" or nil)
			UIStyle.ApplyBox(btn, UIStyle.COLORS.boxBg, UIStyle.COLORS.goldMuted)
			local tex = btn:CreateTexture(nil, "ARTWORK")
			tex:SetPoint("TOPLEFT", 2, -2)
			tex:SetPoint("BOTTOMRIGHT", -2, 2)
			tex:SetTexCoord(unpack(UIStyle.GetTexCoords()))
			btn.icon = tex
			local txt = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			txt:SetPoint("CENTER", 0, 0)
			UIStyle.ApplyFont(txt, 11, "OUTLINE")
			btn.timer = txt
			local glow = btn:CreateTexture(nil, "OVERLAY")
			glow:SetAllPoints(btn)
			glow:SetColorTexture(1.0, 0.85, 0.2, 0.20)
			glow:Hide()
			btn.readyGlow = glow
			cdButtons[i] = btn
		end
		btn.spellID = item.id
		btn.icon:SetTexture(item.icon or "Interface\\Icons\\Spell_Nature_Lightning")
		btn:SetSize(size, size)
		btn:ClearAllPoints()
		btn:SetPoint("BOTTOMLEFT", anchorFrame, "BOTTOMLEFT", startX + (i - 1) * (size + spacing), 0)
		btn:Show()
	end

	RestorePos(anchorFrame)
end

function HudAlerts:RefreshAll()
	if not anchorFrame then return end
	local show = ShamanMate:ShouldShowBars() and ShamanMate.db.profile.hud.enabled
	anchorFrame:SetShown(show)
	self:Layout()
	self:SetLocked(ShamanMate.db.profile.locked)
	UpdateHud()
end

function HudAlerts:Initialize()
	if anchorFrame then return end

	anchorFrame = CreateFrame("Frame", "ShamanMateHudFrame", UIParent)
	anchorFrame:SetFrameStrata("MEDIUM")
	anchorFrame:SetMovable(true)
	anchorFrame:SetClampedToScreen(true)
	RestorePos(anchorFrame)

	dragOverlay = CreateFrame("Frame", nil, anchorFrame, BackdropTemplateMixin and "BackdropTemplate" or nil)
	dragOverlay:SetPoint("TOPLEFT", -4, 18)
	dragOverlay:SetPoint("BOTTOMRIGHT", 4, -4)
	dragOverlay:SetFrameLevel(anchorFrame:GetFrameLevel() + 20)
	UIStyle.ApplyBox(dragOverlay, { 0.10, 0.08, 0.03, 0.55 }, UIStyle.COLORS.gold)
	dragOverlay:EnableMouse(true)
	dragOverlay:RegisterForDrag("LeftButton")
	dragOverlay:SetScript("OnDragStart", function() anchorFrame:StartMoving() end)
	dragOverlay:SetScript("OnDragStop", function()
		anchorFrame:StopMovingOrSizing()
		SavePos(anchorFrame)
	end)
	local dragLbl = dragOverlay:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	dragLbl:SetPoint("TOP", 0, -2)
	dragLbl:SetTextColor(1, 0.82, 0)
	dragLbl:SetText(L["drag_hud_bar"])
	UIStyle.ApplyFont(dragLbl, 10)
	dragOverlay:Hide()

	maelstromBox = CreateFrame("Frame", nil, anchorFrame, BackdropTemplateMixin and "BackdropTemplate" or nil)
	UIStyle.ApplyBox(maelstromBox, UIStyle.COLORS.boxBg, { 0.25, 0.75, 0.95, 0.85 })
	for i = 1, 5 do
		local pip = maelstromBox:CreateTexture(nil, "ARTWORK")
		pip:SetColorTexture(0.12, 0.13, 0.16, 0.85)
		maelstromPips[i] = pip
	end
	maelstromText = maelstromBox:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	maelstromText:SetPoint("RIGHT", -4, 0)
	UIStyle.ApplyFont(maelstromText, 11, "OUTLINE")
	maelstromBox:Hide()

	local accum = 0
	anchorFrame:SetScript("OnUpdate", function(_, elapsed)
		accum = accum + elapsed
		if accum >= 0.15 then
			accum = 0
			UpdateHud()
		end
	end)

	ShamanMate:RegisterEvent("UNIT_AURA", function(_, unit)
		if unit == "player" then UpdateHud() end
	end)
	ShamanMate:RegisterEvent("SPELLS_CHANGED", function() HudAlerts:RefreshAll() end)

	self:RefreshAll()
end
