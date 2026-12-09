local _, ns = ...
local ShamanMate = ns.addon
local Compat = ns.Compat
local SpellData = ns.SpellData
local UIStyle = ns.UIStyle
local L = LibStub("AceLocale-3.0"):GetLocale("ShamanMate", true)

local TrackerBar = {}
ns.TrackerBar = TrackerBar

local MAELSTROM_AURA_SET = { [53817] = true, [344179] = true }

-- Maps WoW GetWeaponEnchantInfo() enchantID -> canonical Shaman imbue spellID
local ENCHANT_ID_TO_SPELL = {
	-- Rockbiter Weapon
	[29] = 8017, [6] = 8017, [1] = 8017, [503] = 8017, [1663] = 8017, [683] = 8017, [1664] = 8017, [2632] = 8017, [2633] = 8017,
	-- Flametongue Weapon
	[5] = 8024, [4] = 8024, [3] = 8024, [523] = 8024, [1665] = 8024, [1666] = 8024, [2634] = 8024, [3779] = 8024, [3780] = 8024, [3781] = 8024, [5400] = 8024,
	-- Frostbrand Weapon
	[2] = 8033, [12] = 8033, [524] = 8033, [1667] = 8033, [1668] = 8033, [2635] = 8033, [3782] = 8033, [3783] = 8033, [3784] = 8033,
	-- Windfury Weapon
	[283] = 8232, [284] = 8232, [525] = 8232, [1669] = 8232, [2636] = 8232, [3785] = 8232, [3786] = 8232, [3787] = 8232, [5401] = 8232,
	-- Earthliving Weapon
	[3345] = 51730, [3346] = 51730, [3347] = 51730, [3348] = 51730, [3349] = 51730, [3350] = 51730, [6498] = 51730,
}

local anchorFrame
local dragOverlay
local btnMH, btnOH, btnShield, btnReinc, btnCure, btnPurge, btnAstral
local maelstromFrame
local maelstromPips = {}
local pendingRebuild = false
local lastAlertTime = 0
local bagWarningShown = false

local CURE_SPELLS = { 77130, 51886, 526, 2870 } -- Purify Spirit, Cleanse Spirit, Cure Poison, Cure Disease
local PURGE_SPELL = 370
local ASTRAL_RECALL_SPELL = 556
local PHYSICAL_TOTEM_ITEMS = {
	{ itemID = 5176, slot = SpellData.SLOT_FIRE,  key = "element_fire" },
	{ itemID = 5175, slot = SpellData.SLOT_EARTH, key = "element_earth" },
	{ itemID = 5177, slot = SpellData.SLOT_WATER, key = "element_water" },
	{ itemID = 5178, slot = SpellData.SLOT_AIR,   key = "element_air" },
}

local function SavePos(frame)
	if not ShamanMate.db or not ShamanMate.db.profile then return end
	local point, _, relPoint, x, y = frame:GetPoint(1)
	if point and relPoint then
		ShamanMate.db.profile.trackerBar.pos = {
			point = point,
			relPoint = relPoint,
			x = math.floor((x or 0) + 0.5),
			y = math.floor((y or 0) + 0.5),
		}
	end
end

local function RestorePos(frame)
	local pos = ShamanMate.db and ShamanMate.db.profile and ShamanMate.db.profile.trackerBar.pos
	frame:ClearAllPoints()
	if type(pos) == "table" and pos.point and pos.relPoint then
		frame:SetPoint(pos.point, UIParent, pos.relPoint, pos.x or 0, pos.y or 0)
	else
		frame:SetPoint("CENTER", UIParent, "CENTER", 0, -215)
	end
end

