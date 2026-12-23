"""Offline byte and geometry checks for the Blender-produced deliverables."""
from pathlib import Path
import json
import struct

ROOT=Path(__file__).resolve().parents[1]
SOURCE=ROOT/'assets/source/mutants';EXPORT=ROOT/'assets/export/mutants'

def read_glb(path):
    raw=path.read_bytes();magic,ver,length=struct.unpack_from('<4sII',raw)
    assert magic==b'glTF' and ver==2 and length==len(raw),path
    size,kind=struct.unpack_from('<I4s',raw,12);assert kind==b'JSON'
    doc=json.loads(raw[20:20+size]);assert doc['asset']['version']=='2.0'
    accessors=doc['accessors'];triangles=0
    for mesh in doc['meshes']:
        for prim in mesh['primitives']:
            assert prim.get('mode',4)==4 and 'POSITION' in prim['attributes'] and 'NORMAL' in prim['attributes']
            count=accessors[prim['indices']]['count'] if 'indices' in prim else accessors[prim['attributes']['POSITION']]['count']
            assert count%3==0;triangles+=count//3
            assert 'material' in prim and 0<=prim['material']<len(doc['materials'])
    return doc,triangles

def main():
    design=json.loads((SOURCE/'design.json').read_text(encoding='utf8'));report=json.loads((SOURCE/'mesh_report.json').read_text(encoding='utf8'))
    assert len(design['modules'])==len(report['modules'])==28
    total=0
    for d,r in zip(design['modules'],report['modules']):
        i=d['index'];path=EXPORT/f'p{i:02}.glb';doc,triangles=read_glb(path)
        assert r['index']==i and r['nonManifoldEdges']==0 and triangles==r['triangles'] and 0<triangles<=20000
        assert path.stat().st_size==r['bytes'] and len(doc['meshes'])==1 and not doc.get('animations')
        assert all(b>0 for b in r['boundsMeters'])
        total+=triangles
    starter,triangles=read_glb(EXPORT/'Drac_Starter_Idle.glb')
    assert triangles==sum(x['triangles'] for x in report['modules'][:4])
    anims=starter.get('animations',[]);assert len(anims)==4 and all(a['channels'] for a in anims)
    durations=[]
    for animation in anims:
        for sampler in animation['samplers']:
            acc=starter['accessors'][sampler['input']];durations.append(acc['max'][0]-acc['min'][0])
    assert all(3.9<=duration<=4.1 for duration in durations),durations
    blend=(SOURCE/'MutantFactory_Modular.blend').read_bytes();assert len(blend)>100000
    print(f'PASS: 28 static GLBs, {total:,} triangles; max {report["maxModuleTriangles"]:,}; no nonmanifold edges reported; starter idle {len(anims)} tracks, {max(durations):.2f} sec; {len(blend):,} byte .blend')

if __name__=='__main__':main()
