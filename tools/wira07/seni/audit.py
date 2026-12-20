"""Periksa enam atlas Wira tanpa mengubah gambar."""
from pathlib import Path
from hashlib import sha256
import json
import numpy as np
from PIL import Image
root=Path(__file__).parent
audit=json.loads((root/'ukuran.json').read_text())
total=set()
for elev in (28,55):
    for action,n in [('diam',8),('jalan',16),('lari',16)]:
        key=f'{action}-{elev}'
        with Image.open(root/(key+'.png')) as im:
            assert im.size==(256*n,2560) and im.mode=='RGBA',key
            frame=np.asarray(im).reshape(8,320,n,256,4)
        heights=[]
        gaps=[]
        for r in range(8):
            for i in range(n):
                tile=frame[r,:,i]
                digest=sha256(tile.tobytes()).digest()
                assert digest not in total,(key,r,i)
                total.add(digest)
                y,x=np.where(tile[:,:,3]>=128)
                height=int(np.ptp(y)+1)
                assert audit[key][i*8+r]==[r,i,int(np.ptp(x)+1),height,int(y.min()),int(y.max())]
                heights.append(height)
                y,x=np.where(tile[:,:,3]>0)
                gaps.append(min(y.min(),319-y.max(),x.min(),255-x.max()))
        assert min(gaps)>0,key
        print(key,8*n,'frames, minimum clear border',min(gaps),'px, height',min(heights),max(heights),'median',np.median(heights),'front',heights[0])
assert len(total)==640
print('PASS',len(total),'unique frames')

