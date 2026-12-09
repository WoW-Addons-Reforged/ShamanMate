local _, ns = ...
local ShamanMate = ns.addon
local Compat = ns.Compat
local UIStyle = ns.UIStyle
local L = LibStub("AceLocale-3.0"):GetLocale("ShamanMate", true)

local AceGUI = LibStub("AceGUI-3.0", true)
local AceConfigDialog = LibStub("AceConfigDialog-3.0", true)
local AceConfigRegistry = LibStub("AceConfigRegistry-3.0", true)

if AceGUI and (AceGUI:GetWidgetVersion("ShamanMateConfigHost") or 0) < 1 then
	local function Constructor()
		local frame = CreateFrame("Frame", nil, UIParent)
		frame:Hide()
		local content = CreateFrame("Frame", nil, frame)
		content:SetPoint("TOPLEFT", 0, 0)
		content:SetPoint("BOTTOMRIGHT", 0, 0)

		local widget = {
			frame = frame,
			content = content,
			type = "ShamanMateConfigHost",
			OnAcquire = function(self) self.frame:Show() end,
			OnRelease = function(self)
				self.frame:ClearAllPoints()
				self.frame:Hide()
			end,
			OnWidthSet = function(self, width)
				self.content:SetWidth(width)
				self.content.width = width
			end,
			OnHeightSet = function(self, height)
				self.content:SetHeight(height)
				self.content.height = height
			end,
			SetStatusTable = function() end,
			SetTitle = function() end,
		}
		frame:SetScript("OnSizeChanged", function(_, width, height)
			if width and width > 0 and height and height > 0 then
				content:SetWidth(width)
				content.width = width
				content:SetHeight(height)
				content.height = height
				if widget.PerformLayout then widget:PerformLayout() end
			end
		end)
		return AceGUI:RegisterAsContainer(widget)
	end
	AceGUI:RegisterWidgetType("ShamanMateConfigHost", Constructor, 1)
end

local ConfigWindow = {}
ns.ConfigWindow = ConfigWindow

local mainFrame
local hostWidget
local navButtons = {}
local activeSection = "general"
local refreshPending = false
local refreshWatcher = CreateFrame("Frame")
refreshWatcher:Hide()

local NAV_ITEMS = {
	{ key = "general",  labelKey = "group_general",   icon = "Interface\\Icons\\INV_Gizmo_02" },
	{ key = "totemBar", labelKey = "group_totem_bar", icon = "Interface\\Icons\\Spell_Nature_StoneClawTotem" },
	{ key = "sets",     labelKey = "group_sets",      icon = "Interface\\Icons\\Spell_Shaman_TotemRecall" },
	{ key = "trackers", labelKey = "group_trackers",  icon = "Interface\\Icons\\Spell_Nature_LightningShield" },
	{ key = "hud",      labelKey = "group_hud",       icon = "Interface\\Icons\\Spell_Shaman_MaelstromWeapon" },
	{ key = "raid",     labelKey = "group_raid",      icon = "Interface\\Icons\\Spell_Shaman_Dropall_01" },
	{ key = "talents",  labelKey = "group_talents",   icon = "Interface\\Icons\\Spell_Nature_StormReach" },
	{ key = "profiles", labelKey = "group_profiles",  icon = "Interface\\Icons\\INV_Misc_Book_09" },
	{ key = "about",    labelKey = "group_about",     icon = "Interface\\Icons\\INV_Misc_Note_01" },
}

local function UpdateFooterStates()
	if not mainFrame or not ShamanMate.db or not ShamanMate.db.profile then return end
	local p = ShamanMate.db.profile

	if mainFrame.profileBadge then
		local prof = ShamanMate.db:GetCurrentProfile() or "Default"
		local setName = p.activeSet or "Solo"
		mainFrame.profileBadge:SetText("|cff888894" .. L["group_profiles"] .. ":|r |cffffd100" .. prof .. "|r  |cff666674•|r  |cff73e0ff" .. setName .. "|r")
	end
	if mainFrame.btnLock then
		local unlocked = not p.locked
		mainFrame.btnLock.text:SetText(unlocked and L["btn_lock"] or L["btn_unlock"])
		mainFrame.btnLock:SetActiveState(unlocked)
	end
	if mainFrame.btnTest then
		mainFrame.btnTest:SetActiveState(ShamanMate.testMode)
	end
	if mainFrame.btnToggle then
		mainFrame.btnToggle.text:SetText(p.enabled and ("|cff55ff55" .. L["status_enabled"] .. "|r") or ("|cffff5555" .. L["status_disabled"] .. "|r"))
		mainFrame.btnToggle:SetActiveState(p.enabled)
	end
end

