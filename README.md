# Rome Classic HD

[![Release v2.1](https://img.shields.io/badge/release-v2.1-8B1A1A)](https://github.com/EdgeCraftOS/RomeClassicHD/releases/latest)
[![ZIP downloads](https://img.shields.io/github/downloads/EdgeCraftOS/RomeClassicHD/total?label=ZIP%20downloads&color=73531C)](https://github.com/EdgeCraftOS/RomeClassicHD/releases)
[![REX required](https://img.shields.io/badge/REX-required-41464B)](https://github.com/Pannoniae/rex)

**A visual remaster of the original Rome: Total War Gold for REX.**

What started as a personal project to improve building and unit artwork quickly led me down the rabbit hole of remastering the entire game's interface. This mod enhances more than **13.000** elements!!!

Rome Classic HD enhances thousands of visual elements throughout the game, including the main menu, units, buildings, generals, agents, event illustrations, wonder pictures and much more. The aim has always been to preserve the distinctive look and atmosphere of the original game while bringing its visuals closer to modern standards.

The first change you'll notice is the main menu. The opening screen features a new background depicting Roman troops, while entering the submenus reveals an enhanced version of the original animated background.

![The red and gold main menu with Roman standards and laurel highlights](screenshots/main-menu.png)

## What’s new in v2.1

Campaign reports now show more HD illustrations with improved timing. Settlement capture and marriage scenes reflect each culture. Ship cards and portraits carry faction colours, and battle maps and wonder videos stay visible when opened.

[Read all changes since v2.0](CHANGELOG.md) · [Browse the file comparison](changes-v2.0-to-v2.1.tsv)

## From faction selection to the battlefield

### Choose a faction

Every faction except the Rebels (slave) is unlockable, as each has received considerable visual attention throughout the development of this mod.

Begin your campaign as the Julii, Brutii or Scipii and unlock 17 additional factions through gameplay, including the Roman Senate. Each faction features an enhanced starting territory map, a portrait of its leader and a brief historical description.

![The House of Julii selected on the Imperial Campaign map alongside 20 faction emblems](screenshots/imperial-campaign.png)

### Build and recruit

Selecting a settlement is perhaps the easiest way to appreciate the extent of the remaster. Building icons, construction illustrations, unit cards and interface buttons have all been enhanced across every faction and culture.

Particular attention has been given to preserving the character of the original artwork, from the architecture of individual buildings to the equipment and colours of each faction's soldiers.

![Settlement details and construction options in Arretium](screenshots/construction.png)

The Hastati in Arretium’s recruitment roster carry the same red shield and pair of pila you’ll see in the larger unit illustration.

![Hastati illustration and statistics beside the Julii recruitment roster in Arretium](screenshots/recruitment.png)

*The zero-turn timer shown here reflects a separate gameplay setting. Rome Classic HD keeps the original recruitment times.*

### Take command

The visual improvements extend to the battlefield, where the familiar marble interface has been given a more detailed finish. The minimap, unit cards, command buttons and various battle indicators have all received similar treatment.

Terrain and water enhancements are provided by REX.

![Julii cavalry and infantry on a grassy hillside beneath red standards, with unit cards and battle controls visible](screenshots/battle.png)

## What stays classic

Rome Classic HD is primarily a visual remaster. I wanted to revisit the game many of us grew up playing while keeping its original identity and gameplay intact.

The following elements have deliberately been left unchanged:

- **Faction introduction videos** — the original campaign cinematics remain intact (Senate Faction Tab video has been enhanced, not remade so eventually i may get into videos).
- **Gameplay mechanics** — recruitment times, unit statistics, building requirements and the game's economic balance remain unchanged.
- **Terrain and map textures** — these are left to REX, which has already made considerable improvements in this area.

## Download and installation

[Download Rome Classic HD v2.1 — Full release](https://github.com/EdgeCraftOS/RomeClassicHD/releases/tag/v2.1-full)

You need the English Steam edition of **Rome: Total War Gold** and **[REX](https://github.com/Pannoniae/rex)** installed separately.

Download **both ZIPs**. They include the settlement capture hotfix and work without v2.0. Skip GitHub’s automatically generated source archives.

| Required download | Size |
| --- | ---: |
| [RomeClassicHD-v2.1-Core.zip](https://github.com/EdgeCraftOS/RomeClassicHD/releases/download/v2.1-full/RomeClassicHD-v2.1-Core.zip) | 1.46 GB |
| [RomeClassicHD-v2.1-Art.zip](https://github.com/EdgeCraftOS/RomeClassicHD/releases/download/v2.1-full/RomeClassicHD-v2.1-Art.zip) | 1.78 GB |

The downloads total 3.23 GB and extract to approximately 4.28 GB, excluding the game and REX. You can verify your downloads with the [SHA-256 checksums](https://github.com/EdgeCraftOS/RomeClassicHD/releases/download/v2.1-full/SHA256SUMS.txt).

### Installation

Close the game. If upgrading, back up your saves and move the previous `RomeClassicHD` folder outside the game directory first.

1. Extract **Core** and then **Art** directly into the Rome Total War Gold directory beside `REX.exe`. Merge the folders when prompted.
2. Ensure that `REX.exe` sits alongside a single `RomeClassicHD` folder containing `data`, `script` and `preferences`.
3. In Steam, open **Properties → Launch Options** for the entry that launches REX and add `-mod:RomeClassicHD`.
4. If your Steam entry launches `RomeTW.exe` instead, add `REX.exe` as a non-Steam game and use that entry.
5. Launch the game and start a new Imperial Campaign.

To disable the mod, simply remove `-mod:RomeClassicHD` from your launch options.

## Troubleshooting

**The original main menu still appears.**

Check that Steam launches `REX.exe` and that its launch options include `-mod:RomeClassicHD` with the leading hyphen. The first screen should show Roman troops against a red sky. The animated background starts when you enter a submenu.

**Some artwork is missing.**

Extract both Core and Art from the same release into the game directory. Check for `RomeClassicHD/data` beside `RomeClassicHD/script`. If you see `RomeClassicHD/RomeClassicHD/data`, the folder is nested one level too deep.

**The game crashes or looks wrong after an update.**

Back up your saves and move the old mod folder aside. Extract both ZIPs into a fresh folder as described above, then test a new campaign with only Rome Classic HD enabled. If the problem persists, remove the launch argument temporarily and check whether it also happens with REX alone.

## Reporting a bug

[Search existing issues](https://github.com/EdgeCraftOS/RomeClassicHD/issues) or [report a bug](https://github.com/EdgeCraftOS/RomeClassicHD/issues/new?template=bug_report.yml). Include your mod and REX versions, screen resolution and the steps that trigger the problem. A screenshot helps with visual glitches. For crashes, share the relevant lines from `system.log.txt` after removing personal details.

## Support the Project

Rome Classic HD is a passion project and will always remain free.

If you enjoy the mod and would like to support its continued
development, you can buy me a coffee. Every contribution is
entirely optional and greatly appreciated!

[![Buy Me a Coffee](https://img.shields.io/badge/Buy_Me_a_Coffee-FFDD00?style=for-the-badge&logo=buymeacoffee&logoColor=black)](https://www.buymeacoffee.com/EdgeCraftOS)

## Credits

AI-assisted artwork: The remastered artwork was created with the assistance of OpenAI’s GPT-6.3 Astra, using the original Rome: Total War visuals as references. All images were carefully reviewed, refined and integrated to preserve the original game's distinctive artistic style and atmosphere.

Rome Classic HD is an unofficial fan-made project born out of a long-standing appreciation for the original Rome: Total War.

All rights to the original game remain with their respective owners.

## Copyright and Usage

Rome Classic HD is a free, unofficial fan-made project.

Please review the [Copyright and Usage Notice](NOTICE.md) for information regarding personal use, redistribution and third-party intellectual property.
