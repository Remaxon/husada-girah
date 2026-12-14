# Wira • uji elevasi kamera ortografis. +X kiri anatomis, wajah ke -Y.
import numpy as np, math as M, json
from math import sin,cos,pi,radians as rad
shapes=[]
def mesh(g,c,p,f):
 shapes.append((g,c,np.array(p,float),np.array(f,int)))
def lathe(g,c,rs,n=32,fx=None):
 p=[]; f=[]
 for j,(z,x,y,w,d) in enumerate(rs):
  for i in range(n):
   a=i*2*pi/n
   X,Y,Z=x+w*sin(a),y-d*cos(a),z
   p.append(fx(X,Y,Z,a) if fx else (X,Y,Z))
   if j:
    k=j*n+i; l=j*n+(i+1)%n
    f.extend(((k-n,l-n,l),(k-n,l,k)))
 for i in range(1,n-1):
  k=len(p)-n;f.extend(((0,i+1,i),(k,k+i,k+i+1)))
 mesh(g,c,p,f)
def oval(g,c,o,r,n=20):
 x,y,z=o;w,d,h=r
 lathe(g,c,[(z-h*cos(t),x,y,max(.05,w*sin(t)),max(.05,d*sin(t))) for t in np.linspace(0,pi,15)],n)
def unit(x):return x/(np.linalg.norm(x)+1e-10)
def cord(g,c,points,r,n=12):
 pp=np.array(points,float);p=[];f=[];a=np.array([0,-1.,0])
 for j,o in enumerate(pp):
  t=unit(pp[min(j+1,len(pp)-1)]-pp[max(0,j-1)])
  if abs(a@t)>.96:a=np.eye(3)[np.argmin(abs(t))]
  b=unit(np.cross(t,a));a=np.cross(b,t)
  s=r[j] if type(r)==list else r
  for i in range(n):
   th=2*pi*i/n;p.append(o+s*(a*cos(th)+b*sin(th)))
   if j:
    k=j*n+i;l=j*n+(i+1)%n
    f.extend(((k-n,l-n,l),(k-n,l,k)))
 for i in range(1,n-1):
  k=len(p)-n;f.extend(((0,i+1,i),(k,k+i,k+i+1)))
 mesh(g,c,p,f)
skin='da8853'; ink='190f20'; hair='292136'; rust='db3b21'; cream='f5e5bf';blue='344363';gold='d9a15a'
# Tungkai dan kaki
for i in [-1,1]:
 x=i*29;y=-i*9
 lathe('kaki'+str(i),skin,[(10,x,y,11,12),(32,x,y,11,11),(74,x,y+3,16,17),(98,x,y+2,16,16),(120,x,y-2,15,16),(188,x*.8,0,21,21)])
 lathe('kaki'+str(i),skin,[(0,x+i*3,y-11,14,25),(5,x+i*4,y-12,15,26),(12,x+i*3,y-9,14,23),(20,x,y,11,12),(24,x,y,9,10)],fx=lambda x,y,z,a:(x+i*6*cos(a),y,z))
 for j in range(4):
  oval('kaki'+str(i),skin,(x+i*(j*6+1),y-34+j*.85,6),(5.5-j*.5,7-j*.5,5.5-j*.6),12)
# Lilit, lipit dan sabuk
def folds(x,y,z,a):
 off=(1.8*cos(7*a+.012*z)+1.4*sin(11*a+.004*z))*min(1,(230-z)/68)
 return x+off*sin(a),y-off*cos(a),z+min(1,(230-z)/90)*(6*sin(a-.45)+3*cos(a*3))
