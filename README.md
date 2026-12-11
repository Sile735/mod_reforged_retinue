# Reforged Retinue

A **Battle Brothers** mod for **[Reforged](https://github.com/Battle-Modders/mod-reforged)** that replaces the 18 base-game followers with **6 followers who grow with your company**. Each one has a story, a perk tree and goals to work towards, from Apprentice to Legendary.

---

## The six followers

Each follower takes over the jobs of three base-game followers.

| Follower | Takes over | Role |
|---|---|---|
| **The Pathfinder** | Scout, Lookout, Cartographer | Travel, sight, discovery |
| **The Marshal** | Recruiter, Paymaster, Bounty Hunter | Hiring, wages, bounties, freed captives |
| **The Armorer** | Blacksmith, Scavenger, Quartermaster | Repairs, salvage, supplies |
| **The Herald** | Agent, Negotiator, Minstrel | Contracts, relations, renown |
| **The Fence** | Alchemist, Trader, Brigand | Trade goods, crafting, caravans |
| **The Warden** | Cook, Surgeon, Drill Sergeant | Food, healing, training, morale |

You still have **5 retinue slots**, so one follower is always left out.

## Finding and hiring followers

- Every follower starts **unknown**. You meet them in **taverns**: buy your men a round, and once the place is lively enough the **Look for Followers** button opens. Searching may turn up someone willing to join.
- You can search **once a day**. Your chances grow with your renown and with every search, and shrink with every follower already found.
- Once found, a follower is hired at your **camp** (Retinue). Prices: Warden and Pathfinder 3,000, Marshal and Armorer 2,500, Herald 2,000, Fence 1,500, plus 500 once you have replaced a follower (it doesn't add up).
- After swapping one follower for another, you must wait **24 hours** before the next swap. Hiring into a free slot is never delayed.
- Retinue slots open at **250 / 600 / 1,200 / 1,800 / 2,400** renown.
- Every follower in a slot draws a daily wage and eats: Pathfinder and Fence 22 crowns, Warden 20, Armorer and Marshal 19, Herald 18; food from 1.5 (Pathfinder, Herald) to 3 (Armorer) a day. Hover a follower or look at the hiring screen to see it.
- A follower you dismiss keeps everything it has learned and comes back where it left off.

## Growing: goals, perk points, tiers

- Every follower has **10 perks**: a base ability it always has, and 9 to learn. Some perks need another one first.
- Perks cost **perk points**. A follower earns them by finishing **goals**, grouped in 9 steps (for the Pathfinder: discover locations, win battles against beasts, find the Curious Ship Wreck, clear a legendary location...). Each finished step gives 1 perk point. Goals only count while the follower is in a slot.
- Points earned raise the follower's **tier**: Apprentice, Journeyman (2 points), Expert (4), Master (6), Legendary (9).
- Each follower has **three possible stories**; your campaign decides which one you get. A new chapter is told every time the follower reaches a new tier.

Click a follower in your camp to open its screen: the perk tree, the story so far, the goals and your perk points.

Some perks add something new to the game:
- **Loose Tongues** (Herald): when a paid tavern rumor names a place, **Grease a Palm** to have it marked on your map.
- **Freed Captives** (Marshal): a cleared camp may hold a prisoner who joins for a quarter of his price. He is always someone your origin could hire (Peasant Militia: lowborn only).
- **Mobile Shop** (Fence): open the Taxidermist from the Fence's screen, wherever you are (needs the Beasts & Exploration DLC).
- **Camp Kitchen** (Warden): while camped, grain is baked into bread and strange meat is salted into **Cured Meat**.
- **Net Mender** (Armorer): reinforced nets come back after the fight. If you use the mod *Reusable Reinforced Nets*, that mod does this for everyone instead.
- **Eye for Talent** (Marshal): a tryout in town shows the recruit's talents. If another mod already shows them, its display is kept.

While **the Pathfinder** rides with you (his Trailblazer perk), a faint shadow on the world map marks how far your company can see. It shrinks at night and grows on hills and mountains. If you use the mod *Vision Radius*, that mod shows it instead.

## Camp

- Each cart upgrade (Cart, Wagon, Big Wagon) adds **45** stash slots instead of 27. This replaces the mod *Better Cart and Quartermaster*.

---

## Requirements

- Modern Hooks
- Modding Standards and Utilities (MSU)
- Reforged
- Blazing Deserts DLC (the base game's retinue needs it)

**Not compatible with** (the game will tell you at startup if one is installed):
- **Retinue Ups** (`mod_retinue_ups`), **More Followers** (`mod_more_followers`), **Expanded Retinue** (`tnf_expandedRetinue`): they change the base-game followers, which this mod replaces.
- **Better Cart and Quartermaster**: its features are part of this mod. Remove it from your data folder.

## Installation

Download the zip from the latest [release](../../releases) and put it (unextracted) into the game's `data` folder.

The mod can be added to an existing campaign: followers already in your retinue are kept, everyone else starts unknown. Removing it from a campaign is not recommended.

### Testing version

Each release also has a **`-testing`** zip for trying the followers out quickly: every **Look for Followers** finds someone, hiring costs **90% less**, **all five slots are open from day one**, and **every goal needs only 1** (one win completes "Win 30 battles"), so a campaign runs through every tier quickly. Buying a round and the one-search-a-day rule still apply. Install **either** the normal zip **or** the testing zip, never both.

---

## Changelog

**0.2.9**
- Freed Captives: the captive is always someone your origin could hire (Peasant Militia: lowborn only, also modded origins)
- Fixed: the Medic perk's Bandage (Okrane's personal mod) counts toward the "Use 25 bandages in battle" goal again

**0.2.8**
- The replacement surcharge is +500 (was +400), still only once

**0.2.7**
- Hiring prices doubled: Warden and Pathfinder 3,000, Marshal and Armorer 2,500, Herald 2,000, Fence 1,500
- The replacement surcharge no longer stacks: +400 once you have replaced a follower, however many times you swap

**0.2.6**
- A follower's wage and food now show in the name section of its camp tooltip, and in the Costs row of the hiring screen (Up Front, Wage, Food)
- Fixed: perk tooltips at the bottom of the follower screen were still cut off
- Lighter icon for Informants

**0.2.5**
- Followers now have their own wages (18-22 crowns a day) and food (1.5-3 a day), shown when you hover a follower in camp and on the hiring screen
- Town Crier: contracts pay 10% more (was 5%)
- Spare Parts: repairs use 10% fewer tools (was 20%)
- Field Salvage: description fixed, it recovers tools only
- Perk tooltips near the bottom of the screen are no longer cut off; shorter "no perk points" line
- New icons for Signing Bonus and Net Mender

**0.2.4**
- Swapping one follower for another now has a 24-hour cooldown; hiring into a free slot is never delayed
- Mobile Shop (Fence) now opens the game's own Taxidermist screen; leaving it brings you back to camp
- Buying and selling the same item back and forth in one town no longer counts towards any goal

**0.2.3**
- Fixed: retinue news (a finished goal step or a new tier) could crash, and some news was lost, when several came at once while you were in a town, e.g. the Marshal's wage goals on payday
- Two tier-ups waiting together now each tell their own story chapter
- Events about a follower now show that follower's portrait: retinue news on the left, the Marshal facing the captive in *Freed Captive*

**0.2.2**
- Fixed: with the Pathfinder's **Treasure Hunter**, camps within sight showed no tooltip at all
- Fixed: a place marked through **Grease a Palm** (Herald) kept its rumor marker even after you had seen it

**0.2.1**
- Clearer tooltip for the Armorer's **Mending the Fallen**: your men's gear is never lost when they fall, and broken shields can be picked up and mended

**0.2.0: the perk rework**
- **The Steward is now the Marshal.** Saves keep working; nothing is lost.
- **Every perk works.** All the perks that had no effect yet now do what they say.
- **10 perks and 9 goal steps per follower.** Legendary is reached at 9 perk points.
- **New perks:** Cartographer (Pathfinder); Freed Captives (Marshal); Net Mender (Armorer); Battle Songs, Dangerous Work, Right of Way, Courier (Herald); Efficient Harvesting, Strong Stomachs, Mobile Shop (Fence); Camp Kitchen (Warden).
- **Reworked perks:** Town Crier now also hands out crowns once a day; Loose Tongues adds *Grease a Palm* in taverns; Bandage Kits also treats an injury every 2 hours in camp; Snake Oil is its own perk.
- **Removed perks:** Silver Tongue, Sung Deeds, Letters of Introduction, No Questions Asked, Quiet Word. If you had learned one, its perk point comes back to spend again.
- **New goals**, one per follower, including *Clear 5 Barrowkin locations* for the Marshal.
- Every perk has a line of flavor text under its name.
- The testing zip also makes every goal need only 1.

**0.1.7**
- Repairs paid at a nearby smith from the inventory screen (mod *EIMO*) now count for the Armorer's smith goal

**0.1.6**
- Fixed: the game crashed when a brother used Bandages (or a used-up item) in battle

**0.1.5**
- The Pathfinder's sight shadow stays fixed to the map when zooming, and is much fainter: a thin band at the edge of sight

**0.1.4**
- The camp's hire screen names the person as well as the role once found, e.g. *Wren Ashby - The Pathfinder*

**0.1.3**
- The Pathfinder shows your sight range on the world map as a faint shadow (left to *Vision Radius* if that mod is installed)

**0.1.2**
- Hiring prices set by how much each follower does: Warden and Pathfinder 1,500, Steward and Armorer 1,250, Herald 1,000, Fence 750

**0.1.1**
- Hiring prices halved: Herald and Warden 1,000, Pathfinder and Fence 1,250, Steward and Armorer 1,500
- Each release now also has a testing zip (see Installation)

**0.1.0**
- First release: six merged followers with perks, goals, tiers and stories; finding followers in taverns; the follower screen in the camp; bigger cart upgrades.
