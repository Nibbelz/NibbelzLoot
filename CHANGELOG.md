# Nibbelz Loot

## 1.6.14 (minor)

- **Player stats: roll stats**: four new columns, sortable like the others: **Avg roll** (average of all numbers rolled), **Need wins** and **Greed wins** (items won with that pick) and **Win rate** (items won out of the rolls with Need or Greed; passes do not count). They are worked out from the saved rolls, so your existing history shows up right away. Grouped by guild, the guild line adds up its members; the Compare view counts only the shared runs. The window is wider for the new columns.
- **Roll History**: the "Your roll" label no longer sits on top of the pick icon when you passed (no roll number).
- **Player stats: choose the columns**: the new **Columns** menu (next to the filters) ticks which columns are shown; the player name always is. Hidden columns close up and the window fits the new width. Saved for all characters.
- **Player stats: delete players**: tick one or more players (box on the left) and click **Delete ticked**. A confirmation asks whether you are sure and names them; only after Yes they are removed from the whole history: their picks and rolls, their runs and guild. Items they won stay in your history and read "won by a deleted player". You cannot delete yourself. Rolling with them again later adds them back like anyone new.
- **Tooltip: compare fixed** (loot history of a player and the roll history): the item you hover is now compared with what you wear in that slot (both rings, trinkets or one-hand weapons). The game's own comparison hid itself again at once unless Shift was held; the addon now shows the worn items in its own tooltips.
- **Preview in the loot histories**: Ctrl + right-click on an item in the roll history (list and the big icon on the right) or in a player's loot history shows it in the dressing room, like in the loot roll window.

## 1.6.13 (minor)

