"""Offline regression check for the world kit exports. No dependencies."""
import json
import math
import struct
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
SOURCE=ROOT/'assets/source/world'
EXPORT=ROOT/'assets/export/world'
design=json.loads((SOURCE/'world_design.json').read_text(encoding='utf8'))
report=json.loads((SOURCE/'mesh_report.json').read_text(encoding='utf8'))
assert set(design['assets'])=={r['asset'] for r in report['assets']}
assert (SOURCE/'MutantFactory_WorldKit.blend').stat().st_size>1000
assert len(report['assets'])==9
total=0
for asset in report['assets']:
    path=EXPORT/(asset['asset']+'.glb');raw=path.read_bytes()
    assert struct.unpack_from('<4sII',raw,0)==(b'glTF',2,len(raw))
    assert len(raw)==asset['bytes'] and len(raw)<20_000_000
    length,kind=struct.unpack_from('<I4s',raw,12);assert kind==b'JSON'
    doc=json.loads(raw[20:20+length])
    assert len(doc['meshes'])==asset['meshes']==len(design['assets'][asset['asset']])
    assert not doc.get('images') and not doc.get('animations')
    tris=0
    for mesh in doc['meshes']:
        mesh_tris=0
        for p in mesh['primitives']:
            assert p.get('mode',4)==4 and 'NORMAL' in p['attributes'] and 'POSITION' in p['attributes']
            accessor=doc['accessors'][p['indices']];assert accessor['count']%3==0
            mesh_tris+=accessor['count']//3
            material=doc['materials'][p['material']]['pbrMetallicRoughness']
            assert all(math.isfinite(x) and 0<=x<=1 for x in material.get('baseColorFactor',[1,1,1,1]))
        assert 0<mesh_tris<20000
        tris+=mesh_tris
    assert tris==asset['triangles'] and asset['nonManifoldEdges']==0
    assert all(math.isfinite(x) and x>0 for x in asset['boundsMeters'])
    total+=tris
    print(f"PASS {asset['asset']}: {asset['meshes']} meshes, {tris} triangles")
assert total==report['totalTriangles']
print(f'PASS {len(report["assets"])} world models, {total} triangles')
