-- SPDX-License-Identifier: GPL-3.0-or-later
local _, ns = ...
local PREFIX="PG Disenchant"

-- Explicit Plan route or enable actions call the writer. Refreshes never change macros.
function ns.DisenchantCandidates()
    local candidates,ingredients,seen={},{},{}
    for _,slug in ipairs(ns.Order) do
        local target=ns.db.targets[slug]
        if target and ns.player.professions[slug] and slug~="enchanting" and not ns.IsGathering(slug) then
            local plan=ns.Plan(slug,ns.player,target)
            if plan then
                for _,step in ipairs(plan.steps) do
                    for _,recipe in ipairs(step.recipes or {}) do
                        local id=ns.RecipeEquipmentOutputs[recipe.spell]
                        if id and not seen[id] then
                            candidates[#candidates+1]={id=id,name=recipe.name}; seen[id]=true
                        end
                    end
                    for _,source in ipairs(ns.GetGuideSteps(slug)) do
                        if source.from<step.to and source.to>step.from then
                            for _,recipe in ipairs(source.recipes or {}) do
                                for _,material in ipairs(recipe.materials or {}) do ingredients[material.name]=true end
                            end
                        end
                    end
                end
            end
        end
    end
    local items,uncached,protected={},{},0
    for _,item in ipairs(candidates) do
        if ingredients[item.name] then protected=protected+1
        else
            local name,_,quality,_,_,_,_,_,equip,_,_,class=ns.Safe(C_Item and C_Item.GetItemInfo or GetItemInfo,item.id)
            if not name or quality==nil or class==nil then
                uncached[#uncached+1]=item.id
                ns.itemRequested=ns.itemRequested or {}; ns.itemRequested[item.id]=true
            elseif (quality==2 or quality==3) and (class==2 or class==4) and equip~="INVTYPE_BAG" then
                items[#items+1]=item.id
            end
        end
    end
    table.sort(items)
    return items,#uncached,protected,uncached
end

function ns.DisenchantMacroBodies(items)
    local spell=ns.Safe(C_Spell and C_Spell.GetSpellName,13262) or ns.Safe(GetSpellInfo,13262) or "Disenchant"
    local header="#showtooltip "..spell.."\n/stopmacro [combat]\n/cast "..spell
    local pages,body={},header
    for _,id in ipairs(items) do
        local line="\n/use item:"..id
        if #body+#line>255 then pages[#pages+1]=body; body=header end
        if #body+#line>255 then return nil end
        body=body..line
    end
    if #items>0 then pages[#pages+1]=body end
    return pages
end

local function limits()
    local constants=Constants and Constants.MacroConsts or {}
    return constants.MAX_ACCOUNT_MACROS or MAX_ACCOUNT_MACROS or 120,
        constants.MAX_CHARACTER_MACROS or MAX_CHARACTER_MACROS or 18
end

local function characterMacros()
    local accountMax,characterMax=limits()
    local byName={}
    for index=accountMax+1,accountMax+characterMax do
        local name=ns.Safe(GetMacroInfo,index)
        if name then
            byName[name]=byName[name] or {}; table.insert(byName[name],index)
        end
    end
    return byName
end

local function normalized(body)
    return type(body)=="string" and body:gsub("\r\n","\n"):gsub("\r","\n"):gsub("\n+$","") or ""
end

function ns.DisenchantPlanSignature()
    local parts={}
    for _,slug in ipairs(ns.Order) do
        local skill=ns.player.professions[slug]
        parts[#parts+1]=slug..":"..tostring(ns.db.targets[slug])..":"..tostring(skill and skill.rank)..":"..tostring(skill and skill.cap)
        local choices={}
        for key,value in pairs(ns.ActiveChoices(slug)) do choices[#choices+1]=key.."="..value end
        table.sort(choices); parts[#parts+1]=table.concat(choices,",")
    end
    return table.concat(parts,";")
end

-- Explicit Plan/enable actions may complete asynchronously when their item data
-- arrives. A changed target, alternate, skill or disabled option cancels that job.
function ns.UpdateDisenchantMacro(resume)
    local pending=ns.pendingDisenchant
    ns.pendingDisenchant=nil
    if not ns.db.disenchantMacro or not ns.player.professions.enchanting then return "" end
    if resume and (not pending or pending.signature~=ns.DisenchantPlanSignature()) then
        return "Disenchant plan changed. Click Plan route to update its macros."
    end
    if ns.Safe(InCombatLockdown)==true then return "Disenchant macro unchanged: leave combat and click Plan route again." end
    if type(CreateMacro)~="function" or type(EditMacro)~="function" or type(GetMacroInfo)~="function"
        or type(GetNumMacros)~="function" then return "Disenchant macros are unavailable in this client session." end
    local items,uncached,protected,missing=ns.DisenchantCandidates()
    if uncached>0 then
        local ids={}; for _,id in ipairs(missing or {}) do ids[id]=true end
        if next(ids) then ns.pendingDisenchant={signature=ns.DisenchantPlanSignature(),ids=ids} end
        for id in pairs(ids) do ns.Safe(C_Item and C_Item.RequestLoadItemDataByID,id) end
        return "Loading disenchant item data; this plan's macros will update when it arrives."
    end
    local pages=ns.DisenchantMacroBodies(items)
    if not pages then return "Disenchant macro unchanged: spell name exceeds the macro length limit." end
    local existing=characterMacros()
    local jobs,new={},0
    for i,body in ipairs(pages) do
        local name=PREFIX..i
        if not existing[name] then new=new+1 end
        jobs[#jobs+1]={name=name,body=body}
    end
    local retired={}
    for name in pairs(existing) do
        local page=tonumber(name:match("^PG Disenchant(%d+)$"))
        if page and page>#pages then retired[#retired+1]=name end
    end
    table.sort(retired)
    for _,name in ipairs(retired) do jobs[#jobs+1]={name=name,body="#showtooltip\n/stopmacro"} end
    local _,count=ns.Safe(GetNumMacros)
    local _,characterMax=limits()
    if type(count)~="number" or count+new>characterMax then
        return "Disenchant macro unchanged: not enough character macro slots (need "..new.." free)."
    end
    local icon=ns.SpellIcon(13262) or "INV_Enchant_Disenchant"
    for _,job in ipairs(jobs) do
        -- Creating a page can re-sort macro indices. Resolve names again before
        -- every write, using character slots only (never the global name lookup).
        local matches=characterMacros()[job.name]
        if matches then
            for _,index in ipairs(matches) do
                if not pcall(EditMacro,index,job.name,icon,job.body) then
                    return "Disenchant macro update failed. Click Plan route to retry."
                end
            end
        elseif not pcall(CreateMacro,job.name,icon,job.body,true) then
            return "Disenchant macro creation failed. Click Plan route to retry."
        end
        matches=characterMacros()[job.name]
        if not matches then return "Disenchant macro was not created. Click Plan route to retry." end
        for _,index in ipairs(matches) do
            local name,_,body=ns.Safe(GetMacroInfo,index)
            if name~=job.name or normalized(body)~=normalized(job.body) then
                return "Disenchant macro update failed verification. Click Plan route to retry."
            end
        end
    end
    if #pages==0 then return "No eligible planned green/blue equipment."..(#jobs>0 and " Old character pages disabled." or "") end
    return "Updated "..PREFIX.."1"..(#pages>1 and (" through "..#pages) or "")..
        ": "..#items.." item types. "..(protected>0 and (protected.." ingredient types excluded. ") or "").."Review in /macro."
end

local events=CreateFrame("Frame")
events:RegisterEvent("GET_ITEM_INFO_RECEIVED")
events:SetScript("OnEvent",function(_,_,id,success)
    local pending=ns.pendingDisenchant
    if not pending or not pending.ids[id] then return end
    if success==false then
        ns.pendingDisenchant=nil; ns.status="Disenchant item data failed to load. Click Plan route to retry."
    else
        pending.ids[id]=nil
        if next(pending.ids) then return end
        ns.status=ns.UpdateDisenchantMacro(true)
    end
    if ns.statusText then ns.statusText:SetText(ns.status or "") end
end)
