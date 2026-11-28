"""Compile the pinned WoWSims Forever database into offline gear facts."""
import hashlib
import json
from pathlib import Path

root = Path('research/endgame')
db = json.loads((root / 'db.json').read_text())
commit = (root / 'commit.txt').read_text(encoding='utf-8-sig').strip()
slots = {1: 1, 2: 2, 3: 3, 4: 15, 5: 5, 6: 9, 7: 10, 8: 6, 9: 7, 10: 8, 11: 11, 12: 13, 13: 16, 14: 18}
locations = {1: 'HEAD', 2: 'NECK', 3: 'SHOULDER', 4: 'CLOAK', 5: 'CHEST', 6: 'WRIST', 7: 'HAND', 8: 'WAIST', 9: 'LEGS', 10: 'FEET', 11: 'FINGER', 12: 'TRINKET'}
stats = {0: 'STRENGTH', 1: 'AGILITY', 2: 'STAMINA', 3: 'INTELLECT', 4: 'SPELL_HEALING_DONE', 5: 'SPELL_DAMAGE_DONE', 13: 'SPIRIT', 14: 'ATTACK_POWER', 15: 'RANGED_ATTACK_POWER', 29: 'HEALTH', 30: 'MANA', 31: 'MANA_REGENERATION'}
zones = {x['id']: x['name'] for x in db['zones']}
npcs = {x['id']: x for x in db['npcs']}
factions = {x['id']: x['name'] for x in db['factions']}
items = []
quest_records = {}
rare_reference = json.loads((root / 'rares.json').read_text(encoding='utf8'))
rare_npcs = set(rare_reference['npcs'])
rare_names = set(rare_reference['names'])
for x in db['items']:
    level = x.get('reqLvl', 0)
    base = x.get('scalingOptions', {}).get('0')
    if x.get('phase') != 1 or not 1 <= level <= 60 or x.get('type') not in slots or not base or x.get('quality', 0) < 2:
        continue
    # Raid-only records await their content release. Keep mixed-source records.
    sources = [s for s in x.get('sources', []) if not s.get('drop', {}).get('difficulty') == 2]
    if x.get('sources') and not sources:
        continue
    slot = slots[x['type']]
    loc = 'INVTYPE_' + locations[x['type']] if x['type'] in locations else None
    if x['type'] == 13:
        weapon = x.get('weaponType')
        loc = {1: 'INVTYPE_WEAPONMAINHAND', 2: 'INVTYPE_WEAPON', 3: 'INVTYPE_WEAPONOFFHAND', 4: 'INVTYPE_2HWEAPON'}.get(x.get('handType'))
        if weapon == 5:
            loc = 'INVTYPE_HOLDABLE'
        if weapon == 7:
            loc = 'INVTYPE_SHIELD'
        if loc in ('INVTYPE_HOLDABLE', 'INVTYPE_SHIELD', 'INVTYPE_WEAPONOFFHAND'):
            slot = 17
    if x['type'] == 14:
        loc = 'INVTYPE_RELIC' if x.get('rangedWeaponType', 0) >= 6 else 'INVTYPE_THROWN' if x.get('rangedWeaponType') == 4 else 'INVTYPE_RANGED'
    if not loc:
        continue
    numeric = {'ITEM_MOD_' + stats[int(k)] + '_SHORT': v for k, v in base.get('stats', {}).items() if int(k) in stats and v}
    armor = sum(base.get('stats', {}).get(str(k), 0) for k in (27, 28, 38))
    if armor:
        numeric['RESISTANCE0_NAME'] = armor
    descriptions, quests, routes = [], [], []
    mode, effort = 'solo', 'purchase'
    for s in sources:
        first_label = len(descriptions)
        route = None
        if 'drop' in s:
            d = s['drop']; npc = npcs.get(d.get('npcId'), {})
            descriptions.append('Drop: ' + npc.get('name', d.get('otherName', 'unknown creature')) + ' / ' + zones.get(d.get('zoneId', npc.get('zoneId')), 'zone unknown'))
            if d.get('difficulty') == 1:
                mode, effort = 'group', 'dungeon'
            world = d.get('otherName', '').lower() == 'world drop'
            rare = d.get('npcId') in rare_npcs or npc.get('name', '').lower() in rare_names
            route = dict(kind='dungeons' if d.get('difficulty') == 1 else 'outdoor', rare=rare, world=world, npcID=d.get('npcId'))
        if 'quest' in s:
            q = s['quest']; quests.append(q['id'])
            quest_records[str(q['id'])] = dict(id=q['id'], name=q.get('name', str(q['id'])), previous=0,
                summary='Review ' + q.get('name', str(q['id'])) + ' and its reward choices in the live quest log.',
                faction={1: 'Alliance', 2: 'Horde'}.get(q.get('faction')), chainIncomplete=True,
                source='https://github.com/wowsims/forever/tree/' + commit,
                evidence='Client-derived reward source; prerequisites require QuestieDB or live verification.')
            descriptions.append('Quest: ' + q.get('name', str(q['id'])) + ' [' + str(q['id']) + ']')
            effort = 'quest'
            route = dict(kind='quests')
        if 'crafted' in s:
            descriptions.append('Crafted; recipe spell ' + str(s['crafted'].get('spellId', 'unknown')) + '; verify skill and profession requirements')
            effort = 'craft'
            route = dict(kind='crafting')
        if 'soldBy' in s:
            descriptions.append('Vendor: ' + s['soldBy'].get('npcName', 'unknown') + '; verify stock, currency and prerequisites')
            route = dict(kind='vendors')
        if 'rep' in s:
            r = s['rep']; descriptions.append('Reputation: ' + factions.get(r.get('repFactionId'), str(r.get('repFactionId'))) + '; standing tier ' + str(r.get('repLevel', 'unknown')))
            route = dict(kind='vendors')
        if 'pvp' in s:
            descriptions.append('PvP reward; verify rank / reputation and availability')
            route = dict(kind='pvp')
        if route:
            route['label'] = '; '.join(descriptions[first_label:])
            routes.append(route)
    if not routes:
        routes.append(dict(kind='unknown', label='Acquisition source unclassified; verify in game before travel.'))
    source_factions = []
    for s in sources:
        if 'quest' in s: source_factions.append(s['quest'].get('faction', 0))
        elif 'soldBy' in s: source_factions.append(s['soldBy'].get('faction', 0))
        elif 'rep' in s: source_factions.append(s['rep'].get('factionId', 0))
        else: source_factions.append(0)
    restriction = x.get('factionRestriction', 0)
    if not restriction and source_factions and len(set(source_factions)) == 1:
        restriction = source_factions[0]
    items.append(dict(id=x['id'], name=x['name'], slot=slot, min=level, max=60,
                      sourceMinLevel=level, sourceEquipLoc=loc, equipLoc=loc, sourceStats=numeric,
                      confirmed=True, randomSuffix=bool(x.get('randomSuffixOptions')), questIDs=sorted(set(quests)),
                      questID=quests[0] if len(set(quests)) == 1 else None,
                      classIDs=x.get('classAllowlist', []), armorType=x.get('armorType', 0),
                      weaponType=x.get('weaponType', 0), handType=x.get('handType', 0),
                      rangedType=x.get('rangedWeaponType', 0), faction={1: 'Alliance', 2: 'Horde'}.get(restriction),
                      mode=mode, effort=effort, materials='', acquisitionRoutes=routes, sourceKnown=bool(descriptions), acquire='; '.join(descriptions) or 'Acquisition source incomplete; verify in game before travel.',
                      source='https://github.com/wowsims/forever/tree/' + commit,
                      levelNote='Client-derived wear level ' + str(level) + '; base variant only. Procs, set bonuses, secondary ratings and weapon DPS are outside the planner stat estimate.',
                      endgame=True))

