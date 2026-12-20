"""Bake orthographic character sprites from an articulated figure and the project's costume sheets.
Run from repository root with Python, Pillow, NumPy and Numba. Coordinates are lateral, forward, up.
"""
from pathlib import Path
import math
import sys
import numpy as np
from PIL import Image, ImageFilter
from numba import njit

ART = Path("assets/stage01/girah")
CONCEPTS = Path("assets/characters/concept")
COUNT = 24
SIZE = 128
AA = 2
TAU = 2 * math.pi
ANGLES = np.arange(20) * TAU / 20
CIRCLE = np.stack([np.sin(ANGLES), np.cos(ANGLES)], axis=1)
SKIN = (195, 132, 89)
INK = (45, 32, 40)
BRONZE = (205, 155, 78)
CLOTH = (132, 53, 35)

def vec(x, y, z):
    return np.array([x,y,z], dtype=float)

def unit(v):
    return v / max(1e-8, np.linalg.norm(v))

def ring_faces(rows):
    ring = len(ANGLES)
    indices = np.arange((rows-1)*ring)
    nxt = indices//ring*ring + (indices+1)%ring
    return np.concatenate([np.stack([indices,nxt,indices+ring],axis=1),
                           np.stack([nxt,nxt+ring,indices+ring],axis=1)])

@njit
def paint(vertices, indices, uv, shades, colors, paper, pixels, depth):
    for i, tri in enumerate(indices):
        a,b,c = vertices[tri[0]],vertices[tri[1]],vertices[tri[2]]
        den = (b[1]-c[1])*(a[0]-c[0])+(c[0]-b[0])*(a[1]-c[1])
        if abs(den)<0.0001:
            continue
        for y in range(max(0,int(min(a[1],b[1],c[1]))),min(len(depth),int(max(a[1],b[1],c[1]))+1)):
            for x in range(max(0,int(min(a[0],b[0],c[0]))),min(len(depth),int(max(a[0],b[0],c[0]))+1)):
                u=((b[1]-c[1])*(x+.5-c[0])+(c[0]-b[0])*(y+.5-c[1]))/den
                v=((c[1]-a[1])*(x+.5-c[0])+(a[0]-c[0])*(y+.5-c[1]))/den
                w=1-u-v
                if min(u,v,w)<-.00001:
                    continue
                z=u*a[2]+v*b[2]+w*c[2]
                if z<=depth[y,x]:
                    continue
                depth[y,x]=z
                for k in range(3):
                    val=colors[i,k]
                    if uv[tri[0],0]>=0:
                        tx=int(u*uv[tri[0],0]+v*uv[tri[1],0]+w*uv[tri[2],0])
                        ty=int(u*uv[tri[0],1]+v*uv[tri[1],1]+w*uv[tri[2],1])
                        # Edge of the printed turnaround can contain cream paper.
                        if paper[ty,tx,0] < 224 or paper[ty,tx,2] < 175:
                            val=paper[ty,tx,k]
                    pixels[y,x,k]=min(255,max(0,val*shades[i]))
                pixels[y,x,3]=255

