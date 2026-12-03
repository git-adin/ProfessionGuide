-- SPDX-License-Identifier: GPL-3.0-or-later
local _, ns = ...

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
    if #result.contacts==0 and #(record.contacts or {})>0 then
        result.note=result.note.."\nNo listed contact for your faction; check the Auction House only if the recipe is tradable."
    end
    return result
end
