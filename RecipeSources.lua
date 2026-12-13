-- SPDX-License-Identifier: GPL-3.0-or-later
local _, ns = ...

-- Acquisition for the hand-reviewed December route options.
ns.RecipeSources.tailoring[18405]={
    name="Runecloth Bag",kind="Vendor / Drop",itemID=14468,
    note="Qia sells the pattern in Everlook. It also drops from Ice Thistle Yetis and can be bought on the Auction House. Requires Tailoring 215.",
    contacts=ns.RecipeSources.tailoring[18417].contacts,
}
ns.RecipeSources.engineering[19800]={
    name="Thorium Shells",kind="World drop",itemID=16051,
    note="Buy the world-drop schematic on the Auction House or loot it yourself. Requires Engineering 285.",
    contacts={},
}

local imperialPlateBars={[16647]=20,[16649]=20,[16657]=40,[16730]=60}

function ns.ImperialPlateRecipeBars(spell)
    return imperialPlateBars[spell]
end

function ns.RecipeRequirementGroups(slug,steps,player)
    local sources=ns.RecipeSources[slug] or {}
    local groups,byMessage={},{}
    local function add(message,recipe)
        local group=byMessage[message]
        if not group then
            group={message=message,recipes={},seen={}}
            byMessage[message]=group
            groups[#groups+1]=group
        end
        if not group.seen[recipe.name] then
            group.recipes[#group.recipes+1]=recipe
            group.seen[recipe.name]=true
        end
    end
    for _,step in ipairs(steps) do
        for _,recipe in ipairs(step.recipes or {}) do
            local source=sources[recipe.spell]
            if imperialPlateBars[recipe.spell] and ns.Safe(IsPlayerSpell,recipe.spell)~=true then
                local quest="Recipe quest (A Blue Light Bargain prerequisite, character level 50"
                if player.level<50 then quest=quest.." required" end
                add(quest..")",recipe)
            elseif source and source.trainerRecommended and source.trainerTier=="Artisan" then
                add("Guide-recommended recipe teachers (Artisan trainers)",recipe)
            end
            if step.note then add(step.note,recipe) end
        end
    end
    return groups
end

-- Pure lookup: choosing or reading a source never changes the route or farming goals.
function ns.RecipeSource(slug,recipe)
    local record=ns.RecipeSources[slug] and ns.RecipeSources[slug][recipe.spell]
    local result={kind="Unknown",name=recipe.name,note="Acquisition not yet verified.",contacts={}}
    if not record then return result end
    for key,value in pairs(record) do if key~="contacts" then result[key]=value end end
    local faction=ns.player and ns.player.faction
    for _,person in ipairs(record.contacts or {}) do
        if not person.faction or person.faction==faction then result.contacts[#result.contacts+1]=person end
    end
    if record.hordeNote then
        if faction=="Horde" then result.note=result.note.."\n"..record.hordeNote
        else result.kind="Vendor" end
    end
    if record.factionNotes and record.factionNotes[faction] then
        result.note=result.note.."\n"..record.factionNotes[faction]
    end
    if #result.contacts==0 and #(record.contacts or {})>0 then
        result.note=result.note..(record.kind=="Trainer" and "\nNo listed trainer for your detected faction." or
            "\nNo listed contact for your faction; check the Auction House only if the recipe is tradable.")
    end
    return result
end

function ns.RecipeTrainerNeedsPriority(slug,skill,recipe)
    local source=ns.RecipeSource(slug,recipe)
    if source.trainerUnverified then return true end
    if not source.trainerTier then return false end
    -- The early directory is sufficient only when it actually includes a
    -- recommended teacher for this selected recipe, rather than just its rank.
    for _,early in ipairs(ns.EarlyTrainersFor(slug,skill)) do
        for _,teacher in ipairs(source.contacts) do
            if early.name==teacher.name then return false end
        end
    end
    return true
end
