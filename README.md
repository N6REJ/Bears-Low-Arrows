# Bears Low Arrows

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
![Size](https://img.shields.io/github/repo-size/N6REJ/Bears-Low-Arrows)
[![Build Curse Release](https://github.com/N6REJ/Bears-Low-Arrows/actions/workflows/release.yml/badge.svg)](https://github.com/N6REJ/Bears-Low-Arrows/actions/workflows/release.yml)
[![GitHub release](https://img.shields.io/github/release/N6REJ/Bears-Low-Arrows.svg)](https://GitHub.com/N6REJ/Bears-Low-Arrows/releases/)

![Supports](https://img.shields.io/badge/Supports-Forever-0B68D7)
![Ready for](https://img.shields.io/badge/Ready_for-Forever-darkgreen)
[![curse](https://img.shields.io/badge/Curseforge_Project_ID:-1834026-purple)](https://www.curseforge.com/wow/addons/bears-low-arrows)

Shows a large on-screen alert when a hunter is running low on ammo. Works for
all hunter ammo types (arrows, bullets, and bolts).

## How it works

- Only active for hunters, and only while alerts are enabled.
- The ammo count includes only arrows, bullets, and bolts inside your equipped
  quivers and ammo pouches. Loose ammo in other bags is not counted.
- If a bow, crossbow, or gun is equipped, the ammo slot is empty, and you still
  have arrows/bullets in your bags or quiver, the alert reads "Equip Arrows"
  (bows/crossbows) or "Equip Bullets" (guns).
- If there is no ammo in your quivers/ammo pouches, no ammo equipped in the
  ammo slot, and no ammo in your bags, the alert reads "Buy Arrows" or
  "Buy Bullets".
- When the total drops below the **Alert below** threshold, a
  large "LOW ARROWS" (bows/crossbows) or "LOW BULLETS" (guns) message appears in
  the center of the screen.
- The message stays up for **Alert duration** seconds, then waits
  **Delay between alerts** seconds before showing again, as long as you are
  still below the threshold.
- Reminder sounds are delayed slightly and are skipped during zone changes,
  loading screens, and continent transitions. Manual sound tests still play
  immediately.
- Once you have enough arrows, the alert stops.

## Options

Open the options window with `/arrows` or `/bla`.

| Option | Range | Default |
| --- | --- | --- |
| Alert below | 200-2000 ammo, steps of 200 | 400 |
| Alert duration | 1-30 seconds | 5 |
| Delay between alerts | 5-120 seconds | 30 |
| Alert font size | 24-128 points, steps of 4 | 96 |
| Font | Any font registered with LibSharedMedia-3.0, including fonts added by other addons. Use `<` and `>` to step through the list. | Friz Quadrata TT |
| Play alert sound | Play a sound each time the alert appears. | on |
| Sound | Click to open a scrollable list (mouse wheel or scrollbar) of built-in sounds (Raid Warning, Level Up, Ready Check, Map Ping, Alarm Clock) plus any sound registered with LibSharedMedia-3.0. Click a sound to select it. | Raid Warning |
| Low ammo text | Color of the "LOW AMMO" text. Click the swatch to open the color wheel. | red |
| Reload quiver text | Color of the "RELOAD YOUR QUIVER" / "RELOAD YOUR AMMO POUCH" text. Click the swatch to open the color wheel. | gold |
| Enable alerts | on/off | on |
| Unlock alert position | On: the alert shows a preview and can be dragged. Off: the alert is click-through. Closing the options window locks it again. | off |
| Reset position | Moves the alert back to the top center of the screen. | - |

The **Test alert** button shows the alert once using the current duration.
The **Flash text** button pulses the alert for the current duration.
The **Test sound** button plays the selected sound, even when alert sounds are off.

## Minimap button

An arrow icon sits at the top of the minimap by default. Left-click it to open
the options window. Drag it around the minimap edge to move it; its position is
saved.

## Commands

| Command | Description |
| --- | --- |
| `/arrows` or `/bla` | Open or close the options window. |
| `/arrows test` or `/bla test` | Show a test alert. |
| `/arrows flash` or `/bla flash` | Flash the alert text. |
| `/arrows sound` or `/bla sound` | Play the selected alert sound. |

## Requirements

- World of Warcraft: Forever (1.60.1, interface 16001).

## Installation

The addon folder must be named `Bears_Low_Arrows` to match
`Bears_Low_Arrows.toc`. Place it in your Forever AddOns folder:

```text
<World of Warcraft>\_forever_\Interface\AddOns\Bears_Low_Arrows\
```

Either copy the addon files into that folder, or clone the repository directly
into it. Run this from the AddOns folder:

```powershell
git clone https://github.com/N6REJ/Bears-Low-Arrows.git Bears_Low_Arrows
```

Then run `/reload` in game, or restart the client.

## File layout

```text
Bears_Low_Arrows.toc       Addon manifest and load order
core.lua                   Settings, ammo checks, and reminder timing
alert.lua                  Large on-screen alert frame
minimap.lua                Minimap button
options.lua                Options window and slash commands (/arrows, /bla)
Libs/                      Embedded libraries (LibStub, CallbackHandler-1.0,
                           LibSharedMedia-3.0)
.github/workflows/         Release, changelog, labels, auto-merge, and stats workflows
.packager/                 BigWigs packager scripts and action
.pkgmeta                   BigWigs packager configuration (externals and packaged name)
README.md                  This file
CHANGELOG.md               Version history
AGENTS.md                  Project guidance for contributors and agents
LICENSE                    MIT license
```

## Development

- The addon name, TOC filename, folder name, and SavedVariables prefix
  (`BearsLowArrowsDB`) must stay consistent. The packaged folder name is set by
  `package-as` in `.pkgmeta`.
- Add any new runtime file to `Bears_Low_Arrows.toc` in load order.
- Keep the code Lua 5.1 compatible.
- Use only APIs available in Forever. Do not use retail-only APIs.
- Update `CHANGELOG.md` and this README when behavior changes.
- Do not hard-code machine-specific paths in the addon or its docs.

## Release automation

`.github/workflows/release.yml` runs BigWigsMods/packager when a tag is pushed.
It expects the repository secrets `CF_API_KEY`, `WAGO_API_TOKEN`, and the
automatic `GITHUB_TOKEN`. The TOC includes `## X-Curse-Project-ID: 1834026`.

`curseforge-stats.yml` refreshes download stats daily and needs the
`CF_STUDIO_API_KEY` secret.

## License

MIT. See [LICENSE](LICENSE).

## Support

If you enjoy this addon, you can support development with a donation:

[![Donate with PayPal](https://img.shields.io/badge/Donate-PayPal-blue?logo=paypal)](https://www.paypal.me/BearLeeAble)