function ConfigWindow:SelectSection(sectionKey)
	if not mainFrame or not hostWidget or not AceConfigDialog then return end
	activeSection = sectionKey or "general"

	for key, btn in pairs(navButtons) do
		btn:SetSelected(key == activeSection)
	end

	local bodyW = math.max(380, (mainFrame.contentArea:GetWidth() or 600) - 32)
	local bodyH = math.max(280, (mainFrame.contentArea:GetHeight() or 440) - 28)
	hostWidget:SetWidth(bodyW)
	hostWidget:SetHeight(bodyH)

	if activeSection == "profiles" then
		AceConfigDialog:Open("ShamanMate Profiles", hostWidget)
	else
		AceConfigDialog:Open("ShamanMate Options", hostWidget, activeSection)
	end
	UpdateFooterStates()
end

refreshWatcher:SetScript("OnUpdate", function(self)
	self:Hide()
	if not refreshPending then return end
	refreshPending = false
	if mainFrame and mainFrame:IsShown() then
		ConfigWindow:SelectSection(activeSection)
	end
end)

if AceConfigRegistry then
	AceConfigRegistry.RegisterCallback(ConfigWindow, "ConfigTableChange", function(_, appName)
		if (appName == "ShamanMate Options" or appName == "ShamanMate Profiles") and mainFrame and mainFrame:IsShown() then
			refreshPending = true
			refreshWatcher:Show()
		end
	end)
end

local function SaveFramePosition(f)
	if not ShamanMate.db or not ShamanMate.db.profile then return end
	local point, _, relPoint, x, y = f:GetPoint(1)
	if point and relPoint then
		ShamanMate.db.profile.windowPos = {
			point = point,
			relPoint = relPoint,
			x = math.floor((x or 0) + 0.5),
			y = math.floor((y or 0) + 0.5),
		}
	end
end

local function RestoreFramePosition(f)
	local pos = ShamanMate.db and ShamanMate.db.profile and ShamanMate.db.profile.windowPos
	f:ClearAllPoints()
	if type(pos) == "table" and pos.point and pos.relPoint then
		f:SetPoint(pos.point, UIParent, pos.relPoint, pos.x or 0, pos.y or 0)
	else
		f:SetPoint("CENTER")
	end
end