class Figure:
    def __init__(self, direction, paper):
        heading = direction*math.pi/4
        self.angle = math.atan2(math.sin(heading),math.cos(heading)/.50)
        self.cs,self.sn=math.cos(self.angle),math.sin(self.angle)
        self.parts=[]
        self.paper=paper

    def surface(self, points, color, uv=None):
        rows=len(points)
        p=np.reshape(points,(-1,3))
        if uv is None:
            uv=np.full((len(p),2),-1.)
        faces=ring_faces(rows)
        self.parts.append((p,faces,uv.reshape(-1,2),color))

    def form(self, base, profile, color, yaw=0, lean=0, sample=None):
        # Each ring describes a distinct anatomical cross-section.
        pts=[]; coords=[]
        for h,width,thick,offset in profile:
            x=CIRCLE[:,0]*width
            f=CIRCLE[:,1]*thick+offset
            pts.append(np.stack([base[0]+x*math.cos(yaw)+f*math.sin(yaw),
                                 base[1]+f*math.cos(yaw)-x*math.sin(yaw)+h*lean,
                                 np.full(len(x),base[2]+h)],axis=1))
            if sample:
                coords.append(sample(h,x,f))
        self.surface(pts,color,np.array(coords) if sample else None)

    def limb(self, start, end, profile, color):
        axis=end-start
        lateral=unit(np.cross(unit(axis),vec(0,1,0)))
        if lateral[0]<0:
            lateral=-lateral
        other=unit(np.cross(axis,lateral))
        points=[start+t*axis + CIRCLE[:,0,None]*r*lateral + CIRCLE[:,1,None]*d*other
                for t,r,d in profile]
        self.surface(points,color)

    def render(self):
        p=np.concatenate([part[0] for part in self.parts])
        offset=0; triangles=[]; tints=[]; textures=[]
        for pts,faces,uv,col in self.parts:
            triangles.append(faces+offset)
            tints.append(np.tile(col,(len(faces),1)))
            textures.append(uv)
            offset+=len(pts)
        indices=np.concatenate(triangles)
        horizontal=p[:,0]*self.cs+p[:,1]*self.sn
        forward=p[:,1]*self.cs-p[:,0]*self.sn
        projected=np.stack([(64+horizontal)*AA,(92+.50*forward-.866*p[:,2])*AA,
                             .866*forward+.50*p[:,2]],axis=1)
        # Faces are lit in screen space, with a broad warm key from upper left.
        v=np.stack([horizontal,forward,p[:,2]],axis=1)[indices]
        n=np.cross(v[:,1]-v[:,0],v[:,2]-v[:,0])
        n/=np.maximum(np.linalg.norm(n,axis=1)[:,None],1e-9)
        n*=np.where(n@np.array([0,.866,.5])<0,-1,1)[:,None]
        light=.78+.31*np.maximum(0,n@np.array([-.48,.36,.8]))
        pixels=np.zeros((SIZE*AA,SIZE*AA,4),dtype=np.uint8)
        depth=np.full(pixels.shape[:2],-1e6)
        paint(projected,indices,np.concatenate(textures),light,np.concatenate(tints).astype(float),
              self.paper,pixels,depth)
        im=Image.fromarray(pixels)
        border=Image.new("RGBA",im.size,INK)
        border.putalpha(im.getchannel("A").filter(ImageFilter.MaxFilter(3)))
        border.alpha_composite(im)
        return border.resize((SIZE,SIZE),Image.Resampling.LANCZOS)

def joint(root,tip,a,b,pole):
    # Two-bone IK keeps the supporting sole at its prescribed ground point.
    delta=tip-root
    direction=unit(delta)
    dist=min(np.linalg.norm(delta),a+b-.001)
    along=(a*a-b*b+dist*dist)/(2*dist)
    bend=unit(pole-direction*np.dot(pole,direction))
    return root+direction*along+bend*math.sqrt(max(0,a*a-along*along))

def sole(phase, stride, support, lift):
    if phase<support:
        return stride*(support/2-phase),0
    u=(phase-support)/(1-support)
    # Hermite swing matches the stance velocity on both sides of contact.
    sweep=u*u*(3-2*u)
    return stride*(-support/2+sweep-(1-support)*u),lift*math.sin(math.pi*u)**1.4

def image_patch(cx,half,top,bottom,height,width):
    def sample(h,x,f):
        return np.stack([cx+half*x/width,np.full(len(x),bottom-(bottom-top)*h/height)],axis=1)
    return sample

