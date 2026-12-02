# Reforged Retinue

A **Battle Brothers** mod for **[Reforged](https://github.com/Battle-Modders/mod-reforged)** that replaces the 18 base-game followers with **6 followers who grow with your company**. Each one has a story, a perk tree and goals to work towards, from Apprentice to Legendary.

---

## The six followers

Each follower takes over the jobs of three base-game followers.

| Follower | Takes over | Role |
|---|---|---|
| **The Pathfinder** | Scout, Lookout, Cartographer | Travel, sight, discovery |
| **The Steward** | Recruiter, Paymaster, Bounty Hunter | Hiring, wages, bounties |
| **The Armorer** | Blacksmith, Scavenger, Quartermaster | Repairs, salvage, supplies |
| **The Herald** | Agent, Negotiator, Minstrel | Contracts, relations, renown |
| **The Fence** | Alchemist, Trader, Brigand | Trade goods, crafting, caravans |
| **The Warden** | Cook, Surgeon, Drill Sergeant | Food, healing, training, morale |

You still have **5 retinue slots**, so one follower is always left out.

## Finding and hiring followers

- Every follower starts **unknown**. You meet them in **taverns**: buy your men a round, and once the place is lively enough the **Look for Followers** button opens. Searching may turn up someone willing to join.
- You can search **once a day**. Your chances grow with your renown and with every search, and shrink with every follower already found.
- Once found, a follower is hired at your **camp** (Retinue). Prices: Warden and Pathfinder 1,500, Steward and Armorer 1,250, Herald 1,000, Fence 750, plus 400 for every follower you have replaced so far.
- Retinue slots open at **250 / 600 / 1,200 / 1,800 / 2,400** renown.
- Every follower in a slot draws **20 crowns a day** and eats like one of your men.
- A follower you dismiss keeps everything it has learned and comes back where it left off.

## Growing: goals, perk points, tiers

- Every follower has **9 perks**: a base ability it always has, and 8 to learn.
- Perks cost **perk points**. A follower earns them by finishing **goals**, grouped in 8 steps (for the Pathfinder: discover locations, win battles against beasts, find the Curious Ship Wreck, clear a legendary location...). Each finished step gives 1 perk point. Goals only count while the follower is in a slot.
- Points earned raise the follower's **tier**: Apprentice, Journeyman (2 points), Expert (4), Master (6), Legendary (8).
- Each follower has **three possible stories**; your campaign decides which one you get. A new chapter is told every time the follower reaches a new tier.

Click a follower in your camp to open its screen: the perk tree, the story so far, the goals and your perk points.

While **the Pathfinder** rides with you, a faint shadow on the world map marks how far your company can see. It shrinks at night and grows on hills and mountains. If you use the mod *Vision Radius*, that mod shows it instead.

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

### Testing version

Each release also has a **`-testing`** zip for trying the followers out quickly: every **Look for Followers** finds someone, hiring costs **90% less**, and **all five slots are open from day one**. Buying a round and the one-search-a-day rule still apply. Install **either** the normal zip **or** the testing zip, never both.
The mod can be added to an existing campaign: followers already in your retinue are kept, everyone else starts unknown. Removing it from a campaign is not recommended.

## Early release: not active yet

The following perks can already be learned but have **no effect yet**; they will come in an update:
Owl Watch, Treasure Hunter, Signing Bonus, Eye for Talent, Spare Parts, Salvager's Eye, Fair Appraisal, Town Crier, Sung Deeds, Letters of Introduction, Bulk Deals, Smuggler's Routes, Haggler, No Questions Asked, Quiet Word, Bandage Kits, Grief Counsel.
Snake Oil is currently unlocked by Thrifty Hands, and Field Rations only keeps food from going bad.

---

## Changelog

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