local function CreateTrackerButton(parent, name, defaultIcon, secure)
	local template = secure and "SecureActionButtonTemplate,BackdropTemplate" or (BackdropTemplateMixin and "BackdropTemplate" or nil)
	local btn = CreateFrame("Button", name, parent, template)
	if secure then btn:RegisterForClicks("AnyDown", "AnyUp") end
	UIStyle.ApplyBox(btn, UIStyle.COLORS.boxBg, UIStyle.COLORS.goldMuted)

	local icon = btn:CreateTexture(nil, "ARTWORK")
	icon:SetPoint("TOPLEFT", 2, -2)
	icon:SetPoint("BOTTOMRIGHT", -2, 2)
	icon:SetTexCoord(unpack(UIStyle.GetTexCoords()))
	icon:SetTexture(defaultIcon)
	btn.icon = icon

	local timer = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	timer:SetPoint("CENTER", 0, 0)
	UIStyle.ApplyFont(timer, 12, "OUTLINE")
	btn.timer = timer

	local count = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	count:SetPoint("BOTTOMRIGHT", -2, 2)
	count:SetTextColor(1, 0.9, 0.25)
	UIStyle.ApplyFont(count, 11, "OUTLINE")
	btn.count = count

	local warn = btn:CreateTexture(nil, "OVERLAY")
	warn:SetAllPoints(btn)
	warn:SetColorTexture(1.0, 0.22, 0.15, 0.30)
	warn:Hide()
	btn.warn = warn

	return btn
end

local function HasOffhandWeapon()
	if type(_G.GetInventoryItemID) ~= "function" then return false end
	local itemID = _G.GetInventoryItemID("player", 17)
	if not itemID then return false end
	if C_Item and type(C_Item.GetItemInfoInstant) == "function" then
		local _, _, _, _, _, classID = C_Item.GetItemInfoInstant(itemID)
		return classID == 2 -- Weapon
	end
	return true
end

local function PlaySoftAlert()
	if not ShamanMate.db.profile.trackerBar.playSoundAlert then return end
	local now = GetTime()
	if (now - lastAlertTime) < 15 then return end
	lastAlertTime = now
	if type(_G.PlaySound) == "function" and _G.SOUNDKIT and _G.SOUNDKIT.RAID_WARNING then
		pcall(_G.PlaySound, _G.SOUNDKIT.RAID_WARNING, "Master")
	end
end

function TrackerBar:ApplySpells()
	if InCombatLockdown() then
		pendingRebuild = true
		return
	end
	local cfg = ShamanMate.db.profile.trackerBar
	local knownImbues = SpellData.GetKnownWeaponImbues()
	local mhID = cfg.imbueMHSpellID or 8232
	if not Compat.IsSpellKnown(mhID) and knownImbues[1] then
		mhID = knownImbues[1].id
		cfg.imbueMHSpellID = mhID
	end
	local mhName, mhIcon = Compat.GetSpellInfo(mhID)
	if btnMH then
		btnMH.icon:SetTexture(mhIcon or "Interface\\Icons\\Spell_Nature_RockBiter")
		if mhName then
			btnMH:SetAttribute("type", "spell")
			btnMH:SetAttribute("spell", mhName)
		end
	end
	local ohID = cfg.imbueOHSpellID or 8024
	if not Compat.IsSpellKnown(ohID) and knownImbues[1] then
		ohID = knownImbues[1].id
		cfg.imbueOHSpellID = ohID
	end
	local ohName, ohIcon = Compat.GetSpellInfo(ohID)
	if btnOH then
		btnOH.icon:SetTexture(ohIcon or "Interface\\Icons\\Spell_Fire_FlameTounge")
		if ohName then
			btnOH:SetAttribute("type", "spell")
			btnOH:SetAttribute("spell", ohName)
		end
	end
	local shName, shIcon = Compat.GetSpellInfo(cfg.shieldSpellID or 324)
	if btnShield then
		btnShield.icon:SetTexture(shIcon or "Interface\\Icons\\Spell_Nature_LightningShield")
		if shName then
			btnShield:SetAttribute("type", "spell")
			btnShield:SetAttribute("spell", shName)
		end
	end
	if btnCure then
		local cureID, cureName, cureIcon
		for _, sid in ipairs(CURE_SPELLS) do
			if Compat.IsSpellKnown(sid) then
				cureName, cureIcon = Compat.GetSpellInfo(sid)
				if cureName then cureID = sid; break end
			end
		end
		btnCure.spellID = cureID
		btnCure.icon:SetTexture(cureIcon or "Interface\\Icons\\Spell_Nature_NullifyPoison")
		if cureName then
			btnCure:SetAttribute("type", "spell")
			btnCure:SetAttribute("spell", cureName)
			btnCure:SetAttribute("unit", "player")
		else
			btnCure:SetAttribute("type", nil)
		end
	end
	if btnPurge then
		local purgeName, purgeIcon = Compat.GetSpellInfo(PURGE_SPELL)
		btnPurge.icon:SetTexture(purgeIcon or "Interface\\Icons\\Spell_Nature_Purge")
		if purgeName and Compat.IsSpellKnown(PURGE_SPELL) then
			btnPurge:SetAttribute("type", "spell")
			btnPurge:SetAttribute("spell", purgeName)
			btnPurge:SetAttribute("unit", "target")
		else
			btnPurge:SetAttribute("type", nil)
		end
	end
	if btnAstral then
		local astralName, astralIcon = Compat.GetSpellInfo(ASTRAL_RECALL_SPELL)
		btnAstral.icon:SetTexture(astralIcon or "Interface\\Icons\\Spell_Nature_AstralRecal")
		if astralName and Compat.IsSpellKnown(ASTRAL_RECALL_SPELL) then
			btnAstral:SetAttribute("type", "spell")
			btnAstral:SetAttribute("spell", astralName)
		else
			btnAstral:SetAttribute("type", nil)
		end
	end
