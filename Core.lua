-- SPDX-License-Identifier: GPL-3.0-or-later
local addon, ns = ...
function ns.LoadSettings()
    if ns.db then return end
    if type(ProfessionGuideDB)~="table" then ProfessionGuideDB={} end
    ns.db=ProfessionGuideDB
    local targets={}
    if type(ns.db.targets)=="table" then
        for slug,target in pairs(ns.db.targets) do
            if ns.Professions[slug] and ns.Integer(target,1,300) then targets[slug]=tonumber(target) end
        end
    end
    ns.db.targets=targets
    local choices={}
    local retiredChoices=0
    if type(ns.db.choices)=="table" then
        for slug,entries in pairs(ns.db.choices) do
            if ns.Professions[slug] and type(entries)=="table" then
                choices[slug]={}
                for groupID,optionID in pairs(entries) do
                    if ns.FindChoice(slug,groupID,optionID) then choices[slug][groupID]=optionID
                    else retiredChoices=retiredChoices+1 end
                end
            end
        end
    end
    for slug,entries in pairs(choices) do choices[slug]=ns.NormalizeChoices(slug,entries) end
    ns.db.choices=choices
    local exports={}
    if type(ns.db.exports)=="table" then
        for slug,entries in pairs(ns.db.exports) do
            if ns.Professions[slug] and type(entries)=="table" then
                exports[slug]={}
                for id,quantity in pairs(entries) do
                    if ns.Integer(id,1,2147483647) and ns.Integer(quantity,1,999999) then exports[slug][tonumber(id)]=tonumber(quantity) end
                end
            end
        end
    end
    ns.db.exports=exports
    ns.db.disenchantMacro=ns.db.disenchantMacro==true
    ns.db.disenchantMacros=nil -- legacy body ownership is no longer used
    if retiredChoices>0 then ns.status="Source guides updated. Retired recipe choices were reset; review your route and farming goals."
    elseif ns.db.sourceDate~=ns.SourceDate and next(targets) then ns.status="Source guides updated to "..ns.SourceDate..". Review the new route and any previously exported goals." end
    ns.db.sourceDate=ns.SourceDate
    if not ns.Professions[ns.db.selected] then ns.db.selected=nil end
    ns.db.hidden=ns.db.hidden~=false -- stay quiet until first /pg
    ns.db.minimapButton=ns.db.minimapButton~=false
    local angle=ns.db.minimapAngle
    ns.db.minimapAngle=type(angle)=="number" and angle==angle and math.abs(angle)<math.huge and angle%360 or 140
    local p=ns.db.position
    local points={TOPLEFT=true,TOP=true,TOPRIGHT=true,LEFT=true,CENTER=true,RIGHT=true,
        BOTTOMLEFT=true,BOTTOM=true,BOTTOMRIGHT=true}
    local function offset(v) return type(v)=="number" and v==v and math.abs(v)<100000 end
    if type(p)~="table" or not points[p.point] or not points[p.relativePoint] or not offset(p.x) or not offset(p.y) then ns.db.position=nil end
end
function ns.KnownProfessions()
    local list={}
    for _,slug in ipairs(ns.Order) do if ns.player.professions[slug] then list[#list+1]=slug end end
    return list
end
function ns.Refresh()
    ns.ClearMarketRoutes()
    ns.player=ns.ReadCharacter()
    if not ns.player.professions[ns.db.selected] then ns.db.selected=ns.KnownProfessions()[1] end
    ns.Render()
end
function ns.SetTarget(value)
    local slug=ns.db.selected
    if not slug or not ns.player.professions[slug] then return false,"Select a learned profession first." end
    local target=ns.Integer(value,1,300)
    if not target then return false,"Target must be a whole number from 1 to 300." end
    ns.db.targets[slug]=target
    if ns.IsGathering(slug) then return true,"Target saved. Gathering route updated." end
    return true,"Target saved. Review materials, then click Export if desired."
end
function ns.Toggle()
    ns.db.hidden=not ns.db.hidden
    ns.Refresh()
end
local function printMessage(message) print("|cff66d9b3ProfessionGuide:|r "..message) end
function ns.Command(message)
    local command,rest=(message or ""):match("^%s*(%S*)%s*(.-)%s*$")
    command=command:lower()
    if command=="hide" then ns.db.hidden=true
    elseif command=="minimap" then
        rest=rest:lower()
        if rest=="show" then ns.db.minimapButton=true
        elseif rest=="hide" then ns.db.minimapButton=false
        elseif rest=="reset" then ns.db.minimapAngle=140; ns.db.minimapButton=true
        elseif rest=="" then ns.db.minimapButton=not ns.db.minimapButton
        else printMessage("/pg minimap [show | hide | reset]"); return end
        ns.UpdateMinimapButton()
    elseif command=="target" then
        local _,info=ns.SetTarget(rest); printMessage(info)
    elseif command=="select" then
        local slug=rest:lower():gsub("%s+","-")
        if ns.player.professions[slug] then ns.db.selected=slug; ns.status=nil
        else printMessage("That profession is not detected. Use /pg and cycle the profession button.") end
    elseif command=="reset" then
        ns.db.position=nil; ns.db.hidden=false; ns.ApplyPosition()
    elseif command=="" or command=="show" then ns.db.hidden=false
    else printMessage("/pg show | hide | select <profession> | target <1-300> | reset | minimap [show | hide | reset]"); return end
    ns.Refresh(); ns.Render(true)
end
local events=CreateFrame("Frame")
ns.events=events
events:RegisterEvent("ADDON_LOADED"); events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent",function(self,event,name)
    if event=="ADDON_LOADED" then
        if name==addon then ns.LoadSettings()
        elseif ns.frame then ns.InitProfessionButton(); ns.InitPricing() end
    elseif event=="PLAYER_LOGIN" then
        ns.LoadSettings(); ns.player=ns.ReadCharacter(); ns.CreateUI()
        ns.InitMinimapButton()
        ns.InitProfessionButton()
        ns.InitPricing()
        SlashCmdList.PROFESSIONGUIDE=ns.Command
        SLASH_PROFESSIONGUIDE1,SLASH_PROFESSIONGUIDE2="/pg","/professionguide"
        for _,e in ipairs({"SKILL_LINES_CHANGED","CHAT_MSG_SKILL","PLAYER_LEVEL_UP","PLAYER_ENTERING_WORLD","BAG_UPDATE_DELAYED","TRADE_SKILL_CLOSE","GET_ITEM_INFO_RECEIVED","AUCTION_HOUSE_CLOSED"}) do self:RegisterEvent(e) end
        ns.Refresh()
    elseif ns.db and ns.frame then
        if event=="GET_ITEM_INFO_RECEIVED" and not (ns.itemRequested and ns.itemRequested[name]) then return end
        if ns.pending then return end
        ns.pending=true
        local function update() ns.pending=nil; ns.Refresh() end
        if C_Timer and C_Timer.After then C_Timer.After(0.1,update) else update() end
    end
end)
