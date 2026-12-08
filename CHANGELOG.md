# Nibbelz Stock

## 1.3.1

- **The font comes with the addon**: the new styles and the Nibbelz style use their font (the Expressway look) from Nibbelz Stock itself, so **EllesmereUI is no longer needed**. Without EllesmereUI the windows used to show the game font instead. The font is EllesmereUI's "EUI Highway" (SIL Open Font License, see `media/fonts/README.txt`). Korean and Chinese clients keep the game font, the font has no letters for them.

## 1.3.0

- The old styles **EllesmereUI, Naowh, Naowh Midnight and Dark are gone**. Who used one of them gets the closest new style: EllesmereUI → Turquoise, Naowh → Frost, Naowh Midnight → Midnight, Dark → Graphite. The same happens to a style taken over from Nibbelz Loot / Instance Farm that Nibbelz Stock doesn't have.
- The **options window can be resized**: drag the grip in the bottom right corner. Everything stretches with the width; if the window is smaller than what's in it, the mouse wheel scrolls (a thin bar on the right shows where you are). The size is remembered; a double-click on the grip makes the window as tall as the open sections again.
- The "Open overview" button and the command line stay at the bottom of the options window.

## 1.2.0

- **The new Nibbelz design**, the same as in Nibbelz Loot and Nibbelz Instance Farm: six new colour styles **Turquoise, Midnight, Frost, Arcane, Graphite and Gold**, with neutral panels, the accent colour on edges and the main button, a soft shadow and rounded corners.
- New options under Display: **Corners** (round, soft or square) and **Title bar** (with a line or filled in the accent colour), for the six new styles. They are taken over from Nibbelz Loot / Instance Farm like the style.
- The style list shows the new styles first, then the Nibbelz style and Classic; the older styles (EllesmereUI, Naowh, Naowh Midnight, Dark) are greyed out but still there. "Midnight" of Naowh is now called "Naowh Midnight".
- The options window's title ("Nibbelz Stock  Options") stays readable on a filled title bar.

## 1.1.1

- Options: the sections (Tooltip, Display, Characters) fold with a click on their header. Which ones are folded is remembered; the window gets as tall as what is open.

## 1.1.0

- **AH value from the newest scan, whichever character scanned**: the price addons keep their prices per realm and faction, so your other characters often had none or old ones. Now the newest price wins: from every auction house NaowhForever has scanned on any of your characters, Auctionator (with its scan age), and what Nibbelz Stock saved account-wide. After a visit to the auction house the prices of everything you own are saved for all characters.
- The tooltip shows how old the AH price is ("scan 2 h ago").
- **The window styles of Nibbelz Loot**: the same six styles, window titles with your character's name (option: with the surname), the size grip with "double-click: default size". The style is taken over from Nibbelz Loot or Nibbelz Instance Farm; if neither is installed, a window asks on the first start (Nibbelz or Classic). `/stock style` and a button in the options open it again.

## 1.0.1

- Fixed: characters were saved twice (once with realm "?"). The two records are merged back into one automatically.
- If a part of the addon can't start (overview, minimap button, options, tooltip), the others still load and the error is shown in chat. `/stock` says what went wrong instead of doing nothing.
- Faster: bag scans that change nothing no longer rebuild the lists, item info is looked up once per session, tooltips and the overview reuse what they built.

## 1.0.0

First public release.

- Tracks every item in your bags, reagent bag, bank (incl. reagent bank / bank tabs) and mailbox, for all characters on the account. Bags are read all the time, bank and mail whenever you open them.
- Mail you send to one of your own characters is counted on that character right away, without logging in.
- Item tooltips: how many the account has in total and which character holds how many, optionally split into bags / bank / mail, plus the AH value per item and for the whole stack. Option to show only characters of the current realm.
- Overview window (`/stock`): all items of the account in one list with search, character and place filters, "Materials only", and a minimum amount slider (e.g. only items you have at least 100 of), with a box to type an exact amount. Sortable by name, total, bags, bank, mail, AH price and AH value; the total AH value of everything shown is at the top. Resizable, Shift-click links an item in chat.
- "Sellable only" (on by default): hides items that can't be sold on the AH — soulbound, quest and account-bound items. Those items get no AH value anywhere.
- AH prices from **TradeSkillMaster**, **Auctionator**, **Auctioneer** or **NaowhForever**: Automatic (first addon that knows a price) or one fixed source. The last known price is kept for when the AH addon has none.
- `/stock <name>` opens the overview already searching for that item.
- Shows when bank and mail were last scanned, and reminds you which characters still need to open them once.
- Forget a character's data, rescan on demand.
- Six window styles (Nibbelz, EllesmereUI, Classic, Naowh, Midnight, Dark), minimap button with account total and AH value, addon compartment entry, English and German.
