# Upstream guide review — November 18, 2026

Fetched all 13 supported guides and compared them with November 17. Eight pages
changed; Cooking, Mining, Herbalism, Skinning and Fishing were unchanged.

| Guide | Changes applied in 0.4.2 |
| --- | --- |
| Alchemy | Minor Fortitude 65-90 now estimates 28 crafts, 56 Earthroot, 28 Peacebloom and 28 Empty Vials. |
| Blacksmithing | Added A Blue Light Bargain as the prerequisite for Imperial Plate recipe quests. Removed the superseded speculation about quest skill gates. Existing recipe quest bar totals already match the source's 140-bar total for all four patterns. |
| Enchanting | Removed a commentary sentence upstream; no recipe quantities or ranges changed. |
| Engineering | Early route now makes 66 powder, 33 bolts and 33 bombs. Their intermediate output is netted together. Dense Blasting Powder 250-260 now estimates 44 crafts and 88 Dense Stone. |
| Leatherworking | Replaced Barbaric Harness 185-195 and the old headband band with 22 Nightscape Headbands at 185-205. Added the optional 30-55 kits/gloves path, retaining the later requirement for 24 cured light hides. Clarified that someone with skill 300 must place the Sewing Machine, even if the player buys it. |
| Tailoring | Full shopping-list ranges and explanatory text changed, but per-step recipe counts are unchanged. The planner continues using per-step estimates; it does not claim the source's whole-list confidence levels for partial plans. |
| First Aid | Updated potion/bandage quantities; added Wool Bandage 80-90 and a linked 90-150 Simple Poultice/Healing Potion alternate. Added Triage's actual level-35 requirement despite its level-45 label. Major Healing Potion manual costs 8 gold at Pexmit; its Horde quest requires Herbs for the Bruised and Weary first. |
| Lockpicking | Restored full coverage through the source's new reader-reported route: Angor Fortress 150-225, upper Slag Pit footlockers 225-300. Removed the previous source gap at 270 and all BRD guidance. |

All changes retain explicit export behavior and prepared-supply accounting. The
source's confidence ranges are not copied as guarantees for scaled route plans.
Unchanged guides were checked, not regenerated from assumed changes. Gameplay
validation remains necessary; source parity is not independent verification of
reader reports or skill-up probabilities.

## Previous review — November 17, 2026

Fetched all 13 supported guides again and compared them with the November 15
baseline. All pages changed, but several changes were only the new completion /
feedback footer. Relevant changes applied in version 0.4.1:

| Guide | Changes since November 15 |
| --- | --- |
| Alchemy | Removed the no-longer-listed Lesser Mana Potion alternative at 130-165. Source shopping-list Kingsblood moved from 36 to 51 to include the Fire Power step; our route calculator already included it. Retained the separate 250-300 finishing alternate. |
| Blacksmithing | The Spurs tab is now a linked 215-245 route: 10 Spurs, 5 Dense Sharpening Stones, then 33 Spurs at 230-245. It skips Imperial Plate Belt. Conflicting 240-270 alternates are exclusive rather than combined into a broken route. |
| Enchanting | Dust path now uses 23 chest enchants at 70-85 and 15 bracer enchants at 85-100. Essence path adds 23 Greater Magic Wands at 110-125, then 37 Lesser Intellect enchants at 125-150; its trainer alternate uses 25 Minor Stamina boots at 125-150. |
| Leatherworking | Shoulders return to 155-165 (10 crafts), followed by 20 Guardian Gloves at 165-185. This reduces leather requirements while preserving the cured-hide credit. |
| Tailoring | Added the optional Horde Runecloth Cuffs pattern quest: Threading a Solution, Kal'tinzan in Elderwild, level 54 and 6 bolts. Its skill requirement remains unverified; the Pexmit vendor route is still available. |
| Cooking | Removed Nyalah Brightfire from the affected fish-recipe vendor lists, matching the source. Recipe quantities are unchanged. |
| Lockpicking | BRD coverage is now 250-270, with an explicit caveat about slow skill-ups after the locks turn grey. The source cannot verify a 270-300 route. The addon now stops route coverage at 270 instead of sending players back to BRD through 300. |
| Other guides | Engineering, First Aid, Mining, Herbalism, Skinning and Fishing changed only their completion/feedback footer. No new route facts were found. |

Retired saved choices reset to the current source default; surviving choices,
targets and export history are retained. No ItemFarmingTool goals are edited by
this refresh. Review goals after changing routes. Source accuracy and in-game
skill-up behavior remain separate; anecdotal and unverified source details are
labeled.

## Previous review — November 15, 2026

Compared fresh downloads of all **13 supported profession guides** with the
November 12 source cache. Refreshed the compiled routes and manually reviewed
the alternate definitions, trainer notes, and gathering recommendations.

