"""Build Ratna's gameplay mesh from the original rigid rig. Requires NumPy.
Coordinates are glTF metres, Y up, +Z faces the player.
"""
import json
import struct
from math import sin, cos, pi
from pathlib import Path

import numpy as np

folder = Path(__file__).resolve().parents[2] / "assets/stage3_3d/karakter"
raw = (folder / "ratna_manggali_p1.glb").read_bytes()
size = struct.unpack_from("<I", raw, 12)[0]
doc = json.loads(raw[20:20+size])
binary = raw[28+size:]
views = doc["bufferViews"]
accessors = doc["accessors"]
materials = doc["materials"]
for name, rgb in [("M_Ratna_Simpul", [.87,.68,.44]), ("M_Ratna_Bibir", [.36,.08,.07])]:
    materials.append(dict(name=name, pbrMetallicRoughness=dict(
        baseColorFactor=rgb+[1], metallicFactor=0, roughnessFactor=1)))

# Group details on the same bone and material, including the flower petals.
parts = {}
def grid(rings, bone, mat, mask=1., hem=False):
    pts, tris, colors, uv = parts.setdefault((bone, mat), ([], [], [], []))
    n = len(rings[0])
    for k, ring in enumerate(rings):
        base = len(pts)
        for j, p in enumerate(ring):
            pts.append(p)
            colors.append([mask,mask,mask,1])
            uv.append([j/(n-1),p[1]-.06] if hem else [0,0])
            if k and j:
                i = base+j
                tris.extend([(i-n-1,i-n,i),(i-n-1,i,i-1)])

def lathe(rows, bone, mat, n=20, mask=1., pleats=0, hem=False):
    rings=[]
    for y,rx,rz,z in rows:
        ring=[]
        for j in range(n+1):
            a=2*pi*j/n
            r=1+pleats*(cos(12*a)+.32*sin(6*a))*(1.1-y)
            ring.append((rx*r*sin(a),y,z+rz*r*cos(a)))
        rings.append(ring)
    grid(rings,bone,mat,mask,hem)

