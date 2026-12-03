# WoW Minigames (WoW: Forever)

Play party minigames with party members who also have the addon — starting with **UNO for 2 to 5 players**!

## Features
- **Host-Authoritative Party Sync**: Uses WoW's hidden addon channels (`PARTY` / `INSTANCE_CHAT` for public board state, `WHISPER` for private player hands) with automatic message chunking for large hands.
- **Party Discovery**: Automatically detects which party members have the addon installed.
- **UNO (2–5 Players, Human Players Only)** with **7 Toggleable House Rules**:
  - **Stack +2 Cards** *(default ON)* — Stack `+2` on `+2` to pass the combined penalty.
  - **Stack +4 Cards** — Stack `Wild +4` on `+4` (or on `+2` when Stack +2 is also enabled).
  - **Draw Until Playable** — Keep drawing automatically until you draw a playable card.
  - **7-0 Swap & Rotate** — Play a `7` to swap hands with any player; play a `0` to rotate everyone's hands in the direction of play.
  - **Jump-In** — Play an exact matching non-wild card out of turn to steal the turn.
  - **UNO Call & Catch (+2)** *(default ON)* — Press `UNO!` when dropping to 1 card or get caught by another player for `+2` penalty cards.
  - **No Wild Last Card** — You cannot win with a Wild / Wild +4 as your final card.
- **Custom Azeroth Tavern Artwork & Animations**:
  - Bespoke tavern felt table background, card back, and Ruby/Gold/Emerald/Sapphire/Wild card faces (`.tga`).
  - Rotating golden play-direction ring that flips and flashes on Reverse.
  - Pulsing fiery starburst aura behind the Draw Pile during active `+2`/`+4` draw stacks.
  - Tactile card-play pop animation, UNO! pulse glow, and floating event banners.
- **Extensible Architecture**: `Core/` handles networking, lobby, and UI so new minigames can be added under `Games/`.

## Installation (WoW: Forever)
1. Copy the `WowMinigames` folder into your WoW Forever AddOns directory:
   ```text
   World of Warcraft\_forever_\Interface\AddOns\WowMinigames\
   ```
2. Make sure `WowMinigames.toc` is directly inside `...\AddOns\WowMinigames\WowMinigames.toc`.
3. Restart WoW (or type `/reload` in-game).
4. Make sure every party member who wants to play also installs the `WowMinigames` folder.

## How to Play
1. Join a party (2–5 players).
2. Click the **MG** minimap button or type `/mg` or `/uno`.
3. One player clicks **Host UNO Lobby** and toggles any desired **UNO House Rules**.
4. Other party members open `/mg` and click **Join Lobby**.
5. Once 2–5 players have joined, the Host clicks **Start UNO!**.

## Slash Commands
- `/mg` or `/uno` — Toggle the Lobby (or active UNO table)
- `/mg lobby` — Open the Lobby window directly
- `/mg scan` — Scan your party for players with the addon
