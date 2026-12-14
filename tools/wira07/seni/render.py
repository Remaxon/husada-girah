from wira import *
import cv2
from numba import njit
from PIL import Image, ImageDraw,ImageFont
# Proyeksi ortografis dan uji kedalaman per sampel
@njit
def fill(t,labels,w,h):
 depth=np.full((h,w),-1e7)
 ix=np.zeros((h,w),np.int32)
 for j in range(t.shape[0]):
  a,b,c=t[j,0],t[j,1],t[j,2]
  dx=b[0]-a[0];dy=b[1]-a[1];ex=c[0]-a[0];ey=c[1]-a[1]
  det=dx*ey-dy*ex
  if abs(det)<.000001:continue
  for y in range(max(0,int(min(a[1],b[1],c[1]))),min(h,int(max(a[1],b[1],c[1]))+1)):
   for x in range(max(0,int(min(a[0],b[0],c[0]))),min(w,int(max(a[0],b[0],c[0]))+1)):
    u=((x+.5-a[0])*ey-(y+.5-a[1])*ex)/det
    v=((y+.5-a[1])*dx-(x+.5-a[0])*dy)/det
    if u>=-1e-8 and v>=-1e-8 and u+v<=1.0000001:
     z=a[2]*(1-u-v)+b[2]*u+c[2]*v
     if z>depth[y,x]:
      depth[y,x]=z;ix[y,x]=j+1
 return ix,depth
def rgb(h):return tuple(bytes.fromhex(h))
def matrix(e,yaw):
 a=rad(yaw);b=rad(e)
 return np.array([[1,0,0],[0,-sin(b),-cos(b)],[0,-cos(b),sin(b)]])@np.array([[cos(a),-sin(a),0],[sin(a),cos(a),0],[0,0,1]])
groups=['bg']+list(dict.fromkeys([g for g,c,p,f in shapes]))
labels=np.array([0]+[groups.index(g) for g,c,p,f in shapes for _ in f],np.uint8)
tris=np.concatenate([p[f] for g,c,p,f in shapes])
base=np.concatenate([np.tile(rgb(c),(len(f),1)) for g,c,p,f in shapes])
def disk(n):
 return cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(n*2+1,)*2)
def draw(e,yaw,pts):
 T=matrix(e,yaw);t=(pts@T.T)[faces]
 nn=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]);nn/=np.maximum(1e-6,np.linalg.norm(nn,axis=1)[:,None])
 nn*=np.where(nn[:,2:]<0,-1,1)
 light=nn@unit(np.array([-.65,-.85,.38]))
 mul=np.where(light<.03,.54,np.where(light<.38,.78,np.where(light>.88,1.13,1)))[:,None]
 pal=np.vstack(([0,0,0],np.clip(base*mul+np.where(mul<.7,np.array([9,-1,5]),0),0,255))).astype('uint8')
 k=.86;t=t*k+np.array([256,502 if e==28 else 422,0])
 ix,d=fill(t,labels,512,640)
 tag=labels[ix];m=(tag>0).astype('uint8');b=pal[ix]
 edges=np.zeros_like(m)
 for dim in [0,1]:
  near=np.roll(tag,1,axis=dim);z=np.roll(d,1,axis=dim)
  edges|=((m>0)&(near>0)&((tag!=near)|(abs(z-d)>24))&((abs(z-d)>5)|np.isin(tag,[groups.index(n) for n in ['pita','kiri','lengan','selendang','tali','bahu','ikat','anyaman','sanggul']]))).astype('uint8')
 b[cv2.dilate(edges,disk(1))>0]=rgb(ink)
 outside=cv2.dilate(m,disk(4));b[(outside>0)&(m==0)]=rgb(ink)
 arr=np.dstack((b,outside*255))
 y,x=np.where(outside)

 if min(x.min(),512-x.max(),y.min(),640-y.max())<=2: raise ValueError((e,yaw,x.min(),x.max(),y.min(),y.max()))
 small=cv2.resize(arr,(256,320),interpolation=cv2.INTER_AREA)
 a=small[:,:,3]
 edge=(a<255)&(a>0)
 small[edge,:3]=np.clip(small[edge,:3]*255./a[edge,None],0,255)
 return small
from pathlib import Path
import sys,os,hashlib
root=Path(__file__).parent
out=Path(os.environ.get('WIRA_OUT',root))
def save(path,data):
 if not cv2.imwrite(str(path),cv2.cvtColor(data,cv2.COLOR_RGBA2BGRA),[cv2.IMWRITE_PNG_COMPRESSION,4]):raise IOError(path)
if __name__=='__main__':
 if 'uji' in sys.argv:
  save(out/'pose.png',np.vstack([np.hstack([draw(e,a,pose(act,t)) for a in [0,45,90,135,180]]) for e,act,t in [(28,'diam',0),(55,'diam',0),(55,'jalan',.6),(55,'lari',.48)]]))
 else:
  stats={}
  for e in [28,55]:
   for act,n in [('diam',8),('jalan',16),('lari',16)]:
    data=np.empty((8,320,n,256,4),np.uint8)
    dims=[]; hashes=set()
    for i in range(n):
     pts=pose(act,i/n)
     for row in range(8):
      tile=draw(e,row*45,pts)
      data[row,:,i]=tile
      y,x=np.where(tile[:,:,3]>127)
      dims.append([row,i,int(np.ptp(x)+1),int(np.ptp(y)+1),int(y.min()),int(y.max())])
      hashes.add(hashlib.sha256(tile.tobytes()).digest())
    name=f'{act}-{e}'
    assert len(hashes)==8*n
    stats[name]=dims
    print(name,len(hashes),'frames',np.min(dims,0),np.max(dims,0),flush=True)
    save(root/(name+'.png'),data.reshape((8*320,n*256,4)))
  (root/'ukuran.json').write_text(json.dumps(stats))