lathe('lilit',blue,[(106,0,0,53,41),(120,0,0,54,42),(165,0,0,49,36),(197,0,0,50,34),(232,0,0,39,28)],64,folds)
lathe('lilit',gold,[(111,0,0,54.5,42.5),(117,0,0,55,43)],64,folds)
cord('lipit','312f49',[(21,-28,218),(8,-38,180),(-6,-42,131),(-12,-43,101)],[3,5,4,1])
lathe('ikat',rust,[(209,0,0,47,34),(217,0,0,49,35),(231,0,0,46,34),(234,0,0,43,31)],fx=lambda x,y,z,a:(x,y,z+4*sin(a)))
cord('simpul',rust,[(-29,-27,222),(-35,-30,203),(-42,-31,173)],[8,10,2])
cord('simpul','85302b',[(-31,-28,216),(-43,-22,192),(-53,-21,182)],[6,6,1])
# Tubuh dan draperi
torso=[(220,0,0,40,29),(248,0,-1,42,31),(283,0,-2,53,35),(305,0,-2,59,35),(320,0,0,55,29),(331,0,0,27,22),(338,0,0,18,16),(367,0,0,18,16)]
lathe('badan',skin,torso)
def wrap(g,c,start,end,width,off,back):
 p=[];f=[];m=16
 for j,z in enumerate(np.linspace(229,329,39)):
  vals=np.array(torso).T
  _,y,w,d=[np.interp(z,vals[0],col) for col in vals[1:]]
  angle=start+(end-start)*(z-229)/100
  for i in range(m+1):
   a=angle+(i/m-.5)*width
   if width<.5 and back:a=.9-1.78*(z-229)/100+(i/m-.5)*width
   r=(off if width>1 else 7)+(1.8*cos(5*pi*i/m+j*.07) if width>1 else 0)
   p.append(((w+r)*sin(a),y+(1 if back else -1)*(d+r)*cos(a),z))
   k=len(p)-1
   if i*j:f.extend([(k-m-2,k-m-1,k),(k-m-2,k,k-1)])
 mesh(g,c,p,f)
for side in [True,False]:
 wrap('selendang',cream,-.29,1.13,1.57,3.4,side)
 wrap('tali','78462f',.95,-1.13,.245,9,side)
cord('tali','77432e',[(-32,-16,321),(-34,-4,331),(-32,10,328),(-31,19,321)],7)
# Lengan kanan turun, tangan kiri memegang tali
cord('kanan',skin,[(-42,0,310),(-56,-1,298),(-61,2,267),(-65,0,238),(-67,-6,218),(-67,-18,181)],[16,20,16,13,15,9],20)
oval('kanan',skin,(-68,-18,171),(11,12,18))
cord('kanan',skin,[(-62,-23,179),(-60,-30,164)],[6,4])
cord('kiri',skin,[(47,0,305),(59,-4,289),(66,-15,260),(65,-26,237)],[21,19,16,14],20)
cord('lengan',skin,[(65,-26,237),(51,-37,248),(31,-47,266),(9,-49,280)],[14,16,13,10],20)
oval('tangan',skin,(3,-48,284),(15,13,14))
for j in range(3):
 cord('tangan',skin,[(-9+j*2,-53,290-j*6),(-3+j*3,-60,286-j*6),(4+j*3,-59,284-j*6)],[4,4,3])
cord('tangan',skin,[(11,-53,286),(4,-55,296),(-1,-55,295)],[6,5,3])
lathe('bahu',cream,[(273,55,-6,27,28),(291,51,-3,28,29),(317,45,-2,26,27),(330,35,-1,19,21),(335,32,0,10,14)],32,lambda x,y,z,a:(x+2*sin(a*5),y-2*cos(5*a),z+5*sin(a)))
# Keranjang tetap di kiri anatomis
cord('sandang','754334',[(36,-25,234),(57,-30,205),(84,-20,199),(68,19,215),(34,25,235)],5.5)
bx=90;by=-14
def binring(color,h1,h2,r1,r2):
 lathe('anyaman',color,[(h1,bx,by,r1,r1*.79),(h2,bx,by,r2,r2*.79)])
