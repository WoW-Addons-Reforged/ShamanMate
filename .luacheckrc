std = "lua51"
max_line_length = false
codes = true
exclude_files = {
  "**/libs",
  "**/Libs",
}
ignore = {
  "211/L",
  "212",
  "213",
}
globals = {
  "ShamanMate", "ShamanMateDB",
  "ShamanMate_OnAddonCompartmentClick",
  "ShamanMate_OnAddonCompartmentEnter",
  "ShamanMate_OnAddonCompartmentLeave",

  "LibStub", "GetBuildInfo", "GetTime", "UnitClass", "InCombatLockdown",
  "IsShiftKeyDown", "CreateFrame", "GameTooltip", "UIParent", "UISpecialFrames",
  "BackdropTemplateMixin", "STANDARD_TEXT_FONT", "CLOSE", "format", "strtrim", "wipe",
  "C_Spell", "C_SpellBook", "C_Item", "C_AddOns", "C_UnitAuras", "C_Timer", "Enum",
  "C_ClassTalents", "C_Traits", "GetSpecialization", "GetSpecializationInfo",
  "GetNumTalentTabs", "GetTalentTabInfo", "C_ChatInfo", "SendAddonMessage", "SendChatMessage",
  "UnitExists", "UnitCanAttack", "UnitDebuff", "UnitGUID", "UnitName",
  "IsInRaid", "IsInGroup", "GetNumGroupMembers", "GetRaidRosterInfo",
  "CombatLogGetCurrentEventInfo", "strsplit",
  "GetSpellInfo", "GetSpellCooldown", "IsPlayerSpell", "IsSpellKnown", "IsPassiveSpell",
  "GetNumSpellTabs", "GetSpellTabInfo", "GetSpellBookItemName", "BOOKTYPE_SPELL",
  "GetSpellBookItemInfo", "GetItemCount", "GetAddOnMetadata", "UnitBuff",
  "GetTotemInfo", "GetWeaponEnchantInfo", "GetInventoryItemID",
  "PlaySound", "SOUNDKIT", "issecretvalue",
  "FIRE_TOTEM_SLOT", "EARTH_TOTEM_SLOT", "WATER_TOTEM_SLOT", "AIR_TOTEM_SLOT",
}
