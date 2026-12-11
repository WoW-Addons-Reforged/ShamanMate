# Changelog

All notable changes to **ShamanMate** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- **Initial Clean-Room Release (`1.0.0`)**:
  - **4-Element Combat-Safe Totem Bar (`Code/TotemBar.lua`)**: `SecureActionButtonTemplate` buttons for Fire, Earth, Water, and Air with element-colored borders, live timers, expiring highlight, pulse/tick bars for pulsing totems, dynamic spellbook discovery (automatically hiding element slots with no learned totems yet), configurable flyouts (**Open on Hover**, **Open on Right-Click**, or **Always Visible**), MouseWheel quick-cycling, Totemic Recall button, Totem Set switcher (*Solo / Dungeon / Raid / PvP* with rank-independent spell-name matching, **Save Current Bar to Set** action, live overview, and Right-Click to edit sets), and optional 10s Windfury Totem-Twist timer.
  - **Class Utility Tracker Bar (`Code/TrackerBar.lua`)**: Mainhand & Offhand Weapon Imbue buttons (with missing/expiring alerts and 1-click recasting), Lightning/Water/Earth Shield tracker (stacks + duration), Reincarnation cooldown & Ankh counter, and segmented Maelstrom Weapon stack bar.
  - **Character HUD Alerts, Proc Counter & Raid Totem Coordination (`Code/HudAlerts.lua`, `Code/ProcTracker.lua`, `Code/RaidTotems.lua`)**: Added draggable Character HUD (Maelstrom Weapon 5-stack overlay with sound alert + ready icons for Stormstrike, Shocks, Lava Burst, Elemental Mastery & Nature's Swiftness), live Windfury & Lightning Overload proc counter, 1-Click Totem Set Drop (`/castsequence`) button, Cure Poison/Disease/Cleanse Spirit & Purge alert buttons, Astral Recall quick button, physical Classic/Forever totem-item bag check, and Raid Totem Coordination with addon sync & chat announcement (`/sm raid`).
  - **Talent Profiler, Direct Talent Button Overlays & Compact Top Strip (`Code/TalentProfiler.lua`)**: Live active spec/talent tree reader (supporting Retail `C_Traits` loadouts, Classic/TBC/Wrath 4-arg and Cata/MoP/Forever 5-arg `GetTalentTabInfo`), direct **Talent Button Overlays** drawing gold/green borders and target rank badges (`0/5`, `2/5`, `OK`) directly over recommended talents inside the Blizzard Talent window, a compact top build-switcher strip (`Enh Level`, `Enh Raid`, `Elemental`, `Resto`, `Overlay`, `Guide`) docked cleanly inside the Talent window header, on-demand scrollable Guide panel (`/sm guide`), 12+ curated Shaman builds including dedicated **WoW Forever `16001`** builds, 1-click **Apply Build Totems & Trackers**, and custom saved profiles.
  - **Multi-Flavor & Secret-Value Compatibility (`Code/Compat.lua`, `Code/SpellData.lua`)**: Unified support for Retail `12.x` (Midnight), MoP, Cata, Wrath, TBC Anniversary, Classic Era, and WoW Forever (`16001`), including `Compat.isCleuRestricted` guards so restricted clients never register `COMBAT_LOG_EVENT_UNFILTERED`.
  - **Modern Dark-Gold & ElvUI/WindTools/BenikUI Configuration UI (`Code/UIStyle.lua`, `Code/ConfigWindow.lua`)**: Standalone resizable configuration window (`/sm`), full window scaling (`75%–140%`), Test Mode, Masque support, Minimap icon (`LibDBIcon-1.0`), Addon Compartment, `enUS` & `deDE` localizations, and an **About** tab with copyable project and donation links.