def oval(c,r,bone,mat,n=12,mask=.5,tilt=0):
    rings=[]
    for h in np.linspace(-pi/2+.001,pi/2-.001,max(6,n//2+1)):
        ring=[]
        for t in np.linspace(0,2*pi,n+1):
            x,y,z=r[0]*cos(h)*sin(t),r[1]*sin(h),r[2]*cos(h)*cos(t)
            ring.append((c[0]+x*cos(tilt)-y*sin(tilt), c[1]+x*sin(tilt)+y*cos(tilt), c[2]+z))
        rings.append(ring)
    grid(rings,bone,mat,mask)

def sweep(path,bone,mat,n=10,mask=.5,axis=(0,0,1)):
    rings=[]
    xyz=np.array(path)[:,:3]
    for i,(p,row) in enumerate(zip(xyz,path)):
        tangent=xyz[min(len(path)-1,i+1)]-xyz[max(i-1,0)]
        tangent/=np.linalg.norm(tangent)
        u=np.cross(tangent,axis)
        u/=np.linalg.norm(u)
        v=np.cross(u,tangent)
        rings.append([p+u*row[3]*sin(a)+v*row[4]*cos(a) for a in np.linspace(0,2*pi,n+1)])
    grid(rings,bone,mat,mask)

# Fitted violet wrap, softly pleated ankle-length skirt and front wiron.
lathe([(.06,.002,.002,0),(.06,.252,.22,0),(.095,.256,.22,0),(.31,.223,.186,0),
       (.52,.197,.17,.006),(.73,.211,.172,0),(.82,.207,.166,0),(.94,.157,.127,0),
       (.98,.151,.124,0)],1,1,48,1,.055,True)
sweep([(.016,.058,.241,.063,.014),(.014,.32,.202,.055,.015),(.012,.54,.183,.046,.012),
       (.019,.78,.17,.038,.012),(.035,.94,.126,.036,.012)],1,8,12,.25)
lathe([(.916,.169,.132,0),(.994,.155,.127,.003),(1.095,.174,.14,.012),
       (1.174,.193,.159,.017),(1.22,.195,.155,.013),(1.275,.185,.13,.004),
       (1.284,.173,.12,.004)],2,1,28)
lathe([(.89,.188,.153,0),(.922,.179,.15,0),(.966,.17,.142,0),(.975,.159,.132,0)],2,9,28)
oval((.066,.934,.15),(.058,.045,.037),2,9,12,.6,-.3)
for side in [-1,1]:
    sweep([(.066,.925,.16,.029,.018),(.09+.02*side,.837,.194,.031,.015),
           (.11+.04*side,.719+.04*side,.193,.033,.009)],2,9)
# Shaped collarbones and neck, gold torque with a lozenge pendant.
lathe([(1.208,.17,.118,.007),(1.268,.181,.116,.003),(1.31,.211,.105,0),
       (1.362,.184,.083,0),(1.393,.084,.071,0),(1.42,.058,.061,0),
       (1.499,.061,.063,0)],2,0,24)
for s in [-1,1]:
    sweep([(0,1.305,.118,.008,.008),(.076*s,1.319,.102,.008,.008),
           (.108*s,1.363,.073,.008,.008),(.088*s,1.389,.015,.008,.008),
           (.065*s,1.40,-.045,.008,.008),(0,1.40,-.073,.008,.008)],2,5,8,.1)
oval((0,1.305,.118),(.063,.025,.012),2,5,10,.2)
# Keep the original shoulder pivots and gesture. Contour the elbows, palms and thumbs.
for s,bone in [(-1,3),(1,4)]:
    oval((s*.083,.04,.045),(.052,.041,.108),0,0)
    sweep([(s*.19,1.37,0,.003,.003),(s*.19,1.356,0,.048,.047),
           (s*.201,1.317,0,.064,.064),(s*.212,1.278,0,.06,.056),
           (s*.231,1.175,.024,.048,.05),(s*.243,1.104,.046,.041,.042),
           (s*.242,1.07,.064,.043,.044),(s*.22,.985,.124,.032,.031),
           (s*.205,.946,.151,.027,.025),(s*.193,.911,.181,.03,.039),
           (s*.175,.885,.209,.021,.031),(s*.17,.878,.218,.003,.003)],bone,0,14,.84)
    oval((s*.17,.924,.163),(.014,.033,.016),bone,0,10,.25,-s*.4)
    sweep([(s*.21,.952,.15,.033,.031),(s*.214,.966,.14,.034,.032)],bone,5,12,.2)
# The diagonal sash hugs the wrap across the chest and continues around the back.
sweep([(-.225,1.216,-.045,.05,.023),(-.176,1.125,-.105,.055,.023),
       (-.152,1.026,-.08,.054,.02),(-.158,.996,.015,.046,.031),
       (-.134,1.014,.099,.054,.029),(-.063,1.062,.155,.055,.02),
       (.018,1.127,.185,.057,.018),(.089,1.195,.164,.056,.021),
       (.148,1.268,.103,.046,.028),(.153,1.286,.01,.044,.029),
       (.106,1.226,-.119,.054,.018),(0,1.159,-.147,.055,.018),
       (-.145,1.083,-.108,.052,.018),(-.22,1.209,-.05,.054,.022)],2,7,12,.6)
# A folded, slanted edge and two woven bands follow the original scarf bone.
scarf=[]
for y,x,z,width in [(.49,-.342,-.03,.087),(.507,-.34,-.031,.087),(.529,-.335,-.04,.087),
                    (.54,-.333,-.044,.086),(.63,-.301,-.064,.078),(.78,-.278,-.089,.071),
                    (.94,-.275,-.086,.068),(1.1,-.24,-.068,.054),(1.25,-.197,-.05,.053),
                    (1.272,-.194,-.05,.003)]:
    row=[]
    for a in np.linspace(0,2*pi,33):
        across=sin(a)
        row.append((x+width*across,y+.38*across*max(0,.70-y),
                    z+.018*cos(a)+.016*sin(5*across)+.021*across))
    scarf.append(row)
for i in range(len(scarf)-1):
    grid(scarf[i:i+2],7,5 if i in [0,2] else 7,.45)
# Face, dark upper lids, brows, mouth, ears and stud earrings.
lathe([(1.422,.007,.018,.068),(1.44,.059,.07,.047),(1.478,.095,.099,.023),
       (1.54,.122,.122,.014),(1.587,.128,.127,.008),(1.646,.122,.119,.004),
       (1.70,.087,.092,.001),(1.725,.005,.008,0)],5,0,24)
oval((0,1.556,.131),(.019,.027,.019),5,0,10,.12)
oval((0,1.504,.133),(.032,.006,.005),5,10,12,0)
for s in [-1,1]:
    oval((s*.119,1.548,.008),(.021,.036,.025),5,0)
    oval((s*.134,1.524,.023),(.014,.014,.014),5,5,10,.1)
    oval((s*.05,1.58,.126),(.027,.012,.009),5,2,12,0,s*.12)
    oval((s*.047,1.58,.134),(.012,.013,.004),5,3,10,0)
    for y in [1.59,1.609]:
        sweep([(s*.022,y,.137,.002,.003),(s*.053,y+.005,.131,.005,.005),
               (s*.084,y+.004,.11,.002,.003)],5,6,6,0)
# Swept hairline with curved locks gathered into a low, flowered bun.
cap=[]
for f in np.linspace(0,1,13):
    row=[]
    for a in np.linspace(0,2*pi,41):
        h=(1-f)*(-.38+.81*cos(a)+.07*sin(3*a)+.13*cos(2*a))+f*1.57
        row.append((.146*cos(h)*sin(a),1.596+.169*sin(h),-.021+.165*cos(h)*cos(a)))
    cap.append(row)
grid(cap,5,6,.95)
for s in [-1,1]:
    sweep([(-.042,1.695,.107,.01,.012),(.021*s,1.719+.015*s,.094,.026,.029),
           (.089*s,1.699+.018*s,.076,.035,.033),(.131*s,1.651+.012*s,.028,.036,.032),
           (.13*s,1.622,-.053,.032,.027),(.089*s,1.59,-.15,.027,.022),
           (.044*s,1.573,-.189,.009,.009)],5,6,14,.32,axis=(0,1,0))
    sweep([(.108*s,1.65,.079,.02,.018),(.119*s,1.606,.061,.017,.015),
           (.117*s,1.546,.056,.003,.003)],5,6,10,.2)
    sweep([(-.044,1.699,.111,.004,.007),(.044*s,1.691+.018*s,.113,.016,.012),
           (.087*s,1.663+.012*s,.092,.016,.012),(.102*s,1.625,.081,.003,.004)],5,6,10,.18)
oval((0,1.548,-.174),(.134,.11,.109),6,6,24,.8)
sweep([(-.164,1.56,-.18,.004,.005),(.148,1.639,-.162,.008,.008)],6,5)
for s in [-1,1]:
    for j in range(3):
        x,y,z=s*(.104+.022*j),1.628-.02*j,-.185+.033*j
        for k in range(5):
            t=2*pi*k/5
            oval((x+.016*sin(t),y+.014*cos(t),z-.012*cos(t)),(.012,.013,.013),6,4,8,0)
        oval((x,y+.006,z+.006),(.009,.009,.01),6,5,8,0)

# Repack the geometry streams. Leave all animation and inverse-bind data byte-identical.
def stream(data, dtype, layout, bounds=False):
    a=np.asarray(data,dtype=dtype)
    offset=len(binary_out)
    binary_out.extend(a.tobytes())
    binary_out.extend(b'\0' * (-len(binary_out)%4))
    views.append(dict(buffer=0,byteOffset=offset,byteLength=a.nbytes))
    item=dict(bufferView=len(views)-1,componentType={'f':5126,'H':5123,'B':5121}[dtype],
              count=len(a),type=layout)
    if bounds:
        item.update(min=a.min(axis=0).tolist(),max=a.max(axis=0).tolist())
    accessors.append(item)
    return len(accessors)-1

original={}
obsolete=set()
for mesh in doc['meshes']:
    prim=mesh['primitives'][0]
    obsolete.update(prim['attributes'].values())
    obsolete.add(prim['indices'])
    acc=accessors[prim['attributes']['JOINTS_0']]
    joint=binary[views[acc['bufferView']]['byteOffset']]
    original[(joint,prim['material'])]=mesh
    mesh['primitives'].clear()

# Preserve the original joint and animation streams, even when interleaved.
assert all(a['bufferView']==i for i,a in enumerate(accessors))
binary_out=bytearray()
for i in sorted(set(range(len(views))) - obsolete):
    view=views[i]
    offset=view['byteOffset']
    view['byteOffset']=len(binary_out)
    binary_out.extend(binary[offset:offset+view['byteLength']])
    binary_out.extend(b'\0' * (-len(binary_out)%4))

for (bone,mat),(verts,tris,colors,uv) in parts.items():
    # A few original parts share a joint and material. Export one surface per group.
    dest=original.get((bone,mat)) or original[(bone,7 if bone==7 else 0)]
    pts=np.asarray(verts)
    faces=np.asarray(tris)
    a,b,c=pts[faces].transpose(1,0,2)
    cross=np.cross(b-a,c-a)
    _,weld=np.unique(pts.round(6),axis=0,return_inverse=True)
    weld=weld.ravel()
    normals=np.zeros_like(pts)
    for ix in faces.T:
        np.add.at(normals,weld[ix],cross)
    normals=normals[weld]
    normals/=np.maximum(np.linalg.norm(normals,axis=1,keepdims=True),1e-12)
    assert np.isfinite(normals).all()
    attrs=dict(POSITION=stream(pts,'f','VEC3',True),NORMAL=stream(normals,'f','VEC3'),
               COLOR_0=stream(colors,'f','VEC4'),JOINTS_0=stream([[bone,0,0,0]]*len(pts),'B','VEC4'),
               WEIGHTS_0=stream([[1,0,0,0]]*len(pts),'f','VEC4'))
    if bone==1 and mat==1:
        attrs['TEXCOORD_0']=stream(uv,'f','VEC2')
    dest['primitives'].append(dict(attributes=attrs,indices=stream(faces.flatten(),'H','SCALAR'),material=mat))
# Drop the source mesh accessors and remap the surviving streams.
keep=sorted(set(range(len(views))) - obsolete)
remap={old:new for new,old in enumerate(keep)}
for skin in doc['skins']:
    skin['inverseBindMatrices']=remap[skin['inverseBindMatrices']]
for clip in doc['animations']:
    for sampler in clip['samplers']:
        for field in ['input','output']:
            sampler[field]=remap[sampler[field]]
for mesh in doc['meshes']:
    assert mesh['primitives'],mesh['name']
    for prim in mesh['primitives']:
        prim['indices']=remap[prim['indices']]
        for key in prim['attributes']:
            prim['attributes'][key]=remap[prim['attributes'][key]]
accessors[:]=[accessors[i] for i in keep]
views[:]=[views[i] for i in keep]
for acc in accessors:
    acc['bufferView']=remap[acc['bufferView']]
doc['buffers'][0]['byteLength']=len(binary_out)
js=json.dumps(doc,separators=(',',':')).encode()
js+=b' '*(-len(js)%4)
out=struct.pack('<4sIII4s',b'glTF',2,28+len(js)+len(binary_out),len(js),b'JSON')+js
out+=struct.pack('<I4s',len(binary_out),b'BIN\0')+binary_out
(folder/'ratna_manggali_p2.glb').write_bytes(out)
print(len(out),'bytes',sum(len(p[1]) for p in parts.values()),'triangles')

