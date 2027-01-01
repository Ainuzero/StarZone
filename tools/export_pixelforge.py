#!/usr/bin/env python3
"""Ekspor subset lapisan PixelForge (animasi jalan) ke aset Godot.
Pemakaian: python3 export_pixelforge.py <folder PixelForge> <root proyek Godot>"""
import json, re, base64, sys, glob, os
src, dst = sys.argv[1], sys.argv[2]
s = open(f'{src}/app/data.js').read(); D = json.loads(s[s.index('=')+1:].rstrip().rstrip(';'))
S = {}
for f in glob.glob(f'{src}/app/c[0-9]*.js'):
    t = open(f).read(); S.update(json.loads(t[t.index(',')+1:t.rindex(')')]))
fix = open(f'{src}/app/credfix.js').read(); FIX = json.loads(fix[fix.index('=')+1:].rstrip().rstrip(';'))
PICK = {
 'body': ['body'],
 'head_male': ['heads_human_male','heads_human_male_plump','heads_human_male_gaunt'],
 'head_female': ['heads_human_female','heads_human_female_small'],
 'head_alien': ['heads_orc_male','heads_orc_female','heads_wolf_male','heads_wolf_female','heads_goblin'],
 'hair': ['hair_afro','hair_bob','hair_plain','hair_buzzcut','hair_longhawk','hair_dreadlocks_short','hair_ponytail','hair_long','hair_pixie','hair_messy1','hair_bangsshort','hair_curly_short'],
 'shirt': ['torso_clothes_longsleeve','torso_clothes_longsleeve2_polo','torso_clothes_longsleeve_formal','torso_clothes_shortsleeve','torso_clothes_longsleeve2_vneck','torso_clothes_vest'],
 'pants': ['legs_pants','legs_pants2','legs_formal','legs_cuffed'],
 'shoes': ['feet_boots_basic','feet_boots_fold','feet_shoes_basic'],
}
os.makedirs(f'{dst}/assets/npc/layers', exist_ok=True)
items, credits, missing = {}, {}, []
for slot, keys in PICK.items():
    for k in keys:
        it = D['items'].get(k)
        if not it or 'def' in it: missing.append(k); continue
        entry = {'slot': slot, 'mat': it.get('m'), 'base': it.get('b'), 'layers': []}
        for n, l in enumerate(it['l']):
            lay = {'z': l['z']}
            for sex in ('male','female'):
                if sex not in l or 'walk' not in l[sex]: continue
                i = l[sex]['walk']; uri, cred = S[str(i)][0], S[str(i)][1:]
                name = f'{i}.png'
                open(f'{dst}/assets/npc/layers/{name}','wb').write(base64.b64decode(uri.split(',',1)[1]))
                lay[sex] = name
                c = cred[0] if len(cred) == 1 else cred
                if isinstance(c, str) and c in FIX: c = FIX[c]
                credits[name] = {'item': k, 'kredit': c}
            entry['layers'].append(lay)
        if any(('male' in l or 'female' in l) for l in entry['layers']): items[k] = entry
        else: missing.append(k)
ramps = {m: D['ramps'][m] for m in {v['mat'] for v in items.values() if v['mat']}}
json.dump({'items': items, 'ramps': ramps}, open(f'{dst}/assets/npc/catalog.json','w'))
json.dump(credits, open(f'{dst}/assets/npc/credits.json','w'), ensure_ascii=False, indent=1)
print('item', len(items), 'berkas', len(credits), 'hilang', missing)
print(list(credits.values())[:2])