| Guide | Findings applied |
| --- | --- |
| Alchemy | Elixir of Minor Force is now the starter default. Artisan route: Nature Protection to 235, Greater Intellect to 250, make Stonescale Oil at 250–260, Greater Intellect to 265, then Greater Defense. The mana alternate now changes 250–300 together. Stonescale Oil's two-item yield is accounted for. |
| Blacksmithing | Coarse Grinding Stone now covers 50–75; removed the copper gauntlet step. Silver Rod is the 75–80 default, with copper belts as alternate. Added spurs at 230–240. Replaced retired Ebon Shiv/Radiant Belt/Ornate Handaxe suggestions with current rapier/hammer/Thorium Bracers options. |
| Enchanting | Essence route now uses 49 Minor Absorptions at 70–109. Final route uses 40 Greater Stamina shield enchants to 299, then the Arcanite Rod; the extra shield alternate is explicitly a minimum estimate. |
| Engineering | Main craft counts are unchanged. Added vendor/bind-on-pickup instructions for Thorium Widget and Thorium Tube schematics. |
| Leatherworking | Refreshed the early hide path and all 130–195 ranges. Barbaric Shoulders extend to 170, Guardian Gloves to 185, then Barbaric Harness to 195. Added Blue Suede Shoes, bracers from 275, and hats from 280 with the Sewing Machine warning. Removed retired low-level alternate paths. |
| Tailoring | Route now reaches 300. Added leggings at 190, Artisan shoulders at 200, Runecloth bolts at 205, cuffs at 250, and shoulders at 280. Wizardweave Turban is selectable as the final alternate. Added pattern vendor and rare-pattern warnings. |
| First Aid | Craft counts unchanged. Major Healing Potion manual is available from Pexmit or the Mount Hyjal quest A Rest Without Pain; removed the obsolete drop-only instruction. |
| Cooking | Updated table defaults and quantities. Goblin Deviled Clams is the 150–175 default; Roast Raptor uses 55 crafts at 175–225. The last band is now 225–300 using about 140 Spotted Yellowtail or Filet of Redgill. Removed retired table recipes. |
| Mining | Reviewed existing ranges; added junior-trainer guidance and the optional Alliance Twilight Mine Light skill bonus. |
| Herbalism | Reviewed ranges and corrected the condensed recommendations: Stranglekelp at 70–115; Hillsbrad/Stonetalon at 115–170; updated Ironforge trainer guidance. |
| Skinning | Reviewed existing ranges; added the optional Horde Keen Skinning Knife bonus. |
| Fishing | Readable differences were formatting; no route/rank changes. |
| Lockpicking | Readable content unchanged. |

The source replaced list markup with route-step blocks. The compiler now handles
both formats, reads the final Tailoring recipe table, validates complete coverage,
and refuses unknown ingredient IDs. `tools/source_manifest.json` records the
download URLs, review date and HTML hashes; full downloaded pages remain ignored.

Remaining qualifications:

- The source still describes beta-derived information. Imperial Plate quest skill
  requirements remain unverified and its quests still need character level 50.
- Tailoring after 280 depends on rare patterns. The source's Loom/reputation routes
  are called out as additional conditional routes; they are not silently treated
  as trainer recipes. Blue Suede Hat requires access to another leatherworker's
  Sewing Machine before skill 300.
- Counts remain estimates, with explicit minimum labels where the source gives no
  full count. Prefixes of new linked branches use the same proportional estimate
  policy as partial bands.
- Retired saved options reset to the current guide default. Targets, prepared-item
  credits and export history are preserved. No ItemFarmingTool goals are changed
  by the refresh; review old exported goals against the new requirements.
- This audit verifies parity with the selected source, not live auction prices or
  actual skill-up probabilities. In-game validation of the refreshed routes remains
  necessary.

## Tailoring route review, December 4, 2026

Use WoW-Professions as the baseline, with market-dependent choices at 215, 240 and 280. Wowhead's selected planner (`guide=6`) returned HTTP 403. Its accessible page identifies its static table as the separate “Tried & Tested in Forever” route. The comparison below covers that published table. [Wowhead](https://www.wowhead.com/forever/profession-leveling-guides/tailoring) · [WoW-Professions](https://www.wow-professions.com/forever/tailoring-leveling-guide)

The latest saved AuctionPriceLite full scan for market `1:15:Horde` was December 4 at 3:19 p.m. MST (7,112 item prices). Estimates use minimum unit buyouts, cloth converted to bolts at recipe yield, and each guide's craft allowances. They exclude thread, dyes, training, travel and resale. Pattern purchases are identified separately. The scan establishes neither bulk supply at the minimum nor actual skill-up counts.

