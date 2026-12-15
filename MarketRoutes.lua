-- SPDX-License-Identifier: GPL-3.0-or-later
-- Recipe facts: ForeverDB.net, build 1.60.1.71139. See SOURCES.md.
local _, ns = ...
local bands = {
    alchemy = {
        {55,65,7183,12}, {65,90,7183,69}, {150,165,7837,27},
        {165,195,7845,54}, {235,250,11450,53}, {260,265,11467,7},
    },
    blacksmithing = {
        {75,80,3320,26}, {125,140,2672,21}, {210,215,9935,6},
        {235,240,10005,5}, {240,245,10005,6}, {290,300,16662,11},
    },
    enchanting = {{151,165,7863,18}, {201,220,13663,23}, {270,275,25127,13}},
    engineering = {{125,135,3945,10}, {195,200,3962,12}},
    leatherworking = {
        {70,80,3756,14}, {175,185,7156,10}, {235,265,1255049,34}, {265,300,1255025,47},
    },
    tailoring = {
        {125,130,8760,5}, {130,135,8760,8}, {135,140,3813,5},
        {215,225,18402,10}, {240,250,18420,11}, {280,300,18450,58},
    },
    ["first-aid"] = {{80,90,3276,34}, {90,115,1259342,31}, {115,150,1259342,103}},
    cooking = {{1,50,7752,55}, {150,175,7755,69}, {175,225,7828,95}, {285,300,18238,53}},
}

local itemNames = {}
for name,id in pairs(ns.ItemIDs) do itemNames[id]=name end
-- Use the same singular material key as the planner for duplicate source aliases.
itemNames[3859]="Steel Bar"
for id,name in pairs({
    [3577]="Gold Bar", [6261]="Orange Dye", [6362]="Raw Rockscale Cod",
    [11134]="Lesser Mystic Essence", [3355]="Wild Steelbloom", [3821]="Goldthorn",
}) do
    itemNames[id]=name
    ns.ItemIDs[name]=id
end