local function CreateMainWindow()
	if mainFrame then return mainFrame end

	local p = ShamanMate.db.profile
	local savedW = math.max(720, math.min(1280, tonumber(p.uiWidth) or 880))
	local savedH = math.max(480, math.min(880, tonumber(p.uiHeight) or 580))

	local f = CreateFrame("Frame", "ShamanMateConfigFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
	f:SetSize(savedW, savedH)
	f:SetScale(math.max(0.75, math.min(1.40, tonumber(p.uiScale) or 1.0)))
	RestoreFramePosition(f)
	f:SetFrameStrata("HIGH")
	f:SetToplevel(true)
	f:EnableMouse(true)
	f:SetMovable(true)
	f:SetResizable(true)
	if f.SetResizeBounds then
		f:SetResizeBounds(720, 480, 1280, 880)
	else
		if f.SetMinResize then f:SetMinResize(720, 480) end
		if f.SetMaxResize then f:SetMaxResize(1280, 880) end
	end
	f:SetClampedToScreen(true)
	UIStyle.ApplyElvUIWindowSkin(f)

	function f:SaveWindowPosition()
		SaveFramePosition(self)
	end

	if type(UISpecialFrames) == "table" then
		local found = false
		for i = 1, #UISpecialFrames do
			if UISpecialFrames[i] == "ShamanMateConfigFrame" then
				found = true
				break
			end
		end
		if not found then table.insert(UISpecialFrames, "ShamanMateConfigFrame") end
	end

	local header = UIStyle.CreateHeader(f, "ShamanMate", "v" .. Compat.GetAddOnVersion("ShamanMate"), function()
		f:Hide()
	end)

	local mult = UIStyle.GetMult()
	local footer = CreateFrame("Frame", nil, f, BackdropTemplateMixin and "BackdropTemplate" or nil)
	footer:SetPoint("BOTTOMLEFT", mult, mult)
	footer:SetPoint("BOTTOMRIGHT", -mult, mult)
	footer:SetHeight(38)
	UIStyle.ApplyBox(footer, UIStyle.COLORS.footerBg, nil)

	local btnLock = UIStyle.CreateButton(footer, L["btn_unlock"], 124, 24)
	btnLock:SetPoint("LEFT", 10, 0)
	btnLock:SetScript("OnClick", function()
		ShamanMate:SetBarsLocked(not ShamanMate.db.profile.locked)
	end)
	f.btnLock = btnLock

	local btnTest = UIStyle.CreateButton(footer, L["btn_test"], 108, 24)
	btnTest:SetPoint("LEFT", btnLock, "RIGHT", 6, 0)
	btnTest:SetScript("OnClick", function()
		ShamanMate:ToggleTestMode()
	end)
	f.btnTest = btnTest

	local btnToggle = UIStyle.CreateButton(footer, L["status_enabled"], 98, 24)
	btnToggle:SetPoint("LEFT", btnTest, "RIGHT", 6, 0)
	btnToggle:SetScript("OnClick", function()
		ShamanMate.db.profile.enabled = not ShamanMate.db.profile.enabled
		ShamanMate:RefreshAllBars()
		ConfigWindow:SelectSection(activeSection)
	end)
	f.btnToggle = btnToggle

	local btnClose = UIStyle.CreateButton(footer, _G.CLOSE or "Close", 90, 24)
	btnClose:SetPoint("RIGHT", -24, 0)
	btnClose:SetScript("OnClick", function() f:Hide() end)

	local sizer = CreateFrame("Button", nil, footer)
	sizer:SetSize(20, 20)
	sizer:SetPoint("BOTTOMRIGHT", footer, "BOTTOMRIGHT", -1, 1)
	sizer:SetFrameLevel(footer:GetFrameLevel() + 10)
	sizer:EnableMouse(true)
	sizer:RegisterForDrag("LeftButton")
	sizer:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
	sizer:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
	sizer:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")

	local function finishResize()
		f:StopMovingOrSizing()
		ShamanMate.db.profile.uiWidth = math.floor(f:GetWidth() + 0.5)
		ShamanMate.db.profile.uiHeight = math.floor(f:GetHeight() + 0.5)
		SaveFramePosition(f)
		ConfigWindow:SelectSection(activeSection)
	end
	sizer:SetScript("OnMouseDown", function(_, b) if b == "LeftButton" then f:StartSizing("BOTTOMRIGHT") end end)
	sizer:SetScript("OnMouseUp", finishResize)
	sizer:SetScript("OnDragStart", function() f:StartSizing("BOTTOMRIGHT") end)
	sizer:SetScript("OnDragStop", finishResize)

	local profileBadge = footer:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	profileBadge:SetPoint("RIGHT", btnClose, "LEFT", -14, 0)
	profileBadge:SetJustifyH("RIGHT")
	UIStyle.ApplyFont(profileBadge, 11)
	f.profileBadge = profileBadge

	local sidebar = CreateFrame("Frame", nil, f, BackdropTemplateMixin and "BackdropTemplate" or nil)
	sidebar:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, 0)
	sidebar:SetPoint("BOTTOMLEFT", footer, "TOPLEFT", 0, 0)
	sidebar:SetWidth(206)
	UIStyle.ApplyBox(sidebar, UIStyle.COLORS.sidebarBg, UIStyle.GetElvUI() and nil or { 0.25, 0.22, 0.14, 0.85 })

	local yOff = -10
	for i = 1, #NAV_ITEMS do
		local item = NAV_ITEMS[i]
		if item.key == "profiles" then
			local sep = sidebar:CreateTexture(nil, "ARTWORK")
			sep:SetHeight(mult)
			sep:SetPoint("TOPLEFT", 12, yOff - 3)
			sep:SetPoint("TOPRIGHT", -12, yOff - 3)
			sep:SetColorTexture(0.45, 0.36, 0.14, 0.55)
			yOff = yOff - 10
		end
		local navBtn = UIStyle.CreateNavButton(sidebar, rawget(L, item.labelKey) or item.labelKey, item.icon, 34)
		navBtn:SetPoint("TOPLEFT", 8, yOff)
		navBtn:SetPoint("TOPRIGHT", -8, yOff)
		navBtn:SetScript("OnClick", function() ConfigWindow:SelectSection(item.key) end)
		navButtons[item.key] = navBtn
		yOff = yOff - 38
	end

	local contentArea = CreateFrame("Frame", nil, f, BackdropTemplateMixin and "BackdropTemplate" or nil)
	contentArea:SetPoint("TOPLEFT", sidebar, "TOPRIGHT", 0, 0)
	contentArea:SetPoint("BOTTOMRIGHT", footer, "TOPRIGHT", 0, 0)
	UIStyle.ApplyBox(contentArea, { 0.05, 0.05, 0.07, 0.70 }, UIStyle.GetElvUI() and nil or { 0.20, 0.20, 0.24, 0.70 })
	f.contentArea = contentArea

	hostWidget = AceGUI:Create("ShamanMateConfigHost")
	hostWidget.frame:SetParent(contentArea)
	hostWidget.frame:ClearAllPoints()
	hostWidget.frame:SetPoint("TOPLEFT", contentArea, "TOPLEFT", 16, -14)
	hostWidget.frame:SetPoint("BOTTOMRIGHT", contentArea, "BOTTOMRIGHT", -16, 14)
	hostWidget.frame:Show()

	f:SetScript("OnShow", function() UpdateFooterStates() end)
	f:SetScript("OnHide", function()
		if hostWidget then hostWidget:ReleaseChildren() end
	end)

	mainFrame = f
	return f
end

function ConfigWindow:Toggle(sectionKey)
	local f = CreateMainWindow()
	if f:IsShown() and not sectionKey then
		f:Hide()
		return
	end
	f:Show()
	self:SelectSection(sectionKey or activeSection or "general")
end

function ConfigWindow:RefreshFooter()
	UpdateFooterStates()
end

function ConfigWindow:ApplyScale()
	if not mainFrame or not ShamanMate.db or not ShamanMate.db.profile then return end
	local scale = tonumber(ShamanMate.db.profile.uiScale) or 1.0
	mainFrame:SetScale(math.max(0.75, math.min(1.40, scale)))
end