binring('c6813e',148,201,20,29)
binring('724132',153,157,22,23)
binring('8e5436',173,177,25.5,26)
binring('73402d',194,202,30,31)
binring('f1b760',199,204,31,31)
binring('442632',204,205,26,26)
def leaf(i,tip,width,color):
 root=np.array([bx,by,198.]);t=np.array(tip)-root;a=unit(np.cross(t,[.12,-1,.54]))
 p=[];f=[]
 for j,(z,w) in enumerate([(0,.06),(.3,.66),(.58,1),(.78,.78),(1,.01)]):
  o=root+z*t+[0,0,26*z*(1-z)]
  p.extend([o-a*width*w,o+np.array([0,-3,2])*w,o+a*width*w])
  if j:
   for k in [0,1]:
    l=j*3+k;f.extend([(l-3,l-2,l),(l-2,l+1,l)])
 mesh('daun'+str(i),color,p,f)
leaf(0,[92,10,262],11,'9ace45')
leaf(1,[140,-7,246],13,'bfdb40')
leaf(2,[70,-31,243],11,'3f9942')
leaf(3,[116,-47,228],16,'84bd37')
leaf(4,[93,-36,219],12,'387141')
# Kepala
lathe('wajah',skin,[(349,0,-21,9,12),(355,0,-15,21,22),(367,0,-10,31,32),(384,0,-9,38,36),(399,0,-8,40,38),(421,0,-6,39,38),(438,0,-5,21,22)])
oval('rambut',hair,(0,8,398),(43,36,46))
lathe('rambut',hair,[(398,0,-4,43,42),(418,0,-5,46,44),(434,0,-3,42,41),(445,0,-1,31,32),(452,0,2,13,17),(453,0,2,3,4)])
for i in [-1,1]:
 oval('wajah',skin,(38*i,-9,378),(8,9,13))
 cord('rambut',hair,[(i*36,-23,414),(i*36,-25,389),(i*34,-26,374)],[10,6,1])
 cord('alis',ink,[(i*5,-46,390),(i*19,-42,394),(i*30,-34,391)],[2.2,3.4,.8])
 cord('mata','fff0cd',[(i*7,-45,382),(i*17,-42,382),(i*25,-37,383)],[.6,3.4,.6])
 cord('mata',ink,[(i*6,-46,382),(i*17,-43,385),(i*27,-37,384)],[.6,1.9,.4])
 oval('mata',ink,(i*15,-45,382),(2.8,2.4,3.6))
lathe('wajah',skin,[(370,0,-43,5,5),(374,0,-44,5,8),(387,0,-42,2,3)],12)
cord('bibir','572630',[(-10,-39,364),(0,-41,364),(10,-39,364)],[.6,1.6,.6])
lathe('pita',rust,[(399,0,-5,45,44),(405,0,-5,46,45),(415,0,-5,47,45.5)],fx=lambda x,y,z,a:(x,y,z-4*cos(a)+3*sin(a)))
lathe('pita','ff9950',[(409,0,-5,47,46),(412,0,-5,47.5,46)],fx=lambda x,y,z,a:(x,y,z-4*cos(a)+3*sin(a)))
oval('simpulr',rust,(0,39,405),(10,10,10))
oval('sanggul',hair,(0,42,382),(24,22,21))
for i in [-1,1]:
 cord('simpulr',rust,[(0,43,406),(i*15,43,392),(i*29,43,385)],[6,5,1])
for a in [-1.1,-.58,.12,.55,1.13,2.52,3.3,4.25]:
 cord('rambut','665065',[(r*sin(a+.25*t),-3-r*cos(a+.25*t),z) for t,(r,z) in enumerate([(44,426),(39,438),(28,447),(15,452)])],[.4,2.2,2,.2])
for s in [-1,1]:
 cord('rambut',hair,[(s*20,-21,441),(s*32,-32,428),(s*39,-36,410),(s*44,-36,389)], [9,12,8,.3],9)
 cord('rambut',hair,[(s*27,12,439),(s*47,17,427),(s*55,30,425)], [14,9,.2],8)
 cord('rambut',hair,[(s*35,16,404),(s*40,22,384),(s*51,36,373)],[11,8,.2])
 oval('anting',gold,(43*s,-10,367),(4,5,6))
