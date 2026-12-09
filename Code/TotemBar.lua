local _, ns = ...
local ShamanMate = ns.addon
local Compat = ns.Compat
local SpellData = ns.SpellData
local UIStyle = ns.UIStyle
local L = LibStub("AceLocale-3.0"):GetLocale("ShamanMate", true)

local TotemBar = {}
ns.TotemBar = TotemBar

local anchorFrame
local dragOverlay
local slotButtons = {}
local castSetButton
local recallButton
local setButton
local twistBar
local pendingRebuild = false
local wfDropTime = 0
local localTotemTrack = {}
local SetSlotSpell

local function SavePos(frame)
	if not ShamanMate.db or not ShamanMate.db.profile then return end
	local point, _, relPoint, x, y = frame:GetPoint(1)
	if point and relPoint then
		ShamanMate.db.profile.totemBar.pos = {
			point = point,
			relPoint = relPoint,
			x = math.floor((x or 0) + 0.5),
			y = math.floor((y or 0) + 0.5),
		}
	end
end

local function RestorePos(frame)
	local pos = ShamanMate.db and ShamanMate.db.profile and ShamanMate.db.profile.totemBar.pos
	frame:ClearAllPoints()
	if type(pos) == "table" and pos.point and pos.relPoint then
		frame:SetPoint(pos.point, UIParent, pos.relPoint, pos.x or 0, pos.y or 0)
	else
		frame:SetPoint("CENTER", UIParent, "CENTER", 0, -160)
	end
end

local function HideAllFlyouts(exceptSlot)
	if InCombatLockdown() then return end
	local mode = ShamanMate.db and ShamanMate.db.profile and ShamanMate.db.profile.totemBar.flyoutMode or "HOVER"
	if mode == "ALWAYS" then return end
	for slot, btn in pairs(slotButtons) do
		if slot ~= exceptSlot and btn.flyoutFrame then
			btn.flyoutFrame:Hide()
		end
	end
end

local function IsMouseOverSlotOrFlyout(btn)
	if not btn then return false end
	if btn:IsMouseOver() then return true end
	if btn.flyoutFrame and btn.flyoutFrame:IsShown() and btn.flyoutFrame:IsMouseOver() then
		return true
	end
	return false
end

local function ScheduleFlyoutHide(btn)
	local mode = ShamanMate.db and ShamanMate.db.profile and ShamanMate.db.profile.totemBar.flyoutMode or "HOVER"
	if mode ~= "HOVER" or not btn or not btn.flyoutFrame then return end
	if C_Timer and type(C_Timer.After) == "function" then
		C_Timer.After(0.25, function()
			if not InCombatLockdown() and btn.flyoutFrame and btn.flyoutFrame:IsShown() and not IsMouseOverSlotOrFlyout(btn) then
				btn.flyoutFrame:Hide()
			end
		end)
	end
end

