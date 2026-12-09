local _, ns = ...
local ShamanMate = ns.addon
local Compat = ns.Compat
local UIStyle = ns.UIStyle
local L = LibStub("AceLocale-3.0"):GetLocale("ShamanMate", true)

local ProcTracker = {}
ns.ProcTracker = ProcTracker

-- Known Windfury & Lightning Overload proc spell IDs across Classic / TBC / Wrath / Forever / Retail
local WINDFURY_IDS = { [25504] = true, [33750] = true, [8516] = true, [10608] = true, [10610] = true, [25584] = true }
local OVERLOAD_IDS = { [45284] = true, [45297] = true, [285452] = true, [285466] = true }

local widgetFrame
local dragOverlay
local wfText, olText

ProcTracker.stats = {
	wfSession = 0,
	wfCombat = 0,
	olSession = 0,
	olCombat = 0,
}

local function SavePos(frame)
	if not ShamanMate.db or not ShamanMate.db.profile then return end
	local point, _, relPoint, x, y = frame:GetPoint(1)
	if point and relPoint then
		ShamanMate.db.profile.hud.procPos = {
			point = point,
			relPoint = relPoint,
			x = math.floor((x or 0) + 0.5),
			y = math.floor((y or 0) + 0.5),
		}
	end
end

local function RestorePos(frame)
	local pos = ShamanMate.db and ShamanMate.db.profile and ShamanMate.db.profile.hud.procPos
	frame:ClearAllPoints()
	if type(pos) == "table" and pos.point and pos.relPoint then
		frame:SetPoint(pos.point, UIParent, pos.relPoint, pos.x or 0, pos.y or 0)
	else
		frame:SetPoint("CENTER", UIParent, "CENTER", 200, -160)
	end
end

function ProcTracker:UpdateDisplay()
	if not widgetFrame then return end
	local s = self.stats
	if wfText then
		wfText:SetText(format("|cff73e0ffWF:|r %d |cff888894(%d)|r", s.wfCombat, s.wfSession))
	end
	if olText then
		olText:SetText(format("|cffffd100OL:|r %d |cff888894(%d)|r", s.olCombat, s.olSession))
	end
end

function ProcTracker:ResetStats()
	self.stats.wfSession = 0
	self.stats.wfCombat = 0
	self.stats.olSession = 0
	self.stats.olCombat = 0
	self:UpdateDisplay()
end

function ProcTracker:SetLocked(locked)
	if dragOverlay then dragOverlay:SetShown(not locked) end
end

function ProcTracker:RefreshAll()
	if not widgetFrame then return end
	local show = ShamanMate:ShouldShowBars() and ShamanMate.db.profile.hud.showProcCounter
	widgetFrame:SetShown(show)
	self:SetLocked(ShamanMate.db.profile.locked)
	self:UpdateDisplay()
end