cord('rambut',hair,[(8,-28,441),(22,-40,424),(21,-51,412),(13,-54,399)], [9,10,6,.3])
cord('rambut',hair,[(-22,-32,433),(-28,-42,416),(-21,-47,405)],[9,7,.3])
cord('rambut',hair,[(-17,-7,440),(-9,-8,457),(10,-6,463),(22,0,460)],[16,9,5,.1])
head_names=['wajah','rambut','alis','mata','bibir','pita','simpulr','sanggul','anting']
H_SCALE=np.array([1.16,1.07,1.07])
pitch=rad(-23)
turn=np.array([[1,0,0],[0,cos(pitch),-sin(pitch)],[0,sin(pitch),cos(pitch)]])
for g,c,p,f in shapes:
 if g in head_names:
  p[:]=((p-[0,0,397])@turn.T)*H_SCALE+[0,-8,396]
# Sambungan kain dan tali melintasi bahu
cord('tali','73412d',[(-34,8,326),(-32,22,319),(-24,32,305),(-16,37,292)],5)
cord('selendang',cream,[(32,12,321),(30,21,314),(23,26,306)],[14,15,17],20)

# Wira 07. Selendang gading, ikat, bebat, labu obat dan kain menjuntai
for z in [195,202,209,216]:
 cord('kanan',cream if z!=195 else gold,[(-67,-13+(z-195)*.3,z-3),(-67,-12+(z-195)*.3,z+4)],[13+(z-195)*.18,14+(z-195)*.18],18)
for s in [-1,1]:
 for z in (39,48):
  lathe('kaki'+str(s), '774531' if z==39 else gold,[(z,s*29,-s*9+1,14,15),(z+7,s*29,-s*9+1,15,16)])
lathe('kerah',cream,[(291,3,4,28,36),(310,6,4,52,46),(322,6,5,56,44),(341,4,3,45,39),(347,3,3,33,28)],40,lambda x,y,z,a:(x,y,z+10*sin(a+.5)+3*cos(4*a)))
cord('kerah','f6bc5d',[(-39,24,316),(-19,46,304),(10,50,300),(36,41,306),(62,20,321)],[3,4,4,4,3])
cord('tali','714235',[(-35,30,312),(-21,48,302),(-8,47,287),(29,29,248)],[6,7,6,5])
oval('labu','f1a23b',(65,23,189),(15,14,19))
oval('labu','ffc668',(65,23,208),(10,10,11))
cord('labu','823b23',[(65,23,212),(65,23,224)],6)
lathe('ikat',gold,[(215,0,0,50,36),(220,0,0,50,36)],fx=lambda x,y,z,a:(x,y,z+4*sin(a)))
for s in [-1,1]:
 cord('juntai',rust if s==1 else 'a52a25',[(-32,18,222),(-54,35,211),(-61,53,195),(-64+s*12,72,165),(-66+s*24,85,154-17*s)], [12,13,12,10,.5],8)
 cord('pitaekor',rust if s==1 else 'bc3025',[(0,44,395),(-18,61,393),(-37,70,375),(-65,74+s*9,361),(-90-s*18,89,354+s*11)],[9,10,9,7,.25],8)
for g,c,p,f in shapes:
 if g not in head_names+['pitaekor']:
  p[:,:2]*=[1.36,1.28]
  if g.startswith('kaki'):
   p[:,0]*=1.15
  if g in ['lilit','lipit']:
   p[:,2]+=np.maximum(0,198-p[:,2])*.26
  if g=='kanan':
   p[:,0]-=np.clip((310-p[:,2])*.16,0,17)
  if g.startswith('daun') or g=='anyaman':
   p[:,0]+=7
   p[:,1]+=7
points=np.concatenate([p for g,c,p,f in shapes])
offsets=np.cumsum([0]+[len(p) for g,c,p,f in shapes])
faces=np.concatenate([f+o for (g,c,p,f),o in zip(shapes,offsets)])
names=np.repeat([g for g,c,p,f in shapes],np.diff(offsets))
def ramp(v):return np.clip(v,0,1)
def rotate(q,i,j,x,y,a):
 u=q[:,i]-x;v=q[:,j]-y
 q[:,i]=x+u*np.cos(a)-v*np.sin(a)
 q[:,j]=y+u*np.sin(a)+v*np.cos(a)