| Skill | Decision for this scan |
| --- | --- |
| 1–140 | Both routes use trainer recipes. Wowhead stretches linen to 75, attractive at 18 copper per linen versus 145 per wool. Make Azure Silk Hoods from 120 to 135, then five Small Silk Packs to 140. Hoods turn yellow at 130 and green at 135. From 125, budget 13 hoods and five packs: 41 silk bolts and 10 Heavy Leather (3.70g), versus 45 bolts and 30 leather (4.55g) for 15 packs. The hybrid also uses 26 more Blue Dye and 17 fewer Fine Thread. The eight yellow crafts are an allowance. Stop on reaching 135. |
| 140–205 | Follow the crimson silk route. At 160–170 alone Wowhead's four elemental reagents cost 36.09g before mageweave or thread. Ten Crimson Silk Vests use 3.36g of raw silk before dye and thread. |
| 215–225 | Use the guide's Runecloth Belt alternative. Ten belts use 7.34g of raw cloth versus 14.41g for 17 Red Mageweave Bags. A player selling bags can compare the proceeds separately. |
| 240–250 | Brightcloth Cloak beats Runecloth Gloves if shopping from scratch. Both use the same bolts and thread. Gold bars cost 2.99g versus 7.81g for leather. The cloak pattern was another 2.11g, still inside the saving. |
| 250–280 | Get the Cuffs pattern first. Pexmit sells it for 10g. Eligible Horde tailors with the quest prerequisites can turn in six bolts (1.47g in cloth). Compared with Wowhead's boots then cuffs, starting cuffs at 250 saves 10 Ironweb and 48 Rugged Leather while using 22 more bolts, a net 10.64g material saving before thread. |
| 280–300 | Secure a finishing pattern before buying cloth. For 58 crafts, Turbans cost 162.20g in materials plus 49g for the pattern. Shoulders cost 227.44g plus 1.01g. Each needs another 58 Rune Thread. Turbans win by about 17.24g buying both alternatives from scratch. If the shoulders pattern is already known, the turban pattern still pays at any price below 65.23g for the full band. |

Wowhead's Timbermaw and Venomspew finish costs about 324.95g at the same minima, before 120 Rune Thread and patterns. It also requires reputation and access to another tailor's camp loom. A tailor who already has both can use that route if neither finishing pattern is available. Buy expensive reagents in batches, especially with Working Overtime. WoW-Professions' main shopping list ends at 280.
## December 13, 2026 profession review

Checked the eight crafting routes and their alternatives against the installed
ForeverDB recipe snapshot, build 1.60.1.71346, and Blizzard’s hotfix log through
December 11. Reviewed the field routes for Mining, Herbalism, Skinning, Fishing,
and Lockpicking against the same hotfix log. The reviewed hotfixes did not call
for field route changes. The default and alternate release routes contained
no recipes marked as reputation- or Merchant’s Favor-gated in the snapshot, so
the writ changes do not change their eligibility.

The installed snapshot contains the December 8 reagent cuts but predates the
December 11 Superior Mana Potion change. The Alchemy route now budgets one
Sungrass and one Blindweed per craft based on Blizzard’s notes. Also corrected
fixed craft yields for Rough Copper Bomb, Silver Contact, Hi-Explosive Bomb,
and Simple Poultice. Variable outputs were left out of those corrections.
The Engineering 135–150 note identifies which part of the mixed step still
grants skill after 145.

The December 13 Horde scan gave the following material estimates from the
released routes. Pattern and schematic prices are added once. Quotes are minimum
observed unit prices and do not guarantee stock depth, sale proceeds, or crafting
results.

| Skill band | Default materials | Alternate with recipe purchase |
|---|---:|---:|
| Tailoring 215–225 | 31.01g | Runecloth Bag, 20.26g |
| Engineering 280–300 | 27.61g | Thorium Shells finish, 16.35g |
| Blacksmithing 84–95 | 1.52g | Coarse Grinding Stones through 85, 1.50g |
| Alchemy 250–300 | 16.65g | Superior Mana Potion finish, 47.19g |

The Horde and December 10 Alliance snapshots both favored the new Tailoring
and Engineering options over their defaults at these quotes. Blacksmithing
was close on both sides. The cheaper Superior Mana Potion recipe still carried
a material premium over the armor elixir route. These comparisons retain the
default routes because recipe availability, local prices, and owned supplies
can change the result.

Checkout verification passed 109 add-on tests and both package tests. The
isolated release passed 99 tests, skipped three optional-provider checks, and
had seven failures already reproduced on 0.10.4. Both release package checks
passed. Installed six changed files and verified all 27 package entries on
disk. The captured market-route work stayed in the checkout.

Sources: [Blizzard’s hotfix log](https://us.forums.blizzard.com/en/wow/t/wow-forever-hotfixes-december-11-2026/2403040/),
[ForeverDB](https://foreverdb.net), and [December 8 recipe diff](https://wowfdb.com/news/post/31244767/).
