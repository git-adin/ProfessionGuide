-- SPDX-License-Identifier: GPL-3.0-or-later
local _, ns = ...
local GOLD, MUTED, GREEN = "|cffdbbc75", "|cffb5b1a8", "|cff94c49e"
local BOOK = "Interface\\Icons\\INV_Misc_Book_09"
local BAG = "Interface\\Icons\\INV_Misc_Bag_10"
local function actionIcon(name,label) return ns.IconTag("Interface\\Icons\\"..name)..label end
local function text(parent, font, width, align)
    local label=parent:CreateFontString(nil,"OVERLAY",font or "GameFontHighlight")
    label:SetWidth(width); label:SetJustifyH(align or "LEFT"); label:SetJustifyV("TOP")
    return label
end
local function place(label,value,x,y)
    label:ClearAllPoints(); label:SetPoint("TOPLEFT",x,-y); label:SetText(value)
    return y+label:GetStringHeight()
end
local function button(parent,label,w,x,y,callback)
    local b=CreateFrame("Button",nil,parent,"BackdropTemplate")
    b:SetSize(w,26); b:SetPoint("TOPLEFT",x,-y)
    b:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=8,
        insets={left=2,right=2,top=2,bottom=2}})
    b:SetBackdropColor(0.18,0.17,0.13,1); b:SetBackdropBorderColor(0.48,0.40,0.25,1)
    local caption=text(b,"GameFontHighlight",w-14,"CENTER")
    caption:SetPoint("CENTER"); caption:SetTextColor(0.86,0.74,0.46)
    b:SetFontString(caption); b:SetText(label); b:SetScript("OnClick",callback)
    b.caption=caption
    b:SetScript("OnEnter",function(self) if self:IsEnabled() then self:SetBackdropColor(0.28,0.25,0.17,1) end end)
    b:SetScript("OnLeave",function(self) self:SetBackdropColor(0.18,0.17,0.13,1) end)
    b:SetScript("OnDisable",function() caption:SetTextColor(0.48,0.47,0.43) end)
    b:SetScript("OnEnable",function() caption:SetTextColor(0.86,0.74,0.46) end)
    return b
end
local function line(parent,x,y,w)
    local t=parent:CreateTexture(nil,"BORDER")
    t:SetColorTexture(0.35,0.33,0.28,0.6); t:SetSize(w,1); t:SetPoint("TOPLEFT",x,-y)
end
local function scroll(parent,x,y,w,h)
    local f=CreateFrame("ScrollFrame",nil,parent,"UIPanelScrollFrameTemplate")
    f:SetPoint("TOPLEFT",x,-y); f:SetSize(w,h)
    local child=CreateFrame("Frame",nil,f); child:SetSize(w,h); f:SetScrollChild(child)
    return f,child
end
local function panel(parent,x,y,w,h)
    local f=CreateFrame("Frame",nil,parent,"BackdropTemplate")
    f:SetSize(w,h); f:SetPoint("TOPLEFT",x,-y)
    f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8"})
    f:SetBackdropColor(0.10,0.12,0.15,1)
    return f
end