def pose(action,t):
 q=points.copy()
 idle=action=='diam';run=action=='lari'
 phase=t*pi*2; beat=sin(phase); stride=710 if run else 535
 stance=.32 if run else .5
 bob=4*beat if idle else (-12-13*sin(2*phase+.1) if run else -10-9*cos(2*phase))
 def step(s):
  if idle:return -s*11.52,0,0
  u=(t+(0 if s==1 else .5))%1
  if u<stance:return (u-.5*stance)*stride,0,0
  u=(u-stance)/(1-stance)
  lift=sin(pi*u)**1.55
  return stride*(stance*.5*cos(pi*u)+.071*sin(pi*2*u)),(121 if run else 65)*lift,(-1 if run else -.65)*lift*(1.15-u)
 legs=np.isin(names,['kaki1','kaki-1'])
 for s in [-1,1]:
  idx=names==('kaki'+str(s));r=q[idx];x,y,z=r.T.copy()
  fy,h,a=step(s);az=16+h
  ky=.52*fy-(28 if idle else 30)-h*.54
  kz=(202+bob+az)*.5+fy*.18
  bottom=ramp((108-z)/92);top=ramp((z-108)/80)
  rotate(r,1,2,-s*11.52,16,a*ramp((70-z)/45))
  r[:,1]+=bottom*(fy+s*11.52)+(1-top-bottom)*(ky+s*11.52+2)
  r[:,2]+=bottom*h+(1-top-bottom)*(kz-108)+top*bob
  r[:,0]-=s*(1-bottom)*(5 if idle else 11)
  q[idx]=r
  skirt=np.isin(names,['lilit','lipit','simpul'])
  x,y,z=q[skirt].T
  weight=ramp((x*s+31)/62)*ramp((216-z)/87)
  q[skirt,1]+=weight*ky
  q[skirt,2]+=weight*(h*.32+max(0,-ky)*.19)
 # Bahu bergerak berlawanan dengan kaki, siku terlipat saat lari
 arm=names=='kanan';r=q[arm]
 rotate(r,1,2,-2,238,(-1.29 if run else (-.18 if idle else -.41))*ramp((271-r[:,2])/38))
 rotate(r,1,2,0,299,(-.22+.048*beat if idle else -step(-1)[0]*(.0057 if run else .0038)+.12))
 q[arm]=r
 torso=~legs
 r=q[torso]
 z=r[:,2].copy()
 turn=ramp((z-210)/92)*(.045*beat if idle else step(1)[0]*(.0014 if run else .0009))
 rotate(r,0,1,0,0,turn)
 angle=(-.032+.019*cos(phase) if idle else (-.295 if run else -.105)+.035*cos(phase*2))
 rotate(r,1,2,0,211,angle*ramp((z-214)/45))
 r[:,2]+=bob
 r[:,0]+= (4 if idle else 8)*sin(phase+.7)
 q[torso]=r
 head=np.isin(names,head_names+["pitaekor"])
 r=q[head];rotate(r,1,2,angle*152,374+bob,-angle*.79);q[head]=r
 for key in ['pitaekor','juntai']:
  sel=names==key
  w=ramp((points[sel,1]-39)/(50 if key=='pitaekor' else 68))
  q[sel,1]+=w*((98 if run else 48) if not idle else 0)
  q[sel,2]+=w*((42 if run else 10)+np.sin(phase*(1 if idle else 2)-w*3)*(8 if idle else 24))
  q[sel,0]+=w*np.cos(phase-w*2)*17
 bag=np.isin(names,['labu','anyaman']+['daun'+str(i) for i in range(5)])
 q[bag,1]+=cos(phase)*(3 if idle else 20)
 q[bag,2]+=sin(phase*2-1)*(1 if idle else 7)
 return q

