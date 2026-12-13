-- SPDX-License-Identifier: GPL-3.0-or-later
local _, ns = ...
-- Reviewed addon alternatives live separately from generated source-guide data.
-- Azure Silk Hood colours: installed ForeverDB snapshot, checked 2026-12-04.
-- Craft allowances below are planning estimates, not source-guide guarantees.
local hood
for _,step in ipairs(ns.Guides.tailoring.steps) do
    for _,recipe in ipairs(step.recipes or {}) do
        if recipe.spell==8760 then hood=recipe; break end
    end
end
if hood then
    local function band(from,to,crafts,note,allowances)
        local recipe={}
        for k,v in pairs(hood) do recipe[k]=v end
        recipe.crafts=crafts
        recipe.craftsBySkill=allowances
        return {from=from,to=to,recipes={recipe},note=note}
    end
    local group={id="silk-hoods",label="Silk hoods or bags",ranges={{125,140}},options={
        {id="default",label="Guide default: Small Silk Pack",blocks={},note="15 bags for 125-140 in the source guide. Compare materials and resale value.",level=1},
        {id="hoods",label="Azure Silk Hood through 140",level=1,
            note="Hoods turn yellow at 130, green at 135 and gray at 140. Planning allowance: 5 + 8 + 25 crafts across those bands (38 total from 125); actual use can vary. Compare totals: cheaper per craft may cost more per skill point. Hoods can be considered for disenchanting.",
            blocks={{from=125,to=140,steps={
                band(125,130,5),band(130,135,8,nil,{[130]=1,[131]=1,[132]=2,[133]=2,[134]=2}),
                band(135,140,25,"Hoods approach gray at 140. Extra crafts are budgeted; quantities are estimates and more may be needed. Stop at 140.",
                    {[135]=2,[136]=3,[137]=4,[138]=6,[139]=10})
            }}}}
    }}
    ns.Alternates.tailoring=ns.Alternates.tailoring or {}
    table.insert(ns.Alternates.tailoring,1,group)
end

-- December route review. Reagents and skill colors checked against ForeverDB
-- build 1.60.1.71346. See SOURCES.md for the hotfix and route references.
ns.RecipeIcons[18405]="Interface\\Icons\\inv_misc_bag_19"
ns.RecipeIcons[19800]="Interface\\Icons\\inv_ammo_bullet_03"

for _,group in ipairs(ns.Alternates.tailoring) do
    if group.id=="bags" then
        group.options[1].label="Guide default: Red Mageweave Bag"
        group.options[#group.options+1]={
            id="runecloth-bag",label="Runecloth Bag",level=1,
            note="The December hotfix removed both dyes. Compare the pattern and materials with Red Mageweave Bag, especially if you already have Runecloth.",
            blocks={{from=215,to=225,steps={{from=215,to=225,recipes={{
                name="Runecloth Bag",spell=18405,crafts=10,yield=1,
                materials={{name="Bolt of Runecloth",quantity=5},{name="Rugged Leather",quantity=2},
                    {name="Rune Thread",quantity=1}},
            }}}}}},
        }
        break
    end
end

ns.ItemIDs["Dense Blasting Powder"]=15992
ns.Alternates.engineering[#ns.Alternates.engineering+1]={
    id="thorium-finish",label="Thorium Tubes or Shells",ranges={{280,300}},options={
        {id="default",label="Guide default: Thorium Tube finish",level=1,note="",blocks={}},
        {id="shells",label="Thorium Widgets, then Thorium Shells",level=1,
            note="Learn the world-drop Thorium Shells schematic at 285. Compare its price with the Thorium Bars saved. Keep Dense Blasting Powder from the 250-260 step.",
            blocks={{from=280,to=300,steps={
                {from=280,to=285,recipes={{name="Thorium Widget",spell=19791,crafts=7,yield=1,
                    materials={{name="Thorium Bar",quantity=3},{name="Runecloth",quantity=1}}}}},
                {from=285,to=300,recipes={{name="Thorium Shells",spell=19800,crafts=15,yield=200,
                    materials={{name="Thorium Bar",quantity=2},{name="Dense Blasting Powder",quantity=1}}}}},
            }}},
        },
    },
}

for _,step in ipairs(ns.Guides.blacksmithing.steps) do
    local leggings=step.recipes[1]
    if leggings.spell==2668 and step.from<85 and step.to==95 then
        local lateLeggings={}
        for key,value in pairs(leggings) do lateLeggings[key]=value end
        lateLeggings.crafts=math.ceil(leggings.crafts*(step.to-85)/(step.to-step.from))
        local allowances={[80]=4,[81]=5,[82]=5,[83]=6,[84]=7}
        local crafts=0
        for skill=step.from,84 do crafts=crafts+allowances[skill] end
        ns.Alternates.blacksmithing[#ns.Alternates.blacksmithing+1]={
            id="coarse-stones",label="Coarse Grinding Stones or bronze",ranges={{step.from,95}},options={
                {id="default",label="Guide default: Rough Bronze Leggings",level=1,note="",blocks={}},
                {id="stones",label="Coarse Grinding Stones to 85",level=1,
                    note="Stones turn gray at 90. Switch to leggings at 85 to avoid the last slow skill-ups. Keep the stones for later recipes.",
                    blocks={{from=step.from,to=95,steps={
                        {from=step.from,to=85,recipes={{name="Coarse Grinding Stone",spell=3326,
                            crafts=crafts,craftsBySkill=allowances,yield=1,
                            materials={{name="Coarse Stone",quantity=2}}}}},
                        {from=85,to=95,recipes={lateLeggings}},
                    }}},
                },
            },
        }
        break
    end
end
