# Pickup automatic checks (P1 plan §6) + 150-enemy crowd still. Usage: python3 checks.py GROUND.png
import sys, glob, random, colorsys
import numpy as np
from PIL import Image
CUT='art_src/pickups/cut'; names=['xp_s','xp_m','xp_l','coin','diamond','heal','item_common','item_rare','item_epic','chest']
H={'xp_s':28,'xp_m':36,'xp_l':46,'coin':34,'diamond':38,'heal':44,'item_common':40,'item_rare':48,'item_epic':58,'chest':64}
PAL=[0x171719,0x303034,0x55565B,0x85868A,0xB6B5B1,0xE5E1D7,0xF5F0E5,0xFAF7EF,0x8B50D8,0x512B83,0xD94343,0x872D35,0x8CCB55,0x367D50,0x53BCEB,0x8AE5E8,0xF28B35,0xF4C84A,0x79543C,0x718D45]
pal=np.array([[(c>>16)&255,(c>>8)&255,c&255] for c in PAL],float)
lum=lambda x:(0.2126*x[...,0]+0.7152*x[...,1]+0.0722*x[...,2])
ANIM=len(sys.argv)>2
img={n:np.array(Image.open(f'art_src/pickups/anim/pck_{n}_idle_00.png' if ANIM else f'{CUT}/pck_{n}.png').convert('RGBA')).astype(float) for n in names}
ground=np.array(Image.open(sys.argv[1]).convert('RGB')).astype(float); gl=np.median(lum(ground))
print(f'ground median luminance {gl:.0f}')
print('asset        off-palette%  value gap  accent%  edge halo px')
for n in names:
    a=img[n]; v=a[...,3]>200; rgb=a[v][:,:3]
    d=np.sqrt(((rgb[:,None,:]-pal[None])**2).sum(-1)).min(1); off=(d>60).mean()*100
    gap=abs(np.median(lum(rgb))-gl)
    hsv=np.array([colorsys.rgb_to_hsv(*(p/255)) for p in rgb[::7]]); acc=((hsv[:,1]>0.45)&(hsv[:,2]>0.55)).mean()*100
    # halo: semi-transparent edge pixels that are bright magenta-ish or light fringe
    e=(a[...,3]>0)&(a[...,3]<200); halo=(e&(a[...,0]>150)&(a[...,2]>150)&(a[...,1]<140)).sum()
    print(f'{n:12s} {off:8.1f}     {gap:7.0f}   {acc:6.1f}   {halo}')
# silhouettes at 64 px, fit by height, centred on 64x64
def sil(n):
    a=Image.fromarray(img[n].astype('uint8')); bb=a.getbbox(); a=a.crop(bb); s=64/max(a.size); a=a.resize((max(1,int(a.width*s)),max(1,int(a.height*s))))
    c=Image.new('L',(64,64)); c.paste(a.split()[3],((64-a.width)//2,(64-a.height)//2)); return np.array(c)>128
S={n:sil(n) for n in names}; worst=[]
for i,x in enumerate(names):
    for y in names[i+1:]:
        iou=(S[x]&S[y]).sum()/(S[x]|S[y]).sum(); worst.append((iou,x,y))
worst.sort(reverse=True); print('silhouette overlap (IoU), top 5 of 45, limit 70%:')
for iou,x,y in worst[:5]: print(f'  {x}/{y}: {iou*100:.0f}%')
# crowd still 1080x1920
random.seed(7); W,Hh=1080,1920
g=Image.open(sys.argv[1]).convert('RGBA'); can=Image.new('RGBA',(W,Hh))
for yy in range(0,Hh,g.height):
    for xx in range(0,W,g.width): can.alpha_composite(g,(xx,yy))
def spr(p,h):
    s=Image.open(p).convert('RGBA'); s=s.crop(s.getbbox()); return s.resize((int(s.width*h/s.height),h),Image.LANCZOS)
EN={'chaser':110,'runner':100,'tank':150,'elite':155}
sp={k:spr(sorted(glob.glob(f'assets/enemies/{k}/enm_{k}_move_*.png')+glob.glob(f'assets/enemies/{k}/enm_{k}_walk_*.png')+glob.glob(f'assets/enemies/{k}/enm_{k}_run_*.png'))[0],h) for k,h in EN.items()}
items=[]
for _ in range(60):
    n=random.choice(names[:6]*4+names[6:]); items.append((random.randint(40,W-80),random.randint(300,Hh-200),n))
for x,y,n in items:
    s=Image.fromarray(img[n].astype('uint8')); s=s.crop(s.getbbox()); h=H[n]; s=s.resize((int(s.width*h/s.height),h),Image.LANCZOS); can.alpha_composite(s,(x,y))
for _ in range(150):
    k=random.choice(['chaser']*5+['runner']*4+['tank']*2+['elite']); s=sp[k]
    if random.random()<.5: s=s.transpose(Image.FLIP_LEFT_RIGHT)
    x,y=random.randint(-30,W-60),random.randint(200,Hh-150)
    if abs(x-W/2)<170 and abs(y-Hh/2)<200: continue
    can.alpha_composite(s,(x,y))
hero=spr(sorted(glob.glob('assets/characters/hero/chr_hero_run_0*.png'))[0],120); can.alpha_composite(hero,(W//2-hero.width//2,Hh//2-60))
can.convert('RGB').save('art_src/pickups/anim/pickups_anim_crowd_forest.png' if ANIM else 'art_src/pickups/pickups_crowd_forest.png'); print('crowd still saved')