function ns.CreateUI()
    if ns.frame then return end
    local f=CreateFrame("Frame","ProfessionGuideFrame",UIParent,"BackdropTemplate")
    ns.frame=f; f:SetSize(860,680); f:SetPoint("CENTER"); f:SetClampedToScreen(true)
    -- Keep the window's children together when overlapping other addon windows.
    f:SetFrameStrata("MEDIUM"); f:SetToplevel(true)
    f:SetMovable(true); f:EnableMouse(true); f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",function(self) self:StartMoving() end)
    f:SetScript("OnDragStop",function(self)
        self:StopMovingOrSizing()
        local point,_,relativePoint,x,y=self:GetPoint()
        ns.db.position={point=point,relativePoint=relativePoint,x=x,y=y}
    end)
    f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",
        edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=12,
        insets={left=3,right=3,top=3,bottom=3}})
    f:SetBackdropColor(0.065,0.078,0.095,1)
    f:SetBackdropBorderColor(0.40,0.36,0.27,1)
    local emblem=f:CreateTexture(nil,"ARTWORK"); emblem:SetSize(24,24); emblem:SetPoint("TOPLEFT",20,-15)
    emblem:SetTexture(BOOK)
    place(text(f,"GameFontNormalLarge",350),GOLD.."ProfessionGuide|r",52,18)
    ns.characterText=text(f,"GameFontHighlightSmall",260,"RIGHT")
    ns.characterText:SetPoint("TOPRIGHT",-100,-23)
    button(f,"Close",64,778,14,function() ns.db.hidden=true; f:Hide() end)
    line(f,18,53,824)
    ns.profButton=button(f,"Profession",274,20,68,function()
        local list=ns.KnownProfessions()
        for i,slug in ipairs(list) do
            if slug==ns.db.selected then ns.db.selected=list[i%#list+1]; ns.status=nil; ns.Render(true); return end
        end
        ns.db.selected=list[1]; ns.Render(true)
    end)
    place(text(f,"GameFontNormal",80),"Target skill",326,75)
    local input=CreateFrame("EditBox",nil,f,"InputBoxTemplate")
    ns.targetInput=input; input:SetSize(55,26); input:SetPoint("TOPLEFT",412,-68)
    input:SetAutoFocus(false); input:SetNumeric(true); input:SetMaxLetters(3)
    input:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
    local function apply()
        local ok,message=ns.SetTarget(input:GetText())
        ns.status=message; input:ClearFocus(); ns.Render(true)
        if ok then
            local favorites=ns.FavoritePlanRecipes(ns.plan)
            if favorites~="" then ns.status=message.." "..favorites; ns.statusText:SetText(ns.status) end
            local disenchant=ns.UpdateDisenchantMacro()
            if disenchant~="" then ns.status=disenchant; ns.statusText:SetText(ns.status) end
        end
    end
    input:SetScript("OnEnterPressed",apply)
    ns.applyButton=button(f,actionIcon("INV_Misc_Map_01","Plan route"),118,486,68,apply)
    ns.clearButton=button(f,actionIcon("INV_Misc_Note_01","Clear target"),112,614,68,function()
        if ns.db.selected then ns.db.targets[ns.db.selected]=nil end
        ns.status="Target cleared. Existing farming goals are unchanged."; ns.Render(true)
    end)
    button(f,actionIcon("INV_Misc_PocketWatch_01","Refresh"),104,738,68,function() ns.Refresh() end)
    local left=panel(f,16,112,216,496)
    place(text(left,"GameFontNormalSmall",180),MUTED.."LEVELING ROUTE|r",12,12)
    ns.routeScroll,ns.routeChild=scroll(left,10,39,174,440)
    ns.routeButtons={}; ns.materialRows={}; ns.costCards={}
    ns.scroll,ns.bodyFrame=scroll(f,254,120,570,480)
    ns.stepHeading=text(ns.bodyFrame,"GameFontNormal",546)
    ns.recipeText=text(ns.bodyFrame,"GameFontNormalLarge",484)
    ns.recipeIcon=ns.bodyFrame:CreateTexture(nil,"ARTWORK"); ns.recipeIcon:SetSize(42,42)
    ns.detailText=text(ns.bodyFrame,"GameFontHighlight",546)
    ns.warningText=text(ns.bodyFrame,"GameFontHighlightSmall",546)
    ns.shoppingTitle=text(ns.bodyFrame,"GameFontNormalLarge",546)
    ns.materialMessage=text(ns.bodyFrame,"GameFontHighlightSmall",546)
    ns.preparedText=text(ns.bodyFrame,"GameFontHighlightSmall",546)
    ns.tableHead={}
    for i,col in ipairs({{0,290,"Material"},{302,66,"In bags"},{382,66,"Required"},{464,66,"To get"}}) do
        ns.tableHead[i]={label=text(ns.bodyFrame,"GameFontHighlightSmall",col[2],i==1 and "LEFT" or "RIGHT"),x=col[1],title=col[3]}
    end
    ns.notesText=text(ns.bodyFrame,"GameFontHighlight",546)
    ns.marketButton=button(ns.bodyFrame,"",546,0,0,function()
        local slug=ns.db.selected
        local active=ns.SelectedOption(slug,ns.MarketRoutes[slug]).id~="default"
        ns.SetChoice(slug,"market-route",active and "default" or "dec2026")
        ns.Render()
    end)
    ns.optionButton=button(ns.bodyFrame,"Recipe option",546,0,0,function() ns.OpenAlternateMenu() end)
    ns.compareButton=button(ns.bodyFrame,"Compare alternatives",176,0,0,function()
        ns.showComparison=not ns.showComparison; ns.Render()
    end)
    ns.compareText=text(ns.bodyFrame,"GameFontHighlightSmall",546)
    ns.choiceDeltaText=text(ns.bodyFrame,"GameFontHighlightSmall",546)
    ns.exportReviewText=text(ns.bodyFrame,"GameFontHighlightSmall",546)
    ns.alternateMenu=CreateFrame("Frame",nil,f,"BackdropTemplate")
    ns.alternateMenu:SetWidth(546); ns.alternateMenu:SetClampedToScreen(true)
    ns.alternateMenu:SetFrameLevel(f:GetFrameLevel()+20)
    ns.alternateMenu:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=12})
    ns.alternateMenu:SetBackdropColor(0.10,0.12,0.15,1)
    ns.alternateMenu:SetBackdropBorderColor(0.48,0.40,0.25,1)
    ns.alternateMenu.buttons={}; ns.alternateMenu:Hide()
    ns.scroll:HookScript("OnVerticalScroll",function() ns.alternateMenu:Hide() end)
    line(f,18,618,824)
    ns.notesButton=button(f,"Training & notes",162,20,631,function()
        ns.showNotes=not ns.showNotes; ns.openSpecialization=nil; ns.Render(); ns.scroll:SetVerticalScroll(0)
    end)
    ns.sourceCredit=text(f,"GameFontHighlightSmall",265)
    place(ns.sourceCredit,MUTED.."WoW-Professions.com  /  Forever|r",206,640)
    ns.disenchantToggle=button(f,"Disenchant macro: Off",245,300,631,function()
        ns.db.disenchantMacro=not ns.db.disenchantMacro
        ns.status=ns.db.disenchantMacro and "Disenchant macro updates enabled. Click Plan route to create or update character macros. Review targets in /macro before using."
            or "Disenchant macro updates disabled. Existing macros remain available."
        if ns.db.disenchantMacro and next(ns.db.targets) then
            local message=ns.UpdateDisenchantMacro(); if message~="" then ns.status=message end
        elseif not ns.db.disenchantMacro then ns.pendingDisenchant=nil end
        ns.Render()
    end)
    ns.disenchantToggle:SetScript("OnEnter",function(self)
        if GameTooltip then
            GameTooltip:SetOwner(self,"ANCHOR_TOP"); if GameTooltip.ClearLines then GameTooltip:ClearLines() end
            GameTooltip:AddLine("Planned disenchant macros")
            GameTooltip:AddLine("Plan route updates green/blue equipment from saved crafting plans. Items needed as ingredients are excluded.",1,1,1,true)
            GameTooltip:AddLine("Targets any bag copy of listed item IDs. Review /macro; each disenchant requires your button press.",1,1,1,true)
            GameTooltip:Show()
        end
    end)
    ns.disenchantToggle:SetScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
    ns.exportButton=button(f,actionIcon("INV_Misc_Bag_10","Export to ItemFarmingTool"),254,588,631,function()
        ns.Refresh()
        local _,message=ns.Export(ns.plan); ns.status=message; ns.Render()
    end)
    ns.statusText=text(f,"GameFontHighlightSmall",820)
    ns.statusText:SetPoint("TOPLEFT",20,-664)
    if UISpecialFrames then UISpecialFrames[#UISpecialFrames+1]="ProfessionGuideFrame" end
    f:SetScript("OnHide",function() if ns.db then ns.db.hidden=true end; ns.alternateMenu:Hide() end)
    ns.ApplyPosition()
end

function ns.OpenAlternateMenu()
    local menu=ns.alternateMenu
    if menu:IsShown() then menu:Hide(); return end
    local slug=ns.db.selected
    local group=ns.GroupForStep(slug,ns.selectedStep)
    if not group then return end
    local active=ns.SelectedOption(slug,group)
    menu:ClearAllPoints(); menu:SetPoint("TOPLEFT",ns.optionButton,"BOTTOMLEFT",0,-2)
    local y=8
    for i,option in ipairs(group.options) do
        local b=menu.buttons[i]
        if not b then
            b=button(menu,"",526,10,y,function(self)
                local ok,message=ns.SetChoice(ns.db.selected,self.groupID,self.optionID)
                if not ok then ns.status=message end
                ns.Render()
            end)
            menu.buttons[i]=b
        end
        b.groupID,b.optionID=group.id,option.id
        local label=(active.id==option.id and "> " or "")..option.label
        if option.faction then label=label.." ("..option.faction.." only)" end
        b:SetText(label)
        b:SetEnabled(not option.faction or ns.player.faction==option.faction)
        local height=math.max(30,b.caption:GetStringHeight()+10)
        b:ClearAllPoints(); b:SetPoint("TOPLEFT",10,-y); b:SetHeight(height); b:Show()
        y=y+height+4
    end
    for i=#group.options+1,#menu.buttons do menu.buttons[i]:Hide() end
    menu:SetHeight(y+4); menu:Show()
end

function ns.RenderChoices(slug,step,y)
    local market=ns.MarketRoutes[slug]
    if market then
        local active=ns.SelectedOption(slug,market).id~="default"
        local label="Use market route (7-day median)"
        if active then
            ns.GetGuideSteps(slug)
            label=ns.MarketStatus(slug).." • Restore my guide"
        end
        ns.marketButton:SetText(label)
        ns.marketButton:ClearAllPoints(); ns.marketButton:SetPoint("TOPLEFT",0,-y); ns.marketButton:Show()
        y=y+36
        if active then return y end
    end
    local group=ns.GroupForStep(slug,step)
    if not group then return y end
    local option=ns.SelectedOption(slug,group)
    ns.optionButton:SetText("Recipe option: "..option.label.."  v")
    local height=math.max(28,ns.optionButton.caption:GetStringHeight()+10)
    ns.optionButton:ClearAllPoints(); ns.optionButton:SetPoint("TOPLEFT",0,-y); ns.optionButton:SetHeight(height); ns.optionButton:Show()
    y=y+height+6
    ns.compareButton:ClearAllPoints(); ns.compareButton:SetPoint("TOPLEFT",0,-y)
    ns.compareButton:SetText(ns.showComparison and "Hide comparisons" or "Compare alternatives"); ns.compareButton:Show()
    y=y+36
    if ns.showComparison then
        local lines={}
        for _,candidate in ipairs(group.options) do
            lines[#lines+1]=GOLD..candidate.label.."|r"
            if candidate.note~="" then lines[#lines+1]=candidate.note end
            if candidate.level>1 then lines[#lines+1]="Character level "..candidate.level.." required." end
            if candidate.faction then lines[#lines+1]=candidate.faction.." only." end
            lines[#lines+1]=ns.CompareChoice(slug,group,candidate)
            lines[#lines+1]=""
        end
        ns.compareText:Show(); y=place(ns.compareText,table.concat(lines,"\n"),0,y)+12
    elseif option.note~="" and not ns.plan then
        ns.compareText:Show(); y=place(ns.compareText,MUTED..option.note.."|r",0,y)+12
    end
    return y
end

function ns.ApplyPosition()
    local p=ns.db.position
    ns.frame:ClearAllPoints()
    if p then ns.frame:SetPoint(p.point,UIParent,p.relativePoint,p.x,p.y)
    else ns.frame:SetPoint("CENTER") end
end

-- Keep the chosen skill band through bag updates; advance after its completion.
function ns.BuildRoute(slug,skill)
    local rows={}
    if ns.plan then
        for _,step in ipairs(ns.plan.steps) do rows[#rows+1]=step end
    elseif skill then
        for _,step in ipairs(ns.GetGuideSteps(slug)) do
            if step.to>skill.rank then rows[#rows+1]=step end
        end
    end
    local selected=1
    for i,step in ipairs(rows) do
        if ns.routeSelection and ns.routeSelection.slug==slug and ns.routeSelection.to==step.to then selected=i; break end
    end
    ns.route=rows; ns.selectedStep=rows[selected]
    ns.routeSelection=ns.selectedStep and {slug=slug,to=ns.selectedStep.to} or nil
    local y=0
    for i,step in ipairs(rows) do
        local b=ns.routeButtons[i]
        if not b then
            b=CreateFrame("Button",nil,ns.routeChild,"BackdropTemplate")
            b:SetWidth(174); b:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8"})
            b.icon=b:CreateTexture(nil,"ARTWORK"); b.icon:SetSize(20,20); b.icon:SetPoint("TOPLEFT",8,-10)
            b.label=text(b,"GameFontHighlight",132); b.label:SetPoint("TOPLEFT",34,-9)
            b:SetScript("OnClick",function(self)
                ns.routeSelection={slug=ns.db.selected,to=self.step.to}
                ns.showNotes=false; ns.Render(); ns.scroll:SetVerticalScroll(0)
            end)
            ns.routeButtons[i]=b
        end
        b.step=step
        b.icon:SetTexture(ns.StepIcon(slug,step))
        local names={}
        for _,r in ipairs(step.recipes or {}) do names[#names+1]=r.name end
        local gathering=ns.IsGathering(slug) and ns.GatheringInfo(slug,step,ns.player)
        local name=#names>0 and table.concat(names," / ") or (gathering and gathering.name or "Gathering route")
        local range=math.max(skill.rank,step.from).."-"..step.to..(i==1 and "  |  Current" or "")
        b.label:SetText((i==selected and GOLD or MUTED)..range.."|r\n"..name)
        local height=math.max(52,b.label:GetStringHeight()+18)
        b:ClearAllPoints(); b:SetPoint("TOPLEFT",0,-y); b:SetHeight(height)
        b:SetBackdropColor(i==selected and 0.22 or 0.10,i==selected and 0.20 or 0.12,i==selected and 0.14 or 0.15,1)
        b:Show(); y=y+height+5
    end
    for i=#rows+1,#ns.routeButtons do ns.routeButtons[i]:Hide() end
    ns.routeChild:SetHeight(math.max(440,y))
end

local function sourceStep(slug,step)
    for _,s in ipairs(ns.GetGuideSteps(slug)) do
        if s.from<=step.from and s.to>=step.to then return s end
    end
end

function ns.RenderCostCard(recipe,crafts,index,y,multiple)
    local card=ns.costCards[index]
    if not card then
        card=panel(ns.bodyFrame,0,0,546,80)
        card.title=text(card,"GameFontNormal",292); card.title:SetPoint("TOPLEFT",12,-10)
        card.each=text(card,"GameFontHighlightSmall",108,"RIGHT"); card.each:SetPoint("TOPLEFT",308,-10); card.each:SetText("Each craft")
        card.total=text(card,"GameFontHighlightSmall",106,"RIGHT"); card.total:SetPoint("TOPLEFT",426,-10); card.total:SetText("This step")
        card.rows={}
        for i=1,2 do
            local row={label=text(card,"GameFontHighlightSmall",280),each=text(card,"GameFontHighlight",108,"RIGHT"),total=text(card,"GameFontHighlight",106,"RIGHT")}
            card.rows[i]=row
        end
        card.footer=text(card,"GameFontHighlightSmall",520)
        card:EnableMouse(true)
        card:SetScript("OnEnter",function(self)
            if not GameTooltip then return end
            GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
            GameTooltip:ClearLines()
            GameTooltip:AddLine("Pricing details",1,0.82,0)
            for _,row in ipairs(self.helpRows) do
                GameTooltip:AddDoubleLine(row[1],row[2],0.7,0.7,0.7,1,1,1)
            end
            if #self.missingPrices>0 then
                GameTooltip:AddLine(" ")
                GameTooltip:AddLine("Unavailable materials",1,0.75,0.4)
                for _,name in ipairs(self.missingPrices) do GameTooltip:AddLine("• "..name,1,1,1,true) end
            end
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(self.helpNote,0.7,0.7,0.7,true)
            GameTooltip:Show()
        end)
        card:SetScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
        ns.costCards[index]=card
    end
    local cost=ns.CraftCost(recipe,crafts)
    card.title:SetText(multiple and recipe.name or "Estimated material cost")
    local rowY=math.max(34,card.title:GetStringHeight()+18)
    card.each:SetShown(cost~=nil); card.total:SetShown(cost~=nil)
    for _,row in ipairs(card.rows) do row.label:Hide(); row.each:Hide(); row.total:Hide() end
    if cost then
        local quotes={}
        if cost.lowLabel then quotes[#quotes+1]={cost.lowLabel,cost.low,cost.missingLow,cost.stepLow,cost.missingStep} end
        if cost.averageLabel then quotes[#quotes+1]={cost.averageLabel,cost.average,cost.missingAverage} end
        for i,quote in ipairs(quotes) do
            local row=card.rows[i]
            local complete=#quote[3]==0
            place(row.label,MUTED..quote[1].."|r",12,rowY)
            local total=cost.stockVerified and quote[4] or (crafts and quote[2]*crafts)
            local stepComplete=cost.stockVerified and #quote[5]==0 or (not cost.stockVerified and complete)
            place(row.each,complete and ns.FormatCost(quote[2]) or (cost.stockVerified and "|cffffbf69Stock short|r" or "|cffffbf69Missing prices|r"),308,rowY)
            place(row.total,crafts and stepComplete and (GOLD..ns.FormatCost(total).."|r")
                or (crafts and cost.stockVerified and "|cffffbf69Stock short|r" or MUTED.."—|r"),426,rowY)
            row.label:Show(); row.each:Show(); row.total:Show()
            rowY=rowY+22
        end
        local stamp=type(cost.scannedAt)=="number" and cost.scannedAt>0 and cost.scannedAt<math.huge
            and ns.Safe(date,"%m/%d %H:%M",cost.scannedAt)
        local footer=cost.source..(stamp and ("  •  "..stamp) or "")
            ..(crafts and ("  •  ~"..crafts.." crafts") or "  •  Choose a target for step totals")
        local stock=cost.source=="AuctionPriceLite" and (cost.stockVerified and "  |  Scanned stock" or "  |  Stock unverified") or ""
        card.footer:SetText(MUTED..footer..stock.."  •  Details on hover|r")
    else
        rowY=30
        card.footer:SetText(MUTED.."No pricing data provider • Guide and planning remain available|r")
    end
    card.helpRows={{"Source",cost and cost.source or "Not available"},
        {"Scope",crafts and "Selected step" or "Per craft; no target"},
        {"Owned materials","Included in value"}}
    if (recipe.yield or 1)>1 then card.helpRows[#card.helpRows+1]={"Output",recipe.yield.." items per craft"} end
    card.missingPrices={}
    local seen={}
    if cost then
        for _,missing in ipairs({cost.lowLabel and cost.missingLow or {},cost.averageLabel and cost.missingAverage or {},cost.missingStep or {}}) do
            for _,name in ipairs(missing) do
                if not seen[name] then
                    local shortage=cost.shortages and cost.shortages[name]
                    card.missingPrices[#card.missingPrices+1]=name..(shortage and (" ("..shortage.found.."/"..shortage.needed.." scanned)") or "")
                    seen[name]=true
                end
            end
        end
    end
    card.helpNote=cost and "Saved prices; may have changed." or "Enable a supported pricing addon for estimates."
    if cost and cost.source=="AuctionPriceLite" then
        card.helpNote=cost.stockVerified and "Cheapest scanned listings for the required quantity. Stock may have changed."
            or "Stock unverified. Run a new full scan in AuctionPriceLite."
    end
    card.footer:ClearAllPoints(); card.footer:SetPoint("TOPLEFT",12,-rowY)
    local height=rowY+card.footer:GetStringHeight()+10
    card:ClearAllPoints(); card:SetPoint("TOPLEFT",0,-y); card:SetHeight(height); card:Show()
    return y+height+14
end

function ns.RenderGathering(slug,skill,y)
    local info=ns.GatheringInfo(slug,ns.selectedStep,ns.player)
    if not info then return y end
    ns.gatheringCards=ns.gatheringCards or {}
    local function card(index,title)
        local c=ns.gatheringCards[index]
        if not c then
            c=panel(ns.bodyFrame,0,0,546,70)
            c.title=text(c,"GameFontNormal",522); c.title:SetPoint("TOPLEFT",12,-10)
            c.body=text(c,"GameFontHighlight",522); c.rows={}
            ns.gatheringCards[index]=c
        end
        c.title:SetText(title); c:ClearAllPoints(); c:SetPoint("TOPLEFT",0,-y)
        c.body:Hide(); c:Show()
        return c
    end
    local function finish(c,height) c:SetHeight(height); y=y+height+12 end
    ns.recipeIcon:ClearAllPoints(); ns.recipeIcon:SetPoint("TOPLEFT",0,-y)
    ns.recipeIcon:SetTexture(info.item and ns.ItemIcon(info.item) or ns.ProfessionIcon(slug)); ns.recipeIcon:Show()
    y=math.max(y+46,place(ns.recipeText,info.name,56,y))+10
    y=place(ns.detailText,MUTED..info.preparation.."|r",0,y)+16
    local c=card(1,"Where to gather")
    local rowY=34
    for _,row in ipairs(c.rows) do row.label:Hide(); row.mapButton:Hide() end
    for i,zone in ipairs(info.zones) do
        local row=c.rows[i]
        if not row then
            row={label=text(c,"GameFontHighlight",390)}
            row.mapButton=button(c,actionIcon("INV_Misc_Map_01","Open map"),112,422,0,function(self)
                local _,message=ns.OpenGatheringMap(self.mapID)
                ns.status=message; ns.statusText:SetText(message)
            end)
            c.rows[i]=row
        end
        place(row.label,zone.name,12,rowY+4); row.label:Show()
        row.mapButton:ClearAllPoints(); row.mapButton:SetPoint("TOPLEFT",422,-rowY)
        row.mapButton.mapID=zone.map; row.mapButton:SetShown(zone.map~=nil)
        rowY=rowY+math.max(26,row.label:GetStringHeight()+8)+8
    end
    if #info.zones==0 then
        c.body:Show(); rowY=place(c.body,"Detect your faction to show the appropriate starting area.",12,rowY)+8
    end
    finish(c,rowY+4)
    c=card(2,"Unlocks & next step")
    local milestones={}
    for _,milestone in ipairs(info.milestones) do
        local remaining=milestone.skill-skill.rank
        milestones[#milestones+1]=milestone.name.." - skill "..milestone.skill.."  "..
            (remaining>0 and (MUTED.."("..remaining.." more skill)|r") or (GREEN.."Available now|r"))
    end
    if info.nextStep then milestones[#milestones+1]="Next route: "..info.nextStep.name.." at skill "..info.nextStep.skill
    else milestones[#milestones+1]="This is the final source route band." end
    if skill.cap<ns.selectedStep.to then milestones[#milestones+1]=GOLD.."Train the next rank to progress beyond "..skill.cap..".|r" end
    if ns.plan then milestones[#milestones+1]=MUTED.."Your target: "..ns.plan.target..". Skill-up counts depend on gathering results.|r" end
    c.body:Show(); finish(c,place(c.body,table.concat(milestones,"\n"),12,34)+12)
    c=card(3,"In the field")
    c.body:Show(); finish(c,place(c.body,info.action or "Follow the selected gathering activity.",12,34)+12)
    ns.warningText:SetText("")
    local warnings={}
    if ns.plan then for _,w in ipairs(ns.plan.warnings) do warnings[#warnings+1]=w end end
    if #warnings>0 then y=place(ns.warningText,"|cffffbf69"..table.concat(warnings,"\n").."|r",0,y)+12 end
    return y
end

function ns.RenderRecipeSource(slug,recipe,index,y,multiple)
    ns.recipeSourceCards=ns.recipeSourceCards or {}
    local card=ns.recipeSourceCards[index]
    if not card then
        card=panel(ns.bodyFrame,0,y,546,80)
        card.heading=text(card,"GameFontNormal",510)
        card.note=text(card,"GameFontHighlight",510)
        card.people={}
        card.directory=button(card,"Trainer directory",180,12,0,function()
            ns.showNotes=true; ns.openSpecialization=nil; ns.Render(); ns.scroll:SetVerticalScroll(0)
        end)
        card.item=CreateFrame("Frame",nil,card); card.item:SetSize(180,22); card.item:EnableMouse(true)
        card.item.label=text(card.item,"GameFontHighlightSmall",180)
        card.item.label:SetPoint("TOPLEFT",0,-4); card.item.label:SetText("|cff66ccffRecipe item (hover)|r")
        card.item:SetScript("OnEnter",function(self)
            if self.itemID and GameTooltip then
                GameTooltip:SetOwner(self,"ANCHOR_LEFT"); GameTooltip:SetHyperlink("item:"..self.itemID); GameTooltip:Show()
            end
        end)
        card.item:SetScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
        ns.recipeSourceCards[index]=card
    end
    for _,person in ipairs(card.people) do person:Hide(); person.location:Hide() end
    card.directory:Hide(); card.item:Hide()
    local source=ns.RecipeSource(slug,recipe)
    local sourceLabel=(source.trainerEvidenceType=="published-record" and "Published recipe teachers")
        or source.trainerTier and ((source.trainerRecommended and "Guide-recommended " or "")..source.trainerTier.." trainer")
        or (source.trainerUnverified and "Trainer - specific teachers unverified") or source.kind
    local cy=place(card.heading,"Recipe source  "..MUTED..sourceLabel.."|r"..
        ((multiple or ns.showNotes) and " - "..recipe.name or ""),12,10)+8
    cy=place(card.note,source.note,12,cy)+8
    for i,entry in ipairs(source.contacts) do
        local person=card.people[i]
        if not person then
            person=button(card,"",510,12,cy,function(self)
                local _,message=ns.PinTrainer(self.entry); ns.status=message; ns.statusText:SetText(message)
            end)
            person.location=text(card,"GameFontHighlightSmall",510)
            card.people[i]=person
        end
        person.entry=entry
        person:ClearAllPoints(); person:SetPoint("TOPLEFT",12,-cy)
        local canPin=entry.map and entry.x and entry.y
        person.caption:SetText((canPin and "|cff66ccff" or MUTED)..entry.name..(canPin and "  - Map pin" or "").."|r")
        person:SetEnabled(canPin and true or false); person:Show()
        cy=cy+26
        local location=entry.location..(canPin and (" ("..entry.x..", "..entry.y..")") or " - pin unavailable")
        cy=place(person.location,MUTED..location.."|r",16,cy)+10; person.location:Show()
    end
    if source.kind=="Trainer" and not ns.showNotes then
        card.directory:ClearAllPoints(); card.directory:SetPoint("TOPLEFT",12,-cy); card.directory:Show(); cy=cy+30
    elseif source.itemID then
        card.item.itemID=source.itemID
        card.item:ClearAllPoints(); card.item:SetPoint("TOPLEFT",12,-cy); card.item:Show(); cy=cy+30
    end
    card:SetHeight(cy+4); card:ClearAllPoints(); card:SetPoint("TOPLEFT",0,-y); card:Show()
    return y+cy+16
end

local function recipeRequirementSection(slug,steps,heading)
    local groups=ns.RecipeRequirementGroups(slug,steps,ns.player)
    if #groups==0 then return end
    local lines={heading}
    for i,group in ipairs(groups) do
        if i>1 then lines[#lines+1]="" end
        lines[#lines+1]=group.message
        for _,recipe in ipairs(group.recipes) do
            local icon=ns.RecipeIcon(recipe.spell) or ns.ProfessionIcon(slug)
            lines[#lines+1]="  "..ns.IconTag(icon)..recipe.name
        end
    end
    return table.concat(lines,"\n")
end

function ns.RenderRecipe(slug,skill)
    local step=ns.selectedStep
    local label=step and (math.max(skill.rank,step.from).."-"..step.to) or "Route complete"
    local y=place(ns.stepHeading,GOLD..label..(ns.route[1]==step and step and "  |  Current step" or "").."|r",0,0)+14
    y=ns.RenderChoices(slug,step,y)
    if step and ns.IsGathering(slug) then return ns.RenderGathering(slug,skill,y) end
    ns.recipeIcon:ClearAllPoints(); ns.recipeIcon:SetPoint("TOPLEFT",0,-y)
    local recipes=step and step.recipes or {}
    local title,details,costs={},{},{}
    local icon=ns.ProfessionIcon(slug)
    if step then
        local original=sourceStep(slug,step)
        for i,r in ipairs(recipes) do
            local recipe=original and original.recipes and original.recipes[i]
            local recipeIcon=recipe and ns.RecipeIcon(recipe.spell)
            title[#title+1]=(i>1 and recipeIcon and ns.IconTag(recipeIcon,20) or "")..r.name
            if ns.plan then details[#details+1]=(r.minimum and "At least " or "About ")..r.crafts.." crafts"..(r.minimum and " (minimum only; allow extra materials)" or "") end
            if recipe then
                local ingredients={}
                for _,m in ipairs(recipe.materials) do
                    local materialIcon=ns.ItemIcon(ns.ItemIDs[m.name])
                    ingredients[#ingredients+1]=(materialIcon and ns.IconTag(materialIcon) or "")..m.quantity.." "..m.name
                end
                details[#details+1]=MUTED.."Per craft: "..table.concat(ingredients,", ").."|r"
                costs[#costs+1]={recipe=recipe,crafts=ns.plan and r.crafts or nil}
                if i==1 then icon=recipeIcon or icon end
            end
        end
        if #recipes==0 then title[1]="Gathering route" end
        if step.action then details[#details+1]=step.action end
    else
        title[1]=ns.plan and ns.plan.complete and "Target reached" or "No further source steps"
        details[1]="Choose another target or view Training & notes."
    end
    ns.recipeIcon:SetTexture(icon); ns.recipeIcon:Show()
    y=math.max(y+46,place(ns.recipeText,table.concat(title,"\n"),56,y))+12
    y=place(ns.detailText,table.concat(details,"\n"),0,y)+12
    for i,cost in ipairs(costs) do y=ns.RenderRecipeSource(slug,cost.recipe,i,y,#costs>1) end
    for i,cost in ipairs(costs) do y=ns.RenderCostCard(cost.recipe,cost.crafts,i,y,#costs>1) end
    local warnings={}
    if ns.plan then for _,w in ipairs(ns.plan.warnings) do warnings[#warnings+1]=w end end
    if ns.player.collapsed then warnings[#warnings+1]="Expand collapsed Skills categories if a profession is missing." end
    local sections={}
    if #warnings>0 then sections[#sections+1]=table.concat(warnings,"\n") end
    if step then
        sections[#sections+1]=recipeRequirementSection(slug,{step},"Selected step")
    end
    if ns.plan then
        local other={}
        for _,planned in ipairs(ns.plan.steps) do
            if planned~=step then other[#other+1]=planned end
        end
        sections[#sections+1]=recipeRequirementSection(slug,other,"Other upcoming steps in the plan")
        if #ns.plan.optionNotes>0 then sections[#sections+1]="Route option notes\n"..table.concat(ns.plan.optionNotes,"\n") end
    end
    ns.warningText:SetText("")
    if #sections>0 then y=place(ns.warningText,"|cffffbf69"..table.concat(sections,"\n\n").."|r",0,y)+18 end
    if ns.choiceDelta then ns.choiceDeltaText:Show(); y=place(ns.choiceDeltaText,MUTED.."Last choice: "..ns.choiceDelta.."|r",0,y)+16 end
    local review=ns.ExportReview(ns.plan)
    if review then ns.exportReviewText:Show(); y=place(ns.exportReviewText,"|cffffbf69"..review.."|r",0,y)+16 end
    return y
end

function ns.RenderMaterials(y)
    if ns.plan and #ns.plan.prepared>0 then
        local lines={GOLD.."Prepared supplies|r"}
        for _,m in ipairs(ns.plan.prepared) do
            local icon=ns.ItemIcon(m.id)
            lines[#lines+1]=(icon and ns.IconTag(icon) or "")..m.name..": "..GREEN.."use "..m.used.." from bags|r; still need "..m.missing.."."
        end
        lines[#lines+1]=MUTED.."Only missing supplies are expanded into raw materials.|r"
        ns.preparedText:Show(); y=place(ns.preparedText,table.concat(lines,"\n"),0,y)+18
    end
    y=place(ns.shoppingTitle,"Shopping list"..(ns.plan and "  "..MUTED.."•  Target "..ns.plan.target.."|r" or "")..(ns.plan and ns.plan.minimum and " (minimum)" or ""),0,y)+12
    local materials=ns.plan and ns.plan.materials or {}
    for _,col in ipairs(ns.tableHead) do
        if #materials>0 then place(col.label,MUTED..col.title.."|r",col.x,y); col.label:Show()
        else col.label:Hide() end
    end
    if #materials>0 then y=y+24 end
    for i,m in ipairs(materials) do
        local row=ns.materialRows[i]
        if not row then
            row=CreateFrame("Frame",nil,ns.bodyFrame); row:SetWidth(546)
            row.background=row:CreateTexture(nil,"BACKGROUND"); row.background:SetAllPoints()
            row.icon=row:CreateTexture(nil,"ARTWORK"); row.icon:SetSize(24,24); row.icon:SetPoint("TOPLEFT",6,-5)
            row.name=text(row,"GameFontHighlight",260); row.name:SetPoint("TOPLEFT",40,-9)
            row.have=text(row,"GameFontHighlight",66,"RIGHT"); row.have:SetPoint("TOPLEFT",302,-9)
            row.need=text(row,"GameFontHighlight",66,"RIGHT"); row.need:SetPoint("TOPLEFT",382,-9)
            row.short=text(row,"GameFontNormal",66,"RIGHT"); row.short:SetPoint("TOPLEFT",464,-9)
            row:EnableMouse(true)
            row:SetScript("OnEnter",function(self)
                if GameTooltip then GameTooltip:SetOwner(self,"ANCHOR_RIGHT"); GameTooltip:SetHyperlink("item:"..self.itemID); GameTooltip:Show() end
            end)
            row:SetScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
            ns.materialRows[i]=row
        end
        row.itemID=m.id
        row.icon:SetTexture(ns.ItemIcon(m.id) or BAG); row.name:SetText(m.name)
        row.background:SetColorTexture(0.12,0.14,0.17,i%2==1 and 0.75 or 0.3)
        row.have:SetText(tostring(m.owned)); row.have:SetTextColor(0.71,0.69,0.66); row.need:SetText(tostring(m.quantity))
        local short=math.max(0,m.quantity-m.owned)
        row.short:SetText((short==0 and GREEN or GOLD)..short.."|r")
        local height=math.max(36,row.name:GetStringHeight()+18)
        row:ClearAllPoints(); row:SetPoint("TOPLEFT",0,-y); row:SetHeight(height); row:Show(); y=y+height
    end
    for i=#materials+1,#ns.materialRows do ns.materialRows[i]:Hide() end
    local message=not ns.plan and "Choose a target and click Plan route to calculate supplies."
        or (#materials==0 and "No consumable materials for this route." or "Entire remaining route • Bags only • Quantities are estimates")
    if ns.plan and ns.plan.minimum then message=message.."\nMinimum estimates only: source does not give a full craft count for this alternate." end
    y=place(ns.materialMessage,MUTED..message.."|r",0,y+12)+14
    return y
end

function ns.HideSpecializationDetails()
    local u=ns.specializationDetailUI
    if not u then return end
    for _,key in ipairs({"back","title","intro","noFaction","trainerTitle","questTitle","quests","supplyTitle","supplyNote","footer","turninsButton","suppliesButton"}) do u[key]:Hide() end
    for _,row in ipairs(u.trainers) do row:Hide() end
    for _,row in ipairs(u.supplies) do row:Hide() end
end

function ns.RenderSpecializationDetail(slug,skill,id)
    local spec,contacts,supplies=ns.SpecializationDetail(slug,id,ns.player.faction)
    local requirement=ns.SpecializationNotes[slug]
    local u=ns.specializationDetailUI
    if not u then
        u={trainers={},supplies={}}
        ns.specializationDetailUI=u
        u.back=button(ns.bodyFrame,"Back to training",164,0,0,function()
            ns.openSpecialization=nil; ns.specSupplyMode=nil; ns.Render(); ns.scroll:SetVerticalScroll(0)
        end)
        u.title=text(ns.bodyFrame,"GameFontNormalLarge",546)
        u.intro=text(ns.bodyFrame,"GameFontHighlight",546)
        u.noFaction=text(ns.bodyFrame,"GameFontHighlightSmall",546)
        for _,key in ipairs({"trainerTitle","questTitle","supplyTitle"}) do u[key]=text(ns.bodyFrame,"GameFontNormal",546) end
        for _,key in ipairs({"quests","supplyNote","footer"}) do u[key]=text(ns.bodyFrame,"GameFontHighlightSmall",546) end
        u.turninsButton=button(ns.bodyFrame,"Final turn-in items",180,0,0,function() ns.specSupplyMode="turnins"; ns.Render() end)
        u.suppliesButton=button(ns.bodyFrame,"Crafting supplies",180,190,0,function() ns.specSupplyMode="supplies"; ns.Render() end)
    end
    u.back:Show()
    local y=place(u.title,spec.name,0,42)+8; u.title:Show()
    y=place(u.intro,"Requires skill "..requirement.skill.." and character level "..requirement.level..".",0,y)+18; u.intro:Show()
    y=place(u.trainerTitle,GOLD.."Quest contacts | "..(ns.player.faction or "Faction not detected").."|r",0,y)+10; u.trainerTitle:Show()
    for i,person in ipairs(contacts) do
        local row=u.trainers[i]
        if not row then
            row=CreateFrame("Button",nil,ns.bodyFrame,"BackdropTemplate")
            row:SetWidth(546); row:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8"}); row:SetBackdropColor(0.10,0.12,0.15,1)
            row.label=text(row,"GameFontHighlight",522); row.label:SetPoint("TOPLEFT",12,-8)
            row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
            row:SetScript("OnClick",function(self)
                local _,message=ns.PinTrainer(self.person); ns.status=message; ns.statusText:SetText(message)
            end)
            u.trainers[i]=row
        end
        row.person=person; row:SetEnabled(person.map~=nil)
        local name=person.map and ("|cff66c7ff["..person.name.."]|r") or person.name
        row.label:SetText(name.."  "..GOLD..person.role.."|r\n"..MUTED..person.location..
            (person.map and (" ("..person.x..", "..person.y..")") or "").."|r")
        local height=row.label:GetStringHeight()+16
        row:ClearAllPoints(); row:SetPoint("TOPLEFT",0,-y); row:SetSize(546,height); row:Show(); y=y+height+6
    end
    if #contacts==0 then
        y=place(u.noFaction,"Faction not detected. Faction-specific contacts are hidden until it is known.",0,y)+14
        u.noFaction:Show()
    end
    y=place(u.questTitle,GOLD.."Quest sequence|r",0,y+8)+8; u.questTitle:Show()
    local steps={}
    for i,step in ipairs(spec.steps) do steps[#steps+1]=i..". "..step end
    y=place(u.quests,table.concat(steps,"\n"),0,y)+16; u.quests:Show()
    for _,pair in ipairs({{u.turninsButton,0},{u.suppliesButton,190}}) do
        pair[1]:ClearAllPoints(); pair[1]:SetPoint("TOPLEFT",pair[2],-y); pair[1]:Show()
    end
    local canShowSupplies=#supplies>0
    u.suppliesButton:SetEnabled(canShowSupplies); u.suppliesButton:SetShown(spec.supplies~=nil)
    local showSupplies=ns.specSupplyMode=="supplies" and canShowSupplies
    local rows=showSupplies and supplies or spec.turnins
    y=y+38
    y=place(u.supplyTitle,GOLD..(showSupplies and "Crafting supplies (from scratch)" or "Final quest turn-ins").."|r",0,y)+10; u.supplyTitle:Show()
    for i,item in ipairs(rows) do
        local row=u.supplies[i]
        if not row then
            row=CreateFrame("Frame",nil,ns.bodyFrame); row:SetWidth(546)
            row.name=text(row,"GameFontHighlight",440); row.name:SetPoint("TOPLEFT",6,-5)
            row.quantity=text(row,"GameFontNormal",72,"RIGHT"); row.quantity:SetPoint("TOPLEFT",464,-5)
            u.supplies[i]=row
        end
        local icon=ns.ItemIcon(ns.ItemIDs[item[1]])
        row.name:SetText((icon and ns.IconTag(icon) or "")..item[1]); row.quantity:SetText(tostring(item[2]))
        local height=math.max(28,row.name:GetStringHeight()+10)
        row:ClearAllPoints(); row:SetPoint("TOPLEFT",0,-y); row:SetHeight(height); row:Show(); y=y+height
    end
    local note=showSupplies and spec.supplyNote or "Finished items for the final quest. Prerequisite quests may need other supplies."
    if showSupplies and spec.hordeExtra and ns.player.faction=="Horde" then note=note.." Includes Horde-specific extras." end
    note=note.."\nReference quantities, not credited for completed quests or owned items. Separate from your leveling shopping list."
    y=place(u.supplyNote,MUTED..note.."|r",0,y+10)+18; u.supplyNote:Show()
    u.footer:Show()
    return place(u.footer,MUTED.."Source: "..spec.source.."|r",0,y)+20
end

function ns.RenderTrainingQuest(slug,skill,y)
    local quest=ns.TrainingQuestFor(slug,skill,ns.showTrainingHelp)
    if not quest then return y end
    local card=ns.trainingQuestCard
    if not card then
        card=panel(ns.bodyFrame,0,0,546,100)
        card.title=text(card,"GameFontNormalLarge",518)
        card.requirements=text(card,"GameFontHighlightSmall",518)
        card.objective=text(card,"GameFontHighlight",518)
        card.head=CreateFrame("Frame",nil,card); card.head:SetSize(518,18)
        for _,col in ipairs({{"name","Bring these supplies",0,292},{"have","In bags",302,60},
            {"need","Required",374,60},{"missing","To get",446,60}}) do
            local label=text(card.head,"GameFontHighlightSmall",col[4],col[1]=="name" and "LEFT" or "RIGHT")
            label:SetPoint("TOPLEFT",col[3],0); label:SetText(MUTED..col[2].."|r")
        end
        card.notes=text(card,"GameFontHighlightSmall",518)
        card.rows={}
        card.pin=button(card,"Map pin: quest giver",518,14,0,function(self)
            local _,message=ns.PinTrainer(self.entry); ns.status=message; ns.statusText:SetText(message)
        end)
        ns.trainingQuestCard=card
    end
    for _,row in ipairs(card.rows) do row:Hide() end
    card.head:Hide(); card.pin:Hide()
    local cy=place(card.title,"Rank unlock quest: "..quest.name,14,12)+8
    cy=place(card.requirements,MUTED.."Requires skill "..quest.skill.." and character level "..quest.level..".|r",14,cy)+10
    cy=place(card.objective,quest.objective,14,cy)+12
    if #quest.items>0 then
        card.head:ClearAllPoints(); card.head:SetPoint("TOPLEFT",14,-cy); card.head:Show(); cy=cy+26
        for i,item in ipairs(quest.items) do
            local row=card.rows[i]
            if not row then
                row=CreateFrame("Frame",nil,card); row:SetWidth(518); row:EnableMouse(true)
                row.name=text(row,"GameFontHighlight",292)
                row.name:SetPoint("TOPLEFT",0,0)
                row.have=text(row,"GameFontHighlight",60,"RIGHT"); row.have:SetPoint("TOPLEFT",302,0)
                row.need=text(row,"GameFontHighlight",60,"RIGHT"); row.need:SetPoint("TOPLEFT",374,0)
                row.missing=text(row,"GameFontNormal",60,"RIGHT"); row.missing:SetPoint("TOPLEFT",446,0)
                row.hint=text(row,"GameFontHighlightSmall",518)
                row:SetScript("OnEnter",function(self)
                    if GameTooltip then GameTooltip:SetOwner(self,"ANCHOR_LEFT"); GameTooltip:SetHyperlink("item:"..self.itemID); GameTooltip:Show() end
                end)
                row:SetScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
                card.rows[i]=row
            end
            row.itemID=item.id
            local icon=ns.ItemIcon(item.id)
            row.name:SetText((icon and ns.IconTag(icon,18) or "")..item.name)
            local have,missing=ns.TrainingQuestCount(item)
            row.have:SetText(tostring(have)); row.need:SetText(tostring(item.quantity)); row.missing:SetText(tostring(missing))
            row.missing:SetTextColor(unpack(missing==0 and {0.58,0.77,0.62} or {0.86,0.74,0.46}))
            local height=math.max(22,row.name:GetStringHeight()+4)
            row.hint:Hide()
            if item.hint then height=place(row.hint,MUTED..item.hint.."|r",0,height)+6; row.hint:Show() end
            row:ClearAllPoints(); row:SetPoint("TOPLEFT",14,-cy); row:SetHeight(height); row:Show(); cy=cy+height+6
        end
    end
    local notes={quest.notes}
    if quest[ns.player.faction] then notes[#notes+1]=quest[ns.player.faction] end
    notes[#notes+1]=quest.planning
    notes[#notes+1]="Counts show bags only; quest completion is not tracked here."
    cy=place(card.notes,MUTED..table.concat(notes,"\n").."|r",14,cy+4)+10
    local contact=ns.TrainingQuestContact(slug)
    if contact and contact.map and contact.x and contact.y then
        card.pin.entry=contact; card.pin:SetText("Map pin: "..contact.name)
        card.pin:ClearAllPoints(); card.pin:SetPoint("TOPLEFT",14,-cy); card.pin:Show(); cy=cy+34
    end
    card:ClearAllPoints(); card:SetPoint("TOPLEFT",0,-y); card:SetHeight(cy+4); card:Show()
    return y+cy+20
end

function ns.RenderTrainingNotes(slug,skill)
    local selection=ns.openSpecialization
    if selection and selection.slug==slug and ns.SpecializationDetail(slug,selection.id,ns.player.faction) then
        return ns.RenderSpecializationDetail(slug,skill,selection.id)
    end
    local faction=ns.player.faction
    local factionLabel=(faction=="Horde" or faction=="Alliance") and faction or "Faction not detected"
    ns.trainingHeader=ns.trainingHeader or text(ns.bodyFrame,"GameFontHighlight",546)
    ns.trainingHeader:Show()
    local y=place(ns.trainingHeader,GOLD..ns.Professions[slug].name.." training|r\n"..
        MUTED..factionLabel.." | Skill "..skill.rank.." / "..skill.cap.."|r",0,0)+14
    if not ns.trainingNext then
        local card=panel(ns.bodyFrame,0,0,546,70)
        card.title=text(card,"GameFontNormalLarge",518); card.title:SetPoint("TOPLEFT",14,-12)
        card.detail=text(card,"GameFontHighlight",518)
        ns.trainingNext=card
    end
    local nextRank
    for _,rank in ipairs(ns.RankRequirements(slug)) do
        if skill.cap<=rank.cap then nextRank=rank; break end
    end
    local card=ns.trainingNext
    local title,detail
    if nextRank then
        title="Next rank: "..nextRank.name
        local needs={}
        if skill.rank<nextRank.skill then needs[#needs+1]=(nextRank.skill-skill.rank).." more skill" end
        if ns.player.level<nextRank.level then needs[#needs+1]=(nextRank.level-ns.player.level).." more character levels" end
        detail=(#needs==0 and (GREEN.."Ready to train|r") or ("Need "..table.concat(needs," and ")))..
            "\nRequires skill "..nextRank.skill.." and character level "..nextRank.level.."."
        if nextRank.name=="Journeyman" then detail=detail.." Visit a full trainer in a friendly capital." end
        if nextRank.name=="Artisan" and ns.TrainingQuests[slug] then
            detail=(#needs==0 and (GREEN.."Eligible for the rank quest|r") or ("Need "..table.concat(needs," and ")))..
                "\nRequires skill "..nextRank.skill.." and character level "..nextRank.level..". Complete the quest below to unlock Artisan."
        end
    elseif slug=="lockpicking" then
        title="Training follows your level"
        detail="Your skill cap is "..math.min(300,ns.player.level*5)..". Practice on suitable locks to improve."
    else
        title="All profession ranks trained"
        detail="Continue your route. Individual recipes may still require a trainer or pattern."
    end
    card.title:SetText(title)
    local detailY=12+card.title:GetStringHeight()+8
    card.detail:ClearAllPoints(); card.detail:SetPoint("TOPLEFT",14,-detailY); card.detail:SetText(detail)
    local height=detailY+card.detail:GetStringHeight()+14
    card:ClearAllPoints(); card:SetPoint("TOPLEFT",0,-y); card:SetHeight(height); card:Show()
    y=y+height+16
    local specificTrainer=false
    for i,recipe in ipairs(ns.selectedStep and ns.selectedStep.recipes or {}) do
        if ns.RecipeTrainerNeedsPriority(slug,skill,recipe) then
            y=ns.RenderRecipeSource(slug,recipe,i,y,true); specificTrainer=true
        end
    end
    y=ns.RenderTrainingQuest(slug,skill,y)
    local specialization=ns.SpecializationNotes[slug]
    if specialization then
        if not ns.trainingSpecialization then
            local c=panel(ns.bodyFrame,0,0,546,80)
            c.title=text(c,"GameFontNormal",518); c.title:SetPoint("TOPLEFT",14,-12)
            c.title:SetText("Specializations - separate from profession rank")
            c.body=text(c,"GameFontHighlightSmall",518); c.body:SetPoint("TOPLEFT",14,-34)
            ns.trainingSpecialization=c
        end
        local c=ns.trainingSpecialization
        c.body:SetText("Requires skill "..specialization.skill.." and character level "..specialization.level..".\n"..
            specialization.choices.."\n"..MUTED.."Specialization quest supplies are not included in your leveling plan.|r")
        c.buttons=c.buttons or {}
        for _,b in ipairs(c.buttons) do b:Hide() end
        local options=ns.SpecializationOrder[slug]
        local buttonY=34+c.body:GetStringHeight()+10
        local width=(518-(#options-1)*8)/#options
        for i,id in ipairs(options) do
            local b=c.buttons[i]
            if not b then
                b=button(c,"",width,14+(i-1)*(width+8),buttonY,function(self)
                    if ns.db.selected~=self.slug then return end
                    ns.openSpecialization={slug=self.slug,id=self.specID}; ns.specSupplyMode="turnins"
                    ns.status=nil; ns.Render(); ns.scroll:SetVerticalScroll(0)
                end)
                c.buttons[i]=b
            end
            b.slug=slug; b.specID=id; b:SetSize(width,26); b:ClearAllPoints()
            b:SetPoint("TOPLEFT",14+(i-1)*(width+8),-buttonY)
            b.caption:SetWidth(width-14); b:SetText(ns.Specializations[id].short); b:Show()
        end
        height=buttonY+38
        c:ClearAllPoints(); c:SetPoint("TOPLEFT",0,-y); c:SetHeight(height); c:Show()
        y=y+height+16
    end
    ns.trainingDirectory=ns.trainingDirectory or text(ns.bodyFrame,"GameFontNormal",546)
    ns.trainingDirectory:Show()
    local directory=GOLD.."Trainer directory|r\n"..MUTED.."Click a blue name for a map pin. Neutral contacts included.|r"
    if factionLabel=="Faction not detected" then directory=directory.."\nOnly neutral contacts shown until your faction is known." end
    y=place(ns.trainingDirectory,directory,0,y)+12
    ns.earlyTrainingRows=ns.earlyTrainingRows or {}
    local early=specificTrainer and {} or ns.EarlyTrainersFor(slug,skill)
    if #early>0 then
        ns.earlyTrainingTitle=ns.earlyTrainingTitle or text(ns.bodyFrame,"GameFontNormal",546)
        ns.earlyTrainingTitle:Show()
        y=place(ns.earlyTrainingTitle,GOLD.."Current trainers|r\n"..MUTED..
            "Learn early recipes and profession ranks here. Books and advanced training are below.|r",0,y)+10
        for i,entry in ipairs(early) do
            local row=ns.earlyTrainingRows[i]
            if not row then
                row=CreateFrame("Button",nil,ns.bodyFrame,"BackdropTemplate")
                row:SetWidth(546); row:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8"})
                row:SetBackdropColor(0.10,0.12,0.15,1)
                row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
                row.label=text(row,"GameFontHighlight",522); row.label:SetPoint("TOPLEFT",12,-10)
                row:SetScript("OnClick",function(self)
                    local _,message=ns.PinTrainer(self.entry)
                    ns.status=message; ns.statusText:SetText(message)
                end)
                ns.earlyTrainingRows[i]=row
            end
            row.entry=entry
            local pin=entry.map and entry.x and entry.y
            row:SetEnabled(not not pin)
            local name=pin and ("|cff66c7ff["..entry.name.."]|r") or entry.name
            row.label:SetText(name.."  "..GOLD..entry.role.."|r\n"..MUTED..entry.location..
                (pin and (" ("..entry.x..", "..entry.y..")") or " - pin unavailable").."|r")
            height=row.label:GetStringHeight()+20
            row:ClearAllPoints(); row:SetPoint("TOPLEFT",0,-y); row:SetHeight(height); row:Show()
            y=y+height+8
        end
        ns.advancedTrainingTitle=ns.advancedTrainingTitle or text(ns.bodyFrame,"GameFontNormal",546)
        ns.advancedTrainingTitle:Show()
        y=place(ns.advancedTrainingTitle,"Advanced trainers, books & quests",0,y+8)+12
    end
    ns.trainingRows=ns.trainingRows or {}
    local trainers=ns.TrainersFor(slug)
    for i,entry in ipairs(trainers) do
        local row=ns.trainingRows[i]
        if not row then
            row=CreateFrame("Button",nil,ns.bodyFrame,"BackdropTemplate")
            row:SetWidth(546); row:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8"})
            row:SetBackdropColor(0.10,0.12,0.15,1)
            row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
            row.label=text(row,"GameFontHighlight",522); row.label:SetPoint("TOPLEFT",12,-10)
            row:SetScript("OnClick",function(self)
                local _,message=ns.PinTrainer(self.entry)
                ns.status=message; ns.statusText:SetText(message)
            end)
            ns.trainingRows[i]=row
        end
        row.entry=entry
        local pin=entry.map and entry.x and entry.y
        row:SetEnabled(not not pin)
        local name=pin and ("|cff66c7ff["..entry.name.."]|r") or entry.name
        local location=entry.location..(pin and (" ("..entry.x..", "..entry.y..")") or "")
        row.label:SetText(name.."  "..GOLD..entry.role.."|r\n"..MUTED..location.."|r"..
            (entry.note and ("\n"..entry.note) or ""))
        height=row.label:GetStringHeight()+20
        row:ClearAllPoints(); row:SetPoint("TOPLEFT",0,-y); row:SetSize(546,height); row:Show()
        y=y+height+8
    end
    local tips=ns.TrainingTips[slug]
    local notes={}
    if #trainers==0 then notes[#notes+1]="Ask a guard in a friendly capital for a profession trainer." end
    if tips then
        if tips.common then notes[#notes+1]=tips.common end
        if tips[faction] then notes[#notes+1]=tips[faction] end
    end
    if #notes>0 then
        ns.notesText:Show(); y=place(ns.notesText,table.concat(notes,"\n"),0,y+6)+14
    end
    if not ns.trainingHelpButton then
        ns.trainingHelpButton=button(ns.bodyFrame,"All ranks & guide help",210,0,0,function()
            ns.showTrainingHelp=not ns.showTrainingHelp; ns.Render()
        end)
    end
    ns.trainingHelpButton:ClearAllPoints(); ns.trainingHelpButton:SetPoint("TOPLEFT",0,-y)
    ns.trainingHelpButton:SetText(ns.showTrainingHelp and "Hide reference details" or "All ranks & guide help")
    ns.trainingHelpButton:Show(); y=y+38
    ns.trainingReference=ns.trainingReference or text(ns.bodyFrame,"GameFontHighlightSmall",546)
    if ns.showTrainingHelp then
        local reference={GOLD.."All rank requirements|r"}
        for _,rank in ipairs(ns.RankRequirements(slug)) do
            reference[#reference+1]=rank.name..": skill "..rank.skill..", level "..rank.level..
                (skill.cap>rank.cap and " (trained)" or "")
        end
        reference[#reference+1]=""
        reference[#reference+1]=GOLD.."Planning & exports|r"
        reference[#reference+1]="Carried intermediates reduce shopping needs. Tools, books, patterns and training fees are separate."
        reference[#reference+1]="Recipe choices save per character. Export changes farming goals only when clicked; higher goals stay. Remove old goals manually."
        reference[#reference+1]="Higher-level routes remain provisional. Craft counts and saved auction prices are estimates."
        ns.trainingReference:Show(); y=place(ns.trainingReference,table.concat(reference,"\n"),0,y)+14
    else
        ns.trainingReference:Hide()
    end
    ns.trainingSource=ns.trainingSource or text(ns.bodyFrame,"GameFontHighlightSmall",546)
    ns.trainingSource:Show()
    return place(ns.trainingSource,MUTED.."WoW-Professions.com / Forever | Data checked "..ns.SourceDate.."|r",0,y)+20
end

function ns.Render(resetInput)
    if not ns.frame or not ns.player then return end
    local slug=ns.db.selected
    local skill=slug and ns.player.professions[slug]
    local target=slug and ns.db.targets[slug]
    local context=(slug or "")..":"..tostring(target)
    if ns.routeContext~=context then
        ns.routeSelection=nil; ns.showNotes=false; ns.openSpecialization=nil; ns.showTrainingHelp=false; ns.showComparison=false; ns.choiceDelta=nil; ns.routeContext=context; resetInput=true
    end
    ns.characterText:SetText("Level "..ns.player.level.."  |  "..(ns.player.faction or "Unknown faction"))
    ns.profButton:SetText(skill and (ns.IconTag(ns.ProfessionIcon(slug),18)..skill.name.."  "..skill.rank.." / "..skill.cap.."   >") or "No profession detected")
    if resetInput or not ns.targetInput:HasFocus() then ns.targetInput:SetText(target and tostring(target) or "") end
    ns.plan=skill and target and ns.Plan(slug,ns.player,target) or nil
    ns.BuildRoute(slug,skill)
    ns.marketButton:Hide(); ns.alternateMenu:Hide(); ns.optionButton:Hide(); ns.compareButton:Hide(); ns.compareText:Hide(); ns.choiceDeltaText:Hide(); ns.exportReviewText:Hide(); ns.preparedText:Hide()
    local content={ns.stepHeading,ns.recipeText,ns.recipeIcon,ns.detailText,ns.warningText,ns.shoppingTitle,ns.materialMessage}
    for _,v in ipairs(content) do v:Hide() end
    for _,v in ipairs(ns.tableHead) do v.label:Hide() end
    for _,v in ipairs(ns.materialRows) do v:Hide() end
    for _,card in ipairs(ns.costCards) do card:Hide() end
    for _,card in ipairs(ns.recipeSourceCards or {}) do card:Hide() end
    for _,row in ipairs(ns.earlyTrainingRows or {}) do row:Hide() end
    if ns.earlyTrainingTitle then ns.earlyTrainingTitle:Hide() end
    if ns.advancedTrainingTitle then ns.advancedTrainingTitle:Hide() end
    if ns.trainingQuestCard then ns.trainingQuestCard:Hide() end
    for _,card in ipairs(ns.gatheringCards or {}) do card:Hide() end
    ns.HideSpecializationDetails()
    ns.notesText:Hide()
    if ns.trainingHeader then ns.trainingHeader:Hide() end
    for _,key in ipairs({"trainingNext","trainingSpecialization","trainingDirectory","trainingHelpButton","trainingReference","trainingSource"}) do
        if ns[key] then ns[key]:Hide() end
    end
    for _,row in ipairs(ns.trainingRows or {}) do row:Hide() end
    local height=480
    if skill and not ns.showNotes then
        for _,v in ipairs(content) do v:Show() end
        height=ns.RenderRecipe(slug,skill)
        if ns.IsGathering(slug) then
            ns.shoppingTitle:Hide(); ns.materialMessage:Hide()
        else height=ns.RenderMaterials(height) end
    else
        if skill then height=ns.RenderTrainingNotes(slug,skill)
        else
            ns.notesText:Show()
            height=place(ns.notesText,GOLD.."No profession detected|r\n\nLearn a profession, then click Refresh. Expand collapsed Skills categories if needed.",0,0)+20
        end
    end
    ns.bodyFrame:SetHeight(math.max(480,height))
    if resetInput then ns.scroll:SetVerticalScroll(0); ns.routeScroll:SetVerticalScroll(0) end
    ns.notesButton:SetText(actionIcon("INV_Misc_Book_09",ns.showNotes and "Back to workshop" or "Training & notes"))
    local canExport, exportStatus = ns.CanExport()
    ns.exportButton:SetEnabled(canExport and ns.plan~=nil and #ns.plan.materials>0)
    ns.exportButton:SetShown(not ns.IsGathering(slug) and not (ns.showNotes and ns.openSpecialization))
    local canDisenchant=ns.player.professions.enchanting~=nil
    ns.disenchantToggle:SetShown(canDisenchant)
    ns.disenchantToggle:SetText("Disenchant macro: "..(ns.db.disenchantMacro and "On" or "Off"))
    ns.sourceCredit:SetShown(not canDisenchant)
    ns.statusText:SetText(ns.status or (ns.IsGathering(slug) and "Follow the selected gathering band. Zone maps do not mark exact nodes."
        or (canExport and "ItemFarmingTool connected. Export only when you click. Existing higher goals are preserved." or exportStatus)))
    if ns.db.hidden then ns.frame:Hide() else ns.frame:Show() end
end
