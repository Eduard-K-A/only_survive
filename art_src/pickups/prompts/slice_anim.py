# Slice a 6x2 Codex pickup animation sheet into frames on one shared canvas.
# Usage: python3 slice_anim.py NAME  (reads anim_raw/NAME_anim_raw.png, writes anim/pck_NAME_<clip>_NN.png + preview GIF)
import sys, os
import numpy as np
from PIL import Image
from scipy import ndimage
n=sys.argv[1]; src=f'art_src/pickups/anim_raw/{n}_anim_raw.png'; out='art_src/pickups/anim'; os.makedirs(out,exist_ok=True)
a=np.array(Image.open(src).convert('RGBA')).astype(int); r,g,b=a[...,0],a[...,1],a[...,2]
bg=(r>150)&(b>150)&(g<150); bg|=ndimage.binary_dilation(bg,iterations=3)&((np.minimum(r,b)-g)>60);  # magenta fringe next to the background
a[...,3]=np.where(bg,0,255); a[bg,:3]=(23,23,25);  # ink black under transparency, so resizing cannot bleed magenta
H,W=bg.shape; cw,ch=W/6,H/2
frames=[]
for i in range(11):
    x0,y0=int((i%6)*cw),int((i//6)*ch); cell=a[y0:int(y0+ch),x0:int(x0+cw)].copy()
    m=cell[...,3]>0; lb,_=ndimage.label(m); cnt=np.bincount(lb.ravel()); cnt[0]=0
    lim=cnt.max()*(0.999 if i>=9 else 0.01)  # magnet frames: main piece only (no speed strokes)
    cell[(cnt[lb]<lim)&(lb>0),3]=0
    cell[cell[...,3]==0,:3]=(23,23,25)  # drop specks < 10% of the main piece
    ys,xs=np.nonzero(cell[...,3]); frames.append(Image.fromarray(cell[ys.min():ys.max()+1,xs.min():xs.max()+1].astype('uint8')))
# size and canvas from the approved cutout: idle_00 height = cutout content height,
# canvas = cutout canvas (192/256), grown in 64 px steps only if a frame would not fit
cut=Image.open(f'art_src/pickups/cut/pck_{n}.png'); bb=cut.getbbox(); s=(bb[3]-bb[1])/frames[0].height
frames=[f.resize((max(1,round(f.width*s)),max(1,round(f.height*s))),Image.LANCZOS) for f in frames]
side=cut.width
while max(max(f.width,f.height) for f in frames)+8>side: side+=64
base=side//2+frames[0].height//2  # baseline of the rest frame
# landing plays stretch (cell 8), squash (cell 7), settle (cell 9)
clips={'idle':range(0,6),'land':[7,6,8],'magnet':range(9,11)}
out_frames={}
for clip,idx in clips.items():
    for k,i in enumerate(idx):
        f=frames[i]; c=Image.new('RGBA',(side,side))
        y=base-f.height if clip=='land' else side//2-f.height//2
        c.alpha_composite(f,(side//2-f.width//2,y)); c.save(f'{out}/pck_{n}_{clip}_{k:02d}.png'); out_frames.setdefault(clip,[]).append(c)
# preview: game size x3 on the forest ground colour, idle loop x2 then land then magnet
gs=int(sys.argv[2]) if len(sys.argv)>2 else 40; sc=gs*3/200
seq=out_frames['idle']*2+out_frames['land']+[out_frames['land'][-1]]*3+out_frames['magnet']
gif=[]
for c in seq:
    bgc=Image.new('RGBA',(int(side*sc)+20,int(side*sc)+20),(40,48,44,255)); bgc.alpha_composite(c.resize((int(side*sc),int(side*sc)),Image.LANCZOS),(10,10)); gif.append(bgc.convert('P',palette=Image.ADAPTIVE))
gif[0].save(f'art_src/pickups/anim/pck_{n}_preview.gif',save_all=True,append_images=gif[1:],duration=125,loop=0)
print(n,'canvas',side,'frames',len(seq))
