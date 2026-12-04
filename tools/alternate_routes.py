"""Reviewed branch definitions for the 2026-11-23 source snapshot.

Only recipe facts are retained. Notes are original summaries. A minimum-count
branch is explicitly flagged when the source gives ingredients but no estimate.
"""
import re

def build(guides, soups, recipe, items):
    groups={}
    def step(lo,hi,value,minimum=False):
        r=recipe(value)
        if not r or not r['spell']: raise ValueError(('Unresolved alternate recipe',value))
        if minimum: r['minimum']=True
        return {'from':lo,'to':hi,'recipes':[r]}
    def block(lo,hi,*steps): return {'from':lo,'to':hi,'steps':list(steps)}
    def option(key,label,blocks,note='',level=1,faction=None):
        out={'id':key,'label':label,'blocks':blocks,'note':note,'level':level}
        if faction: out['faction']=faction
        return out
    def add(slug,key,label,ranges,default,*options):
        groups.setdefault(slug,[]).append({'id':key,'label':label,'ranges':ranges,
            'options':[option('default','Guide default: '+default,[])]+list(options)})
    s,b,o=step,block,option
    def source_alternate(slug, default_name, alternate_name):
        default = next(entry for entry in guides[slug]['steps']
                       if entry['recipes'][0]['name'] == default_name)
        lo, hi = default['from'], default['to']
        for section in soups[slug].select('li.route-step'):
            label = section.select_one('.route-range')
            if not label or label.get_text(strip=True) != f'{lo}-{hi}':
                continue
            for link in section.find_all('a'):
                if link.get_text(' ', strip=True) == alternate_name:
                    parent = link.find_parent(['p', 'li'])
                    if parent is not None and parent is not section:
                        return default, s(lo,hi,parent.get_text(' ',strip=True))
        raise ValueError(('Missing source alternate',slug,alternate_name,lo,hi))
    add('alchemy','finish','Oil or mana finishing path',[[250,300]],'Stonescale Oil, then Greater Defense',
        o('mana','Greater Intellect, then Superior Mana Potion',[b(250,300,
            s(250,265,'21x Elixir of Greater Intellect - 21 Blindweed, 21 Khadgar\'s Whisker, 21 Crystal Vial'),
            s(265,300,'55x Superior Mana Potion - 110 Sungrass, 110 Blindweed, 55 Crystal Vial'))],
          'Changes 250-300 together. Skip Stonescale Oil. Superior Mana recipe: Algernon (Undercity) or Ulthir (Darnassus).'))
    bronze,warhammer=source_alternate('blacksmithing','Silvered Bronze Boots','Bronze Warhammer')
    bronze_start=bronze['from']
    add('blacksmithing','bronze','Bronze recipe',[[bronze_start,140]],'Silvered Bronze Boots, then Gauntlets',
        o('warhammer','Bronze Warhammer',[b(bronze_start,140,dict(warhammer,to=140))],
          'Buy Strong Flux from a Blacksmithing supply vendor.'))
    add('blacksmithing','heavy-boots','Mace or boots',[[235,240]],'Big Black Mace',
        o('boots','Heavy Mithril Boots',[b(235,240,s(235,240,'11x Heavy Mithril Boots - 154 Mithril Bar, 44 Thick Leather'))],
          'Useful when Black Pearls or Shadowgems are expensive. Keep two boots if you need them for Armorsmithing.'))
    add('blacksmithing','spurs','Mithril path',[[210,245]],'Heavy Mithril path',
        o('spurs','Mithril Spurs path (210-245)',[b(210,245,
            s(210,225,'15x Mithril Spurs - 60 Mithril Bar, 45 Solid Grinding Stone'),
            s(225,235,'16x Dense Sharpening Stone - 16 Dense Stone'),
            s(235,245,'28x Mithril Spurs - 112 Mithril Bar, 84 Solid Grinding Stone'))],
          'Requires world-drop Plans: Mithril Spurs. Skips Imperial Plate Belt. Replaces any selected 240-270 alternate path.'))
    groups['blacksmithing'][-1]['conflicts']=['imperial','heavy-boots']
    bracers=s(255,270,'17x Imperial Plate Bracers - 340 Thorium Bar, 17 Star Ruby')
    add('blacksmithing','imperial','Imperial Plate alternative path',[[240,270]],'Imperial Plate quests',
        o('rapier','Dazzling Mithril Rapier, then Imperial Plate Bracers',[b(240,270,
            s(240,255,'27x Dazzling Mithril Rapier - 378 Mithril Bar, 27 Aquamarine, 54 Lesser Moonstone, 54 Moss Agate, 27 Solid Grinding Stone, 54 Mageweave Cloth'),bracers)],
          'Requires world-drop rapier plans. After 255, resumes Imperial Plate Bracers (scaled estimate); that quest still needs level 50.'),
        o('hammer','Runed Mithril Hammer, then Imperial Plate Bracers',[b(240,270,
            s(240,255,'20x Runed Mithril Hammer - 360 Mithril Bar, 40 Core of Earth, 20 Solid Grinding Stone, 80 Thick Leather'),bracers)],
          'Requires world-drop hammer plans. After 255, resumes Imperial Plate Bracers (scaled estimate); that quest still needs level 50.'),
        o('thorium','Thorium Bracers, then Imperial Plate Bracers',[b(240,270,s(240,255,'17x Thorium Bracers - 204 Thorium Bar, 68 Blue Power Crystal'),bracers)],
          'Requires world-drop Thorium Bracers plans. After 255, resumes Imperial Plate Bracers (scaled estimate); that quest still needs level 50.'),
        o('thorium-boots','Thorium Bracers, then Thorium Boots',[b(240,270,
            s(240,255,'17x Thorium Bracers - 204 Thorium Bar, 68 Blue Power Crystal'),
            s(255,270,'15x Thorium Boots - 300 Thorium Bar, 120 Rugged Leather, 60 Green Power Crystal'))],
          'Buy or obtain both plans. This route has no Imperial Plate quest requirement.'),
        o('thorium-helm','Thorium Bracers, then Thorium Helm',[b(240,270,
            s(240,255,'17x Thorium Bracers - 204 Thorium Bar, 68 Blue Power Crystal'),
            s(255,270,'15x Thorium Helm - 360 Thorium Bar, 15 Star Ruby, 60 Yellow Power Crystal'))],
          'Buy or obtain both plans. This route has no Imperial Plate quest requirement.'))
    groups['blacksmithing'][-1]['options'][0].update(level=50,
        note='Imperial Plate recipe quests: Derotain Mudsipper, Tanaris. Complete A Blue Light Bargain first; level 50 required.')
    groups['blacksmithing'][-1]['conflicts']=['spurs']
    add('blacksmithing','finish','Blacksmithing finishing route',[[270,300]],'Radiant Boots, then Radiant Leggings',
        o('thorium','Imperial Plate Bracers, then Thorium Leggings',[b(270,300,
            s(270,275,'11x Imperial Plate Bracers - 220 Thorium Bar, 11 Star Ruby'),
            s(275,300,'27x Thorium Leggings - 702 Thorium Bar, 108 Red Power Crystal'))],
          'Thorium Leggings require world-drop plans. Imperial Plate Bracers require the recipe quest at level 50.',level=50),
        o('imperial','Imperial Plate Boots, then Imperial Plate Leggings',[b(270,300,
            s(270,290,'20x Imperial Plate Boots - 680 Thorium Bar, 20 Star Ruby, 20 Aquamarine'),
            s(290,300,'10x Imperial Plate Leggings - 440 Thorium Bar, 20 Star Ruby'))],
          'Both recipes are earned from Derotain Mudsipper in Tanaris.',level=50))
    # Use the site's active dust tab as a consistent default, including 20-70.
    dust=[]; essence=[]
    for tab,dest in [('tab2-70-150',dust),('tab1-70-150',essence)]:
        for li in soups['enchanting'].find(id=tab).select('li'):
            label=li.find('b',recursive=False)
            if not label: continue
            match=re.fullmatch(r'(\d+)-(\d+)',label.get_text(strip=True))
            if not match: continue
            direct=' '.join(c.get_text(' ',strip=True) if getattr(c,'name',None) else str(c)
                for c in li.contents if getattr(c,'name',None) not in ['p','ul','ol','details'])
            direct=li.get('data-primary',direct)
            r=recipe(' '.join(direct.split()))
            if not r: raise ValueError(('Enchanting tab',direct))
            dest.append({'from':int(match[1]),'to':int(match[2]),'recipes':[r]})
    base=guides['enchanting']['steps']
    dust_start,essence_start=source_alternate('enchanting','Enchant Chest - Inferior Stamina','Enchant Bracer - Minor Deflect')
    early_start=dust_start['from']
    guides['enchanting']['steps']=[x for x in base if x['to']<=70]+dust+[x for x in base if x['from']>=150]
    train=[x for x in essence if x['to']<=125]+[s(125,150,'25x Enchant Boots - Minor Stamina - 100 Strange Dust')]
    soul=dust[:-1]+[s(130,150,'20x Enchant Bracer - Lesser Stamina - 20 Soul Dust')]
    add('enchanting','early-path','Dust or essence path',[[early_start,150]],'Strange Dust path',
        o('essence','Lesser Magic Essence path',[b(early_start,150,essence_start,*essence)],'Lesser Intellect formula: Kithas, Nata Dawnstrider, Leo Sarn or Tilli Thistlefuzz.'),
        o('essence-trainer','Essence start, then trainer recipes',[b(early_start,150,essence_start,*train)],'Uses trainer alternatives at 110-150 instead of buying Lesser Intellect.'),
        o('soul','Strange Dust, then Soul Dust at 130',[b(early_start,150,dust_start,*soul)],f'Changes the full {early_start}-150 path together.'))
    add('enchanting','agility-strength','Dust choice',[[165,200]],'Lesser Agility to 200',
        o('strength','Lesser Agility to 185, then Strength',[b(165,200,
            s(165,185,'22x Enchant Boots - Lesser Agility - 22 Soul Dust'),
            s(185,200,'15x Enchant Bracer - Strength - 15 Vision Dust'))],
          'The 22 boot crafts are inferred from the source shopping-list alternative.'))
    add('enchanting','lotus','Oil or enchant',[[250,270]],'Lesser Mana Oil',
        o('strength','Enchant Bracer - Greater Strength',[b(250,270,s(250,270,'20x Enchant Bracer - Greater Strength - 20 Dream Dust, 40 Lesser Nether Essence',True))],
          'Annora teaches this. Minimum craft count only: the source provides no estimate; allow extra materials.'))
    add('enchanting','finish','Final skill point',[[299,300]],'Runed Arcanite Rod',
        o('shield','One more Greater Stamina shield enchant',[b(299,300,s(299,300,'1x Enchant Shield - Greater Stamina - 6 Dream Dust',True))],
          'Source suggests one more shield instead if you do not need the rod yet. Minimum estimate; skill-up is not guaranteed.'))
    add('engineering','silver','Contacts or goggles',[[97,105]],'Silver Contact',
        o('goggles','Silver Contact, then Flying Tiger Goggles',[b(97,105,
            s(97,100,'3x Silver Contact - 3 Silver Bar'),
            s(100,105,'5x Flying Tiger Goggles - 30 Light Leather, 10 Tigerseye'))]))
    add('engineering','scope','Scope or powder',[[125,135]],'Standard Scope',
        o('powder','Heavy Blasting Powder',[b(125,135,s(125,135,'10x Heavy Blasting Powder - 10 Heavy Stone',True))],
          'Minimum craft count only: source gives no estimate for this alternate. Save the powder for later steps.'))
    add('leatherworking','light-hides','Early hide or leather path',[[30,40]],'Cured Light Hide',
        o('kits','Light Armor Kits',[b(30,40,s(30,40,'14x Light Armor Kit - 14 Light Leather'))],
          'The default pants at 70 still need 10 Cured Light Hides. Choose gloves at 70 to skip them.'))
    add('leatherworking','early-gloves','Pants or gloves',[[70,80]],'Embossed Leather Pants',
        o('gloves','Embossed Leather Gloves',[b(70,80,
            s(70,80,'14x Embossed Leather Gloves - 42 Light Leather, 28 Coarse Thread'))]))
    add('leatherworking','guardians','Gloves or harnesses',[[165,185]],'Guardian Gloves, then Barbaric Harness',
        o('gloves','Guardian Gloves',[b(165,185,
            s(165,185,'20x Guardian Gloves - 80 Heavy Leather, 20 Cured Heavy Hide, 20 Silken Thread'))],
          'Uses the guide’s ten orange crafts per ten points at 165-185.'),
        o('harness','Barbaric Harness',[b(165,185,
            s(165,185,'20x Barbaric Harness - 280 Heavy Leather, 40 Fine Thread, 20 Iron Buckle'))],
          'Start the harness early if you lack cured hides.'))
    add('leatherworking','shoes','Gauntlets or shoes',[[235,265]],'Wicked Leather Gauntlets',
        o('shoes','Blue Suede Shoes',[b(235,265,s(235,265,'36x Blue Suede Shoes - 288 Rugged Leather, 36 Blue Dye, 36 Rune Thread'))],
          'Requires the Blue Suede Shoes pattern.'),
        o('tooled-boots','Gauntlets, then Tooled Leather Boots',[b(235,265,
            s(235,240,'5x Wicked Leather Gauntlets - 40 Rugged Leather, 5 Black Dye, 5 Rune Thread'),
            s(240,265,'27x Tooled Leather Boots - 216 Rugged Leather, 27 Orange Dye, 27 Rune Thread'))],
          'Requires the Tooled Leather Boots pattern.'),
        o('headband','Gauntlets, then Wicked Leather Headband',[b(235,265,
            s(235,255,'20x Wicked Leather Gauntlets - 160 Rugged Leather, 20 Black Dye, 20 Rune Thread'),
            s(255,265,'10x Wicked Leather Headband - 120 Rugged Leather, 10 Black Dye, 10 Rune Thread'))],
          'Requires the Wicked Leather Headband pattern.'))
    add('leatherworking','finish','Finishing leatherwork',[[265,300]],'Runic Leather Headband',
        o('bracers','Headbands to 275, then Blue Suede Bracers',[b(265,300,
            s(265,275,'10x Runic Leather Headband - 140 Rugged Leather, 100 Runecloth, 10 Rune Thread'),
            s(275,300,'27x Blue Suede Bracers - 270 Rugged Leather, 27 Blue Dye, 27 Rune Thread'))],
          'Requires the Blue Suede Bracers pattern.'),
        o('hat','Headbands to 280, then Blue Suede Hat',[b(265,300,
            s(265,280,'15x Runic Leather Headband - 210 Rugged Leather, 150 Runecloth, 15 Rune Thread'),
            s(280,300,'20x Blue Suede Hat - 320 Rugged Leather, 80 Blue Dye, 20 Rune Thread'))],
          'Requires the hat pattern and a Sewing Machine placed by someone with Leatherworking 300. Buying a machine does not let you place it before 300.'),
        o('tooled-bracers','Headbands, then Tooled Leather Bracers',[b(265,300,
            s(265,270,'5x Runic Leather Headband - 70 Rugged Leather, 50 Runecloth, 5 Rune Thread'),
            s(270,300,'36x Tooled Leather Bracers - 360 Rugged Leather, 36 Orange Dye, 36 Rune Thread'))],
          'Requires the Tooled Leather Bracers pattern.'),
        o('shoulders','Blue Suede Shoulders, then Headbands',[b(265,300,
            s(265,290,'31x Blue Suede Shoulders - 310 Rugged Leather, 62 Blue Dye, 31 Rune Thread'),
            s(290,300,'27x Runic Leather Headband - 378 Rugged Leather, 270 Runecloth, 27 Rune Thread'))],
          'Requires the Blue Suede Shoulders pattern.'),
        o('wicked-belt','Headbands, then Wicked Leather Belt',[b(265,300,
            s(265,295,'36x Runic Leather Headband - 504 Rugged Leather, 360 Runecloth, 36 Rune Thread'),
            s(295,300,'7x Wicked Leather Belt - 98 Rugged Leather, 14 Black Dye, 14 Rune Thread'))],
          'Requires the Wicked Leather Belt pattern.'),
        o('wicked-headband','Wicked Leather Headbands, then Runic Headbands',[b(265,300,
            s(265,275,'10x Wicked Leather Headband - 120 Rugged Leather, 10 Black Dye, 10 Rune Thread'),
            s(275,300,'39x Runic Leather Headband - 546 Rugged Leather, 390 Runecloth, 39 Rune Thread'))],
          'Requires the Wicked Leather Headband pattern.'))
    add('tailoring','bags','Bags or belts',[[215,225]],'Mageweave Bag',
        o('belts','Runecloth Belt',[b(215,225,s(215,225,'10x Runecloth Belt - 30 Bolt of Runecloth, 10 Rune Thread'))],
          'Requires Artisan Tailoring, even though this step is below 225.',35))
    add('tailoring','finish','Final tailoring recipe',[[280,300]],'Runecloth Shoulders',
        o('turban','Wizardweave Turban',[b(280,300,s(280,300,'58x Wizardweave Turban - 348 Bolt of Runecloth, 232 Dream Dust, 58 Star Ruby, 58 Rune Thread'))],
          'Requires a rare pattern; check availability before buying materials. Both 280-300 options depend on world-drop patterns.'))
    add('first-aid','starter','Bandages or potions',[[1,75]],'Linen bandages',
        o('potions','Minor Healing Potion',[b(1,75,s(1,75,'86x Minor Healing Potion - 86 Peacebloom, 86 Mild Spices, 86 Empty Vial'))],
          'Mild Spices: Cooking supply vendors. Empty Vial: Alchemy supply vendors.'))
    add('first-aid','journeyman','Bandages or poultice/potion path',[[90,150]],'Wool bandages',
        o('potions','Simple Poultice, then Healing Potion',[b(90,150,
            s(90,125,'54x Simple Poultice - 54 Spider Ichor, 54 Mild Spices, 54 Bottle of Dalaran Noir'),
            s(125,150,'31x Healing Potion - 31 Bruiseweed, 31 Hot Spices, 31 Leaded Vial'))],
          'Linked 90-150 path. Buy spices from Cooking suppliers, vials from Alchemy suppliers and Bottle of Dalaran Noir from barkeeps; use capital-city vendors for Hot Spices and Leaded Vials.'))

    add('first-aid','artisan','Bandages or healing potions',[[260,300]],'Runecloth bandages',
        o('potions','Runecloth Bandage, then Major Healing Potion',[b(260,300,
            s(260,275,'24x Runecloth Bandage - 24 Runecloth'),
            s(275,300,'30x Major Healing Potion - 30 Golden Sansam, 90 Soothing Spices, 30 Crystal Vial'))],
          'Bandage count is scaled from the guide. Potion manual: Pexmit in Mount Hyjal, the Auction House, or the Horde quest A Rest Without Pain.'))

    # Cooking offers several complete recipe rows at each skill band.
    lo,hi=1,50
    for el in soups['cooking'].find_all(['h2','h3','table']):
        if el.name!='table':
            match=re.search(r'(\d+)-(\d+)',el.get_text(' ',strip=True).replace('\u2060',''))
            if match: lo,hi=map(int,match.groups())
            continue
        rows=[r for r in el.select('tr') if r.find('td')]
        ancestor=el.find_parent('li',class_='route-step')
        if ancestor:
            match=re.fullmatch(r'(\d+)-(\d+)',ancestor.find('b',recursive=False).get_text(strip=True))
            if match: lo,hi=map(int,match.groups())
        opts=[]
        for row in rows:
            cells=row.find_all('td',recursive=False)
            if len(cells)!=3: continue
            food=cells[0].get_text(' ',strip=True)
            if not re.match(r'^\d+(?:-\d+)?x ',food): continue
            food=re.sub(r'^\d+-(\d+)x',r'\1x',food)
            mat=re.sub(r'\(.*?\)','',cells[1].get_text(' ',strip=True)).replace('x ',' ')
            mat=re.sub(r'\d+-(\d+) ',r'\1 ',mat)
            # A table cell can separate ingredients with <br> instead of commas.
            mat=re.sub(r'(?<=[A-Za-z])\s+(?=\d+\s)',', ',mat)
            r=recipe(food+' - '+mat)
            if not r or not r['spell']: raise ValueError(('Cooking alternate',food,mat))
            source=cells[2].get_text(' ',strip=True)
            faction='Horde' if '(Horde only)' in source else 'Alliance' if '(Alliance only)' in source else None
            # Two separate quest routes exist for Strider Stew; keep both factions.
            if '(Horde only)' in source and '(Alliance only)' in source: faction=None
            opts.append(o(str(r['spell']),r['name'],[b(lo,hi,{'from':lo,'to':hi,'recipes':[r]})],
                'Recipe source: '+source,1,faction))
        if len(opts)>1: add('cooking','recipe-'+str(lo),'Cooking recipe',[[lo,hi]],opts[0]['label'],*opts[1:])

    for group in groups.get('cooking',[]):
        if group['id']=='recipe-150':
            group['options'].append(o('catfish','Bristle Whisker Catfish',[b(150,175,
                s(150,175,'90x Bristle Whisker Catfish - 90 Raw Bristle Whisker Catfish'))],
                'Source estimates about 90; this recipe is green from 160.'))

    add('cooking','recipe-285','Cooking recipe',[[285,300]],'Nightfin Soup',
        o('redgill','Filet of Redgill',[b(285,300,
            s(285,300,'69x Filet of Redgill - 69 Raw Redgill'))],
            'Uses Raw Redgill. Buy the recipe from Kelsey Yance in Booty Bay.'))

    items.update({'Dense Grinding Stone':12644,'Iron Buckle':7071,'Cured Light Hide':4231,
        'Blue Power Crystal':11184,'Heart of Fire':7077,'Large Opal':12799,
        'Lesser Nether Essence':11174,'Truesilver Bar':6037,'Core of Earth':7075,
        'Cured Heavy Hide':4236,'Lesser Moonstone':1705,'Stonescale Oil':13423})
    return groups
