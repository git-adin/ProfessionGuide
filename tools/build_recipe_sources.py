"""Build a static acquisition catalog for guide recipes, never a runtime dependency.

Usage: python tools/build_recipe_sources.py --database /path/to/ForeverDB/Data
Requires development-only lupa. Guide overrides are reviewed facts in recipe_sources.json.
"""
from pathlib import Path
import argparse, json, sys
ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT.parent/'.tools'), str(ROOT/'.tools')]
from lupa.lua51 import LuaRuntime

def build(database,extra_roots=()):
    lua=LuaRuntime(unpack_returned_tuples=True)
    ns,db=lua.table(),lua.table()
    for file in ['Data.lua','Routes.lua']:
        lua.execute((ROOT/file).read_text(encoding='utf-8-sig'),'ProfessionGuide',ns)
    for file in ['Recipes.lua','Items.lua','NPCs.lua']:
        lua.execute((database/file).read_text(encoding='utf-8-sig'),'ForeverDB',db)
    lookup={int(r[1]):r for _,rows in db.recipes.items() for _,r in rows.items()}
    recipes={}
    def walk(table,slug):
        if table['spell'] and table['materials']: recipes[(slug,int(table['spell']))]=table['name']
        for _,value in table.items():
            if hasattr(value,'items'): walk(value,slug)
    for key in ['Guides','Alternates']:
        for slug,table in ns[key].items(): walk(table,slug)
    for root in extra_roots:
        extra=lua.table()
        for file in ['Data.lua','Routes.lua']:
            lua.execute((root/file).read_text(encoding='utf-8-sig'),'ProfessionGuide',extra)
        for key in ['Guides','Alternates']:
            for slug,table in extra[key].items(): walk(table,slug)
    overrides=json.loads((ROOT/'tools/recipe_sources.json').read_text(encoding='utf-8'))
    audit_path=ROOT/'tools/recipe_trainer_overrides.json'
    audited=json.loads(audit_path.read_text(encoding='utf-8')) if audit_path.exists() else {}
    contacts={}
    for _,row in db.npcs.items(): contacts[row[1]]=row
    result={}
    for (slug,spell),name in sorted(recipes.items()):
        row=lookup.get(spell); tag=row[10] if row else ''
        entry={'name':name,'kind':'Unknown','note':'Acquisition not yet verified. Check the recipe item or profession trainer.'}
        info=db.recipeInfo[spell]
        if tag in ['t','a'] or (info and info['tf']==1):
            automatic=tag=='a' and not (info and info['tf']==1)
            entry={'name':name,'kind':'Starting recipe' if automatic else 'Trainer',
                   'note':'Learned when you learn the profession.' if automatic else 'Visit a profession trainer. Higher recipes may require an Expert or Artisan trainer.'}
        elif tag.startswith('i'):
            item=int(tag[1:]); entry['itemID']=item
            entry['kind']='Recipe item'
            entry['note']='Learn from the recipe item. Its acquisition is not yet verified.'
        override={**audited.get(slug,{}).get(name,{}),**overrides.get(slug,{}).get(name,{})}
        if override: entry.update(override)
        entry['contacts']=[]
        for person in (override or {}).get('people',[]):
            npc=contacts.get(person['name']); contact=dict(person)
            if npc:
                # Only use NPC locations actually observed in Forever.
                if not person.get('noPin') and npc[7]==1 and npc[3] and npc[3]>0:
                    contact.update(map=npc[3],x=npc[4],y=npc[5])
                side={'A':'Alliance','H':'Horde'}.get(npc[6])
                if side: contact.setdefault('faction',side)
            entry['contacts'].append(contact)
        entry.pop('people',None)
        result.setdefault(slug,{})[spell]=entry
    def encode(value):
        if isinstance(value,str): return json.dumps(value,ensure_ascii=True)
        if isinstance(value,bool): return 'true' if value else 'false'
        if isinstance(value,(int,float)): return str(value)
        if isinstance(value,list): return '{'+','.join(encode(v) for v in value)+'}'
        return '{'+','.join('['+encode(k)+']='+encode(v) for k,v in value.items())+'}'
    header='-- SPDX-License-Identifier: GPL-3.0-or-later\n-- Generated acquisition facts, checked 2026-12-02. See SOURCES.md.\n-- Data: ForeverDB.net (https://foreverdb.net), build 1.60.1.71139.\nlocal _, ns = ...\n'
    lines=[header,'ns.RecipeSources={']
    for slug,entries in result.items():
        lines.append('['+encode(slug)+']={')
        lines.extend('['+str(spell)+']='+encode(entry)+',' for spell,entry in entries.items())
        lines.append('},')
    lines.append('}\n')
    (ROOT/'RecipeSourcesData.lua').write_text('\n'.join(lines),encoding='utf-8')
    print('Recipe sources:',sum(map(len,result.values())),'recipes in',len(result),'professions')

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--database',type=Path,required=True)
    parser.add_argument('--route-root',type=Path,action='append',default=[],help='Also cover recipes in another installed/release snapshot')
    args=parser.parse_args()
    build(args.database,args.route_root)