- **Preview in the loot roll window**: Ctrl + right-click on an item card (or its icon) shows the item in the game's preview window (dressing room). Items without an appearance get a short note in the chat. The item tooltip names the shortcut.
- **Chat error fixed** ("attempt to perform arithmetic on a secret number value (execution tainted by 'NibbelzLoot')" in the chat input's UpdateHeader): shift-clicking an item in the addon's windows no longer goes through the game's HandleModifiedItemClick. Called from addon code, that could open the chat input and leave its chat type tainted, and every later whisper or slash command through that input failed. Now the link is only added to a chat input that is already open. If none is open, the link is printed in the chat window, where a shift-click puts it into the input the game's own way.

## 1.6.12 (minor)

- **Works without other addons**: the Expressway font was taken from the EllesmereUI folder. Without it, buttons, edit boxes and the dropdown lines showed no text. Now Expressway is used only when an addon has it (EllesmereUI, ElvUI or a SharedMedia font); otherwise every text uses the game font. No other addon is needed.
- **Undermine Reals without NaowhForever**: the Real data (bosses, drop chances) is built in. Boss names in your client language are now learned in game when you kill the boss, no longer read from NaowhForever.
- Cleanup: unused texts of removed features are gone (instances, gold per hour, loot battle, quest loot, old styles, Questie hint). OptionalDeps: NaowhForever_QoL removed (not used), ElvUI and LibSharedMedia-3.0 added (they can provide the Expressway font).

## 1.6.11 (minor)

- The older window styles **EllesmereUI, Naowh, Naowh Midnight and Dark** are removed. The style list now has the six new styles, the Nibbelz style and Classic.
  - If you used one of them: Naowh Midnight becomes the new Midnight, the others become the Nibbelz style (on the next login or reload).
  - Windows no longer take the accent colour or font from EllesmereUI.

## 1.6.10 (minor)

- The **quest loot** feature is removed: no more "Loot it for your quest" line in enemy tooltips, no quest item icon after a kill, no hint when the last quest item is looted. Its options (Options > Loot icons > Quest loot) and its saved settings are gone too, and so is the Questie overlap note.
- Options > Loot icons now only holds the Undermine Real icon.

## 1.6.9 (minor)

- New: **six new window styles** in the new Nibbelz design: Turquoise, Midnight, Frost, Arcane, Graphite and Gold. Neutral dark panels, white text, the accent colour only on edges, lines and the main button.
  - Rounded windows, buttons, switches and roll pills, with a soft shadow around windows.
  - Two new choices under Options > General, next to Style (they only apply to the six new styles and need a UI reload):
    - **Corners**: Round, Soft or Square.
    - **Title bar**: Line (dark bar with a thin accent line) or Filled (bar in the accent colour with dark text).
  - The main or selected button is filled with the accent colour.
  - Window titles and labels that are too long now shrink or end with "..." instead of running under the buttons.
- The style list is sorted: the six new styles first, then "Nibbelz style" (the old "Nibbelz", still the default) and Classic, then the older styles (EllesmereUI, Naowh, Naowh Midnight, Dark) in grey. The old "Midnight" is now called "Naowh Midnight", so it is not mixed up with the new one.
- Gold per hour is no longer reachable from Nibbelz Loot: Shift + right-click on the minimap button (and the addon compartment) no longer opens it, and the minimap tooltip has no gold per hour lines or switch any more. Use `/gph` or Nibbelz Instance Farm's own compartment entry. The "Instances this hour" tooltip line stays.

## 1.6.8 (minor)

- New: **Value alert**. When something valuable drops in a group roll or you loot it yourself (alone too), a sound plays and a small banner shows the item and its value for 5 seconds. Hover to keep it and see the tooltip, Shift-click to link it, drag to move it.
  - "Valuable" = its AH value (vendor value when there is no AH price) reaches the threshold; for a stack the whole stack counts. Epic items can always alert.
  - New options category "Value alert": on / off (on by default), threshold 5-500 gold (default 50), epic items always, also for group rolls, sound, banner size, "Move banner" and "Test alert".
  - The same item alerts only once a minute, so a roll you win and then loot does not alert twice.

## 1.6.7 (minor)

- **Gold per hour has moved into its own addon: Nibbelz Instance Farm**, together with the new instance tracker. Nibbelz Loot keeps the loot rolls, roll history, player stats, fair share, Undermine Reals and loot icons.
  - Install Nibbelz Instance Farm to keep using gold per hour. On its first start it takes over your farm sessions, the history and their settings from Nibbelz Loot (window positions too).
  - `/goldhour`, `/gph`, the Gold per hour button and its options category are gone from Nibbelz Loot; they live in Nibbelz Instance Farm now (`/nif` for its options).
  - With Nibbelz Instance Farm installed, the minimap button still shows the farm session and the instance limit in its tooltip, and Shift + right-click still opens gold per hour. Without it, those lines and switches are hidden.

## 1.6.6 (minor)

- The **loot battle** is removed (window, battle history, options, `/lootbattle`, `/rolls battle`). Saved battles stay in your saved data, they are just not shown any more.
- Alt-click on the minimap button (and the addon compartment) now opens the Undermine Reals window instead of the loot battle.
- Options > Loot icons: the "Play a sound then" option for finished quest items is removed.
- Roll History: the "Your roll" line in the item details is removed (the player list below shows it). In the item list, your own pick and roll on the right now has a small "Your roll" above it.
- Roll History: searching an item shows how often you won it ("you won it 3 of 7 times").
- Scrollbars in all lists (Roll History, Player stats, Undermine Reals, gold per hour, ...) can be dragged with the mouse: hold the bar and pull, or click beside it to jump there. The mouse wheel works as before.
- Loot icons (quest item icon, Undermine Real icon) are off on a new install; switch them on in Options > Loot icons. Existing settings stay as they are.
- Options > Loot icons: the headings "Quest loot" and "Undermine Reals" are bigger, in the accent colour and with a line, so each part is easy to find.

## 1.6.5 (minor)

- Loot Rolls window: once a roll is done, the second line of an item shows your own pick and roll ("Your roll: Greed 54", "You passed") instead of the winner a second time; it stays empty when you won. While rolling it still shows who is choosing.
- Loot Rolls window: a long item name ends with "..." before the winner and his roll instead of running into them.

## 1.6.4 (minor)

- New: **Gold per hour** (`/goldhour` or `/gph`, Shift + right-click on the minimap button, Options > Menus).
  - Start, pause, "Stop & save" and reset a farm session. It counts what you loot yourself (items and coins) and the time it runs (time offline does not count).
  - Shows gold per hour, the session time and zone, money looted, vendor value, AH value, disenchant value (TradeSkillMaster "destroy" price or the Auctionator price API, which NaowhForever also answers), the number of items and the most valuable item. The items list sorts the loot by value.
  - History of finished sessions (zone, date, time, gold per hour, best item in the tooltip); right-click one to delete it.
  - The window is small (300 pixels wide, only as tall as the rows you show) so it can stay open while farming; "+" folds out the items and history list.
  - Options > Gold per hour: what "per hour" counts (best value, vendor, AH or disenchant value), which rows the window shows, start a session by itself when you loot, delete the farm history.
- Windows show the current character's first name in the title (e.g. "Nibbelz  Loot Rolls"); Options > General "Show the surname in window titles" adds the surname. The addon's own name stays on the options and the minimap button.
- "Group stats" is now called "Player stats" everywhere.
- Options: the category "Windows" is now called "Menus".
- Fewer frame spikes:
  - Minimap tooltip: its sums over the whole history (up to 5000 items) are kept until something changes; "today" is a time comparison instead of a date text per item.
  - AH prices: an item without a price is asked again only after a day (or after switching the price source), instead of after every /reload for all old items at once.
  - Day keys in the roll history are remembered instead of made again for every item.
  - Quest loot: new nameplates in a big pull are checked two per frame instead of all in one frame.
- Roll History: the "Tooltip: off / hover / compare" button (from the player loot history) is now also in the Roll History's detail panel. Both windows share the setting; switching one switches the other.
- Options > Loot icons: two switches right at the top turn the icons on or off, each on its own: "Quest item icon" (after a kill) and "Undermine Real icon" (the reminder after a boss kill). They replace the two switches further down.
- Overlap check: at login (once) and in Options > Loot icons the addon tells you when another addon does the same: NaowhForever's own Undermine Real Reminder (two blinking Reals) or Questie's quest objectives in enemy tooltips.
- Minimap tooltip: the mouse shortcuts come in two columns. New switches under Options > General (two columns of three) choose what it shows: this run, gold won today, gold won in total, gold per hour, Undermine Reals today, mouse shortcuts.

## 1.6.2 (minor)

- Options > General: "Gold per dungeon in chat" now sits next to the style, and "AH prices" has its own row with its note right below it.

## 1.6.1 (minor)

- Options: the category "Others" is removed. Its settings (AH prices, window style, Gold per dungeon in chat) are now in "General" at the top, together with the minimap button.

## 1.6.0 (minor)

- Classic style reworked to look like the WoW Forever interface: windows in the game menu's dialog frame (dark, metal corners), the game's red buttons with gold text (white on hover), gold titles and section headers over bronze lines like the quest tracker, Blizzard check boxes and the game's slider knob.
- Classic style: the metal frame sits around the window, so title bars, buttons and search boxes no longer run into it. Rolls in the Loot Rolls window show the game's roll icon (dice, coin, cross) with the word instead of coloured boxes.
- Sliders: the coloured bar now reaches exactly to the knob (all styles).
- First start after installing: a window lets you choose between the Nibbelz style and the Classic style (with a small preview of each). Change it later in Options > Others. `/rolls style` opens it again.
- Quest loot: when the last item of a quest objective is looted, a short hint shows at the top of the screen ("The Hunt Begins: all Plainstrider Meat looted", or "quest complete!" when nothing is left). Optional sound (off by default). Both switch in Options > Loot icons.
- Quest loot: the quest item icon no longer shows for an objective that is already done (the quest log is read fresh at the kill).
- New: loot battle history. The last 30 battles with place, mode, date, players, stake and winner; click one to see its result, right-click to delete it. Open it from the loot battle window's title bar or Options > Loot battle, where "Delete battle history" deletes all of them.
- The "What's new" window shows the 1.6.0 changes once after the update.
- Options: new category "General" at the top (minimap button). The "Roll history" category is gone: its buttons (add / remove demo history, delete roll history) are in the Roll History window's title bar now, "Gold per dungeon in chat" is under "Others". The Undermine Reals button under "Loot icons" is removed (it is under "Windows").

## 1.5.1 (minor)

- Quest loot: the icon and the tooltip line only count items from quests in your own quest log. In a group, the enemy's tooltip also lists your group members' quests; those are ignored now.
- Quest item icon: the green background (and "Drag to move") only shows while you move the icon, not on every kill.

## 1.5.0 (minor)

- New: "What's new" window. After an update it opens once at login with the latest changes in short: what is new or changed and how to use it (up to the last four versions). Open it again any time with `/rolls news`. A fresh install shows nothing.
- The window has a box "Don't show the changelog any more": ticked, it no longer opens after updates (`/rolls news` still works, untick it there to get it back).
- `/rolls news` is listed in the `/rolls` help.

## 1.4.9 (minor)

Less CPU:
- Quest loot: every enemy is looked at once (until your quest log changes) instead of on every mouseover and nameplate. The death checks (health, flags, nameplates) only listen while a quest enemy is being watched, and only to your target's health instead of every unit's.
- Quest loot tooltip line: uses the tooltip's own data instead of reading the unit's tooltip a second time.
- Player loot history: the "hover" tooltip mode no longer runs code every frame on every row, only on the row under the mouse.
- Undermine Reals window: reads the saved state once per rebuild instead of twice per boss.

## 1.4.8 (minor)

- Loot icons: the quest item icon and the Undermine Real reminder look the same now: same size, a frame in the addon's accent colour (follows the window style), a gold line on top ("Loot it for your quest" / "Loot your Real!") and a white line with the item or boss.

## 1.4.7 (minor)

- Undermine Real reminder: now also for the bosses of Blackmaw Hold and Shaper's Terrace (e.g. Blackmaw Behemoth showed "drops no Real" although it gave one).
- The reminder learns: a boss that gives you a Real but is not on the list yet is remembered and reminds you from then on (for all your characters).

## 1.4.6 (minor)

- Undermine Real reminder fixed: it now works like NaowhForever's. The day's first kill of a boss that drops a Real (by encounter) shows the blinking Real until you open that boss's loot. It no longer depends on the Reals already counted for the window, and several bosses in a row are remembered.
- New: `/reals test` shows the reminder for a few seconds, `/reals debug` prints every boss kill and what the reminder did in chat.
- Options: "Quest loot" and "Undermine Reals" are now one category, "Loot icons".
- Options: the addon version is shown top right.

## 1.4.5 (minor)

- New: Undermine Real reminder. After the day's first kill of a boss that drops a Tarnished Undermine Real, a blinking Real ("Loot your Real!" with the boss name) shows on screen until you loot the boss. Right-click hides it. New options category "Undermine Reals": on/off, icon size (50-250 %), time shown (1-60 seconds or until looted) and "Move icon".

## 1.4.4 (minor)

- Undermine Reals: in a dungeon, the window opens with that dungeon unfolded (all other dungeons stay folded). Fold it by hand and it stays folded until you enter a dungeon again.

## 1.4.3 (minor)

- Options > Roll history: "Gold per dungeon in chat" is now a dropdown. Pick "All dungeons + total" (as before) or a single dungeon to post only its gold, items, runs and AH value.

## 1.4.2 (minor)

- Undermine Reals: all dungeons start folded (click one to unfold it). New search for a dungeon or boss: matching dungeons unfold, with only the matching bosses when you searched a boss.
- Options: every category can be folded with a click on its title (remembered).
- Options: new category "Windows" with Roll history, Fair share, Group stats and Undermine Reals. New order: Loot roll window, Roll history, Windows, Quest loot, Loot battle, Others.

## 1.4.1 (minor)

- Quest loot: the bag icon next to the nameplates is removed again (it could sit in the wrong place with nameplate addons). Enemies to loot for a quest are still marked in their tooltip.
- Quest loot reminder: when you kill an enemy that drops an item your quest still needs, the icon of that item (with its name) pops up on screen for a moment. Options: on/off, icon size (50-250 %), how long it is shown (1-10 seconds) and "Move icon" to drag it where you want it.

## 1.4.0 (minor)

- **Quest loot:** enemies that drop an item one of your quests still needs get a bag icon next to their nameplate and a line in their tooltip ("Loot it for your quest"). Kill objectives and finished objectives are left out. Two new switches under "Quest loot": in dungeons and outdoors.
- **Undermine Reals:** new window (button under "Quest loot", or `/reals`) showing which bosses already gave you your Tarnished Undermine Reals today. All bosses from Sunken Temple and Blackrock Depths on (Dire Maul, Lower/Upper Blackrock Spire, Scholomance, Stratholme, Blackmaw Hold, Shaper's Terrace), last bosses marked with 3, the others 1. Shows your Reals, today's total and the time until the daily reset. Per character; the dungeon you are in comes first; option to hide looted bosses; dungeons fold with a click.

## 1.3.1 (minor)

- The options window scrolls (mouse wheel) and can now also be made taller or shorter at the bottom-right corner.
- Loot battle, Fair share, Roll history and Group stats are one block of four buttons (2 x 2).
- New category "Others": AH prices and window style side by side (replaces the "Design" category).

## 1.3.0 (minor)

(Released on GitHub as 2.0.0 by mistake: no new features, so it is a minor version.)

Options window re-sorted and resizable.

- New order: Loot roll window (Window size, Window stays open, Show minimap button, Play a sound, Hide roll messages, buttons), Roll history, Loot battle (with the Fair share / Roll history / Group stats buttons and the AH prices below them), and the new category **Design** with the window style.
- "Open loot battle" is now just "Loot battle".
- "Gold per dungeon in chat" moved down, next to "Delete roll history".
- The "Display" category is gone; its settings moved as listed above.
- The options window can be made wider by dragging the bottom-right corner (double-click for the default size); the buttons grow with it.

## 1.2.4 (minor)

- Loot history window: item tooltips are off by default. A new button switches between "off", "hover" (item tooltip only) and "compare" (item tooltip plus the comparison with your equipped item). The setting is saved.
- Group stats: no more tooltip when hovering a player, everything is already in the row.
- Group stats: hint in the title bar "Right-click a player for their loot history".

## 1.2.3 (minor)

- Group stats: right-click a player to open their loot history in a small window: every item they won (or, with "All rolls", every item they rolled on) with their pick, roll, place, date and value. Follows the time range of Group stats.
- The loot history window shows about five items, the rest scrolls. It can be resized by dragging the bottom-right corner (double-click for the default size).

## 1.2.2 (minor)

- Roll history search: when you search a player, each item now shows that player's pick and roll (and whether they won it, or who got it) instead of the winner.
- Roll history > Stats: the "Only me" switch is replaced by "Only me" / "Group" for the Overview. "Only me" (default) shows your own numbers, "Group" adds up everyone's picks, items won, gold and AH value.
- Roll History, Group stats, Loot battle and Fair share can be resized by dragging the bottom-right corner, like the Loot Rolls window. The size is saved; double-click the corner for the default size.

## 1.2.1 (minor)

- Roll history only keeps dungeons. Rolls and coins outside of dungeons (e.g. Durotar) are no longer saved; they still show in the Loot Rolls window. Entries from zones saved by older versions are removed once.
- Roll history search works for players: type a name to see every item that player rolled on, with their pick, roll and wins on the right. The search looks through the whole history, item names work too.
- Roll history > Stats: new "Only me" switch to see only your own stats.
- Roll history > Rolls: removed the "Picked" filter (it showed almost the same as "All").

## 1.2.0

- AH value now also from **TradeSkillMaster** (AuctionDB market value, else min buyout), **Auctionator** (last scan) and **Auctioneer** (market value), besides NaowhForever.
- New option "AH prices": Automatic (first addon that knows a price, in the order TSM, Auctionator, Auctioneer, NaowhForever) or one fixed source. Addons that are not installed are greyed out.
- AH prices are taken when an item drops; older items without a price look it up once (again after switching the source).

## 1.1.0

- New option: how long the Loot Rolls window stays open after the last roll. From "Never opens" through 1-60 seconds to "Stays open" (replaces the two old switches, your old setting is kept).
- Money looted: coins from mobs and chests (and your share of the group's coins) are now tracked as gold, silver and copper, per run and per place.
- Roll history stats: new rows "Money looted" and "Total (money + vendor value)". Choose which stats you see with the new "Shown stats" menu.
- Options: Fair share, Roll history and Group stats buttons right below the loot battle button.

## 1.0.0

First public release.

- Loot Rolls window: live Need / Greed / Pass / still choosing for every group roll, with timer bars, class-coloured names and collapsible item cards. Resizable via the grip in the bottom-right corner; closes on its own when all rolls are done.
- Roll history by day and dungeon, with vendor value and auction house value of everything won.
- Group stats: everyone you ran with, items, gold and AH value won, sortable, grouped by guild, compare ticked players over the runs you did together.
- Fair share: who has to trade whom how much so everyone ends up with the same gold. Counts only in dungeons, early leavers only share until they leave, run history with delete.
- Loot battle: contest or tip game with gold stake, loot categories and extra bets (damage, boss damage, healing, killing blows, deaths, ...). Players without the addon join via `!join` / `!tip` in chat.
- Sound when someone rolls a 100, option to hide Blizzard's roll messages in chat.
- Six window styles (Nibbelz, EllesmereUI, Classic, Naowh, Midnight, Dark), minimap button, addon compartment entry, English and German.
