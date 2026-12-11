<p align="center">
  <img src="logo.png" alt="No Whammies logo: a lit-up 3x3 board of coin, pickaxe, skinning knife and herb tiles around a red whammy X" width="256">
</p>

# No Whammies: Gathering Sounds

A World of Warcraft: Forever addon that turns every Mining, Herbalism, and Skinning gather into a press-your-luck spin. It's made for chasing scarce materials, which the **Bountiful Harvest** Legacy talent makes more common:

- **While you gather:** wheel clicks that slow down as the cast finishes (or one full spin clip).
- **Bad harvest** (a small haul, like 1 Peacebloom): WHAMMY!
- **Good harvest** (a big haul): a cheerful sound and "GOOD HARVEST! 7x Copper Ore". By default No Whammies learns each material and counts about 3/4 of your best haul of it as good (3+ items until it has seen a few). Set a fixed number in the options or with `/nw good 5`; `/nw good auto` goes back.
- **Scarce material** (Pyrite, Frilled Lichen, Pristine Leather, ...): jackpot sound and "BIG BUCKS!"

## Screenshots

### WHAMMY! (a small haul)

![WHAMMY! 1x Peacebloom](screenshots/result-whammy.png)

### GOOD HARVEST! (a big haul)

![GOOD HARVEST! 7x Copper Ore](screenshots/result-good-harvest.png)

### BIG BUCKS! (a scarce material)

![BIG BUCKS! Pyrite](screenshots/result-big-bucks.png)

### Options

| Settings | Sounds and test rolls |
| --- | --- |
| ![No Whammies options: status, toggles, text size and sound channel](screenshots/options-top.png) | ![No Whammies sound options and test roll buttons](screenshots/options-sounds.png) |

## Install

1. Download `NoWhammies-vX.Y.Z.zip` from the [latest release](../../releases/latest).
2. Unzip it into:

   ```
   World of Warcraft\_forever_\Interface\AddOns\
   ```

   so that you end up with `...\AddOns\NoWhammies\NoWhammies.toc`.
3. Restart the game.

## Use

- `/nw` opens the options (also under Esc > Options > AddOns > No Whammies: Gathering Sounds). Pick built-in sounds from the dropdowns and preview them with the Test and roll buttons.
- Choose which audio channel the sounds use (Master, Sound effects, Music, Ambience or Dialog). Volume follows that channel's slider in Options > System > Audio.
- `/nw test`, `/nw test whammy`, `/nw test jackpot` simulate a gather.
- By default every gather gets a spin. Check "Only when Bountiful Harvest is learned" (or type `/nw auto`) to stay quiet on characters without the talent; `/nw always` turns that off again.
- `/nw addscarce <item>` and `/nw addspell <spell>` extend the item and spell lists.
- `/nw debug` prints gather casts, loot, and talent detection to chat.
- `/nw stats` shows your lifetime jackpot rate.

## Custom sounds

See `NoWhammies/Sounds/README.txt`. Drop `spin.ogg`, `whammy.ogg`, and `jackpot.ogg` into `NoWhammies/Sounds/`, restart the game, and pick them in the menu.

## License

No Whammies: Gathering Sounds is free software, licensed under the [GNU General Public License v3.0](LICENSE).

### Third-party content

`NoWhammies/Sounds/whammy.mp3` (the "Whammy! foghorn") is **not** covered by the GPL. It's a third-party clip from [myinstants.com](https://www.myinstants.com/) and remains the property of its original owner. It's included for convenience; if you're the owner and want it removed, please open an issue.
