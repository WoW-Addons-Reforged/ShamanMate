<div align="center">
  <img src=".github/assets/social-banner.png" alt="ShamanMate Banner" width="100%" />

  # ShamanMate

  **Modern 4-Element Totem Bar, Weapon Imbue, Shield, Reincarnation & Maelstrom Weapon Tracker for Retail, Classic & Forever!**

  [![Code Quality](https://github.com/WoW-Addons-Reforged/ShamanMate/actions/workflows/quality.yml/badge.svg)](https://github.com/WoW-Addons-Reforged/ShamanMate/actions/workflows/quality.yml)
  [![Release](https://github.com/WoW-Addons-Reforged/ShamanMate/actions/workflows/release.yml/badge.svg)](https://github.com/WoW-Addons-Reforged/ShamanMate/actions/workflows/release.yml)
  [![GitHub Release](https://img.shields.io/github/v/release/WoW-Addons-Reforged/ShamanMate?include_prereleases&label=Version&color=brightgreen&logo=github)](https://github.com/WoW-Addons-Reforged/ShamanMate/releases/latest)
  [![CurseForge](https://img.shields.io/badge/CurseForge-ShamanMate-f16436?logo=curseforge&logoColor=white)](https://www.curseforge.com/wow/addons/shamanmate)
  [![Wago.io](https://img.shields.io/badge/Wago.io-ShamanMate-c1272d?logo=wagtail&logoColor=white)](https://addons.wago.io/addons/shamanmate)
  [![WoW Versions](https://img.shields.io/badge/WoW-Retail%20%7C%20MoP%20%7C%20Cata%20%7C%20Wrath%20%7C%20TBC%20%7C%20Classic%20%7C%20Forever-f8b700?logo=battle.net&logoColor=white)](#-supported-wow-versions)
  [![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)
  [![Support](https://img.shields.io/badge/Support-donate.goover.dev-ff69b4?logo=ko-fi&logoColor=white)](https://donate.goover.dev)
</div>

---

**ShamanMate** is a clean, lightweight, open-source (**GPL-3.0**) Shaman utility addon built from the ground up on **Ace3** — featuring a combat-safe 4-element Totem Bar with flyout selectors, pulse/tick bars, Totem Sets, Weapon Imbue & Shield trackers, Reincarnation/Ankh counter, Windfury Totem-Twist timer, Maelstrom Weapon stack indicator, and a **Modern Dark-Gold & ElvUI/WindTools/BenikUI** configuration suite.

---

## 🎮 Supported WoW Versions

- **Retail (Midnight `12.x` & The War Within `11.2.x`)**
- **Mists of Pandaria Classic (`5.5.x`)**
- **Cataclysm Classic (`4.4.x`)**
- **Wrath of the Lich King Classic (`3.4.x` & Titan Reforged `3.8.x`)**
- **The Burning Crusade Classic / Anniversary (`2.5.x`)**
- **World of Warcraft: Forever (`16001`)**
- **Classic Era / Hardcore / Season of Discovery (`1.15.x`)**

---

## ✨ Key Features

- 🔥 **Combat-Safe 4-Element Totem Bar (`Fire`, `Earth`, `Water`, `Air`)**:
  - `SecureActionButtonTemplate` buttons with element-colored rims, live countdown timers, expiring warnings, and **Right-Click Flyout Menus** dynamically populated with the totems your Shaman knows.
  - **Pulse / Tick Progress Bars** for pulsing totems (*Tremor, Poison/Disease Cleansing, Healing Stream, Mana Spring, Mana Tide, Magma, Searing*).
  - **Totemic Recall** button, **Totem Set Switcher** (*Solo / Dungeon / Raid / PvP*), and an optional **10s Windfury Totem-Twist Timer**.
- ⚡ **Class Utility Trackers & Alerts**:
  - **Mainhand & Offhand Weapon Imbue Buttons**: Tracks *Windfury, Flametongue, Rockbiter, Frostbrand, Earthliving* with 1-click recasting, expiring highlight, and optional in-combat audio alert.
  - **Shield Tracker**: Tracks *Lightning Shield, Water Shield, and Earth Shield* duration & charges with low-stack warning and 1-click recasting.
  - **Reincarnation & Ankh Counter**: Shows Reincarnation cooldown and Ankh inventory count.
  - **Maelstrom Weapon Stack Bar**: Segmented 5-pip bar that glows gold at 5+ stacks.
- 🌟 **Built-in Shaman Talent Profiler**:
  - Reads your active specialization, Classic/Forever talent tree split, or Retail/Midnight Blizzard Loadout export string live.
  - Includes 11 curated **Elemental, Enhancement & Restoration** builds (Classic/Forever + Retail Midnight) with key talents, stat priorities, and **1-click Apply Totems & Trackers**, plus custom saved talent profiles.
- 🏛️ **Modern Dark-Gold UI, ElvUI & Masque Support**:
  - Standalone resizable Dark-Gold configuration window (`/sm`) with vertical icon sidebar, full **Window Scale (`75%–140%`)**, Test Mode, **ElvUI / ElvUI_WindTools / ElvUI_BenikUI** skinning, **Masque** icon skinning, Minimap launcher, Addon Compartment, and **About** tab.
- 🛡️ **Retail 12.x & Forever Secret-Value Safe**:
  - Full `issecretvalue` guards and cross-expansion `C_Spell` / `C_UnitAuras` / `C_Item` compatibility.

---

## ⌨️ Slash Commands

| Command | Description |
| :--- | :--- |
| `/sm` or `/shamanmate` | Open or toggle the ShamanMate configuration window |
| `/sm lock` | Lock or unlock the Totem Bar and Tracker Bar for dragging |
| `/sm test` | Toggle Test Mode with live sample timers and bars |
| `/sm set` | Cycle through Solo / Dungeon / Raid / PvP totem sets |
| `/sm reset` | Reset bar positions to screen center |

---

## 📜 Credits & License

- **Author**: **gOOvER** ([goover.dev](https://www.goover.dev))
- **License**: [GNU General Public License v3.0 (GPL-3.0)](LICENSE)
- **Support Development**: [donate.goover.dev](https://donate.goover.dev) • [Ko-fi](https://ko-fi.com/goover) • [Buy Me a Coffee](https://www.buymeacoffee.com/goover)

See [`CONTRIBUTORS.md`](CONTRIBUTORS.md) for everyone who has contributed to **ShamanMate**.
