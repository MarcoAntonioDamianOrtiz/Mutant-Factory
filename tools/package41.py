"""Genera comandos de Studio para actualizar v0.40.0 por etapas."""
from pathlib import Path
import subprocess,difflib
base='542771dc922c99bd5013bacefff9cff29cbca0a9'
root=Path('studio/v041')
root.mkdir(exist_ok=True)
names=['Bases','Eventos','Limites','Equipo','Inventario']
def group(name,i):
    if name=='FactoryHUD':
        return 1 if 500<i<620 else 2 if 620<=i<700 else 5
    if name=='Factory':
        return 2 if i<50 or i>900 else 3 if i<100 or 440<i<490 else 5
    if name=='ProfileCodec': return 5 if 190<i<210 else 4
    if name=='CreatureMotion':return 5 if i<100 else 2
    if name=='GardenMotion':return 5 if i<190 else 2
    if name=='World':return 1 if i<425 else 3
    return {'Showroom':1,'Gallery':1,'Weather':2,'AtmosphereFX':2,'Progression':2,'Bounds':3,'GameState':5,'PrototypeTests':5,'LockerView':4,'GearCatalog':4,'Combat':4,'EquipmentBar':4,'LabExperience':4}[name]
def digest(s):
    n=0
    for b in s.encode():n=(n*31+b)%2147483647
    return n
def git(*args):return subprocess.check_output(['git',*args]).decode()
preamble="""-- Mutant Factory 0.40.0 a 0.41.0. Pegar toda esta sección en la barra de comandos de Studio en modo edición.
assert(not game:GetService("RunService"):IsRunning(),"Detén la prueba primero")
local editor=game:GetService("ScriptEditorService")
local server=game.ServerScriptService.MutantFactoryServer
local shared=game.ReplicatedStorage.MutantFactoryShared
local client=game.StarterPlayer.StarterPlayerScripts.MutantFactoryClient
local queue={}
local function check(s)
    local n=0
    for i=1,#s do n=(n*31+s:byte(i))%2147483647 end
    return n
end
local function patch(folder,name,before,after,final,edits)
    local obj=folder:FindFirstChild(name)
    local src=if obj then editor:GetEditorSource(obj):gsub("\\r\\n","\\n") else ""
    local mark=check(src)
    if mark==after or mark==final then return end
    assert(mark==before and (obj or before==0),"Versión distinta en "..name..". Revisa las secciones anteriores.")
    local result=src
    for _,op in edits do
        result=result:sub(1,op[1])..op[3]:sub(2)..result:sub(op[2]+1)
    end
    assert(check(result)==after,"Texto incompleto en "..name)
    table.insert(queue,function()
        if not obj then
            obj=Instance.new("ModuleScript");obj.Name=name;obj.Source=result;obj.Parent=folder
        else
            editor:UpdateSourceAsync(obj,function(now)
                assert(now:gsub("\\r\\n","\\n")==src,"Cambio simultáneo en "..name)
                return result
            end)
        end
    end)
end
"""
out=[preamble for _ in names]
for f in git('diff',base,'--name-only','--','src').splitlines():
    name=Path(f).name.split('.')[0]
    dest=f.split('/')[1]
    a=git('show',base+':'+f) if git('ls-tree',base,'--',f) else ''
    b=Path(f).read_text(encoding='utf8')
    aa=a.splitlines(True);bb=b.splitlines(True)
    changes=[]
    for op,i,j,k,l in difflib.SequenceMatcher(None,aa,bb,autojunk=False).get_opcodes():
        if op!='equal':changes.append((group(name,i),i,j,''.join(bb[k:l])))
    cur=a
    for n in range(1,6):
        edits=[]
        prior=cur
        for sec,i,j,s in reversed(changes):
            if sec!=n:continue
            start=len(''.join(aa[:i]))+sum(len(r)-len(''.join(aa[u:v])) for q,u,v,r in changes if q<n and u<i)
            end=start+len(''.join(aa[i:j]))
            assert cur[start:end]==''.join(aa[i:j])
            edits.append('{%d,%d,[====[X%s]====]},'%(len(cur[:start].encode()),len(cur[:end].encode()),s))
            cur=cur[:start]+s+cur[end:]
        if edits:
            out[n-1]+='patch(%s,"%s",%d,%d,%d,{\n%s\n})\n'%(dest,name,digest(prior),digest(cur),digest(b),'\n'.join(edits))
    assert cur==b,f
for i,label in enumerate(names):
    code=out[i]+'for _,apply in queue do apply() end\nprint("Sección '+str(i+1)+' · '+label+' lista",#queue)\n'
    (root/f'{i+1}_{label}.luau').write_bytes(code.encode())
