-- SPDX-License-Identifier: GPL-3.0-or-later
local _, ns = ...
-- Original summaries and objective facts; Forever guides checked 2026-12-03.
ns.TrainingQuests={
    cooking={name="Clamlette Surprise",skill=225,level=35,
        objective="Bring these supplies to Dirge Quikcleave in Gadgetzan, Tanaris, to unlock Artisan Cooking (up to 300).",
        items={{name="Giant Egg",id=12207,quantity=12},{name="Zesty Clam Meat",id=7974,quantity=10},
            {name="Alterac Swiss",id=8932,quantity=20}},
        notes="Buy eggs and clam meat on the Auction House or gather them before traveling. Take and turn in the quest with Dirge.",
        Horde="Alterac Swiss: Innkeeper Abeqwa in Freewind Post, Thousand Needles, or the Auction House.",
        Alliance="Alterac Swiss: Ben Trias in Stormwind, or the Auction House.",
        planning="These supplies are included when you plan Cooking past 225 while Artisan is untrained."},
    ["first-aid"]={name="Triage",skill=225,level=35,
        objective="Save 15 patients using the Triage Bandages provided by the doctor. Prioritize critically injured patients, then badly injured patients.",
        items={},notes="Use the quest bandages, not your own. Turn in the quest immediately after saving 15. If the doctor is busy with another player, wait and try again.",
        Horde="Doctor Gregory Victor: inside the building on the left after entering Hammerfall, Arathi Highlands.",
        Alliance="Doctor Gustaf VanHowzen: inside the main keep in Theramore, Dustwallow Marsh; turn right, then left.",
        planning="Quest bandages are provided; no purchased turn-in supplies are required. Unlocks Artisan First Aid (up to 300)."},
    fishing={name="Nat Pagle, Angler Extreme",skill=225,level=35,
        objective="Accept the quest from Nat Pagle in Tidefury Cove, Dustwallow Marsh. Catch one of each quest fish, then return to him to unlock Artisan Fishing (up to 300).",
        items={{name="Savage Coast Blue Sailfin",id=16969,quantity=1,hint="Savage Coast / Southern Savage Coast, Stranglethorn Vale"},
            {name="Sar'theris Striker",id=16968,quantity=1,hint="Desolace coast; Shadowprey Village or the northern coast"},
            {name="Misty Reed Mahi Mahi",id=16970,quantity=1,hint="Misty Reed Strand, east coast of Swamp of Sorrows"},
            {name="Feralas Ahi",id=16967,quantity=1,hint="Verdantis River, Feralas, west of the road bridge"}},
        notes="Bring your fishing pole and lures. Bright Baubles help in Feralas.",
        planning="These are quest catches, not shopping or farming export goals."},
}

function ns.TrainingQuestFor(slug,skill,reference)
    if reference or (skill and skill.cap>150 and skill.cap<=225) then return ns.TrainingQuests[slug] end
end

function ns.TrainingQuestContact(slug)
    for _,entry in ipairs(ns.TrainersFor(slug)) do
        if entry.role:find("Artisan",1,true) then return entry end
    end
end

function ns.TrainingQuestCount(item)
    local count=ns.Safe(C_Item and C_Item.GetItemCount or GetItemCount,item.id,false,false,false,false)
    count=type(count)=="number" and math.max(0,count) or 0
    return count,math.max(0,item.quantity-count)
end