local function UpdateCastSetMacro()
	if not castSetButton or InCombatLockdown() then return end
	local seq = {}
	for _, elem in ipairs(SpellData.ELEMENTS) do
		local btn = slotButtons[elem.slot]
		if btn and btn.hasKnownTotem and btn.spellName and btn.spellName ~= "" then
			seq[#seq + 1] = btn.spellName
		end
	end
	if #seq > 0 then
		castSetButton:SetAttribute("type", "macro")
		castSetButton:SetAttribute("macrotext", "/castsequence reset=8 " .. table.concat(seq, ", "))
	else
		castSetButton:SetAttribute("type", nil)
		castSetButton:SetAttribute("macrotext", nil)
	end
end

local function CycleSlotTotem(btn, delta)
	if InCombatLockdown() or not btn then return end
	local known = SpellData.GetKnownTotems(btn.slot)
	if #known <= 1 then return end
	local curIdx = 1
	for i, t in ipairs(known) do
		if t.id == btn.spellID or (btn.spellName and t.name == btn.spellName) then
			curIdx = i
			break
		end
	end
	local step = (delta and delta > 0) and -1 or 1
	local nextIdx = ((curIdx - 1 + step) % #known) + 1
	local nextTotem = known[nextIdx]
	if nextTotem then
		ShamanMate:GetActiveSetTable()[btn.slot] = nextTotem.id
		SetSlotSpell(btn, nextTotem.id)
		UpdateCastSetMacro()
		if btn.flyoutFrame and btn.flyoutFrame:IsShown() then
			-- Refresh golden highlight on flyout buttons
			for _, fb in ipairs(btn.flyoutFrame.buttons) do
				if fb:IsShown() then
					UIStyle.ApplyBox(fb, UIStyle.COLORS.btnBg, (fb.totemID == nextTotem.id) and UIStyle.COLORS.gold or btn.elemInfo.color)
				end
			end
		end
		local reg = LibStub("AceConfigRegistry-3.0", true)
		if reg then reg:NotifyChange("ShamanMate Options") end
	end
end

function SetSlotSpell(btn, spellID)
	if InCombatLockdown() then
		pendingRebuild = true
		return
	end
	local name, icon = Compat.GetSpellInfo(spellID)
	local elem = btn.elemInfo
	btn.spellID = spellID
	btn.spellName = name
	btn.baseIcon = icon or elem.fallbackIcon
	btn.icon:SetTexture(btn.baseIcon)
	if name then
		btn:SetAttribute("type1", "spell")
		btn:SetAttribute("spell1", name)
	else
		btn:SetAttribute("type1", nil)
		btn:SetAttribute("spell1", nil)
	end
end

local function BuildFlyoutForSlot(btn)
	if InCombatLockdown() then
		pendingRebuild = true
		return
	end
	local cfg = ShamanMate.db.profile.totemBar
	local size = cfg.buttonSize or 42
	local spacing = cfg.spacing or 6
	local dir = cfg.flyoutDirection or "UP"

	if not btn.flyoutFrame then
		local ff = CreateFrame("Frame", nil, btn, BackdropTemplateMixin and "BackdropTemplate" or nil)
		ff:SetFrameStrata("DIALOG")
		ff:Hide()
		ff.buttons = {}
		btn.flyoutFrame = ff
	end

	local ff = btn.flyoutFrame
	for _, fb in ipairs(ff.buttons) do
		fb:Hide()
	end

	local known = SpellData.GetKnownTotems(btn.slot)
	if #known == 0 then
		ff:Hide()
		return
	end

	local mode = cfg.flyoutMode or "HOVER"
	-- In ALWAYS mode, show other learned totems (excluding the active slot totem so there is no duplicate);
	-- in HOVER/CLICK mode, show all learned totems for quick casting & switching.
	local displayList = {}
	for _, t in ipairs(known) do
		if mode ~= "ALWAYS" or (t.id ~= btn.spellID and t.name ~= btn.spellName) then
			displayList[#displayList + 1] = t
		end
	end
	if #displayList == 0 then
		ff:Hide()
		return
	end

	local count = #displayList
	local isHoriz = (dir == "LEFT" or dir == "RIGHT")
	local fw = isHoriz and (count * size + (count - 1) * spacing + 8) or (size + 8)
	local fh = isHoriz and (size + 8) or (count * size + (count - 1) * spacing + 8)
	ff:SetSize(fw, fh)
	UIStyle.ApplyBox(ff, UIStyle.COLORS.mainBg, btn.elemInfo.color)
	ff:SetScript("OnLeave", function()
		ScheduleFlyoutHide(btn)
	end)

	ff:ClearAllPoints()
	if dir == "UP" then
		ff:SetPoint("BOTTOM", btn, "TOP", 0, 4)
	elseif dir == "DOWN" then
		ff:SetPoint("TOP", btn, "BOTTOM", 0, -4)
	elseif dir == "LEFT" then
		ff:SetPoint("RIGHT", btn, "LEFT", -4, 0)
	else
		ff:SetPoint("LEFT", btn, "RIGHT", 4, 0)
	end

	for i, totem in ipairs(displayList) do
		local fb = ff.buttons[i]
		if not fb then
			fb = CreateFrame("Button", nil, ff, "SecureActionButtonTemplate,BackdropTemplate")
			fb:RegisterForClicks("AnyDown", "AnyUp")
			local tex = fb:CreateTexture(nil, "ARTWORK")
			tex:SetPoint("TOPLEFT", 2, -2)
			tex:SetPoint("BOTTOMRIGHT", -2, 2)
			tex:SetTexCoord(unpack(UIStyle.GetTexCoords()))
			fb.icon = tex
			ff.buttons[i] = fb
		end
		fb.totemID = totem.id
		fb:SetSize(size, size)
		local isSelected = (totem.id == btn.spellID or totem.name == btn.spellName)
		UIStyle.ApplyBox(fb, UIStyle.COLORS.btnBg, isSelected and UIStyle.COLORS.gold or btn.elemInfo.color)
		fb.icon:SetTexture(totem.icon or btn.elemInfo.fallbackIcon)
		-- Left-Click casts & selects; Right-Click selects without casting
		fb:SetAttribute("type1", "spell")
		fb:SetAttribute("spell1", totem.name)
		fb:SetAttribute("type2", nil)
		fb:ClearAllPoints()
		local offset = (i - 1) * (size + spacing) + 4
		if dir == "UP" then
			fb:SetPoint("BOTTOM", ff, "BOTTOM", 0, offset)
		elseif dir == "DOWN" then
			fb:SetPoint("TOP", ff, "TOP", 0, -offset)
		elseif dir == "LEFT" then
			fb:SetPoint("RIGHT", ff, "RIGHT", -offset, 0)
		else
			fb:SetPoint("LEFT", ff, "LEFT", offset, 0)
		end

		fb:SetScript("PostClick", function()
			if not InCombatLockdown() then
				ShamanMate:GetActiveSetTable()[btn.slot] = totem.id
				SetSlotSpell(btn, totem.id)
				UpdateCastSetMacro()
				if mode == "ALWAYS" then
					BuildFlyoutForSlot(btn)
				else
					ff:Hide()
				end
				local reg = LibStub("AceConfigRegistry-3.0", true)
				if reg then reg:NotifyChange("ShamanMate Options") end
			end
		end)
		fb:SetScript("OnEnter", function(self)
			if GameTooltip then
				GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
				GameTooltip:SetSpellByID(totem.id)
				GameTooltip:AddLine(L["flyout_btn_hint"], 0.75, 0.75, 0.80)
				GameTooltip:Show()
			end
		end)
		fb:SetScript("OnLeave", function()
			if GameTooltip then GameTooltip:Hide() end
			ScheduleFlyoutHide(btn)
		end)
		fb:Show()
	end

	if mode == "ALWAYS" then
		ff:Show()
	end
end

local function CreateSlotButton(parent, elem)
	local btn = CreateFrame("Button", "ShamanMateTotemBtn" .. elem.slot, parent, "SecureActionButtonTemplate,BackdropTemplate")
	btn.slot = elem.slot
	btn.elemInfo = elem
	btn:RegisterForClicks("AnyDown", "AnyUp")
	UIStyle.ApplyBox(btn, UIStyle.COLORS.boxBg, elem.color)

	local icon = btn:CreateTexture(nil, "ARTWORK")
	icon:SetPoint("TOPLEFT", 2, -2)
	icon:SetPoint("BOTTOMRIGHT", -2, 2)
	icon:SetTexCoord(unpack(UIStyle.GetTexCoords()))
	icon:SetTexture(elem.fallbackIcon)
	btn.icon = icon

	local cd = CreateFrame("Cooldown", nil, btn, "CooldownFrameTemplate")
	cd:SetAllPoints(icon)
	cd:SetDrawEdge(false)
	btn.cooldown = cd

	local timerText = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	timerText:SetPoint("CENTER", 0, 1)
	UIStyle.ApplyFont(timerText, 13, "OUTLINE")
	btn.timerText = timerText

	local pulseBar = CreateFrame("StatusBar", nil, btn)
	pulseBar:SetHeight(4)
	pulseBar:SetPoint("BOTTOMLEFT", 2, 2)
	pulseBar:SetPoint("BOTTOMRIGHT", -2, 2)
	pulseBar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
	pulseBar:SetStatusBarColor(elem.color[1], elem.color[2], elem.color[3], 0.95)
	pulseBar:SetMinMaxValues(0, 1)
	pulseBar:Hide()
	btn.pulseBar = pulseBar

	local warnBorder = btn:CreateTexture(nil, "OVERLAY")
	warnBorder:SetAllPoints(btn)
	warnBorder:SetColorTexture(1.0, 0.25, 0.15, 0.28)
	warnBorder:Hide()
	btn.warnBorder = warnBorder

	btn:EnableMouseWheel(true)
	btn:SetScript("OnMouseWheel", function(self, delta)
		CycleSlotTotem(self, delta)
	end)

	btn:SetScript("OnEnter", function(self)
		local mode = ShamanMate.db and ShamanMate.db.profile and ShamanMate.db.profile.totemBar.flyoutMode or "HOVER"
		if mode == "HOVER" and not InCombatLockdown() then
			HideAllFlyouts(self.slot)
			BuildFlyoutForSlot(self)
			if self.flyoutFrame and #self.flyoutFrame.buttons > 0 then
				self.flyoutFrame:Show()
			end
		end
		if GameTooltip then
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			if self.spellID then
				GameTooltip:SetSpellByID(self.spellID)
			else
				GameTooltip:AddLine(L["element_" .. elem.key], elem.color[1], elem.color[2], elem.color[3])
			end
			GameTooltip:AddLine(L["totem_btn_hint"], 0.75, 0.75, 0.80)
			GameTooltip:Show()
		end
	end)
	btn:SetScript("OnLeave", function(self)
		if GameTooltip then GameTooltip:Hide() end
		ScheduleFlyoutHide(self)
	end)
	btn:SetScript("PostClick", function(self, mouseButton)
		local mode = ShamanMate.db and ShamanMate.db.profile and ShamanMate.db.profile.totemBar.flyoutMode or "HOVER"
		if mouseButton == "RightButton" then
			if not InCombatLockdown() then
				if self.flyoutFrame and self.flyoutFrame:IsShown() and mode ~= "ALWAYS" then
					self.flyoutFrame:Hide()
				else
					HideAllFlyouts(self.slot)
					BuildFlyoutForSlot(self)
					if self.flyoutFrame then self.flyoutFrame:Show() end
				end
			end
		elseif mode ~= "ALWAYS" then
			HideAllFlyouts(nil)
		end
	end)

	return btn
end

function TotemBar:GetCurrentSlotSpells()
	local out = {}
	for _, elem in ipairs(SpellData.ELEMENTS) do
		local btn = slotButtons[elem.slot]
		if btn and btn.hasKnownTotem and btn.spellID then
			out[elem.slot] = btn.spellID
		end
	end
	return out
end

function TotemBar:ApplyActiveSet()
	if InCombatLockdown() then
		pendingRebuild = true
		return
	end
	local activeSet, setName = ShamanMate:GetActiveSetTable()
	for _, elem in ipairs(SpellData.ELEMENTS) do
		local btn = slotButtons[elem.slot]
		if btn then
			local known = SpellData.GetKnownTotems(elem.slot)
			local savedID = activeSet[elem.slot]
			btn.hasKnownTotem = (#known > 0) and (savedID ~= 0)
			local chosenID = nil
			if btn.hasKnownTotem then
				if savedID then
					local savedName = Compat.GetSpellName(savedID)
					for _, t in ipairs(known) do
						if t.id == savedID or (savedName and t.name == savedName) then
							chosenID = t.id
							break
						end
					end
				end
				if not chosenID then
					chosenID = known[1].id
				end
			elseif ShamanMate.testMode then
				chosenID = (savedID and savedID ~= 0) and savedID or (SpellData.TOTEMS[elem.slot][1] and SpellData.TOTEMS[elem.slot][1].id)
			end
			SetSlotSpell(btn, chosenID)
			BuildFlyoutForSlot(btn)
		end
	end
	if setButton and setButton.label then
		setButton.label:SetText(string.sub(setName or "Solo", 1, 4))
	end
	UpdateCastSetMacro()
end

function TotemBar:Layout()
	if not anchorFrame then return end
	if InCombatLockdown() then
		pendingRebuild = true
		return
	end
	local cfg = ShamanMate.db.profile.totemBar
	local size = cfg.buttonSize or 42
	local spacing = cfg.spacing or 6
	local horiz = (cfg.orientation ~= "VERTICAL")

	local anyKnownSlot = false
	for _, elem in ipairs(SpellData.ELEMENTS) do
		local btn = slotButtons[elem.slot]
		if btn and btn.hasKnownTotem then
			anyKnownSlot = true
			break
		end
	end

	local items = {}
	if castSetButton then
		if cfg.showCastSet ~= false and (anyKnownSlot or ShamanMate.testMode) then
			castSetButton:Show()
			items[#items + 1] = castSetButton
		else
			castSetButton:Hide()
		end
	end
	for _, elem in ipairs(SpellData.ELEMENTS) do
		local btn = slotButtons[elem.slot]
		if btn then
			if btn.hasKnownTotem or ShamanMate.testMode then
				btn:Show()
				items[#items + 1] = btn
			else
				btn:Hide()
				if btn.flyoutFrame then btn.flyoutFrame:Hide() end
			end
		end
	end

	local recallID, recallName, recallIcon = SpellData.GetKnownRecallSpell()
	if recallButton then
		if cfg.showRecall and (recallName or ShamanMate.testMode) then
			recallButton:Show()
			recallButton.icon:SetTexture(recallIcon or "Interface\\Icons\\Spell_Shaman_TotemRecall")
			if recallName then
				recallButton:SetAttribute("type", "spell")
				recallButton:SetAttribute("spell", recallName)
			else
				recallButton:SetAttribute("type", nil)
			end
			recallButton.spellID = recallID
			items[#items + 1] = recallButton
		else
			recallButton:Hide()
		end
	end

	if setButton then
		if cfg.showSetButton and (anyKnownSlot or ShamanMate.testMode) then
			setButton:Show()
			items[#items + 1] = setButton
		else
			setButton:Hide()
		end
	end

	local count = #items
	local totalW = (count > 0 and horiz) and (count * size + (count - 1) * spacing) or size
	local totalH = (count > 0 and not horiz) and (count * size + (count - 1) * spacing) or size
	anchorFrame:SetSize(totalW, totalH)

	for i, btn in ipairs(items) do
		btn:SetSize(size, size)
		btn:ClearAllPoints()
		local off = (i - 1) * (size + spacing)
		if horiz then
			btn:SetPoint("LEFT", anchorFrame, "LEFT", off, 0)
		else
			btn:SetPoint("TOP", anchorFrame, "TOP", 0, -off)
		end
	end

	if twistBar then
		twistBar:SetSize(totalW, 12)
		twistBar:ClearAllPoints()
		twistBar:SetPoint("BOTTOM", anchorFrame, "TOP", 0, 5)
	end

	RestorePos(anchorFrame)
end

function TotemBar:SetLocked(locked)
	if not anchorFrame or not dragOverlay then return end
	if locked then
		dragOverlay:Hide()
	else
		dragOverlay:Show()
	end
end

local function UpdateTimers()
	if not anchorFrame or not anchorFrame:IsShown() then return end
	local cfg = ShamanMate.db.profile.totemBar
	local now = GetTime()
	local threshold = cfg.expiringThreshold or 10

	if ShamanMate.testMode then
		local demoTimes = { 48.2, 24.5, 8.3, 112.0 }
		for _, elem in ipairs(SpellData.ELEMENTS) do
			local btn = slotButtons[elem.slot]
			if btn then
				local rem = demoTimes[elem.slot] or 30
				btn.timerText:SetText(Compat.FormatTime(rem))
				btn.timerText:SetTextColor(rem <= threshold and 1 or 1, rem <= threshold and 0.35 or 1, rem <= threshold and 0.25 or 1)
				btn.warnBorder:SetShown(rem <= threshold)
				if cfg.showPulseBar then
					btn.pulseBar:SetValue((now % 3.0) / 3.0)
					btn.pulseBar:Show()
				else
					btn.pulseBar:Hide()
				end
			end
		end
		if twistBar then
			if cfg.showTwistTimer then
				local demoTwist = 10 - (now % 10)
				twistBar:SetValue(demoTwist)
				twistBar.text:SetText(format("WF Twist: %.1fs", demoTwist))
				twistBar:Show()
			else
				twistBar:Hide()
			end
		end
		return
	end

	for _, elem in ipairs(SpellData.ELEMENTS) do
		local btn = slotButtons[elem.slot]
		if btn then
			local haveTotem, totemName, startTime, duration, icon = false, "", 0, 0, nil
			local gotSecret = false
			if type(_G.GetTotemInfo) == "function" then
				local ok, h, n, s, d, ic = pcall(_G.GetTotemInfo, elem.slot)
				if ok then
					if Compat.IsSecretValue(h) or Compat.IsSecretValue(s) or Compat.IsSecretValue(d) then
						gotSecret = true
					else
						haveTotem = Compat.SafeBool(h, false)
						totemName = Compat.SafeString(n, "")
						startTime = Compat.SafeNumber(s, 0) or 0
						duration = Compat.SafeNumber(d, 0) or 0
						icon = not Compat.IsSecretValue(ic) and ic or nil
					end
				end
			end

			-- Secret-safe fallback: use locally tracked cast timer when GetTotemInfo returns secret values in combat
			if gotSecret then
				local tracked = localTotemTrack[elem.slot]
				if tracked and tracked.startTime and tracked.duration and (tracked.startTime + tracked.duration) > now then
					haveTotem = true
					totemName = tracked.name or ""
					startTime = tracked.startTime
					duration = tracked.duration
					icon = tracked.icon
				end
			elseif not haveTotem then
				localTotemTrack[elem.slot] = nil
			end

			local rem = (haveTotem and duration > 0) and (startTime + duration - now) or 0
			if rem > 0 then
				if icon then btn.icon:SetTexture(icon) end
				btn.timerText:SetText(Compat.FormatTime(rem))
				if rem <= threshold then
					btn.timerText:SetTextColor(1.0, 0.32, 0.25)
					btn.warnBorder:SetShown((math.floor(now * 4) % 2) == 0)
				else
					btn.timerText:SetTextColor(1.0, 1.0, 1.0)
					btn.warnBorder:Hide()
				end
				if cfg.showPulseBar then
					local pulse = SpellData.GetPulseForTotemName(totemName)
					if pulse and pulse > 0 then
						local elapsed = (now - startTime) % pulse
						btn.pulseBar:SetValue(elapsed / pulse)
						btn.pulseBar:Show()
					else
						btn.pulseBar:Hide()
					end
				else
					btn.pulseBar:Hide()
				end
			else
				btn.icon:SetTexture(btn.baseIcon or elem.fallbackIcon)
				btn.timerText:SetText("")
				btn.warnBorder:Hide()
				btn.pulseBar:Hide()
			end
		end
	end

	-- Windfury Totem-Twist 10s timer
	if twistBar then
		local twistRem = (wfDropTime > 0) and (wfDropTime + 10.0 - now) or 0
		if cfg.showTwistTimer and twistRem > 0 then
			twistBar:SetValue(twistRem)
			twistBar.text:SetText(format("WF Twist: %.1fs", twistRem))
			twistBar:Show()
		else
			twistBar:Hide()
		end
	end
end

function TotemBar:RefreshAll()
	if not anchorFrame then return end
	local show = ShamanMate:ShouldShowBars() and ShamanMate.db.profile.totemBar.enabled
	if not InCombatLockdown() then
		anchorFrame:SetShown(show)
		self:ApplyActiveSet()
		self:Layout()
	else
		pendingRebuild = true
	end
	self:SetLocked(ShamanMate.db.profile.locked)
	UpdateTimers()
end

function TotemBar:Initialize()
	if anchorFrame then return end

	anchorFrame = CreateFrame("Frame", "ShamanMateTotemBar", UIParent)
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
	dragLbl:SetText(L["drag_totem_bar"])
	UIStyle.ApplyFont(dragLbl, 10)
	dragOverlay:Hide()

	-- 1-Click Totem Set Drop button (/castsequence)
	castSetButton = CreateFrame("Button", "ShamanMateCastSetBtn", anchorFrame, "SecureActionButtonTemplate,BackdropTemplate")
	castSetButton:RegisterForClicks("AnyDown", "AnyUp")
	UIStyle.ApplyBox(castSetButton, UIStyle.COLORS.boxBg, UIStyle.COLORS.gold)
	local csIcon = castSetButton:CreateTexture(nil, "ARTWORK")
	csIcon:SetPoint("TOPLEFT", 2, -2)
	csIcon:SetPoint("BOTTOMRIGHT", -2, 2)
	csIcon:SetTexCoord(unpack(UIStyle.GetTexCoords()))
	csIcon:SetTexture("Interface\\Icons\\Spell_Shaman_Dropall_01")
	castSetButton.icon = csIcon
	castSetButton:SetScript("OnEnter", function(btn)
		if GameTooltip then
			GameTooltip:SetOwner(btn, "ANCHOR_TOP")
			GameTooltip:AddLine(L["showCastSet"], 1, 0.82, 0)
			GameTooltip:AddLine(L["cast_set_hint"]:format(ShamanMate.db.profile.activeSet or "Solo"), 0.85, 0.85, 0.90, true)
			GameTooltip:Show()
		end
	end)
	castSetButton:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)

	for _, elem in ipairs(SpellData.ELEMENTS) do
		slotButtons[elem.slot] = CreateSlotButton(anchorFrame, elem)
	end

	-- Totemic Recall button
	recallButton = CreateFrame("Button", "ShamanMateRecallBtn", anchorFrame, "SecureActionButtonTemplate,BackdropTemplate")
	recallButton:RegisterForClicks("AnyDown", "AnyUp")
	UIStyle.ApplyBox(recallButton, UIStyle.COLORS.boxBg, UIStyle.COLORS.goldMuted)
	local rIcon = recallButton:CreateTexture(nil, "ARTWORK")
	rIcon:SetPoint("TOPLEFT", 2, -2)
	rIcon:SetPoint("BOTTOMRIGHT", -2, 2)
	rIcon:SetTexCoord(unpack(UIStyle.GetTexCoords()))
	rIcon:SetTexture("Interface\\Icons\\Spell_Shaman_TotemRecall")
	recallButton.icon = rIcon
	recallButton:SetScript("OnEnter", function(btn)
		if GameTooltip then
			GameTooltip:SetOwner(btn, "ANCHOR_TOP")
			if btn.spellID then GameTooltip:SetSpellByID(btn.spellID) else GameTooltip:AddLine(L["showRecall"]) end
			GameTooltip:Show()
		end
	end)
	recallButton:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)

	-- Totem Set switcher button
	setButton = CreateFrame("Button", "ShamanMateSetBtn", anchorFrame, BackdropTemplateMixin and "BackdropTemplate" or nil)
	setButton:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	UIStyle.ApplyBox(setButton, UIStyle.COLORS.btnBg, UIStyle.COLORS.goldMuted)
	local sLbl = setButton:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	sLbl:SetPoint("CENTER", 0, 0)
	sLbl:SetTextColor(1, 0.85, 0.25)
	UIStyle.ApplyFont(sLbl, 10, "OUTLINE")
	setButton.label = sLbl
	setButton:SetScript("OnClick", function(_, mouseButton)
		if mouseButton == "RightButton" then
			ShamanMate:OpenConfig("sets")
		elseif not InCombatLockdown() then
			ShamanMate:CycleTotemSet()
		end
	end)
	setButton:SetScript("OnEnter", function(btn)
		if GameTooltip then
			local tbl, setName = ShamanMate:GetActiveSetTable()
			GameTooltip:SetOwner(btn, "ANCHOR_TOP")
			GameTooltip:AddLine(L["activeSet"] .. ": " .. setName, 1, 0.82, 0)
			for _, elem in ipairs(SpellData.ELEMENTS) do
				local sid = tbl[elem.slot]
				local tName = (sid and sid ~= 0) and (Compat.GetSpellName(sid) or ("#" .. tostring(sid))) or "-"
				GameTooltip:AddDoubleLine(L["element_" .. elem.key], tName, elem.color[1], elem.color[2], elem.color[3], 0.92, 0.92, 0.94)
			end
			GameTooltip:AddLine(" ")
			GameTooltip:AddLine(L["set_btn_hint"], 0.75, 0.75, 0.80)
			GameTooltip:Show()
		end
	end)
	setButton:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)

	-- Windfury Twist 10s bar
	twistBar = CreateFrame("StatusBar", nil, anchorFrame, BackdropTemplateMixin and "BackdropTemplate" or nil)
	twistBar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
	twistBar:SetStatusBarColor(0.35, 0.85, 1.0, 0.90)
	twistBar:SetMinMaxValues(0, 10)
	UIStyle.ApplyBox(twistBar, { 0.05, 0.06, 0.08, 0.85 }, { 0.35, 0.75, 0.95, 0.90 })
	local tTxt = twistBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	tTxt:SetPoint("CENTER", 0, 0)
	UIStyle.ApplyFont(tTxt, 10, "OUTLINE")
	twistBar.text = tTxt
	twistBar:Hide()

	-- Optional Masque integration
	local MSQ = LibStub("Masque", true)
	if MSQ then
		local group = MSQ:Group("ShamanMate", L["group_totem_bar"])
		for _, btn in pairs(slotButtons) do
			group:AddButton(btn, { Icon = btn.icon, Cooldown = btn.cooldown })
		end
		group:AddButton(recallButton, { Icon = recallButton.icon })
	end

	local elapsedAccum = 0
	anchorFrame:SetScript("OnUpdate", function(_, elapsed)
		elapsedAccum = elapsedAccum + elapsed
		if elapsedAccum >= 0.1 then
			elapsedAccum = 0
			UpdateTimers()
		end
	end)

	ShamanMate:RegisterEvent("PLAYER_TOTEM_UPDATE", function(_, slot)
		if slot == SpellData.SLOT_AIR and type(_G.GetTotemInfo) == "function" then
			local ok, have, name, start = pcall(_G.GetTotemInfo, slot)
			if ok and Compat.SafeBool(have, false) and SpellData.IsWindfuryTotemName(Compat.SafeString(name, "")) then
				wfDropTime = Compat.SafeNumber(start, GetTime()) or GetTime()
			end
		end
		UpdateTimers()
	end)
	ShamanMate:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED", function(_, unit, _, spellID)
		if Compat.IsSecretValue(unit) or unit ~= "player" then return end
		local cleanID = Compat.SafeNumber(spellID, nil)
		if not cleanID then return end
		if SpellData.IsRecallSpell(cleanID) then
			wipe(localTotemTrack)
			wfDropTime = 0
			UpdateTimers()
			return
		end
		local sName, sIcon = Compat.GetSpellInfo(cleanID)
		local slot, entry = SpellData.FindTotemBySpell(cleanID, sName)
		if slot and entry then
			local now = GetTime()
			localTotemTrack[slot] = {
				id = cleanID,
				name = sName or "",
				icon = sIcon,
				startTime = now,
				duration = entry.duration or 120,
				pulse = entry.pulse,
			}
			if entry.isWindfury then
				wfDropTime = now
			end
			UpdateTimers()
		end
	end)
	ShamanMate:RegisterEvent("SPELLS_CHANGED", function()
		Compat.InvalidateSpellbookCache()
		TotemBar:RefreshAll()
	end)
	pcall(function()
		ShamanMate:RegisterEvent("LEARNED_SPELL_IN_TAB", function()
			Compat.InvalidateSpellbookCache()
			TotemBar:RefreshAll()
		end)
	end)
	ShamanMate:RegisterEvent("PLAYER_REGEN_ENABLED", function()
		if pendingRebuild then
			pendingRebuild = false
			TotemBar:RefreshAll()
		end
	end)

	self:RefreshAll()
end
