# Source provenance

## December 14 source review

Restored the Lockpicking alternatives and updated Wulan's vendor map pin
using ForeverDB 0.90.1 snapshot 2026-12-12.b95c2f4c. The Herbalism guide
recommends that low-level Alliance characters gather south of Hammerfall.
Smelting Pants from Gilnid speed up early smelting and do not add Mining
skill. The Greater Stoneshield Potion alternate needs a separate check of
the Forever recipe and oil conversion before shipping.

- https://www.wow-professions.com/forever/lockpicking-leveling-guide
- https://www.wow-professions.com/forever/herbalism-leveling-guide
- https://www.wowhead.com/forever/item=5199/smelting-pants


Disenchant macro update, 2026-12-06: character slots are resolved by name for
each write. Explicit Plan/enable actions overwrite numbered PG Disenchant pages
without saved-body ownership checks. Pending item-data updates cancel when plans
change. Offline regression coverage includes account/character name collisions,
resorted indices, asynchronous loading, combat and macro capacity. Live QA pending.

Blacksmithing teacher-list follow-up, 2026-12-04: the published Runed Copper Belt
and Silver Rod records list Saru Steelfury (Horde) and Bengus Deepforge (Alliance).
These are named published teacher records, not a live check on the user's
character, and are labeled separately from guide recommendations. Minimum skill
thresholds differ between datasets and are deliberately not asserted. References:
- https://foreverdb.net/item/2857
- https://www.foreverdb.app/en/forever/items/6338/silver-rod

Full recipe trainer audit, 2026-12-04: the eight current Forever crafting guides
were cached and reviewed against all 159 acquisition records in the combined
checkout and installed route snapshots. `tools/audit_recipe_trainers.py` produces
`tools/recipe_trainer_overrides.json` and the internal `TRAINER_AUDIT.md` inventory.
Guide-section recommendations are distinguished from explicit recipe exceptions
and are not exhaustive per-NPC proof. Hand-maintained recipe corrections always
override generated recommendations. Existing non-trainer acquisitions are retained.
The two teacher gaps in the source guide were filled by the separate published
teacher records described above; live character verification remains pending.

The First Aid and Cooking book-versus-recipe distinctions follow explicit guide
instructions. Expert/Artisan recipe transitions are treated separately from rank
unlock requirements. New directory contacts, Shurome and Kaylaena Springwhisper,
are listed in the current Alchemy and Engineering guides. Static coordinates and
faction facts use the same installed ForeverDB snapshot, with no outdoor pin for
Annora. Data from ForeverDB.net (https://foreverdb.net), build 1.60.1.71139.

Bolt of Mageweave recipe trainers, 2026-12-04: user confirmed in game that Magar
does not teach the recipe. The Forever Tailoring guide's 140-150 section directs
players to the Expert trainers Josef Gregorian (Horde) and Georgio Bolero
(Alliance), rather than Journeyman trainers. The reviewed recipe-source override
preserves this distinction across data rebuilds. This does not equate the recipe
trainer tier with the character's learned profession rank.

Azure Silk Hood alternate, 2026-12-04: the source guide keeps Small Silk Pack as
the default 125-140 route. `RouteAlternates.lua` adds an original optional path
using the existing hood recipe facts. Installed ForeverDB recipe 8760 lists
yellow 130, green 135, gray 140. Data from ForeverDB.net (https://foreverdb.net),
build 1.60.1.71139. Allowances of 5, 8 and 25 crafts are conservative addon planning
estimates for those bands, not measured odds or guaranteed quantities. The path
does not claim to optimize auction cost per skill point or disenchant returns.

Disenchant output IDs, 2026-12-04: `DisenchantData.lua` includes only the crafted
equipment product IDs for guide recipes from the installed ForeverDB Recipes.lua
and Gear.lua snapshot. Data from ForeverDB.net (https://foreverdb.net), build
1.60.1.71139. The live client supplies quality and item class; missing data is not
treated as eligibility. No database addon is required. API behavior cross-checked
against Blizzard's Macro UI and Item API documentation source:
- https://github.com/Gethe/wow-ui-source/blob/live/Interface/AddOns/Blizzard_MacroUI/Blizzard_MacroUI.lua
- https://github.com/Gethe/wow-ui-source/blob/live/Interface/AddOns/Blizzard_APIDocumentationGenerated/ItemDocumentation.lua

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
or any other addon at runtime. Attribution retained as required by its notice.
Map points are approximate; unverified locations remain text only.

Blue Suede pattern drops were also checked against Wowhead's Forever records:
- https://www.wowhead.com/forever/item=252859/pattern-blue-suede-shoes
- https://www.wowhead.com/forever/item=252888/pattern-blue-suede-bracers
- https://www.wowhead.com/forever/item=252890/pattern-blue-suede-hat

Trainer observation cross-check: https://foreverdb.net/profession/enchanting
Recipe pages are data references; no full guide prose or maps are bundled.

Snapshot date: **2026-11-24**. Recipe names, skill ranges, estimated craft counts,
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
- https://www.wow-professions.com/forever/skinning-leveling-guide
- https://www.wow-professions.com/forever/fishing-leveling-guide
- https://www.wow-professions.com/forever/lockpicking-leveling-guide

Item IDs primarily come from upstream Wowhead item links; ordinary intermediate
and vendor-supply IDs are explicitly mapped in the compiler. Spell IDs come from
the guide's recipe links. No whole shopping list is copied as a fixed goal:
requirements are calculated from the remaining steps and chosen target.

Default branch policy: first continuous recipe branch, the active Strange Dust
Enchanting tab, First Aid bandages at low skill and the first cooking-table option;
both Engineering 135-150 and 190-195 crafts are required. Reviewed alternate branches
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
## December 2026 profession review

[Blizzard’s December 8 and 11 hotfix notes](https://us.forums.blizzard.com/en/wow/t/wow-forever-hotfixes-december-11-2026/2403040/)
confirm reduced recipe costs and the new Superior Mana Potion recipe. The
December 11 change is applied directly because the installed December 8
recipe snapshot still lists two of each herb.

Data from ForeverDB.net (https://foreverdb.net), build 1.60.1.71346, was used
to check existing route reagents, fixed output quantities, skill colors, and
the three added alternatives. The
[December 8 recipe diff](https://wowfdb.com/news/post/31244767/) confirms the
Runecloth Bag dye removal. The
[pattern’s acquisition record](https://foreverdb.net/item/14468-pattern-runecloth-bag)
lists Everlook and Ice Thistle Yetis. The
[Forever Engineering guide](https://www.wow-professions.com/forever/engineering-leveling-guide)
confirms Thorium Shells at 285 and the world-drop schematic.

See [the ForeverDB license](FOREVERDB_LICENSE.txt) for its attribution terms.