-- Additional recipes absent from both the guide and its existing alternatives.
local extras = {}
local function recipe(slug,spell,name,art,pattern,ingredients)
    local materials={}
    for i=1,#ingredients,2 do
        materials[#materials+1]={name=itemNames[ingredients[i]],quantity=ingredients[i+1]}
    end
    extras[spell]={name=name,spell=spell,materials=materials,yield=1}
    ns.RecipeIcons[spell]="Interface\\Icons\\"..art
    ns.RecipeSources[slug][spell]=ns.RecipeSources[slug][spell] or {
        name=name,kind=pattern and "Pattern" or "Trainer",itemID=pattern,contacts={},
        trainerUnverified=not pattern and 1 or nil,
        note=pattern and ("Learn the recipe from item #"..pattern..". Check availability and price before buying materials.")
            or "Client records identify a trainer recipe; specific teachers for this market alternative have not been verified. The general trainer directory is only a reference.",
    }
end
recipe("alchemy",11450,"Elixir of Defense","INV_Potion_64",nil,{3355,1,3821,1,3372,1})
recipe("alchemy",11467,"Elixir of Greater Agility","INV_Potion_94",nil,{8838,1,3821,1,8925,1})
recipe("blacksmithing",9935,"Steel Plate Helm","INV_Helmet_03",nil,{3859,14,7966,1})
recipe("enchanting",13663,"Enchant Chest - Greater Intellect","Spell_Holy_GreaterHeal",nil,{11134,1})
recipe("leatherworking",1255049,"Tooled Leather Belt","INV_Belt_03",252858,{8170,8,14341,1,6261,1})
recipe("leatherworking",1255025,"Tooled Leather Crown","INV_Helmet_15",252882,{8170,14,14341,1,6261,1})
recipe("tailoring",18420,"Brightcloth Cloak","INV_Misc_Cape_11",14484,{14048,4,3577,2,14341,1})
recipe("cooking",7828,"Rockscale Cod","INV_Misc_Fish_04",6369,{6362,1})

ns.MarketRoutes={}
for slug,ranges in pairs(bands) do
    local catalog={}
    local function index(steps)
        for _,step in ipairs(steps) do
            for _,r in ipairs(step.recipes) do catalog[r.spell]=catalog[r.spell] or r end
        end
    end
    index(ns.Guides[slug].steps)
    for _,group in ipairs(ns.Alternates[slug] or {}) do
        for _,option in ipairs(group.options) do
            for _,block in ipairs(option.blocks) do index(block.steps) end
        end
    end
    local steps={}
    local nextBand=1
    for _,base in ipairs(ns.Guides[slug].steps) do
        if not ranges[nextBand] or ranges[nextBand][1]~=base.from then
            steps[#steps+1]=base
        else
            repeat
                local band=ranges[nextBand]
                local src=extras[band[3]] or catalog[band[3]]
                local r={name=src.name,spell=src.spell,materials=src.materials,yield=src.yield,crafts=band[4]}
                if slug=="tailoring" and band[1]==130 then
                    r.craftsBySkill={[130]=1,[131]=1,[132]=2,[133]=2,[134]=2}
                end
                local source=ns.RecipeSources[slug][r.spell]
                local note=source.kind~="Trainer" and source.kind~="Starting recipe" and source.note or nil
                steps[#steps+1]={from=band[1],to=band[2],level=base.level,recipes={r},note=note}
                nextBand=nextBand+1
            until not ranges[nextBand] or ranges[nextBand][1]>=base.to
        end
    end
    local group={id="market-route",label="Leveling route",ranges={},options={
        {id="default",label="My guide and recipe choices",level=1,note="",blocks={}},
        {id="dec2026",label="Seven-day market route",level=1,
            note="Uses seven days of AuctionPriceLite history with the December 2026 route as fallback.",
            blocks={{from=1,to=300,steps=steps}}},
    }}
    ns.MarketRoutes[slug]=group
    table.insert(ns.Alternates[slug],group)
end

-- Compare only complete, interchangeable ranges. The saved December route
-- remains immutable so a missing quote can always restore the original band.
local cache={}
function ns.ClearMarketRoutes()
    cache={}
end

function ns.MarketStatus(slug)
    return cache[slug] and cache[slug].status or "December fallback"
end

local function requirements(slug,steps,player,first,last)
    local skill=player.professions[slug]
    local context={level=player.level,faction=player.faction,
        professions={[slug]={rank=first,cap=skill.cap}}}
    local plan=ns.Plan(slug,context,last,{},steps)
    if plan.minimum then return end
    local quantities={}
    for _,material in ipairs(plan.materials) do
        quantities[material.id]=(quantities[material.id] or 0)+material.quantity
    end
    for _,step in ipairs(plan.steps) do
        for _,r in ipairs(step.recipes) do
            local source=ns.RecipeSources[slug][r.spell]
            if source and source.itemID and not ns.Safe(IsPlayerSpell,r.spell) then
                quantities[source.itemID]=1
            end
        end
    end
    return quantities
end

local function quote(quantities,prices)
    if not quantities then return end
    local typical,buyout=0,0
    for id,count in pairs(quantities) do
        if prices[id]==nil then
            prices[id]=ns.Safe(AuctionPriceLite.GetTypicalAsk,id) or false
        end
        local median=prices[id]
        if type(median)~="number" or median<=0 then return end
        local cost,found=ns.Safe(AuctionPriceLite.GetItemCost,id,count)
        if type(cost)~="number" or cost<=0 or found~=count then return end
        typical=typical+median*count
        buyout=buyout+cost
    end
    return typical,buyout
end

local function compareRanges(slug,player,target,steps)
    local rank=player.professions[slug].rank
    local prices={}
    local compared,changed=0,0
    local function consider(first,last,alternative)
        if first>=target or last<=rank then return end
        local startIndex,endIndex
        for i,step in ipairs(steps) do
            if step.from==first then startIndex=i end
            if step.to==last then endIndex=i end
        end
        if not startIndex or not endIndex then return end
        local lo,hi=math.max(rank,first),math.min(target,last)
        local current,stock=quote(requirements(slug,steps,player,lo,hi),prices)
        if not current or current==0 then return end
        local proposed,buy=quote(requirements(slug,alternative,player,lo,hi),prices)
        if not proposed then return end
        compared=compared+1
        if proposed>current*0.9 or buy>stock then return end
        for i=endIndex,startIndex,-1 do table.remove(steps,i) end
        for i=#alternative,1,-1 do table.insert(steps,startIndex,alternative[i]) end
        changed=changed+1
    end
    local original={}
    for _,step in ipairs(steps) do original[step.from]=step end
    for _,step in ipairs(ns.Guides[slug].steps) do
        if original[step.from]~=step then consider(step.from,step.to,{step}) end
    end
    for _,group in ipairs(ns.Alternates[slug]) do
        if group.id~="market-route" then
            for _,option in ipairs(group.options) do
                if #option.blocks==1 and (not option.faction or option.faction==player.faction) then
                    local block=option.blocks[1]
                    consider(block.from,block.to,block.steps)
                end
            end
        end
    end
    if compared==0 then return "December fallback" end
    return "7-day market • "..changed.." changed"
end

function ns.ResolveMarketRoute(slug,player,target)
    local fallback=ns.MarketRoutes[slug].options[2].blocks[1].steps
    local skill=player and player.professions[slug]
    local api=AuctionPriceLite
    local scan,_,stock=ns.Safe(api and api.GetScanTime)
    if not skill or not scan or not stock or type(api.GetTypicalAsk)~="function"
        or type(api.GetItemCost)~="function" then
        cache[slug]=nil
        return fallback
    end
    local day=math.floor((ns.Safe(GetServerTime) or scan)/86400)
    local entry=cache[slug]
    if entry and entry.scan==scan and entry.rank==skill.rank and entry.target==target
        and entry.day==day and entry.faction==player.faction then return entry.steps end
    local steps={}
    for i,step in ipairs(fallback) do steps[i]=step end
    local status=compareRanges(slug,player,target,steps)
    cache[slug]={scan=scan,rank=skill.rank,target=target,day=day,faction=player.faction,steps=steps,status=status}
    return steps
end
