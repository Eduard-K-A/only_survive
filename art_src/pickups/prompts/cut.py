from PIL import Image
import numpy as np
from scipy import ndimage
im=Image.open('art_src/pickups/raw/pickups_sheet_raw_v5.png').convert('RGBA'); a=np.array(im).astype(int)
r,g,b=a[...,0],a[...,1],a[...,2]
bg=(r>170)&(b>170)&(g<130)
a[...,3]=np.where(bg,0,255)
# soften magenta fringe
fr=(r>150)&(b>150)&(g<150)&~bg; a[fr,3]=0
lab,n=ndimage.label(~bg & ~fr)
objs=[(s,(lab[s]>0).sum()) for s in ndimage.find_objects(lab)]
objs=[s for s,c in objs if c>800]
objs.sort(key=lambda s:((s[0].start+s[0].stop)//2>800,s[1].start))
names=['xp_s','xp_m','xp_l','coin','diamond','heal','item_common','item_rare','item_epic','chest']
print(len(objs))
out=Image.fromarray(a.astype('uint8'))
import os; os.makedirs('art_src/pickups/cut',exist_ok=True)
for nm,s in zip(names,objs):
    y0,y1,x0,x1=s[0].start-4,s[0].stop+4,s[1].start-4,s[1].stop+4
    c=out.crop((x0,y0,x1,y1)); ca=np.array(c); lb,_=ndimage.label(ca[...,3]>0); cnt=np.bincount(lb.ravel()); cnt[0]=0
    ca[(cnt[lb]<0.05*cnt.max())&(lb>0),3]=0; c=Image.fromarray(ca); c.save(f'art_src/pickups/cut/pck_{nm}.png'); print(nm,c.size)
# preview on forest ground at game size
F='/private/tmp/claude-501/s/480528758651/scratchpad/ground.png'
gr=Image.open(F).convert('RGBA').resize((720,360))
sizes={'xp_s':28,'xp_m':36,'xp_l':46,'coin':34,'diamond':38,'heal':44,'item_common':40,'item_rare':48,'item_epic':58,'chest':64}
x=20
for nm in names:
    c=Image.open(f'art_src/pickups/cut/pck_{nm}.png'); h=sizes[nm]; c=c.resize((int(c.width*h/c.height),h),Image.LANCZOS)
    gr.alpha_composite(c,(x,150-h//2)); x+=c.width+18
gr.save('art_src/pickups/pickups_preview_forest.png')
# pad to centred square canvases
import colorsys
for nm in names:
    p=f'art_src/pickups/cut/pck_{nm}.png'; c=Image.open(p); side=128 if max(c.size)<=128 else (192 if max(c.size)<=192 else 256)
    sq=Image.new('RGBA',(side,side)); sq.alpha_composite(c,((side-c.width)//2,(side-c.height)//2)); sq.save(p)
    a=np.array(sq).astype(float)/255; v=a[...,3]>0.5
    blue=sum(1 for px in a[v][:,:3] if (lambda h,s,vv:0.47<h<0.64 and s>0.3 and vv>0.3)(*colorsys.rgb_to_hsv(*px)))
    print(nm,sq.size,'blue px',blue)
