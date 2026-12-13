"""Audit the acquisition catalog against cached Forever crafting guide sections.

Writes reviewed trainer recommendations separately from hand-maintained corrections.
Usage: python tools/audit_recipe_trainers.py --cache-dir PATH
Caches are fetched/read separately; this command has no network or game dependency.
Guide section recommendations are distinguished from explicit recipe exceptions.
"""
from pathlib import Path
import argparse, collections, hashlib, json, sys
ROOT=Path(__file__).resolve().parents[1]
sys.path[:0]=[str(ROOT.parent/'.tools'),str(ROOT/'.tools')]
from bs4 import BeautifulSoup
from lupa.lua51 import LuaRuntime

ORDER={'Apprentice':0,'Journeyman':1,'Expert':2,'Artisan':3}

def audit(cache):
    lua=LuaRuntime(unpack_returned_tuples=True);ns=lua.table()
    for file in ['Data.lua','Routes.lua','EarlyTrainers.lua','Trainers.lua','RecipeSourcesData.lua']:
        lua.execute((ROOT/file).read_text(encoding='utf-8-sig'),'ProfessionGuide',ns)
    manual=json.loads((ROOT/'tools/recipe_sources.json').read_text(encoding='utf-8'))
    overrides,report,hashes={},{},{}
    for slug,catalog in sorted(ns.RecipeSources.items()):
        path=cache/(slug+'.html');data=path.read_bytes();hashes[slug]=hashlib.sha256(data).hexdigest()
        soup=BeautifulSoup(data,'html.parser');stages={}
        for step in soup.select('.route-step'):
            heading=step.find_previous('h2')
            tier=heading.get_text(' ',strip=True).split(' ',1)[0] if heading else ''
            if tier not in ORDER:continue
            for a in step.select('a'):
                name=a.get_text(' ',strip=True)
                if name:stages.setdefault(name,set()).add(tier)
        report[slug]=[];overrides[slug]={}
        def people(tier):
            if tier in ['Apprentice','Journeyman']:
                stage=tier.lower()
                entries=[p for _,p in ns.EarlyTrainers[slug].items() if p['stage'] in [stage,'basic']]
            else:
                entries=[p for _,p in ns.Trainers[slug].items() if tier in p['role']]
            result=[]
            for p in entries:
                person={'name':p['name'],'location':p['location']}
                if p['name']=='Annora':person['noPin']=1
                if p['faction']:person['faction']=p['faction']
                result.append(person)
            return result
        for spell,record in sorted(catalog.items()):
            name,kind=record['name'],record['kind']
            row={'spell':spell,'name':name,'kind':kind,'url':ns.Guides[slug]['source']}
            if kind!='Trainer':
                row.update(status='not-trainer-taught',tier='Not applicable',evidence='Existing reviewed acquisition catalog; preserved')
                report[slug].append(row);continue
            choices=stages.get(name,set())
            tier=min(choices,key=lambda k:ORDER[k]) if choices else None
            evidence='Guide section recommendation; not an exhaustive per-NPC teaching list'
            # A rank book is not a recipe lesson. The guides explicitly direct these
            # recipes back to the regular profession trainer, before visiting the book vendor.
            if slug=='first-aid' and name=='Silk Bandage':
                tier='Journeyman';evidence='Explicit guide instruction: learn Silk Bandage before leaving the regular trainer'
            if slug=='cooking' and name=='Goblin Deviled Clams':
                tier='Journeyman';evidence='Explicit guide instruction: learn from a Cooking trainer; Expert Cookbook is the rank upgrade'
            if slug=='first-aid' and name in ['Heavy Mageweave Bandage','Runecloth Bandage','Heavy Runecloth Bandage']:
                tier='Artisan';evidence='Explicit guide instruction: Triage doctor teaches at 240, 260 and 290 respectively'
            if slug=='tailoring' and name=='Bolt of Mageweave':
                tier='Expert';evidence='Explicit guide exclusion of Journeyman trainers, corroborated by player observation'
            published=manual.get(slug,{}).get(name,{})
            if published.get('trainerEvidenceType')=='published-record':
                entry=dict(published)
                row.update(status='published-teacher-record',tier='Published recipe teachers',
                    evidence=published['trainerEvidence'],url=published['trainerEvidenceURL'])
            elif tier is None:
                entry={'trainerUnverified':1,'trainerEvidence':'Specific recipe teachers not established by current guide',
                    'note':'Client records identify this as trainer taught, but this recipe is not assigned to a trainer group in the current guide. Specific teachers are unverified; the directory below is a general reference.'}
                row.update(status='specific-trainer-unverified',tier='Unverified',evidence=entry['trainerEvidence'])
            else:
                contacts=people(tier)
                assert contacts,(slug,name,tier)
                entry={'trainerTier':tier,'trainerEvidence':evidence,'trainerRecommended':1,
                    'note':'The guide recommends '+tier+' '+ns.Professions[slug]['name']+' trainers for this recipe or part of the route. This is a recipe-teacher recommendation, not a requirement to buy that profession rank. Other trainers may also teach it.',
                    'people':contacts}
                if slug=='first-aid' and name=='Silk Bandage':
                    entry['note']='Learn Silk Bandage from your regular First Aid trainer before visiting the Expert book vendor. The book raises your skill cap; it does not teach this recipe.'
                elif slug=='cooking' and name=='Goblin Deviled Clams':
                    entry['note']='Learn Goblin Deviled Clams from a regular Cooking trainer. The Expert Cookbook raises your skill cap; its seller is not the recipe teacher.'
                elif slug=='enchanting' and tier=='Artisan':
                    entry['note']='The guide sends you to Annora inside Uldaman for these recipes. Expert trainers do not teach the trainer recipes from 230 onward. There is no verified outdoor pin for her dungeon location.'
                row.update(status='guide-recommended',tier=tier,evidence=evidence)
                if name in manual.get(slug,{}):
                    row['evidence']+='; explicit recipe override retained'
            overrides[slug][name]=entry
            report[slug].append(row)
    (ROOT/'tools/recipe_trainer_overrides.json').write_text(json.dumps(overrides,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
    output={'checked':'2026-12-04','sourceHashes':hashes,'recipes':report}
    (cache/'audit.json').write_text(json.dumps(output,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
    totals=collections.Counter(row['status'] for rows in report.values() for row in rows)
    lines=['# Recipe trainer audit - 2026-12-04','',
        'Scope: every recipe in the compiled source-guide acquisition catalog, including installed route alternates. Not every recipe in the game. Uninstalled market-route additions are reviewed separately below.',
        'Guide recommendations are not exhaustive proof of every NPC teaching every recipe. Explicit exceptions and player corrections take precedence. Rank-up requirements remain separate.', '',
        '| Profession | Recipes | Guide recommendations | Published teacher lists | Specific teacher unverified | Non-trainer sources |',
        '| --- | ---: | ---: | ---: | ---: | ---: |']
    for slug,rows in report.items():
        counts=collections.Counter(r['status'] for r in rows)
        lines.append(f"| {slug} | {len(rows)} | {counts['guide-recommended']} | {counts['published-teacher-record']} | {counts['specific-trainer-unverified']} | {counts['not-trainer-taught']} |")
    lines+=['','Important exceptions: Silk Bandage is learned from the regular First Aid trainer, not the Expert book vendor; Goblin Deviled Clams is learned from a Cooking trainer, not the Expert Cookbook seller. Triage doctors teach the three upper bandages. Annora is inside Uldaman and intentionally has no outdoor waypoint.',
        '','Trainer transition findings: Blacksmithing Expert recipes start in the 140 route; Engineering and Tailoring Artisan recipe sections start at 200; Leatherworking switches at 205; Blacksmithing Artisan starts at 210. These are recipe trainer changes, separate from the 150/225 profession caps.',
        '','Added missing guide contacts: Master Mycologist Shurome (Expert/Artisan Alchemy, Felwood) and Kaylaena Springwhisper (Artisan Engineering, Mount Hyjal).',
        '', 'Follow-up: Runed Copper Belt and Silver Rod now have published teacher-list assignments to Saru Steelfury (Horde) and Bengus Deepforge (Alliance). Minimum lesson skill is intentionally not asserted because source thresholds differ. These are published records, not a live character verification.',
        '- Runed Copper Belt: https://foreverdb.net/item/2857',
        '- Silver Rod: https://www.foreverdb.app/en/forever/items/6338/silver-rod','']
    for slug,rows in report.items():
        lines+=['## '+slug,'',f"Source: https://www.wow-professions.com/forever/{slug}-leveling-guide",'',
            '| Spell | Recipe | Acquisition | Recommended tier | Evidence status |','| ---: | --- | --- | --- | --- |']
        for r in rows:lines.append(f"| {r['spell']} | {r['name']} | {r['kind']} | {r['tier']} | {r['status']} |")
        lines.append('')
    market=ROOT/'MarketRoutes.lua'
    if market.exists():
        before={(slug,spell) for slug,rows in ns.RecipeSources.items() for spell in rows}
        lua.execute(market.read_text(encoding='utf-8-sig'),'ProfessionGuide',ns)
        lines+=['## Supplemental uninstalled market-route entries','',
            'These recipes belong to a concurrent feature outside this release. Trainer identities are explicitly unverified; recipe-item sources are retained without assuming a teacher. Existing reviewed acquisition records are not overwritten.','',
            '| Profession | Spell | Recipe | Acquisition | Audit result |','| --- | ---: | --- | --- | --- |']
        for slug,rows in sorted(ns.RecipeSources.items()):
            for spell,r in sorted(rows.items()):
                if (slug,spell) not in before:
                    result='Specific teacher unverified' if r['kind']=='Trainer' else 'Recipe item; acquisition location unverified'
                    lines.append(f"| {slug} | {spell} | {r['name']} | {r['kind']} | {result} |")
        lines.append('')
    (ROOT/'TRAINER_AUDIT.md').write_text('\n'.join(lines),encoding='utf-8')
    print('Audited',sum(map(len,report.values())),'recipes across',len(report),'professions:',dict(totals))

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('--cache-dir',type=Path,required=True)
    audit(parser.parse_args().cache_dir)
