# Source provenance

Rank quest requirements checked 2026-12-03 against the Forever Cooking, First Aid
and Fishing guides. `TrainingQuests.lua` contains original summaries of Clamlette
Surprise (12 Giant Egg, 10 Zesty Clam Meat, 20 Alterac Swiss), Triage (save 15
patients with provided bandages), and Nat Pagle, Angler Extreme (one quest fish
from each of four zones). All three require skill 225 and character level 35.
Quest items are compared against carried bag contents, not quest-log completion.
References:
- https://www.wow-professions.com/forever/cooking-leveling-guide
- https://www.wow-professions.com/forever/first-aid-leveling-guide
- https://www.wow-professions.com/forever/fishing-leveling-guide

Early training directory, 2026-12-03: `EarlyTrainers.lua` adds capital-city
Apprentice and Journeyman trainer facts from the eight Forever crafting guides
linked below. First Aid and Cooking use the same early trainers for both ranks.
Locations and factions are cross-checked with the installed ForeverDB NPC snapshot
(build 1.60.1.71139); only locations marked seen in Forever receive map pins.
Data from ForeverDB.net (https://foreverdb.net). This is a capital-city directory,
not a claim to list every trainer or every recipe taught by each NPC.

Player correction, 2026-12-03: Recipe: Brilliant Smallfish is sold in Undercity
by Lizbeth Cromwell, not Ronald Burch. The reviewed acquisition override retains
this in-game observation even if the upstream vendor table still groups them.
Other recipes sold by Ronald Burch are unchanged.

## Recipe acquisition catalog (2026-12-02)

`RecipeSourcesData.lua` contains a static subset of acquisition facts for the
eight crafting guides' recipes and alternates. Reviewed vendor/quest overrides
are in `tools/recipe_sources.json`; regenerate with `tools/build_recipe_sources.py`.
Vendor, quest, binding and prerequisite facts were checked against the current
Forever Alchemy, Blacksmithing, Enchanting, Engineering, Leatherworking, Tailoring,
First Aid and Cooking guides linked below. These checks update acquisition
information only; they do not claim a new verification date for route quantities.

Data from ForeverDB.net (https://foreverdb.net), build 1.60.1.71139. Its installed
`Recipes.lua` provides trainer/automatic/recipe-item classifications, including
observed Forever trainer records that supersede Classic recipe-item assumptions.
`NPCs.lua` supplies faction and map coordinate facts; pins are included only for
NPC locations marked seen in Forever. These static facts do not require ForeverDB
or any other addon at runtime. See [the ForeverDB license](FOREVERDB_LICENSE.txt) for its attribution terms.
Map points are approximate; unverified locations remain text only.

Blue Suede pattern drops were also checked against Wowhead's Forever records:
- https://www.wowhead.com/forever/item=252859/pattern-blue-suede-shoes
- https://www.wowhead.com/forever/item=252888/pattern-blue-suede-bracers
- https://www.wowhead.com/forever/item=252890/pattern-blue-suede-hat

Drop records for leatherworking alternatives in the refreshed routes:
- https://www.wowhead.com/forever/item=252865/pattern-tooled-leather-boots
- https://www.wowhead.com/forever/item=252885/pattern-tooled-leather-bracers
- https://www.wowhead.com/forever/item=252881/pattern-blue-suede-shoulders
- https://www.wowhead.com/forever/item=15744/pattern-wicked-leather-headband
- https://www.wowhead.com/forever/item=15768/pattern-wicked-leather-belt

Trainer observation cross-check: https://foreverdb.net/profession/enchanting
Recipe pages are data references; no full guide prose or maps are bundled.

Snapshot date: **2026-11-30**. Recipe names, skill ranges, estimated craft counts,

Trainer observation cross-check: https://foreverdb.net/profession/enchanting
Recipe pages are data references; no full guide prose or maps are bundled.

Snapshot date: **2026-11-30**. Recipe names, skill ranges, estimated craft counts,
ingredient quantities and location facts were checked against the pages below.
Guide prose and maps are not bundled. UI instructions are original summaries.
Upstream guides describe beta-derived and untested higher-level content; the
addon exposes this limitation and does not silently fill missing routes.

- https://www.wow-professions.com/forever
- https://www.wow-professions.com/forever/alchemy-leveling-guide
- https://www.wow-professions.com/forever/blacksmithing-leveling-guide
- https://www.wow-professions.com/forever/enchanting-leveling-guide
- https://www.wow-professions.com/forever/engineering-leveling-guide
- https://www.wow-professions.com/forever/leatherworking-leveling-guide
- https://www.wow-professions.com/forever/tailoring-leveling-guide
- https://www.wow-professions.com/forever/first-aid-leveling-guide
- https://www.wow-professions.com/forever/cooking-leveling-guide
- https://www.wow-professions.com/forever/mining-leveling-guide
- https://www.wow-professions.com/forever/herbalism-leveling-guide
- https://www.wow-professions.com/forever/herbalism-trainers
- https://www.wow-professions.com/forever/skinning-leveling-guide
- https://www.wow-professions.com/forever/fishing-leveling-guide
- https://www.wow-professions.com/forever/lockpicking-leveling-guide

Item IDs primarily come from upstream Wowhead item links; ordinary intermediate
and vendor-supply IDs are explicitly mapped in the compiler. Spell IDs come from
the guide's recipe links. No whole shopping list is copied as a fixed goal:
requirements are calculated from the remaining steps and chosen target.

Default branch policy: first continuous recipe branch, the active Strange Dust
Enchanting tab, First Aid bandages at low skill and the first cooking-table option;
both Engineering 135–150 and 193–195 crafts are required. Reviewed alternate branches
are defined in `tools/alternate_routes.py`, including linked replacements. Cooking
table options retain ingredient facts and vendor/quest locations, not guide prose.
Sparse suggestions without verifiable ingredients are not compiled as recipes.
Where the source gives ingredients but no craft count, explicit minimum estimates
are marked in the compiled data and UI. Lesser Agility 165-185 uses 22 crafts,
inferred from the source alternative shopping list (39 Soul Dust minus the rod
and oil requirements). Smoked Bear Meat uses the upper end of its source range.
Tailoring now has a complete 1-300 route, with rare-pattern and station caveats.
Leatherworking 1-30 now uses the source's 35 crafts and 105 scraps. Fire Oil and
Stonescale Oil produce two per craft. See [SOURCE_UPDATE_AUDIT.md](SOURCE_UPDATE_AUDIT.md)
for changed ranges, removed branches, manual sources and gathering corrections.

Client compatibility was cross-checked against installed Forever addons' use of
`C_SkillInfo`, legacy skill APIs and profession APIs. The paired test exercises
the `ItemFarmingToolAPI` in ItemFarmingTool 0.2.5 for material-goal exports.

Icon lookup signatures were checked against Blizzard's generated API definitions
in the [UI source mirror](https://github.com/Gethe/wow-ui-source/tree/live/Interface/AddOns/Blizzard_APIDocumentationGenerated).
Recipe fallback paths reference Blizzard icon names in the guide links. These
are client texture references; no website images or Blizzard image files ship
with the addon.

## November 20 crafting route review

The updated guides change recipe ranges and material estimates. Cooking moves
from its late fish recipes to Nightfin Soup at 285. First Aid defaults to
Runecloth bandages, with Major Healing Potion still available from 275. The
Leatherworking light-hide and Enchanting oil alternatives now end at the
updated route boundaries. The First Aid potion path uses a scaled bandage
count, and the Greater Strength Enchanting alternate uses a minimum estimate.
The source manifest records hashes for the reviewed guide pages.

## November 20 gathering route review

The updated Skinning and Lockpicking guides above move the Loch Modan to
Wetlands transition to skill 130, add a Hillsbrad route for 150-160, and
document underwater locks at 110 and Lost Rigger Cove at 225-300. The recipe
snapshot date above refers to the compiled crafting routes.

## November 21 guide review

Fetched all 13 guide pages and regenerated the eight crafting routes. The
generated Lua matched the November 20 snapshot. The gathering notes now
include where to catch Nat Pagle's four quest fish and the optional Horde
Herbalism bonus from Apothecary Gloves.

## November 22 guide review

Blacksmithing 125–140 now defaults to 15 Silvered Bronze Gauntlets, with
15 Bronze Warhammers as the alternate. The planner accounts for the extra
Coarse Grinding Stones needed for the gauntlets. The source also lists rare
Blessed Plate plans without complete per-step craft estimates. The Enchanting
page removed a character-level claim and its compiled recipe route is unchanged.

## November 27 guide review

Blacksmithing uses Rough Grinding Stone through 75, then Coarse Grinding
Stone through 84. Its bracers and gauntlets use the coarse stones made
earlier, and Golden Scale Bracers use the heavy stones made at 100–115.
Cooking adds Filet of Redgill as an alternative to Nightfin Soup at 285–300.
Five Skinning trainer locations were cross-checked in installed ForeverDB
0.77.3. The installed snapshot labels Malux a Druid Trainer; both the guide
and [Wowhead Forever](https://www.wowhead.com/forever/npc=12030/malux) list him
as a Skinning Trainer. [Kelsey Yance](https://www.wowhead.com/forever/npc=2664/kelsey-yance)
sells the Redgill recipe.

## November 26 guide review

The Engineering route now uses 61 Solid Blasting Powder crafts from 175–193,
followed by the Gyromatic Micro-Adjustor and three Iron Grenades. The
[Forever client recipe for spell 12585](https://kfcguild.online/tools/forever/encyclopedia/recipes/12585)
records one powder from two Solid Stone. Thorium Widget and Thorium Tube
have separate skill ranges. Blacksmithing revises grinding stone estimates
and adds Golden Scale Bracers from 185–195. First Aid updates its Runecloth
Bandage estimate.

## November 25 recipe review

Kor'gar in Riverglades also
sells the Thorium Tube schematic. Leatherworking can use all Guardian
Gloves or all Barbaric Harnesses through 165-185. The Wizardweave Turban
alternate now includes its Rune Thread.

## November 24 Engineering review

Updated the early bomb counts, revised the 175-195 bands, and included both
the Gyromatic Micro-Adjustor and Iron Grenades at 190-195. The other reviewed
profession and gathering steps compile to the same recipe routes.

## November 23 guide review

Blacksmithing starts the Mithril Spurs alternate at 210 and offers three
finishing routes from 270. Radiant Boots and Leggings are the default.
The planner charges the Imperial Plate recipe quest cost once per recipe,
including when the same bracers span two route bands. Leatherworking adjusts
the early hide, glove and pants ranges. Tailoring uses fewer wool bolts and
switches to Azure Silk Hood at 120. Cooking uses one catfish band from 100
to 150 and updates the clam estimate for 150–175.

## Trainer locations

Trainer roles and profession notes follow the Forever guides listed above.
The static trainer map IDs and coordinates in `Trainers.lua` were cross-referenced
against the installed ForeverDB `NPCs.lua` snapshot on 2026-11-18. Only coordinate
facts are included; no NPC database addon is required. Coordinates are approximate
points, not walking routes. Contacts without coordinates, including Annora inside
Uldaman and newer recipe vendors, remain text only. Map pins use the client's
native `C_Map` waypoint API and are created only by clicking a trainer name.

## Later November 27 source refresh

Seven crafting guides changed their default steps or material counts. The
Enchanting dust and essence routes now start at 21, and the Blacksmithing
gauntlet and warhammer routes start at 126. Both alternatives take their
skill ranges and craft counts from the source. Alchemy, Engineering,
Leatherworking, Tailoring and First Aid also use updated skill ranges or
counts. The source manifest records the exact fetched pages.

## Specialization summaries

On 2026-11-27, checked the Specializations sections of the Forever Leatherworking,
Blacksmithing and Engineering guides listed above. The training cards summarize
branch names, entry requirements and the distinction from profession rank. They
do not add specialization quest costs or assume which branch a character learned.

## Specialization quest references

Trainer paths, quest outlines and reference quantities checked on 2026-11-27:

- https://www.wow-professions.com/forever/dragonscale-leatherworking
- https://www.wow-professions.com/forever/elemental-leatherworking
- https://www.wow-professions.com/forever/tribal-leatherworking
- https://www.wow-professions.com/forever/armorsmith-specialization
- https://www.wow-professions.com/forever/weaponsmith-specialization
- https://www.wow-professions.com/forever/gnomish-vs-goblin-engineering

`Specializations.lua` contains original compact summaries and item/count facts,
not full guide prose. Trainer map points use explicit guide coordinates where
available and the installed ForeverDB NPC snapshot otherwise. Contacts lacking
verified coordinates remain text only. Finished turn-ins and crafting supplies
are separate reference views, not quantities to add together.

## November 29 Alchemy review

Minor Mana Potion now runs through 70, followed by 23 Elixirs of Minor
Fortitude through 90. The guide estimates 31 Nature Protection Potions at
225–235 and 12 Elixirs of Greater Intellect at 260–265. Other bundled
crafting routes use the November 28 review.

## November 30 Blacksmithing and Leatherworking review

Blacksmithing uses Silvered Bronze Boots from 126–136 and Gauntlets
from 136–140. The Bronze Warhammer alternative still covers both bands.
The 235–240 default uses Big Black Mace. The continuous Imperial Plate
path and reviewed alternatives remain available.

Leatherworking adds Tooled Leather Boots and Bracers, Blue Suede
Shoulders and Wicked Leather alternatives. The Blue Suede Bracers and
Hat routes use the source's updated opening headband counts.

## December 1 guide review

Skinning uses Feralas at 225–250 and eastern Un'Goro from 250. The
Armorsmith self-crafting introduction starts at Blacksmithing 185.
The six crafting guides added Working Overtime advice. Crafting route
estimates continue to use the standard skill-up rates.

## December 2 guide review

Highperch in western Thousand Needles is an alternate Skinning route at 150.
Qia sells the optional Mooncloth pattern and the Runecloth Gloves pattern.
The Barbaric Shoulders step now reminds players to obtain any missing Cured Heavy Hide.

## December 3 Herbalism trainer review

The Herbalism guide and trainer directory distinguish Junior trainers (through
75) from full trainers (through 300). Capital-city contacts for both factions
use the directory’s map locations. Reyna Stonebranch retains the prior
ForeverDB coordinate.

## December 4 route and trainer review

Engineering uses 27 Coarse Blasting Powder through 93, nine Coarse Dynamite
through 97, and eight Silver Contact through 105. The goggles alternative
makes three Silver Contact before switching at 100. Blacksmithing has two
Thorium finishing alternatives for 255–270 without Imperial Plate quests.
The two early Alchemy transmutes have independent one-hour cooldowns.
Additional Herbalism trainer pins follow the Forever trainer directory.
The recipe acquisition catalog was refreshed against ForeverDB 0.84.0.
