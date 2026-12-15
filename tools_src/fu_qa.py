#!/usr/bin/env python3
"""FU QA: tris/size/extensions/embedded/shared URI, 44 GLB."""
import json, struct, os, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def info(p):
    d = open(p, 'rb').read(); ln = struct.unpack('<I', d[12:16])[0]
    j = json.loads(d[20:20+ln])
    t = sum(j['accessors'][pr['indices']]['count']//3 if 'indices' in pr
            else j['accessors'][pr['attributes']['POSITION']]['count']//3
            for m in j.get('meshes', []) for pr in m['primitives'])
    emb = sum(1 for i in j.get('images', []) if 'bufferView' in i)
    uris = [i.get('uri', '') for i in j.get('images', [])]
    bad = [u for u in uris if not (u.startswith('shared_tex/') or
           u.startswith('../models_v03/shared_tex/'))]
    missing = []
    for u in uris:
        full = os.path.normpath(os.path.join(os.path.dirname(p), u))
        if not os.path.exists(full):
            missing.append(u)
    # FC: COLOR_0 nongrey = exporter rainbow bug, fail
    off=20+ln; bln=struct.unpack('<I',d[off:off+4])[0]; buf=d[off+8:off+8+bln]
    nongrey=0
    for m in j.get('meshes',[]):
        for pr in m['primitives']:
            if 'COLOR_0' not in pr['attributes']: continue
            a=j['accessors'][pr['attributes']['COLOR_0']]
            bv=j['bufferViews'][a['bufferView']]
            comp={5121:('B',1),5123:('H',2),5126:('f',4)}[a['componentType']]
            s=bv.get('byteOffset',0)+a.get('byteOffset',0)
            nc={'VEC3':3,'VEC4':4}[a['type']]; st=bv.get('byteStride',comp[1]*nc)
            for i in range(a['count']):
                v=struct.unpack('<'+str(nc)+comp[0],buf[s+i*st:s+i*st+comp[1]*nc])
                nongrey += not(v[0]==v[1]==v[2])
    return t, os.path.getsize(p), j.get('extensionsRequired'), emb, bad, missing, nongrey
guns = ['gun_m4a1_world','gun_ak47_world','gun_mp5_world','gun_scarl_world',
        'gun_bolt_rifle_ph','gun_awm_world','gun_lmg','gun_ridge_world',
        'gun_kite_world','gun_hornet_world','gun_pistol_world',
        'gun_pump_world','gun_crossbow_world']
fails = 0; n = 0
for g in guns:
    for suf, dir_ in [('L0','models_v03'),('lod1','models_v10'),('lod2','models_v10')]:
        p = os.path.join(ROOT, 'project/assets', dir_,
                         g + ('' if suf == 'L0' else '_' + suf) + '.glb')
        t, s, e, emb, bad, missing, ng = info(p); n += 1
        print(g, suf, t, s, 'ext', e, 'emb', emb, 'baduri', bad, 'missing', missing, 'nongrey', ng)
        fails += bool(e or emb or bad or missing or ng)
for a in ['red_dot','scope_2x','scope_4x','scope_8x','ext_mag']:
    p = os.path.join(ROOT, 'project/assets/models_v07', f'attach_{a}.glb')
    t, s, e, emb, bad, missing, ng = info(p); n += 1
    print('attach', a, t, s, 'ext', e, 'emb', emb, 'baduri', bad, 'missing', missing, 'nongrey', ng)
    fails += bool(e or emb or bad or missing or ng)
d = os.path.join(ROOT, 'project/assets/models_v03/shared_tex')
files = [f for f in os.listdir(d) if os.path.isfile(os.path.join(d, f))
         and not f.endswith('.import')]
print('shared', len(files), sum(os.path.getsize(os.path.join(d, f)) for f in files))
print('GLB count', n, 'fails', fails)
sys.exit(1 if fails else 0)