end

function TrackerBar:Layout()
	if not anchorFrame then return end
	if InCombatLockdown() then
		pendingRebuild = true
		return
	end
	local cfg = ShamanMate.db.profile.trackerBar
	local size = cfg.buttonSize or 36
	local spacing = cfg.spacing or 6

	local visible = {}
	if cfg.showWeaponMH then
		btnMH:Show()
		visible[#visible + 1] = btnMH
	else
		btnMH:Hide()
	end
	if cfg.showWeaponOH and (HasOffhandWeapon() or ShamanMate.testMode) then
		btnOH:Show()
		visible[#visible + 1] = btnOH
	else
		btnOH:Hide()
	end
	if cfg.showShield then
		btnShield:Show()
		visible[#visible + 1] = btnShield
	else
		btnShield:Hide()
	end
	if cfg.showReincarnation then
		btnReinc:Show()
		visible[#visible + 1] = btnReinc
	else
		btnReinc:Hide()
	end
	if cfg.showCure and ((btnCure and btnCure.spellID) or ShamanMate.testMode) then
		btnCure:Show()
		visible[#visible + 1] = btnCure
	elseif btnCure then
		btnCure:Hide()
	end
	if cfg.showPurge and (Compat.IsSpellKnown(PURGE_SPELL) or ShamanMate.testMode) then
		btnPurge:Show()
		visible[#visible + 1] = btnPurge
	elseif btnPurge then
		btnPurge:Hide()
	end
	if cfg.showAstralRecall and (Compat.IsSpellKnown(ASTRAL_RECALL_SPELL) or ShamanMate.testMode) then
		btnAstral:Show()
		visible[#visible + 1] = btnAstral
	elseif btnAstral then
		btnAstral:Hide()
	end

	local count = math.max(1, #visible)
	local totalW = count * size + (count - 1) * spacing
	anchorFrame:SetSize(totalW, size)

	for i, btn in ipairs(visible) do
		btn:SetSize(size, size)
		btn:ClearAllPoints()
		btn:SetPoint("LEFT", anchorFrame, "LEFT", (i - 1) * (size + spacing), 0)
	end

	if maelstromFrame then
		maelstromFrame:SetSize(math.max(totalW, 120), 10)
		maelstromFrame:ClearAllPoints()
		maelstromFrame:SetPoint("TOP", anchorFrame, "BOTTOM", 0, -5)
		local pipW = (math.max(totalW, 120) - 4 * 3) / 5
		for i = 1, 5 do
			local pip = maelstromPips[i]
			pip:SetSize(pipW, 8)
			pip:ClearAllPoints()
			pip:SetPoint("LEFT", maelstromFrame, "LEFT", (i - 1) * (pipW + 3), 0)
		end
	end

	RestorePos(anchorFrame)
end

function TrackerBar:SetLocked(locked)
	if not dragOverlay then return end
	dragOverlay:SetShown(not locked)
end

local function HasDispellableDebuffOnPlayer()
	local types = { Poison = true, Disease = true, Curse = true }
	if C_UnitAuras and type(C_UnitAuras.GetAuraDataByIndex) == "function" then
		for i = 1, 40 do
			local ok, aura = pcall(C_UnitAuras.GetAuraDataByIndex, "player", i, "HARMFUL")
			if not ok or not aura then break end
			local dt = Compat.SafeString(aura.dispelName, nil)
			if dt and types[dt] then return true end
		end
		return false
	end
	if type(_G.UnitDebuff) == "function" then
		for i = 1, 40 do
			local ok, name, _, _, dispelType = pcall(_G.UnitDebuff, "player", i)
			if not ok or not name then break end
			local dt = Compat.SafeString(dispelType, nil)
			if dt and types[dt] then return true end
		end
	end
	return false
end

local function HasPurgeableBuffOnTarget()
	if not (UnitExists and UnitExists("target") and UnitCanAttack and UnitCanAttack("player", "target")) then
		return false
	end
	if C_UnitAuras and type(C_UnitAuras.GetAuraDataByIndex) == "function" then
		for i = 1, 40 do
			local ok, aura = pcall(C_UnitAuras.GetAuraDataByIndex, "target", i, "HELPFUL")
			if not ok or not aura then break end
			local dt = Compat.SafeString(aura.dispelName, nil)
			if dt == "Magic" or Compat.SafeBool(aura.isStealable, false) then return true end
		end
		return false
	end
	if type(_G.UnitBuff) == "function" then
		for i = 1, 40 do
			local ok, name, _, _, dispelType, _, _, _, isStealable = pcall(_G.UnitBuff, "target", i)
			if not ok or not name then break end
			local dt = Compat.SafeString(dispelType, nil)
			if dt == "Magic" or Compat.SafeBool(isStealable, false) then return true end
		end
	end
	return false
end

local function CheckPhysicalTotemItems()
	if bagWarningShown or not ShamanMate:IsPlayerShaman() then return end
	if not ShamanMate.db.profile.trackerBar.checkTotemItems then return end
	-- Only applies to Classic Era / TBC / Forever where physical totem items are required
	if Compat.tocVersion >= 30300 then return end
	local missing = {}
	for _, info in ipairs(PHYSICAL_TOTEM_ITEMS) do
		local known = SpellData.GetKnownTotems(info.slot)
		if #known > 0 and Compat.GetItemCount(info.itemID) == 0 then
			missing[#missing + 1] = L[info.key]
		end
	end
	if #missing > 0 then
		bagWarningShown = true
		ShamanMate:Print("|cffff5555" .. L["missing_totem_items"]:format(table.concat(missing, ", ")) .. "|r")
	end
end

local function UpdateTrackers()
	if not anchorFrame or not anchorFrame:IsShown() then return end
	local cfg = ShamanMate.db.profile.trackerBar
	local now = GetTime()
	local blink = (math.floor(now * 3) % 2) == 0

	if ShamanMate.testMode then
		btnMH.timer:SetText("18m")
		btnMH.warn:Hide()
		btnOH.timer:SetText("1m")
		btnOH.warn:SetShown(blink)
		btnShield.timer:SetText("8m")
		btnShield.count:SetText("3")
		btnShield.warn:Hide()
		btnReinc.timer:SetText("")
		btnReinc.count:SetText("5")
		btnReinc.icon:SetDesaturated(false)
		if cfg.showMaelstrom then
			local stacks = (math.floor(now * 2) % 6)
			for i = 1, 5 do
				maelstromPips[i]:SetColorTexture(i <= stacks and 0.25 or 0.14, i <= stacks and 0.85 or 0.15, i <= stacks and 1.0 or 0.20, 0.95)
			end
			maelstromFrame:Show()
		else
			maelstromFrame:Hide()
		end
		return
	end

	-- Weapon Imbues (MH & OH)
	local hasMH, mhExp, mhEnchID, hasOH, ohExp, ohEnchID = false, 0, nil, false, 0, nil
	if type(_G.GetWeaponEnchantInfo) == "function" then
		local ok, a, b, _, d, e, f, _, h = pcall(_G.GetWeaponEnchantInfo)
		if ok then
			hasMH = Compat.SafeBool(a, false)
			mhExp = Compat.SafeNumber(b, 0) or 0
			mhEnchID = Compat.SafeNumber(d, nil)
			hasOH = Compat.SafeBool(e, false)
			ohExp = Compat.SafeNumber(f, 0) or 0
			ohEnchID = Compat.SafeNumber(h, nil)
		end
	end
	local warnSec = cfg.imbueWarnSeconds or 120

	if btnMH:IsShown() then
		local activeSpellID = mhEnchID and ENCHANT_ID_TO_SPELL[mhEnchID] or nil
		if activeSpellID then
			local tex = Compat.GetSpellTexture(activeSpellID)
			if tex then btnMH.icon:SetTexture(tex) end
		end
		local mhRem = hasMH and (mhExp / 1000) or 0
		if mhRem > 0 then
			btnMH.timer:SetText(Compat.FormatTime(mhRem))
			btnMH.timer:SetTextColor(mhRem <= warnSec and 1 or 1, mhRem <= warnSec and 0.35 or 1, mhRem <= warnSec and 0.25 or 1)
			btnMH.warn:SetShown(mhRem <= warnSec and blink)
			btnMH.icon:SetDesaturated(false)
		else
			btnMH.timer:SetText("!")
			btnMH.timer:SetTextColor(1, 0.3, 0.2)
			btnMH.warn:SetShown(blink)
			btnMH.icon:SetDesaturated(true)
			if InCombatLockdown() then PlaySoftAlert() end
		end
	end

	if btnOH:IsShown() then
		local activeOHSpellID = ohEnchID and ENCHANT_ID_TO_SPELL[ohEnchID] or nil
		if activeOHSpellID then
			local tex = Compat.GetSpellTexture(activeOHSpellID)
			if tex then btnOH.icon:SetTexture(tex) end
		end
		local ohRem = hasOH and (ohExp / 1000) or 0
		if ohRem > 0 then
			btnOH.timer:SetText(Compat.FormatTime(ohRem))
			btnOH.timer:SetTextColor(ohRem <= warnSec and 1 or 1, ohRem <= warnSec and 0.35 or 1, ohRem <= warnSec and 0.25 or 1)
			btnOH.warn:SetShown(ohRem <= warnSec and blink)
			btnOH.icon:SetDesaturated(false)
		else
			btnOH.timer:SetText("!")
			btnOH.timer:SetTextColor(1, 0.3, 0.2)
			btnOH.warn:SetShown(blink)
			btnOH.icon:SetDesaturated(true)
		end
	end

	-- Shield Tracker (match by SpellID OR localized shield spell name for Forever/Classic ranks)
	if btnShield:IsShown() then
		local shieldNameSet = {}
		for _, s in ipairs(SpellData.SHIELDS) do
			local sn = Compat.GetSpellName(s.id)
			if sn and sn ~= "" then shieldNameSet[sn] = true end
		end
		local name, icon, stacks, _, expTime = Compat.FindPlayerBuffBySpellIDs("player", SpellData.SHIELD_AURA_SET, shieldNameSet)
		if name then
			local rem = (expTime and expTime > 0) and (expTime - now) or 0
			if icon then btnShield.icon:SetTexture(icon) end
			btnShield.icon:SetDesaturated(false)
			btnShield.timer:SetText(rem > 0 and Compat.FormatTime(rem) or "")
			btnShield.count:SetText(stacks and stacks > 0 and tostring(stacks) or "")
			local low = stacks and stacks > 0 and stacks <= (cfg.shieldLowStacks or 2)
			btnShield.warn:SetShown(low and blink)
		else
			btnShield.icon:SetDesaturated(true)
			btnShield.timer:SetText("!")
			btnShield.timer:SetTextColor(1, 0.3, 0.2)
			btnShield.count:SetText("")
			btnShield.warn:SetShown(blink)
		end
	end

	-- Reincarnation + Ankh
	if btnReinc:IsShown() then
		local start, dur = Compat.GetSpellCooldown(SpellData.REINCARNATION_SPELL)
		local rem = (dur and dur > 1.5) and (start + dur - now) or 0
		if rem > 0 then
			btnReinc.timer:SetText(Compat.FormatTime(rem))
			btnReinc.timer:SetTextColor(1, 0.4, 0.3)
			btnReinc.icon:SetDesaturated(true)
		else
			btnReinc.timer:SetText("")
			btnReinc.icon:SetDesaturated(false)
		end
		local ankhs = Compat.GetItemCount(SpellData.ANKH_ITEM_ID)
		btnReinc.count:SetText(ankhs > 0 and tostring(ankhs) or "")
	end

	-- Cure Poison / Disease / Cleanse Spirit
	if btnCure and btnCure:IsShown() then
		local hasDebuff = HasDispellableDebuffOnPlayer()
		btnCure.warn:SetColorTexture(0.15, 0.95, 0.45, 0.35)
		btnCure.warn:SetShown(hasDebuff and blink)
		btnCure.icon:SetDesaturated(not hasDebuff)
	end

	-- Purge (Hostile Target Magic Buff)
	if btnPurge and btnPurge:IsShown() then
		local hasMagic = HasPurgeableBuffOnTarget()
		btnPurge.warn:SetColorTexture(0.55, 0.25, 1.0, 0.38)
		btnPurge.warn:SetShown(hasMagic and blink)
		btnPurge.icon:SetDesaturated(not hasMagic)
	end

	-- Astral Recall
	if btnAstral and btnAstral:IsShown() then
		local start, dur = Compat.GetSpellCooldown(ASTRAL_RECALL_SPELL)
		local rem = (dur and dur > 1.5) and (start + dur - now) or 0
		if rem > 0 then
			btnAstral.timer:SetText(Compat.FormatTime(rem))
			btnAstral.timer:SetTextColor(0.75, 0.85, 1.0)
			btnAstral.icon:SetDesaturated(true)
		else
			btnAstral.timer:SetText("")
			btnAstral.icon:SetDesaturated(false)
		end
	end

	-- Maelstrom Weapon Stacks
	if maelstromFrame then
		if cfg.showMaelstrom then
			local mName, _, mStacks = Compat.FindPlayerBuffBySpellIDs("player", MAELSTROM_AURA_SET)
			if mName and mStacks and mStacks > 0 then
				local capped = math.min(5, mStacks)
				for i = 1, 5 do
					if i <= capped then
						if mStacks >= 5 then
							maelstromPips[i]:SetColorTexture(1.0, 0.85, 0.18, 1.0)
						else
							maelstromPips[i]:SetColorTexture(0.25, 0.85, 1.0, 0.95)
						end
					else
						maelstromPips[i]:SetColorTexture(0.12, 0.13, 0.16, 0.85)
					end
				end
				maelstromFrame:Show()
			else
				maelstromFrame:Hide()
			end
		else
			maelstromFrame:Hide()
		end
	end
end

function TrackerBar:RefreshAll()
	if not anchorFrame then return end
	local show = ShamanMate:ShouldShowBars() and ShamanMate.db.profile.trackerBar.enabled
	if not InCombatLockdown() then
		anchorFrame:SetShown(show)
		self:ApplySpells()
		self:Layout()
	else
		pendingRebuild = true
	end
	self:SetLocked(ShamanMate.db.profile.locked)
	UpdateTrackers()
end

function TrackerBar:Initialize()
	if anchorFrame then return end

	anchorFrame = CreateFrame("Frame", "ShamanMateTrackerBar", UIParent)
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
	dragLbl:SetText(L["drag_tracker_bar"])
	UIStyle.ApplyFont(dragLbl, 10)
	dragOverlay:Hide()

	btnMH = CreateTrackerButton(anchorFrame, "ShamanMateMHBtn", "Interface\\Icons\\Spell_Nature_RockBiter", true)
	btnMH:SetScript("OnEnter", function(btn)
		if not GameTooltip then return end
		GameTooltip:SetOwner(btn, "ANCHOR_TOP")
		local cfg = ShamanMate.db.profile.trackerBar
		local sName = Compat.GetSpellName(cfg.imbueMHSpellID or 8017) or ""
		GameTooltip:AddLine(L["showWeaponMH"], 1, 0.82, 0)
		if sName ~= "" then
			GameTooltip:AddLine(L["tracker_click_cast"]:format(sName), 0.85, 0.85, 0.90)
		end
		GameTooltip:Show()
	end)
	btnMH:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)

	btnOH = CreateTrackerButton(anchorFrame, "ShamanMateOHBtn", "Interface\\Icons\\Spell_Fire_FlameTounge", true)
	btnOH:SetScript("OnEnter", function(btn)
		if not GameTooltip then return end
		GameTooltip:SetOwner(btn, "ANCHOR_TOP")
		local cfg = ShamanMate.db.profile.trackerBar
		local sName = Compat.GetSpellName(cfg.imbueOHSpellID or 8024) or ""
		GameTooltip:AddLine(L["showWeaponOH"], 1, 0.82, 0)
		if sName ~= "" then
			GameTooltip:AddLine(L["tracker_click_cast"]:format(sName), 0.85, 0.85, 0.90)
		end
		GameTooltip:Show()
	end)
	btnOH:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)

	btnShield = CreateTrackerButton(anchorFrame, "ShamanMateShieldBtn", "Interface\\Icons\\Spell_Nature_LightningShield", true)
	btnShield:SetScript("OnEnter", function(btn)
		if not GameTooltip then return end
		GameTooltip:SetOwner(btn, "ANCHOR_TOP")
		local cfg = ShamanMate.db.profile.trackerBar
		local sName = Compat.GetSpellName(cfg.shieldSpellID or 324) or ""
		GameTooltip:AddLine(L["showShield"], 1, 0.82, 0)
		if sName ~= "" then
			GameTooltip:AddLine(L["tracker_click_cast"]:format(sName), 0.85, 0.85, 0.90)
		end
		GameTooltip:Show()
	end)
	btnShield:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)

	btnReinc = CreateTrackerButton(anchorFrame, "ShamanMateReincBtn", "Interface\\Icons\\Spell_Nature_Reincarnation", false)
	btnReinc:SetScript("OnEnter", function(btn)
		if not GameTooltip then return end
		GameTooltip:SetOwner(btn, "ANCHOR_TOP")
		GameTooltip:SetSpellByID(SpellData.REINCARNATION_SPELL)
		local ankhs = Compat.GetItemCount(SpellData.ANKH_ITEM_ID)
		if ankhs > 0 then
			GameTooltip:AddLine(L["tracker_ankh_count"]:format(ankhs), 0.85, 0.85, 0.90)
		end
		GameTooltip:Show()
	end)
	btnReinc:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)

	btnCure = CreateTrackerButton(anchorFrame, "ShamanMateCureBtn", "Interface\\Icons\\Spell_Nature_NullifyPoison", true)
	btnCure:SetScript("OnEnter", function(btn)
		if not GameTooltip then return end
		GameTooltip:SetOwner(btn, "ANCHOR_TOP")
		if btn.spellID then GameTooltip:SetSpellByID(btn.spellID) else GameTooltip:AddLine(L["showCure"], 1, 0.82, 0) end
		GameTooltip:Show()
	end)
	btnCure:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)

	btnPurge = CreateTrackerButton(anchorFrame, "ShamanMatePurgeBtn", "Interface\\Icons\\Spell_Nature_Purge", true)
	btnPurge:SetScript("OnEnter", function(btn)
		if not GameTooltip then return end
		GameTooltip:SetOwner(btn, "ANCHOR_TOP")
		GameTooltip:SetSpellByID(PURGE_SPELL)
		GameTooltip:Show()
	end)
	btnPurge:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)

	btnAstral = CreateTrackerButton(anchorFrame, "ShamanMateAstralBtn", "Interface\\Icons\\Spell_Nature_AstralRecal", true)
	btnAstral:SetScript("OnEnter", function(btn)
		if not GameTooltip then return end
		GameTooltip:SetOwner(btn, "ANCHOR_TOP")
		GameTooltip:SetSpellByID(ASTRAL_RECALL_SPELL)
		GameTooltip:Show()
	end)
	btnAstral:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)

	maelstromFrame = CreateFrame("Frame", "ShamanMateMaelstromBar", anchorFrame)
	for i = 1, 5 do
		local pip = maelstromFrame:CreateTexture(nil, "ARTWORK")
		pip:SetColorTexture(0.12, 0.13, 0.16, 0.85)
		maelstromPips[i] = pip
	end
	maelstromFrame:Hide()

	local MSQ = LibStub("Masque", true)
	if MSQ then
		local group = MSQ:Group("ShamanMate", L["group_trackers"])
		group:AddButton(btnMH, { Icon = btnMH.icon })
		group:AddButton(btnOH, { Icon = btnOH.icon })
		group:AddButton(btnShield, { Icon = btnShield.icon })
		group:AddButton(btnReinc, { Icon = btnReinc.icon })
	end

	local elapsedAccum = 0
	anchorFrame:SetScript("OnUpdate", function(_, elapsed)
		elapsedAccum = elapsedAccum + elapsed
		if elapsedAccum >= 0.25 then
			elapsedAccum = 0
			UpdateTrackers()
		end
	end)

	ShamanMate:RegisterEvent("UNIT_INVENTORY_CHANGED", function(_, unit)
		if unit == "player" then TrackerBar:RefreshAll() end
	end)
	ShamanMate:RegisterEvent("UNIT_AURA", function(_, unit)
		if unit == "player" or unit == "target" then UpdateTrackers() end
	end)
	ShamanMate:RegisterEvent("PLAYER_TARGET_CHANGED", function() UpdateTrackers() end)
	ShamanMate:RegisterEvent("BAG_UPDATE_DELAYED", function() CheckPhysicalTotemItems() end)
	ShamanMate:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED", function(_, unit, _, spellID)
		if Compat.IsSecretValue(unit) or unit ~= "player" then return end
		local cleanID = Compat.SafeNumber(spellID, nil)
		if not cleanID then return end
		-- Automatically sync MH imbue icon when player casts any weapon imbue spell
		for _, entry in ipairs(SpellData.WEAPON_IMBUES) do
			local match = (entry.id == cleanID)
			if not match and entry.altIds then
				for _, aid in ipairs(entry.altIds) do
					if aid == cleanID then match = true; break end
				end
			end
			if match then
				local tex = Compat.GetSpellTexture(cleanID)
				if tex and btnMH then btnMH.icon:SetTexture(tex) end
				if not InCombatLockdown() then
					ShamanMate.db.profile.trackerBar.imbueMHSpellID = cleanID
					TrackerBar:ApplySpells()
				end
				break
			end
		end
	end)
	ShamanMate:RegisterEvent("PLAYER_REGEN_ENABLED", function()
		if pendingRebuild then
			pendingRebuild = false
			TrackerBar:RefreshAll()
		end
	end)

	self:RefreshAll()
end