function ProcTracker:Initialize()
	if widgetFrame then return end

	widgetFrame = CreateFrame("Frame", "ShamanMateProcFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
	widgetFrame:SetSize(148, 42)
	widgetFrame:SetFrameStrata("MEDIUM")
	widgetFrame:SetMovable(true)
	widgetFrame:SetClampedToScreen(true)
	UIStyle.ApplyBox(widgetFrame, UIStyle.COLORS.boxBg, UIStyle.COLORS.goldMuted)
	RestorePos(widgetFrame)

	widgetFrame:EnableMouse(true)
	widgetFrame:SetScript("OnMouseUp", function(_, button)
		if button == "RightButton" then
			ProcTracker:ResetStats()
			ShamanMate:Print(L["proc_stats_reset"])
		end
	end)
	widgetFrame:SetScript("OnEnter", function(frame)
		if not GameTooltip then return end
		GameTooltip:SetOwner(frame, "ANCHOR_TOP")
		GameTooltip:AddLine(L["proc_counter_title"], 1, 0.82, 0)
		GameTooltip:AddLine(L["proc_counter_hint"], 0.85, 0.85, 0.90)
		GameTooltip:Show()
	end)
	widgetFrame:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)

	wfText = widgetFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	wfText:SetPoint("TOPLEFT", 8, -6)
	UIStyle.ApplyFont(wfText, 11, "OUTLINE")

	olText = widgetFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	olText:SetPoint("BOTTOMLEFT", 8, 6)
	UIStyle.ApplyFont(olText, 11, "OUTLINE")

	dragOverlay = CreateFrame("Frame", nil, widgetFrame, BackdropTemplateMixin and "BackdropTemplate" or nil)
	dragOverlay:SetPoint("TOPLEFT", -3, 16)
	dragOverlay:SetPoint("BOTTOMRIGHT", 3, -3)
	dragOverlay:SetFrameLevel(widgetFrame:GetFrameLevel() + 20)
	UIStyle.ApplyBox(dragOverlay, { 0.10, 0.08, 0.03, 0.55 }, UIStyle.COLORS.gold)
	dragOverlay:EnableMouse(true)
	dragOverlay:RegisterForDrag("LeftButton")
	dragOverlay:SetScript("OnDragStart", function() widgetFrame:StartMoving() end)
	dragOverlay:SetScript("OnDragStop", function()
		widgetFrame:StopMovingOrSizing()
		SavePos(widgetFrame)
	end)
	local dragLbl = dragOverlay:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	dragLbl:SetPoint("TOP", 0, -2)
	dragLbl:SetTextColor(1, 0.82, 0)
	dragLbl:SetText(L["drag_proc_bar"])
	UIStyle.ApplyFont(dragLbl, 10)
	dragOverlay:Hide()

	-- Reset per-fight counters on combat start
	ShamanMate:RegisterEvent("PLAYER_REGEN_DISABLED", function()
		ProcTracker.stats.wfCombat = 0
		ProcTracker.stats.olCombat = 0
		ProcTracker:UpdateDisplay()
	end)

	-- Track procs safely via UNIT_SPELLCAST_SUCCEEDED (works on Forever & Midnight even when CLEU is restricted)
	ShamanMate:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED", function(_, unit, _, spellID)
		if Compat.IsSecretValue(unit) or unit ~= "player" then return end
		local cleanID = Compat.SafeNumber(spellID, nil)
		if not cleanID then return end
		if WINDFURY_IDS[cleanID] then
			ProcTracker.stats.wfCombat = ProcTracker.stats.wfCombat + 1
			ProcTracker.stats.wfSession = ProcTracker.stats.wfSession + 1
			ProcTracker:UpdateDisplay()
		elseif OVERLOAD_IDS[cleanID] then
			ProcTracker.stats.olCombat = ProcTracker.stats.olCombat + 1
			ProcTracker.stats.olSession = ProcTracker.stats.olSession + 1
			ProcTracker:UpdateDisplay()
		end
	end)

	-- Optional CLEU listener only on clients where COMBAT_LOG_EVENT_UNFILTERED is permitted
	-- (On WoW Forever 16001 & Retail Midnight 12.x, even pcall(RegisterEvent) triggers ADDON_ACTION_FORBIDDEN)
	if not Compat.isCleuRestricted and type(_G.CombatLogGetCurrentEventInfo) == "function" then
		local cleuFrame = CreateFrame("Frame")
		cleuFrame:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
		cleuFrame:SetScript("OnEvent", function()
			local _, subevent, _, srcGUID, _, _, _, _, _, _, _, spellID = _G.CombatLogGetCurrentEventInfo()
			if Compat.IsSecretValue(srcGUID) or Compat.IsSecretValue(spellID) then return end
			local playerGUID = UnitGUID and UnitGUID("player")
			if not playerGUID or Compat.IsSecretValue(playerGUID) or srcGUID ~= playerGUID then return end
			if subevent == "SPELL_EXTRA_ATTACKS" or (subevent == "SPELL_DAMAGE" and WINDFURY_IDS[spellID]) then
				ProcTracker.stats.wfCombat = ProcTracker.stats.wfCombat + 1
				ProcTracker.stats.wfSession = ProcTracker.stats.wfSession + 1
				ProcTracker:UpdateDisplay()
			elseif subevent == "SPELL_DAMAGE" and OVERLOAD_IDS[spellID] then
				ProcTracker.stats.olCombat = ProcTracker.stats.olCombat + 1
				ProcTracker.stats.olSession = ProcTracker.stats.olSession + 1
				ProcTracker:UpdateDisplay()
			end
		end)
	end

	self:RefreshAll()
end
