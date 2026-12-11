local _, ns = ...
local Compat = ns.Compat
local SpellData = ns.SpellData

local ShamanMate = LibStub("AceAddon-3.0"):NewAddon(
	"ShamanMate",
	"AceConsole-3.0",
	"AceEvent-3.0"
)
ns.addon = ShamanMate
_G.ShamanMate = ShamanMate

local L = LibStub("AceLocale-3.0"):GetLocale("ShamanMate", true)
local MINIMAP_ICON = "Interface\\Icons\\Spell_Nature_StoneClawTotem"

local DEFAULTS = {
	profile = {
		enabled = true,
		locked = true,
		onlyShaman = true,
		uiScale = 1.0,
		uiWidth = 880,
		uiHeight = 580,
		minimap = { hide = false },
		totemBar = {
			enabled = true,
			buttonSize = 42,
			spacing = 6,
			orientation = "HORIZONTAL",
			flyoutMode = "HOVER",
			flyoutDirection = "UP",
			showPulseBar = true,
			showCastSet = true,
			showRecall = true,
			showSetButton = true,
			showTwistTimer = true,
			expiringThreshold = 10,
			pos = { point = "CENTER", relPoint = "CENTER", x = 0, y = -160 },
		},
		trackerBar = {
			enabled = true,
			buttonSize = 36,
			spacing = 6,
			showWeaponMH = true,
			showWeaponOH = true,
			showShield = true,
			showReincarnation = true,
			showCure = true,
			showPurge = true,
			showAstralRecall = true,
			checkTotemItems = true,
			showMaelstrom = true,
			imbueMHSpellID = 8232, -- Windfury Weapon
			imbueOHSpellID = 8024, -- Flametongue Weapon
			shieldSpellID = 324,   -- Lightning Shield
			imbueWarnSeconds = 120,
			shieldLowStacks = 2,
			playSoundAlert = true,
			pos = { point = "CENTER", relPoint = "CENTER", x = 0, y = -215 },
		},
		hud = {
			enabled = true,
			showMaelstromHud = true,
			maelstromSound = true,
			showCooldowns = true,
			iconSize = 32,
			showProcCounter = false,
			pos = { point = "CENTER", relPoint = "CENTER", x = 0, y = -95 },
			procPos = { point = "CENTER", relPoint = "CENTER", x = 200, y = -160 },
		},
		raidAssignments = {},
		tpShowTalentGuide = true,
		tpShowButtonOverlay = true,
		tpGuideCollapsed = true,
		activeSet = "Solo",
		sets = {
			Solo    = { [1] = 3599, [2] = 8075, [3] = 5394, [4] = 8512 },
			Dungeon = { [1] = 8190, [2] = 8075, [3] = 5675, [4] = 8512 },
			Raid    = { [1] = 8227, [2] = 8075, [3] = 5675, [4] = 8512 },
			PvP     = { [1] = 3599, [2] = 8143, [3] = 5394, [4] = 8177 },
		},
	},
}

function ShamanMate:IsPlayerShaman()
	local _, classToken = UnitClass("player")
	return classToken == "SHAMAN"
end

function ShamanMate:ShouldShowBars()
	if not self.db or not self.db.profile or not self.db.profile.enabled then
		return false
	end
	if self.db.profile.onlyShaman and not self:IsPlayerShaman() and not self.testMode then
		return false
	end
	return true
end

function ShamanMate:GetSetTable(setName)
	local p = self.db.profile
	p.sets = p.sets or {}
	local target = setName or p.activeSet or "Solo"
	if type(p.sets[target]) ~= "table" then
		p.sets[target] = {}
	end
	return p.sets[target], target
end

function ShamanMate:GetActiveSetTable()
	return self:GetSetTable(self.db.profile.activeSet or "Solo")
end

function ShamanMate:SelectTotemSet(setName)
	if not self.db or not self.db.profile then return end
	if not setName or setName == "" then return end
	self:GetSetTable(setName)
	self.db.profile.activeSet = setName
	if ns.TotemBar and ns.TotemBar.ApplyActiveSet then
		ns.TotemBar:ApplyActiveSet()
	end
	if ns.TotemBar and ns.TotemBar.Layout then
		ns.TotemBar:Layout()
	end
	if ns.ConfigWindow and ns.ConfigWindow.RefreshFooter then
		ns.ConfigWindow:RefreshFooter()
	end
	LibStub("AceConfigRegistry-3.0"):NotifyChange("ShamanMate Options")
end

function ShamanMate:SaveCurrentBarToSet(setName)
	local tbl, target = self:GetSetTable(setName)
	if ns.TotemBar and ns.TotemBar.GetCurrentSlotSpells then
		local cur = ns.TotemBar:GetCurrentSlotSpells()
		for slot = 1, 4 do
			if cur[slot] ~= nil then
				tbl[slot] = cur[slot]
			end
		end
	end
	self:Print(L["set_saved_msg"]:format(target))
	self:RefreshAllBars()
	LibStub("AceConfigRegistry-3.0"):NotifyChange("ShamanMate Options")