def lua(value):
    if value is None: return 'nil'
    if isinstance(value, bool): return str(value).lower()
    if isinstance(value, str): return json.dumps(value, ensure_ascii=False)
    if isinstance(value, list): return '{' + ','.join(map(lua, value)) + '}'
    if isinstance(value, dict): return '{' + ','.join('[' + lua(k) + ']=' + lua(v) for k, v in value.items()) + '}'
    return str(value)

data = dict(reviewed='2026-11-25', commit=commit, items=items, quests=quest_records)
Path('RuinousForeverPlanner/EndgameData.lua').write_text('local _,P=...\nP.EndgameData=' + lua(data) + '\n', encoding='utf8')
Path('RuinousForeverPlanner/RareSourceData.lua').write_text('local _,P=...\nP.RareSourceData=' + lua(rare_reference) + '\n', encoding='utf8')
Path('RuinousForeverPlanner/WOWSIMS-LICENSE.txt').write_bytes((root / 'LICENSE').read_bytes())
manifest = dict(reviewed=data['reviewed'], commit=commit, items=len(items),
                sha256=hashlib.sha256((root / 'db.json').read_bytes()).hexdigest(),
                source='https://github.com/wowsims/forever', phase=1, minLevel=31, maxLevel=60,
                limits='Base variants only. Raid-only and unknown-phase records excluded. Source presence does not verify live acquisition. Stat estimates omit procs, set effects, secondary ratings and weapon DPS.')
(root / 'manifest.json').write_text(json.dumps(manifest, indent=2))
print(json.dumps(manifest, indent=2))