def pose(name,direction,gait,frame,paper,energy=1.0):
    fig=Figure(direction,paper)
    warrior=name=="bahula"
    idle=gait=="idle"; run=gait=="sprint"
    t=frame/(8 if idle else COUNT); ang=t*TAU
    sine=math.sin(ang)*energy; turn=math.cos(ang)*energy
    stance=0 if idle else (.36 if run else .52)
    stride=0 if idle else (147 if run else 98)
    width=7.0 if warrior else 5.0
    # Double support lowers the pelvis. Flight in the run lifts it.
    rest_height=48.0 if warrior else 48.8
    height=rest_height if idle else rest_height+(39-rest_height if run else 42-rest_height)*energy
    root=vec((0 if idle else 1.3*sine),0,height+(0.34*sine if idle else -(2.2 if run else 1.35)*math.sin(2*ang)*energy))
    hips=.10*sine if not idle else -.035
    shoulders=-hips*1.6
    lean=.025+energy*(.195 if run else (.04 if not idle else 0))
    front=fig.cs>=0
    base_x=(188 if warrior else 171) if front else (464 if warrior else 481)
    knees=[]
    for side in [-1,1]:
        phase=(t+(0 if side==1 else .5))%1
        step,lift=(side*(2 if warrior else 1),0) if idle else sole(phase,stride,stance,17 if run else 9)
        step=step*energy+side*(2 if warrior else 1)*(1-energy)
        lift*=energy
        foot=vec(side*(width+1.6),step,2.7+lift)
        pitch=0.0
        if not idle:
            if phase<stance:
                pitch=.23*max(0,1-phase/.10)-.48*max(0,1-(stance-phase)/.13)
            else:
                swing=(phase-stance)/(1-stance)
                pitch=-.48*math.cos(math.pi*swing)+.23*math.sin(math.pi*swing)
        pitch*=energy
        pivot=vec(0,-2.6 if pitch>0 else 7.0,-2.4)
        c,s=math.cos(pitch),math.sin(pitch)
        ankle_rotation=np.array([[1,0,0],[0,c,-s],[0,s,c]])
        ankle=foot+pivot-ankle_rotation@pivot
        hip=root+vec(side*width,-side*width*hips,0)
        knee=joint(hip,ankle,24.8,24,vec(side*.08,1,0))
        knees.append(knee)
        fig.limb(hip,knee,[(0,5.4,5.7),(.32,5.3,5.5),(.84,3.5,3.7),(1,3.25,3.5)],(69,54,51) if warrior else (132,117,99))
        fig.form(knee,[(-3,1.3,1.6,0),(-1,3.3,3.6,0),(1,3.5,3.6,0),(3,1.4,1.6,0)],(69,54,51) if warrior else SKIN)
        fig.limb(knee,ankle,[(0,3.65,3.9),(.27,4.0,4.3),(.56,3.2,3.3),(.96,2,2),(1,2.1,2.1)],SKIN)
        if warrior:
            fig.limb(knee,ankle,[(0,4.4,4.6),(.26,4.9,4.9),(.34,4.0,4.2)],(74,56,52))
        fig.form(foot, [(-2.4,2.65,5.0,2.2),(-1.5,3.0,5.5,2.4),(.5,2.65,4.7,2.1),(2.1,1.9,2,0)], SKIN)
        points=fig.parts[-1][0]
        points[:]=(points-foot-pivot)@ankle_rotation.T + foot+pivot
    skirt=(118,64,43) if warrior else (211,193,152)
    length=18 if warrior else 25
    rings=[]; texture=[]
    # Let the hem bridge the two bent thighs. The rear panel follows half a beat behind.
    for u in [1,.96,.72,.43,.18,0]:
        side=CIRCLE[:,0]
        body_depth=CIRCLE[:,1]
        leg_mix=np.clip(.5+.78*side,0,1)
        knee_forward=knees[0][1]*(1-leg_mix)+knees[1][1]*leg_mix
        folds=np.cos(ANGLES*9+.6)*u*.85
        lateral=side*(9.4+4.0*u+folds)
        radius=6.4+2.3*u+folds
        forward=body_depth*radius+knee_forward*u*(.65 if warrior else .96)
        height=root[2]+5-u*length+u*(np.abs(knee_forward)*.15+side*1.9)
        rings.append(np.stack([root[0]+lateral,root[1]+forward,height],axis=1))
        texture.append(np.stack([base_x+side*49,np.full(len(side),360+u*(123 if warrior else 215))],axis=1))
    fig.surface(rings,skirt,np.array(texture))
    torso=root+vec(0,0,2)
    chest=13.0 if warrior else 10.9
    fig.form(torso,[(0,8,5.5,0),(5,8.8,5.8,0),(11,9.1,6,0),(19,chest,7.2,.6),
                    (24,chest+.6,6,.1),(26,9.2,4.9,0),(27,4.2,3.6,0)],
             SKIN,shoulders,lean,image_patch(base_x,53 if warrior else 44,184,322,27,chest+1))
    fig.form(root,[(1,8.9,6.1,0),(2.7,9.3,6.4,0),(5,9,6.1,0),(6.2,8.7,5.9,0)],(77,53,42) if warrior else (197,181,140),hips)
    # Shoulder opposite the leading foot rotates forward; elbows fold higher in sprint.
    for side in [-1,1]:
        shoulder=torso+vec(side*chest,-side*chest*shoulders+24*lean,23)
        swing=0 if idle else side*turn
        hand=shoulder+vec(side*(3.1 if warrior else 2.1),
                          (3 if idle else 3-swing*(15 if run else 10)),
                          -27+(8*energy if run else 0)+abs(swing)*(3 if not idle else 0))
        rest_weight=1.0 if idle else 1.0-energy
        if side==1:
            # Wira cups the satchel; Bahula keeps his wrist above the hilt.
            hand+=rest_weight*vec(-6,5,10 if warrior else 8)
        else:
            hand+=rest_weight*vec(-1,-1,2)
        elbow=joint(shoulder,hand,14.5,14,vec(side*.16,-1,-.5))
        fig.limb(shoulder,elbow,[(0,2,2),(.11,4.5,4.5),(.35,4.2,4.2),(.68,3.4,3.8),(1,2.8,2.8)],SKIN)
        fig.limb(elbow,hand,[(0,2.7,2.7),(.24,3.3,3.3),(.70,2.35,2.65),(1,1.9,2.0)],SKIN)
        fig.limb(elbow,hand,[(.68,2.65,2.9),(.76 if not warrior else .94,2.4,2.65)],BRONZE if warrior else INK)
        if warrior:
            fig.limb(shoulder,elbow,[(.38,4.5,4.7),(.51,4.2,4.4)],BRONZE)
        fig.form(hand,[(-4.8,1,1,1),(-3.7,2.15,2.25,1),(-1,2.35,2.5,.6),(1,1.85,2,0)],SKIN)
        fig.limb(hand+vec(-side,1,0),hand+vec(-2.3*side,2,-2.5),[(0,.85,1.1),(.7,1,1),(1,.5,.6)],SKIN)
    neck=torso+vec(0,27*lean,25)
    fig.form(neck,[(0,3.8,3.4,0),(5,3.7,3.9,0),(6,3.4,3.5,0)],SKIN)
    head=neck+vec(0,.5,4)
    # Face landmarks sampled from the corresponding orthographic concept view.
    side_view=direction in (2,6)
    if side_view:
        center=748 if warrior else 768
        facing=-1 if warrior else 1
        def face_uv(h,x,f):
            return np.stack([center+f*facing*5.6,np.full(len(x),(156 if warrior else 159)-h*6.1)],axis=1)
    else:
        center=(205 if warrior else 170) if front else (465 if warrior else 481)
        face_uv=image_patch(center,37,51,158,17,6.8)
    fig.form(head,[(0,2.2,3,1),(2,4.4,4.4,1),(5,5.8,5.5,.6),(8.6,6.35,6.35,.5),
                   (12,6.7,6,.2),(15,6.3,5.8,0),(17,4.8,4.7,0),(17.7,0,0,0)],SKIN,sample=face_uv)
    fig.form(head+vec(0,6.1,5.6),[(0,1.35,1.3,.15),(1.25,1.4,1.65,.6),(4.1,.5,.7,0)],SKIN)
    for side in (-1,1):
        fig.form(head+vec(side*5.95,0,6),[(0,.5,.8,0),(1.8,1,1.35,0),(3.8,.65,1.2,0)],SKIN)
    ink=(46,36,40)
    fig.form(head,[(11.5,6.7,6.05,0),(13.6,7,6.4,-.15),(16.8,5.7,5.6,-.35),(18.1,1.4,2,-.5)],ink)
    fig.form(head,[(11.3,6.7,6.2,0),(12.2,7.05,6.5,0),(13.4,6.9,6.4,0)],(147,79,54) if warrior else (88,68,78))
    if warrior:
        fig.form(head+vec(0,-2.2,17),[(0,2.9,2.8,0),(2.2,3.9,3.7,0),(4.8,3.2,3,0),(6.2,1,1,0)],ink)
        fig.form(head+vec(0,-4.5,-7),[(0,2,.7,0),(4,5,1.6,0),(15,6,2,0),(19,4.4,2,0)],ink)
    else:
        for side in [-1,1]:
            fig.limb(head+vec(0,-5,11),head+vec(side*5,-8,4+side),[(0,1.7,1.5),(.65,2,1.2),(1,.2,.2)],ink)
    lag=math.sin(ang-.65)*(1.7*energy if not idle else .25)
    if warrior:
        sheath=root+vec(9,-3.8,5)
        end=sheath+vec(6,-5+lag,-20)
        fig.limb(sheath,end,[(0,2.2,2.6),(.12,1.9,2),(.96,1.05,1.35),(1,.4,.4)],(124,73,39))
        fig.limb(sheath+vec(-2,0,2),sheath+vec(2,0,2),[(0,1.8,2),(.5,2.2,2.3),(1,1.4,1.6)],BRONZE)
        fig.limb(sheath,sheath+vec(-2.8,0,8.2),[(0,1,1.3),(.7,1.6,1.6),(1,.9,1.2)],(75,46,34))
    else:
        bag=root+vec(11.5,3.5+lag,-4)
        fig.limb(torso+vec(-8,5+24*lean,25),bag,[(0,1.1,1),(.58,1.25,1),(1,1,1)],(91,60,41))
        fig.form(bag,[(-4,2.4,2.4,0),(-2,4.4,4.2,0),(5,4.8,4.6,0),(7,4.5,4.6,0)],(182,133,71))
        fig.form(bag,[(5,4.9,4.7,0),(6,4.9,4.7,0)],(119,84,48))
        for i in [-1,0,1]:
            fig.limb(bag+vec(i,0,5),bag+vec(i*4.5,1,13-abs(i)*2),[(0,.7,.6),(.52,1.8,1.1),(1,.1,.1)],(105+i*12,144+i*12,69))
    return fig.render()

def bake(name):
    paper=np.asarray(Image.open(CONCEPTS/f"{name}_concept_sheet.jpg").convert("RGB"))
    sheet=Image.new("RGBA",(SIZE*COUNT,SIZE*32))
    for state,gait in enumerate(("idle","walk","sprint")):
        for direction in range(8):
            for frame in range(8 if state==0 else COUNT):
                tile=pose(name,direction,gait,frame,paper)
                sheet.paste(tile,(frame*SIZE,(state*8+direction)*SIZE))
    # Six starting foot phases, each with four progressively settled silhouettes.
    for direction in range(8):
        for phase in range(6):
            for k,energy in enumerate((.82,.52,.22,.05)):
                tile=pose(name,direction,"sprint",phase*4,paper,energy)
                sheet.paste(tile,((phase*4+k)*SIZE,(24+direction)*SIZE))
    sheet.save(ART/name/"gerak.png")

if __name__=="__main__":
    for actor in sys.argv[1:] or ["wira","bahula"]:
        bake(actor)