end

function ShamanMate:CycleTotemSet()
	local order = { "Solo", "Dungeon", "Raid", "PvP" }
	local cur = self.db.profile.activeSet or "Solo"
	local nextIdx = 1
	for i, name in ipairs(order) do
		if name == cur then
			nextIdx = (i % #order) + 1
			break
		end
	end
	self:SelectTotemSet(order[nextIdx])
	self:Print(L["set_switched"]:format(order[nextIdx]))
end

function ShamanMate:SetBarsLocked(locked)
	self.db.profile.locked = not not locked
	if ns.TotemBar and ns.TotemBar.SetLocked then
		ns.TotemBar:SetLocked(self.db.profile.locked)
	end
	if ns.TrackerBar and ns.TrackerBar.SetLocked then
		ns.TrackerBar:SetLocked(self.db.profile.locked)
	end
	if ns.HudAlerts and ns.HudAlerts.SetLocked then
		ns.HudAlerts:SetLocked(self.db.profile.locked)
	end
	if ns.ProcTracker and ns.ProcTracker.SetLocked then
		ns.ProcTracker:SetLocked(self.db.profile.locked)
	end
	if ns.ConfigWindow and ns.ConfigWindow.RefreshFooter then
		ns.ConfigWindow:RefreshFooter()
	end
	LibStub("AceConfigRegistry-3.0"):NotifyChange("ShamanMate Options")
end

function ShamanMate:ToggleTestMode()
	self.testMode = not self.testMode
	if ns.TotemBar and ns.TotemBar.RefreshAll then
		ns.TotemBar:RefreshAll()
	end
	if ns.TrackerBar and ns.TrackerBar.RefreshAll then
		ns.TrackerBar:RefreshAll()
	end
	if ns.HudAlerts and ns.HudAlerts.RefreshAll then
		ns.HudAlerts:RefreshAll()
	end
	if ns.ProcTracker and ns.ProcTracker.RefreshAll then
		ns.ProcTracker:RefreshAll()
	end
	if ns.ConfigWindow and ns.ConfigWindow.RefreshFooter then
		ns.ConfigWindow:RefreshFooter()
	end
	self:Print(self.testMode and L["test_mode_on"] or L["test_mode_off"])
end

function ShamanMate:RefreshAllBars()
	if ns.TotemBar and ns.TotemBar.RefreshAll then
		ns.TotemBar:RefreshAll()
	end
	if ns.TrackerBar and ns.TrackerBar.RefreshAll then
		ns.TrackerBar:RefreshAll()
	end
	if ns.HudAlerts and ns.HudAlerts.RefreshAll then
		ns.HudAlerts:RefreshAll()
	end
	if ns.ProcTracker and ns.ProcTracker.RefreshAll then
		ns.ProcTracker:RefreshAll()
	end
	if ns.ConfigWindow and ns.ConfigWindow.RefreshFooter then
		ns.ConfigWindow:RefreshFooter()
	end
end

function ShamanMate:OpenConfig(sectionKey)
	if ns.ConfigWindow and ns.ConfigWindow.Toggle then
		ns.ConfigWindow:Toggle(sectionKey)
	else
		LibStub("AceConfigDialog-3.0"):Open("ShamanMate Options")
	end
end

function ShamanMate:SetMinimapIconShown(shown)
	self.db.profile.minimap = self.db.profile.minimap or { hide = false }
	self.db.profile.minimap.hide = not shown
	local dbIcon = LibStub("LibDBIcon-1.0", true)
	if dbIcon and dbIcon:IsRegistered("ShamanMate") then
		dbIcon:Refresh("ShamanMate", self.db.profile.minimap)
		if shown then dbIcon:Show("ShamanMate") else dbIcon:Hide("ShamanMate") end
	end
end

function ShamanMate:PopulateTooltip(tooltip)
	if not tooltip then return end
	local enabled = self.db and self.db.profile and self.db.profile.enabled
	local status = enabled and ("|cff55ff55" .. L["status_enabled"] .. "|r") or ("|cffff5555" .. L["status_disabled"] .. "|r")
	tooltip:AddLine("|cff00ccffShamanMate|r  |cff888894v" .. Compat.GetAddOnVersion("ShamanMate") .. "|r")
	tooltip:AddDoubleLine(L["tooltip_status"], status)
	tooltip:AddDoubleLine(L["tooltip_set"], "|cffffd100" .. (self.db.profile.activeSet or "Solo") .. "|r")
	tooltip:AddLine(" ")
	tooltip:AddLine(L["tooltip_left_click"], 0.8, 0.8, 0.8)
	tooltip:AddLine(L["tooltip_right_click"], 0.8, 0.8, 0.8)
	tooltip:AddLine(L["tooltip_shift_click"], 0.8, 0.8, 0.8)
end

function ShamanMate:SetupMinimapIcon()
	local ldb = LibStub("LibDataBroker-1.1", true)
	local dbIcon = LibStub("LibDBIcon-1.0", true)
	if not ldb or not dbIcon then return end
	self.db.profile.minimap = self.db.profile.minimap or { hide = false }
	local dataObj = ldb:GetDataObjectByName("ShamanMate") or ldb:NewDataObject("ShamanMate", {
		type = "launcher",
		label = "ShamanMate",
		text = "ShamanMate",
		icon = MINIMAP_ICON,
		OnClick = function(_, button)
			if IsShiftKeyDown and IsShiftKeyDown() then
				ShamanMate:CycleTotemSet()
			elseif button == "RightButton" then
				ShamanMate:SetBarsLocked(not ShamanMate.db.profile.locked)
			else
				ShamanMate:OpenConfig()
			end
		end,
		OnTooltipShow = function(tooltip)
			ShamanMate:PopulateTooltip(tooltip)
		end,
	})
	if dataObj then
		if not dbIcon:IsRegistered("ShamanMate") then
			dbIcon:Register("ShamanMate", dataObj, self.db.profile.minimap)
		else
			dbIcon:Refresh("ShamanMate", self.db.profile.minimap)
		end
	end
end

function ShamanMate_OnAddonCompartmentClick(_, button)
	if button == "RightButton" then
		ShamanMate:SetBarsLocked(not ShamanMate.db.profile.locked)
	else
		ShamanMate:OpenConfig()
	end
end

function ShamanMate_OnAddonCompartmentEnter(_, menuButtonFrame)
	if not GameTooltip or not menuButtonFrame then return end
	GameTooltip:SetOwner(menuButtonFrame, "ANCHOR_LEFT")
	ShamanMate:PopulateTooltip(GameTooltip)
	GameTooltip:Show()
end

function ShamanMate_OnAddonCompartmentLeave()
	if GameTooltip then GameTooltip:Hide() end
end

local function BuildTotemChoices(slot)
	local choices = {
		[0] = "|cff888894" .. L["set_slot_empty"] .. "|r",
	}
	local known = SpellData.GetKnownTotems(slot)
	local knownNames = {}
	for _, t in ipairs(known) do
		choices[t.id] = t.name
		if t.name then knownNames[t.name] = true end
	end
	if #known == 0 then
		for _, entry in ipairs(SpellData.TOTEMS[slot] or {}) do
			local name = Compat.GetSpellName(entry.id)
			if name and not knownNames[name] then
				choices[entry.id] = "|cff777784" .. name .. " (" .. L["set_not_learned"] .. ")|r"
			end
		end
	end
	return choices
end

local function ResolveTotemChoice(slot, savedID)
	if savedID == 0 then return 0 end
	local choices = BuildTotemChoices(slot)
	if savedID and choices[savedID] then
		return savedID
	end
	if savedID then
		local savedName = Compat.GetSpellName(savedID)
		if savedName then
			for id in pairs(choices) do
				if id ~= 0 and Compat.GetSpellName(id) == savedName then
					return id
				end
			end
		end
	end
	local known = SpellData.GetKnownTotems(slot)
	if known[1] then
		return known[1].id
	end
	return savedID or 0
end

local function FormatSetsOverview()
	local order = { "Solo", "Dungeon", "Raid", "PvP" }
	local active = (ShamanMate.db and ShamanMate.db.profile and ShamanMate.db.profile.activeSet) or "Solo"
	local lines = {}
	for _, setName in ipairs(order) do
		local tbl = ShamanMate:GetSetTable(setName)
		local names = {}
		for slot = 1, 4 do
			local sid = tbl[slot]
			if sid and sid ~= 0 then
				names[#names + 1] = Compat.GetSpellName(sid) or ("#" .. tostring(sid))
			else
				names[#names + 1] = "-"
			end
		end
		local prefix = (setName == active) and "|cffffd100► " or "|cff9999a8  "
		lines[#lines + 1] = prefix .. setName .. ":|r " .. table.concat(names, "  •  ")
	end
	return table.concat(lines, "\n")
end

local function BuildImbueChoices()
	local choices = {}
	local known = SpellData.GetKnownWeaponImbues()
	if #known > 0 then
		for _, item in ipairs(known) do
			choices[item.id] = item.name
		end
	else
		for _, entry in ipairs(SpellData.WEAPON_IMBUES) do
			local name = Compat.GetSpellName(entry.id)
			if name then choices[entry.id] = name end
		end
	end
	return choices
end

local function BuildShieldChoices()
	local choices = {}
	local known = SpellData.GetKnownShields()
	if #known > 0 then
		for _, item in ipairs(known) do
			choices[item.id] = item.name
		end
	else
		for _, entry in ipairs(SpellData.SHIELDS) do
			local name = Compat.GetSpellName(entry.id)
			if name then choices[entry.id] = name end
		end
	end
	return choices
end

function ShamanMate:BuildOptions()
	local function getTB(key) return self.db.profile.totemBar[key] end
	local function setTB(key, val)
		self.db.profile.totemBar[key] = val
		self:RefreshAllBars()
	end
	local function getTR(key) return self.db.profile.trackerBar[key] end
	local function setTR(key, val)
		self.db.profile.trackerBar[key] = val
		self:RefreshAllBars()
	end

	local opts = {
		type = "group",
		name = "ShamanMate",
		args = {
			general = {
				order = 1,
				type = "group",
				name = L["group_general"],
				args = {
					core = {
						order = 1,
						type = "group",
						inline = true,
						name = L["section_core"],
						args = {
							enabled = {
								order = 1,
								type = "toggle",
								width = "full",
								name = L["enabled"],
								desc = L["enabled_desc"],
								get = function() return self.db.profile.enabled end,
								set = function(_, v)
									self.db.profile.enabled = v
									self:RefreshAllBars()
								end,
							},
							onlyShaman = {
								order = 2,
								type = "toggle",
								width = "full",
								name = L["onlyShaman"],
								desc = L["onlyShaman_desc"],
								get = function() return self.db.profile.onlyShaman end,
								set = function(_, v)
									self.db.profile.onlyShaman = v
									self:RefreshAllBars()
								end,
							},
							locked = {
								order = 3,
								type = "toggle",
								width = "full",
								name = L["locked"],
								desc = L["locked_desc"],
								get = function() return self.db.profile.locked end,
								set = function(_, v) self:SetBarsLocked(v) end,
							},
						},
					},
					interface = {
						order = 2,
						type = "group",
						inline = true,
						name = L["section_interface"],
						args = {
							minimapIcon = {
								order = 1,
								type = "toggle",
								width = "full",
								name = L["minimapIcon"],
								desc = L["minimapIcon_desc"],
								get = function() return not (self.db.profile.minimap and self.db.profile.minimap.hide) end,
								set = function(_, v) self:SetMinimapIconShown(v) end,
							},
							uiScale = {
								order = 2,
								type = "range",
								width = 1.5,
								min = 0.75,
								max = 1.40,
								step = 0.05,
								isPercent = true,
								name = L["uiScale"],
								desc = L["uiScale_desc"],
								get = function() return self.db.profile.uiScale or 1.0 end,
								set = function(_, v)
									self.db.profile.uiScale = v
									if ns.ConfigWindow and ns.ConfigWindow.ApplyScale then
										ns.ConfigWindow:ApplyScale()
									end
								end,
							},
						},
					},
				},
			},
			totemBar = {
				order = 2,
				type = "group",
				name = L["group_totem_bar"],
				args = {
					layout = {
						order = 1,
						type = "group",
						inline = true,
						name = L["section_totem_layout"],
						args = {
							enabled = {
								order = 1,
								type = "toggle",
								width = "full",
								name = L["tb_enabled"],
								desc = L["tb_enabled_desc"],
								get = function() return getTB("enabled") end,
								set = function(_, v) setTB("enabled", v) end,
							},
							buttonSize = {
								order = 2,
								type = "range",
								width = 1.3,
								min = 28,
								max = 64,
								step = 2,
								name = L["buttonSize"],
								get = function() return getTB("buttonSize") end,
								set = function(_, v) setTB("buttonSize", v) end,
							},
							spacing = {
								order = 3,
								type = "range",
								width = 1.3,
								min = 0,
								max = 20,
								step = 1,
								name = L["spacing"],
								get = function() return getTB("spacing") end,
								set = function(_, v) setTB("spacing", v) end,
							},
							orientation = {
								order = 4,
								type = "select",
								width = 1.3,
								name = L["orientation"],
								values = { HORIZONTAL = L["horizontal"], VERTICAL = L["vertical"] },
								get = function() return getTB("orientation") end,
								set = function(_, v) setTB("orientation", v) end,
							},
							flyoutMode = {
								order = 5,
								type = "select",
								width = 1.3,
								name = L["flyoutMode"],
								desc = L["flyoutMode_desc"],
								values = {
									HOVER = L["flyout_hover"],
									CLICK = L["flyout_click"],
									ALWAYS = L["flyout_always"],
								},
								get = function() return getTB("flyoutMode") or "HOVER" end,
								set = function(_, v) setTB("flyoutMode", v) end,
							},
							flyoutDirection = {
								order = 6,
								type = "select",
								width = 1.3,
								name = L["flyoutDirection"],
								values = { UP = L["dir_up"], DOWN = L["dir_down"], LEFT = L["dir_left"], RIGHT = L["dir_right"] },
								get = function() return getTB("flyoutDirection") end,
								set = function(_, v) setTB("flyoutDirection", v) end,
							},
						},
					},
					features = {
						order = 2,
						type = "group",
						inline = true,
						name = L["section_totem_features"],
						args = {
							showPulseBar = {
								order = 1,
								type = "toggle",
								width = "full",
								name = L["showPulseBar"],
								desc = L["showPulseBar_desc"],
								get = function() return getTB("showPulseBar") end,
								set = function(_, v) setTB("showPulseBar", v) end,
							},
							showCastSet = {
								order = 2,
								type = "toggle",
								width = "full",
								name = L["showCastSet"],
								desc = L["showCastSet_desc"],
								get = function() return getTB("showCastSet") ~= false end,
								set = function(_, v) setTB("showCastSet", v) end,
							},
							showRecall = {
								order = 3,
								type = "toggle",
								width = "full",
								name = L["showRecall"],
								desc = L["showRecall_desc"],
								get = function() return getTB("showRecall") end,
								set = function(_, v) setTB("showRecall", v) end,
							},
							showSetButton = {
								order = 3,
								type = "toggle",
								width = "full",
								name = L["showSetButton"],
								desc = L["showSetButton_desc"],
								get = function() return getTB("showSetButton") end,
								set = function(_, v) setTB("showSetButton", v) end,
							},
							showTwistTimer = {
								order = 4,
								type = "toggle",
								width = "full",
								name = L["showTwistTimer"],
								desc = L["showTwistTimer_desc"],
								get = function() return getTB("showTwistTimer") end,
								set = function(_, v) setTB("showTwistTimer", v) end,
							},
							expiringThreshold = {
								order = 5,
								type = "range",
								width = 1.5,
								min = 3,
								max = 30,
								step = 1,
								name = L["expiringThreshold"],
								desc = L["expiringThreshold_desc"],
								get = function() return getTB("expiringThreshold") end,
								set = function(_, v) setTB("expiringThreshold", v) end,
							},
						},
					},
				},
			},
			sets = {
				order = 3,
				type = "group",
				name = L["group_sets"],
				args = {
					selector = {
						order = 1,
						type = "group",
						inline = true,
						name = L["section_active_set"],
						args = {
							activeSet = {
								order = 1,
								type = "select",
								width = 1.2,
								name = L["activeSet"],
								values = { Solo = "Solo", Dungeon = "Dungeon", Raid = "Raid", PvP = "PvP" },
								get = function() return self.db.profile.activeSet or "Solo" end,
								set = function(_, v) self:SelectTotemSet(v) end,
							},
							saveCurrentBar = {
								order = 2,
								type = "execute",
								width = 1.6,
								name = L["set_save_bar_btn"],
								desc = L["set_save_bar_desc"],
								func = function() self:SaveCurrentBarToSet(self.db.profile.activeSet or "Solo") end,
							},
						},
					},
					slots = {
						order = 2,
						type = "group",
						inline = true,
						name = L["section_set_totems"],
						args = {
							fire = {
								order = 1,
								type = "select",
								width = 1.4,
								name = "|cffff6b24" .. L["element_fire"] .. "|r",
								values = function() return BuildTotemChoices(SpellData.SLOT_FIRE) end,
								get = function() return ResolveTotemChoice(SpellData.SLOT_FIRE, self:GetActiveSetTable()[SpellData.SLOT_FIRE]) end,
								set = function(_, v)
									self:GetActiveSetTable()[SpellData.SLOT_FIRE] = v
									self:RefreshAllBars()
									LibStub("AceConfigRegistry-3.0"):NotifyChange("ShamanMate Options")
								end,
							},
							earth = {
								order = 2,
								type = "select",
								width = 1.4,
								name = "|cffc78f3d" .. L["element_earth"] .. "|r",
								values = function() return BuildTotemChoices(SpellData.SLOT_EARTH) end,
								get = function() return ResolveTotemChoice(SpellData.SLOT_EARTH, self:GetActiveSetTable()[SpellData.SLOT_EARTH]) end,
								set = function(_, v)
									self:GetActiveSetTable()[SpellData.SLOT_EARTH] = v
									self:RefreshAllBars()
									LibStub("AceConfigRegistry-3.0"):NotifyChange("ShamanMate Options")
								end,
							},
							water = {
								order = 3,
								type = "select",
								width = 1.4,
								name = "|cff389eff" .. L["element_water"] .. "|r",
								values = function() return BuildTotemChoices(SpellData.SLOT_WATER) end,
								get = function() return ResolveTotemChoice(SpellData.SLOT_WATER, self:GetActiveSetTable()[SpellData.SLOT_WATER]) end,
								set = function(_, v)
									self:GetActiveSetTable()[SpellData.SLOT_WATER] = v
									self:RefreshAllBars()
									LibStub("AceConfigRegistry-3.0"):NotifyChange("ShamanMate Options")
								end,
							},
							air = {
								order = 4,
								type = "select",
								width = 1.4,
								name = "|cff73e0ff" .. L["element_air"] .. "|r",
								values = function() return BuildTotemChoices(SpellData.SLOT_AIR) end,
								get = function() return ResolveTotemChoice(SpellData.SLOT_AIR, self:GetActiveSetTable()[SpellData.SLOT_AIR]) end,
								set = function(_, v)
									self:GetActiveSetTable()[SpellData.SLOT_AIR] = v
									self:RefreshAllBars()
									LibStub("AceConfigRegistry-3.0"):NotifyChange("ShamanMate Options")
								end,
							},
						},
					},
					overview = {
						order = 3,
						type = "group",
						inline = true,
						name = L["section_sets_overview"],
						args = {
							summary = {
								order = 1,
								type = "description",
								fontSize = "medium",
								name = FormatSetsOverview,
							},
						},
					},
				},
			},
			trackers = {
				order = 4,
				type = "group",
				name = L["group_trackers"],
				args = {
					bar = {
						order = 1,
						type = "group",
						inline = true,
						name = L["section_tracker_bar"],
						args = {
							enabled = {
								order = 1,
								type = "toggle",
								width = "full",
								name = L["tr_enabled"],
								desc = L["tr_enabled_desc"],
								get = function() return getTR("enabled") end,
								set = function(_, v) setTR("enabled", v) end,
							},
							buttonSize = {
								order = 2,
								type = "range",
								width = 1.3,
								min = 26,
								max = 56,
								step = 2,
								name = L["buttonSize"],
								get = function() return getTR("buttonSize") end,
								set = function(_, v) setTR("buttonSize", v) end,
							},
							spacing = {
								order = 3,
								type = "range",
								width = 1.3,
								min = 0,
								max = 20,
								step = 1,
								name = L["spacing"],
								get = function() return getTR("spacing") end,
								set = function(_, v) setTR("spacing", v) end,
							},
							showWeaponMH = {
								order = 4,
								type = "toggle",
								width = 1.4,
								name = L["showWeaponMH"],
								get = function() return getTR("showWeaponMH") end,
								set = function(_, v) setTR("showWeaponMH", v) end,
							},
							showWeaponOH = {
								order = 5,
								type = "toggle",
								width = 1.4,
								name = L["showWeaponOH"],
								get = function() return getTR("showWeaponOH") end,
								set = function(_, v) setTR("showWeaponOH", v) end,
							},
							showShield = {
								order = 6,
								type = "toggle",
								width = 1.4,
								name = L["showShield"],
								get = function() return getTR("showShield") end,
								set = function(_, v) setTR("showShield", v) end,
							},
							showReincarnation = {
								order = 7,
								type = "toggle",
								width = 1.4,
								name = L["showReincarnation"],
								get = function() return getTR("showReincarnation") end,
								set = function(_, v) setTR("showReincarnation", v) end,
							},
							showCure = {
								order = 8,
								type = "toggle",
								width = 1.4,
								name = L["showCure"],
								get = function() return getTR("showCure") end,
								set = function(_, v) setTR("showCure", v) end,
							},
							showPurge = {
								order = 9,
								type = "toggle",
								width = 1.4,
								name = L["showPurge"],
								get = function() return getTR("showPurge") end,
								set = function(_, v) setTR("showPurge", v) end,
							},
							showAstralRecall = {
								order = 10,
								type = "toggle",
								width = 1.4,
								name = L["showAstralRecall"],
								get = function() return getTR("showAstralRecall") end,
								set = function(_, v) setTR("showAstralRecall", v) end,
							},
							checkTotemItems = {
								order = 11,
								type = "toggle",
								width = "full",
								name = L["checkTotemItems"],
								desc = L["checkTotemItems_desc"],
								get = function() return getTR("checkTotemItems") end,
								set = function(_, v) setTR("checkTotemItems", v) end,
							},
							showMaelstrom = {
								order = 12,
								type = "toggle",
								width = "full",
								name = L["showMaelstrom"],
								desc = L["showMaelstrom_desc"],
								get = function() return getTR("showMaelstrom") end,
								set = function(_, v) setTR("showMaelstrom", v) end,
							},
						},
					},
					spells = {
						order = 2,
						type = "group",
						inline = true,
						name = L["section_tracker_spells"],
						args = {
							imbueMHSpellID = {
								order = 1,
								type = "select",
								width = 1.4,
								name = L["imbueMHSpell"],
								values = BuildImbueChoices,
								get = function() return getTR("imbueMHSpellID") end,
								set = function(_, v) setTR("imbueMHSpellID", v) end,
							},
							imbueOHSpellID = {
								order = 2,
								type = "select",
								width = 1.4,
								name = L["imbueOHSpell"],
								values = BuildImbueChoices,
								get = function() return getTR("imbueOHSpellID") end,
								set = function(_, v) setTR("imbueOHSpellID", v) end,
							},
							shieldSpellID = {
								order = 3,
								type = "select",
								width = 1.4,
								name = L["shieldSpell"],
								values = BuildShieldChoices,
								get = function() return getTR("shieldSpellID") end,
								set = function(_, v) setTR("shieldSpellID", v) end,
							},
							playSoundAlert = {
								order = 4,
								type = "toggle",
								width = "full",
								name = L["playSoundAlert"],
								desc = L["playSoundAlert_desc"],
								get = function() return getTR("playSoundAlert") end,
								set = function(_, v) setTR("playSoundAlert", v) end,
							},
						},
					},
				},
			},
			about = {
				order = 99,
				type = "group",
				name = L["group_about"],
				args = {
					info = {
						order = 1,
						type = "group",
						inline = true,
						name = L["about_info_title"],
						args = {
							summary = {
								order = 1,
								type = "description",
								fontSize = "medium",
								name = function()
									return "|cffffd100ShamanMate|r  |cff888894v" .. Compat.GetAddOnVersion("ShamanMate") .. "|r\n"
										.. L["about_desc"] .. "\n\n"
										.. "|cffc8c8d0" .. L["about_author"] .. ":|r  |cffffd100gOOvER|r\n"
										.. "|cffc8c8d0" .. L["about_license"] .. ":|r  GPL-3.0"
								end,
							},
						},
					},
					links = {
						order = 2,
						type = "group",
						inline = true,
						name = L["about_links_title"],
						args = {
							hint = {
								order = 1,
								type = "description",
								name = "|cff9999a8" .. L["about_copy_hint"] .. "|r",
							},
							github = {
								order = 2,
								type = "input",
								width = "full",
								name = "GitHub",
								get = function() return "https://github.com/WoW-Addons-Reforged/ShamanMate" end,
								set = function() end,
							},
							issues = {
								order = 3,
								type = "input",
								width = "full",
								name = L["about_issues"],
								get = function() return "https://github.com/WoW-Addons-Reforged/ShamanMate/issues" end,
								set = function() end,
							},
							curseforge = {
								order = 4,
								type = "input",
								width = "full",
								name = "CurseForge",
								get = function() return "https://www.curseforge.com/wow/addons/shamanmate" end,
								set = function() end,
							},
							wago = {
								order = 5,
								type = "input",
								width = "full",
								name = "Wago.io",
								get = function() return "https://addons.wago.io/addons/shamanmate" end,
								set = function() end,
							},
						},
					},
					support = {
						order = 3,
						type = "group",
						inline = true,
						name = L["about_support_title"],
						args = {
							thanks = {
								order = 1,
								type = "description",
								fontSize = "medium",
								name = L["about_support_desc"],
							},
							donate = {
								order = 2,
								type = "input",
								width = "full",
								name = L["about_donate"],
								get = function() return "https://donate.goover.dev" end,
								set = function() end,
							},
							kofi = {
								order = 3,
								type = "input",
								width = 1.4,
								name = "Ko-fi",
								get = function() return "https://ko-fi.com/goover" end,
								set = function() end,
							},
							bmc = {
								order = 4,
								type = "input",
								width = 1.4,
								name = "Buy Me a Coffee",
								get = function() return "https://www.buymeacoffee.com/goover" end,
								set = function() end,
							},
						},
					},
				},
			},
		},
	}
	if ns.TalentProfiler and type(ns.TalentProfiler.GetOptionsGroup) == "function" then
		opts.args.talents = ns.TalentProfiler:GetOptionsGroup()
	end
	if ns.RaidTotems and type(ns.RaidTotems.GetOptionsGroup) == "function" then
		opts.args.raid = ns.RaidTotems:GetOptionsGroup()
	end
	opts.args.hud = {
		order = 4.5,
		type = "group",
		name = L["group_hud"],
		args = {
			hudBox = {
				order = 1,
				type = "group",
				inline = true,
				name = L["section_hud_alerts"],
				args = {
					enabled = {
						order = 1,
						type = "toggle",
						width = "full",
						name = L["hud_enabled"],
						get = function() return self.db.profile.hud.enabled end,
						set = function(_, v) self.db.profile.hud.enabled = v; self:RefreshAllBars() end,
					},
					showMaelstromHud = {
						order = 2,
						type = "toggle",
						width = "full",
						name = L["hud_maelstrom"],
						get = function() return self.db.profile.hud.showMaelstromHud end,
						set = function(_, v) self.db.profile.hud.showMaelstromHud = v; self:RefreshAllBars() end,
					},
					maelstromSound = {
						order = 3,
						type = "toggle",
						width = "full",
						name = L["hud_maelstrom_sound"],
						get = function() return self.db.profile.hud.maelstromSound end,
						set = function(_, v) self.db.profile.hud.maelstromSound = v end,
					},
					showCooldowns = {
						order = 4,
						type = "toggle",
						width = "full",
						name = L["hud_cooldowns"],
						get = function() return self.db.profile.hud.showCooldowns end,
						set = function(_, v) self.db.profile.hud.showCooldowns = v; self:RefreshAllBars() end,
					},
					iconSize = {
						order = 5,
						type = "range",
						width = 1.4,
						min = 24,
						max = 52,
						step = 2,
						name = L["buttonSize"],
						get = function() return self.db.profile.hud.iconSize or 32 end,
						set = function(_, v) self.db.profile.hud.iconSize = v; self:RefreshAllBars() end,
					},
				},
			},
			procBox = {
				order = 2,
				type = "group",
				inline = true,
				name = L["section_proc_counter"],
				args = {
					showProcCounter = {
						order = 1,
						type = "toggle",
						width = "full",
						name = L["proc_show"],
						desc = L["proc_show_desc"],
						get = function() return self.db.profile.hud.showProcCounter end,
						set = function(_, v) self.db.profile.hud.showProcCounter = v; self:RefreshAllBars() end,
					},
					resetProcs = {
						order = 2,
						type = "execute",
						width = 1.4,
						name = L["proc_reset_btn"],
						func = function()
							if ns.ProcTracker then ns.ProcTracker:ResetStats() end
							self:Print(L["proc_stats_reset"])
						end,
					},
				},
			},
		},
	}
	return opts
end

function ShamanMate:OnInitialize()
	self.db = LibStub("AceDB-3.0"):New("ShamanMateDB", DEFAULTS, true)
	self.db.RegisterCallback(self, "OnProfileChanged", "OnProfileUpdate")
	self.db.RegisterCallback(self, "OnProfileCopied", "OnProfileUpdate")
	self.db.RegisterCallback(self, "OnProfileReset", "OnProfileUpdate")

	local registry = LibStub("AceConfigRegistry-3.0")
	registry:RegisterOptionsTable("ShamanMate Options", function() return self:BuildOptions() end)
	registry:RegisterOptionsTable("ShamanMate Profiles", LibStub("AceDBOptions-3.0"):GetOptionsTable(self.db))

	local dialog = LibStub("AceConfigDialog-3.0")
	dialog:AddToBlizOptions("ShamanMate Options", "ShamanMate")
	dialog:AddToBlizOptions("ShamanMate Profiles", L["group_profiles"], "ShamanMate")

	self:RegisterChatCommand("sm", "HandleSlashCommand")
	self:RegisterChatCommand("shamanmate", "HandleSlashCommand")
end

function ShamanMate:OnEnable()
	self:SetupMinimapIcon()
	if ns.TotemBar and ns.TotemBar.Initialize then
		ns.TotemBar:Initialize()
	end
	if ns.TrackerBar and ns.TrackerBar.Initialize then
		ns.TrackerBar:Initialize()
	end
	if ns.HudAlerts and ns.HudAlerts.Initialize then
		ns.HudAlerts:Initialize()
	end
	if ns.ProcTracker and ns.ProcTracker.Initialize then
		ns.ProcTracker:Initialize()
	end
	if ns.RaidTotems and ns.RaidTotems.Initialize then
		ns.RaidTotems:Initialize()
	end
	if ns.TalentProfiler and ns.TalentProfiler.Initialize then
		ns.TalentProfiler:Initialize()
	end
end

function ShamanMate:OnProfileUpdate()
	local dbIcon = LibStub("LibDBIcon-1.0", true)
	if dbIcon and dbIcon:IsRegistered("ShamanMate") then
		self.db.profile.minimap = self.db.profile.minimap or { hide = false }
		dbIcon:Refresh("ShamanMate", self.db.profile.minimap)
	end
	if ns.ConfigWindow and ns.ConfigWindow.ApplyScale then
		ns.ConfigWindow:ApplyScale()
	end
	self:RefreshAllBars()
end

function ShamanMate:HandleSlashCommand(input)
	local cmd = string.lower(strtrim and strtrim(input or "") or (input or ""))
	if cmd == "" or cmd == "config" or cmd == "options" then
		self:OpenConfig()
	elseif cmd == "lock" or cmd == "unlock" then
		self:SetBarsLocked(not self.db.profile.locked)
	elseif cmd == "test" then
		self:ToggleTestMode()
	elseif cmd == "set" then
		self:CycleTotemSet()
	elseif cmd == "raid" then
		self:OpenConfig("raid")
	elseif cmd == "guide" or cmd == "talents" then
		if ns.TalentProfiler and ns.TalentProfiler.ToggleStandaloneGuide then
			ns.TalentProfiler:ToggleStandaloneGuide()
		else
			self:OpenConfig("talents")
		end
	elseif cmd == "reset" then
		self.db.profile.totemBar.pos = { point = "CENTER", relPoint = "CENTER", x = 0, y = -160 }
		self.db.profile.trackerBar.pos = { point = "CENTER", relPoint = "CENTER", x = 0, y = -215 }
		self:RefreshAllBars()
		self:Print(L["positions_reset"])
	else
		self:OpenConfig()
	end
end
