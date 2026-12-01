-- SPDX-License-Identifier: GPL-3.0-or-later
local _,ns=...
-- Original summaries of the Forever specialization guides, reviewed 2026-11-27.
-- Trainer coordinates: guide /way entries or installed ForeverDB NPC snapshot.
local function contact(name,location,faction,map,x,y,role)
    return {name=name,location=location,faction=faction,map=map,x=x,y=y,role=role or "Specialization trainer"}
end
local t=contact
local prefix="https://www.wow-professions.com/forever/"
ns.SpecializationOrder={leatherworking={"dragonscale","elemental","tribal"},
    blacksmithing={"armorsmith","weaponsmith"},engineering={"gnomish","goblin"}}
ns.Specializations={
    dragonscale={profession="leatherworking",name="Dragonscale Leatherworking",short="Dragonscale",source=prefix.."dragonscale-leatherworking",
        contacts={t("Peter Galen","Ruins of Eldarath, Azshara","Alliance",1447,37.6,65.4),t("Thorkaf Dragoneye","Badlands","Horde",1418,62.6,57.6)},
        steps={"Learn the Tough Scorpid Breastplate and Gloves patterns (AH or Wastewander Bandits/Thieves in Tanaris).","Prepare the turn-in items, then complete Dragonscale Leatherworking with your trainer."},
        turnins={{"Tough Scorpid Breastplate",2},{"Tough Scorpid Gloves",2},{"Worn Dragonscale",10}},
        supplies={{"Thick Leather",36},{"Scorpid Scale",40},{"Silken Thread",12},{"Worn Dragonscale",10}},supplyNote="For crafting the turn-ins from scratch; pattern purchases are separate."},
    elemental={profession="leatherworking",name="Elemental Leatherworking",short="Elemental",source=prefix.."elemental-leatherworking",
        contacts={t("Sarah Tanner","Searing Gorge","Alliance",1427,63.6,75.8),t("Brumn Winterhoof","Arathi Highlands","Horde",1417,28.2,45.0)},
        steps={"Bring the four elemental materials to your trainer and complete Elemental Leatherworking."},
        turnins={{"Globe of Water",2},{"Heart of Fire",2},{"Core of Earth",2},{"Breath of Wind",2}}},
    tribal={profession="leatherworking",name="Tribal Leatherworking",short="Tribal",source=prefix.."tribal-leatherworking",
        contacts={t("Jangdor Swiftstrider","Camp Mojache, Feralas","Horde",1444,74.4,43.0,"Wild Leather quests"),
            t("Una","Thunder Bluff","Horde",1456,41.8,42.8,"Master of the Wild Leather"),
            t("Se'Jib","Stranglethorn Vale","Horde",1434,36.5,34.1),
            t("Pratt McGrubben","Feathermoon Stronghold, Feralas","Alliance",1444,30.6,42.7,"Wild Leather quests"),
            t("Telonis","Darnassus","Alliance",1457,64.2,21.6,"Master of the Wild Leather"),
            t("Caryssia Moonhunter","Thalanaar, Feralas","Alliance",1444,89.4,46.6)},
        steps={"Start Wild Leather Armor with your faction's Feralas quest giver; buy Pattern: Turtle Scale Gloves there.",
            "Complete Wild Leather Shoulders, Helmet and Vest, then Leggings and Boots.",
            "Finish Master of the Wild Leather at your capital trainer.",
            "Craft Wild Leather Vest and Helmet, then take them to your Tribal trainer for Tribal Leatherworking.",
            "Other Leatherworking specialization quests in your log can block the Tribal offer."},
        turnins={{"Wild Leather Vest",1},{"Wild Leather Helmet",1}},
        supplies={{"Thick Leather",214},{"Turtle Scale",112},{"Silken Thread",22},{"Heavy Silken Thread",12},{"Wildvine",11},{"Cured Thick Hide",2}},
        supplyNote="Full Wild Leather chain plus final Tribal turn-in. Do not gather the full list again for quests already completed."},
    armorsmith={profession="blacksmithing",name="Armorsmithing",short="Armorsmithing",source=prefix.."armorsmith-specialization",
        contacts={t("Myolor Sunderfury","Ironforge","Alliance",nil,nil,nil,"Declare your choice"),t("Grumnus Steelshaper","Ironforge","Alliance",1455,50.0,42.8),
            t("Krathok Moltenfist","Orgrimmar","Horde",nil,nil,nil,"Declare your choice"),t("Okothos Ironrager","Orgrimmar","Horde",1454,79.8,24.1)},
        steps={"Declare Armorsmithing with the choice NPC, then accept The Art of the Armorsmith from the nearby trainer.",
            "Deliver the finished armor below. Buying it or using another crafter is allowed.",
            "Self-crafting recipes: start the faction intro at skill 185, then visit McGavan (Booty Bay), Galvan (Stranglethorn) and Trenton (Gadgetzan). Final recipe crafts need skill 235; this optional chain is not required if you obtain the armor elsewhere."},
        turnins={{"Ornate Mithril Helm",4},{"Ornate Mithril Boots",2},{"Ornate Mithril Breastplate",1}},
        supplies={{"Mithril Bar",342},{"Truesilver Bar",26},{"Solid Stone",36},{"Iron Bar",40},{"Steel Bar",30},{"Heavy Stone",36},{"Mageweave Cloth",18},{"Thick Leather",22},{"Heart of Fire",1},{"Citrine",4},{"Aquamarine",3},{"Black Pearl",4}},
        hordeExtra={{"Steel Bar",90},{"Solid Stone",16},{"Citrine",4}},
        supplyNote="Optional Mithril Order self-crafting route including final armor."},
    weaponsmith={profession="blacksmithing",name="Weaponsmithing",short="Weaponsmithing",source=prefix.."weaponsmith-specialization",
        contacts={t("Myolor Sunderfury","Ironforge","Alliance",nil,nil,nil,"Declare your choice"),t("Ironus Coldsteel","Ironforge","Alliance",1455,50.3,43.6),
            t("Krathok Moltenfist","Orgrimmar","Horde",nil,nil,nil,"Declare your choice"),t("Borgosh Corebender","Orgrimmar","Horde",1454,79.4,23.7)},
        steps={"Declare Weaponsmithing with the choice NPC, then accept The Way of the Weaponsmith from the nearby trainer.",
            "Deliver the finished weapons below; buying them or using another crafter is allowed.",
            "Moonsteel Broadsword plans: Zarena Cromwind, Booty Bay. Massive Iron Axe plans: Jaquilina Dramet, Nesingwary's Camp.",
            "Afterward, weapon sub-specializations have dungeon quests from trainers in Everlook: Kilram (Axesmith), Lilith the Lithe (Hammersmith), Seril Scourgebane (Swordsmith)."},
        turnins={{"Moonsteel Broadsword",4},{"Massive Iron Axe",4},{"Heavy Mithril Axe",2},{"Big Black Mace",2}},
        supplies={{"Mithril Bar",56},{"Steel Bar",32},{"Iron Bar",56},{"Gold Bar",16},{"Heavy Grinding Stone",16},{"Solid Grinding Stone",4},{"Lesser Moonstone",12},{"Citrine",4},{"Black Pearl",2},{"Shadowgem",8},{"Heavy Leather",28},{"Thick Leather",4},{"Strong Flux",16}},
        supplyNote="From-scratch crafting supplies. Grinding stones are prepared items, not additional raw stone requirements."},
    gnomish={profession="engineering",name="Gnomish Engineering",short="Gnomish",source=prefix.."gnomish-vs-goblin-engineering",
        contacts={t("Springspindle Fizzlegear","Ironforge","Alliance",1455,68.5,43.9,"Gnome Engineering starter"),
            t("Tinkmaster Overspark","Ironforge","Alliance",1455,69.8,50.5),
            t("Tinkerwiz","Ratchet, The Barrens","Horde",1413,62.7,36.3,"Gnome Engineering starter"),
            t("Oglethorpe Obnoticus","Booty Bay, Stranglethorn Vale","Horde",1434,28.4,76.3)},
        steps={"Accept Gnome Engineering from the starter, then visit your faction's specialization trainer.","Accept The Pledge of Secrecy and use the pledge in your bags. Complete Show Your Work with the items below.","Accurate Scope schematic: Mazk Snipeshot, Booty Bay."},
        turnins={{"Mithril Tube",6},{"Accurate Scope",1},{"Advanced Target Dummy",2}},
        supplies={{"Mithril Bar",18},{"Bronze Bar",6},{"Jade",1},{"Citrine",1},{"Iron Bar",6},{"Medium Leather",2},{"Wool Cloth",2},{"Gold Bar",1},{"Heavy Leather",8}},supplyNote="From scratch; reuse Mithril Tubes and other components already crafted."},
    goblin={profession="engineering",name="Goblin Engineering",short="Goblin",source=prefix.."gnomish-vs-goblin-engineering",
        contacts={t("Tinkerwiz","Ratchet, The Barrens",nil,1413,62.7,36.3,"Goblin Engineering starter"),t("Nixx Sprocketspring","Gadgetzan, Tanaris",nil,1446,52.5,27.3)},
        steps={"Accept Goblin Engineering from Tinkerwiz, then visit Nixx Sprocketspring.","Accept The Pledge of Secrecy and use the pledge in your bags. Complete Show Your Work with the items below."},
        turnins={{"Big Iron Bomb",20},{"Solid Dynamite",20},{"Explosive Sheep",5}},
        supplies={{"Silver Bar",2},{"Iron Bar",30},{"Heavy Stone",40},{"Solid Stone",20},{"Silk Cloth",10},{"Wool Cloth",10},{"Medium Leather",5},{"Bronze Bar",20}},supplyNote="From scratch, including five sheep. Turn-in counts are items, not crafting casts."},
}
function ns.SpecializationDetail(slug,id,faction)
    local spec=ns.Specializations[id]
    if not spec or spec.profession~=slug then return end
    local contacts={}
    for _,person in ipairs(spec.contacts) do
        if not person.faction or person.faction==faction then contacts[#contacts+1]=person end
    end
    local supplies,index={},{}
    for _,row in ipairs(spec.supplies or {}) do
        supplies[#supplies+1]={row[1],row[2]}; index[row[1]]=#supplies
    end
    if spec.hordeExtra and faction~="Horde" and faction~="Alliance" then supplies={} end
    if faction=="Horde" then
        for _,row in ipairs(spec.hordeExtra or {}) do
            local i=index[row[1]]
            if i then supplies[i][2]=supplies[i][2]+row[2] else supplies[#supplies+1]={row[1],row[2]} end
        end
    end
    return spec,contacts,supplies
end
