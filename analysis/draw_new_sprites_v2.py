#!/usr/bin/env python3
"""Redo new sprites in original Prehistoric Tribes style.
Style rules extracted from Zisan's 5 screenshots + extracted originals:
- Buildings are top-down stone-ring yards with sandy interior, torch posts
  at corners, small props inside; hut is a straw teepee. NOT front-facing
  houses, no white walls/red roofs/blue windows.
- Exact original palette: straw 213,188,48 / 185,163,41; sand 173,132,7 /
  177,136,10; stone greys 80,74,74 / 129,129,129 / 168,168,168; outline
  38,21,10 / black; animal browns 151,50,0 / 199,102,54 / 105,38,23.
- Heavy dither/grain, dark outline, soft ellipse shadow under animals.
- Prefer recomposing original sprite parts (rings, teepee, torches, icons).
"""
from PIL import Image, ImageDraw, ImageFont
import os, random, math

ROOT = os.path.expanduser('~/workspace/prehistoric-tribes/repo/game/assets_local')
OUT = os.path.join(ROOT, 'new')
os.makedirs(OUT, exist_ok=True)

O=(38,21,10,255); OD=(15,5,1,255); BLACK=(0,0,0,255)
STRAW=(213,188,48,255); STRAW2=(185,163,41,255); STRAW3=(171,150,39,255)
STRAW_D=(108,95,19,255); STRAW_X=(63,45,7,255)
SAND=(173,132,7,255); SAND2=(177,136,10,255); SAND_L=(196,154,32,255)
STONE=(129,129,129,255); STONE_L=(168,168,168,255); STONE_D=(80,74,74,255); STONE_X=(56,49,49,255)
WOOD=(133,78,0,255); WOOD2=(98,58,0,255); WOOD_D=(64,43,29,255); WOOD_L=(179,124,45,255)
CREAM=(245,213,181,255); BONE=(232,220,190,255)
BROWN=(151,50,0,255); BROWN2=(105,38,23,255); TAN=(199,102,54,255); TAN_L=(255,164,93,255)
DARKB=(58,14,0,255); GREY=(110,100,90,255); GREY_D=(64,56,48,255)
GREEN_D=(5,86,5,255); GREEN=(40,120,20,255); LEAF=(90,160,40,255)
RED=(160,35,15,255); GOLD=(251,214,8,255); ORANGE=(244,123,17,255)
SHADOW=(89,79,49,160)

def load(rel):
    return Image.open(os.path.join(ROOT, rel)).convert('RGBA')

def canvas(w,h):
    im=Image.new('RGBA',(w,h),(0,0,0,0)); return im,ImageDraw.Draw(im)

def grain(im, seed, amount=0.10):
    rnd=random.Random(seed); px=im.load()
    for y in range(im.height):
        for x in range(im.width):
            r,g,b,a=px[x,y]
            if a>200 and (r,g,b) not in [(38,21,10),(15,5,1),(0,0,0)] and rnd.random()<amount:
                f=0.86 if rnd.random()<0.5 else 1.12
                px[x,y]=(min(255,int(r*f)),min(255,int(g*f)),min(255,int(b*f)),a)
    return im

def save(im,name):
    grain(im,name)
    im.save(os.path.join(OUT,name+'.png')); return im

def paste(im, src, box=None, at=(0,0), size=None):
    part=src.crop(box) if box else src.copy()
    if size: part=part.resize(size,Image.NEAREST)
    im.alpha_composite(part,at); return part

def yard(w,h,base_rel):
    """Original stone-ring sandy yard scaled to canvas."""
    im=Image.new('RGBA',(w,h),(0,0,0,0))
    base=load(base_rel).resize((w,h),Image.NEAREST)
    im.alpha_composite(base,(0,0))
    return im,ImageDraw.Draw(im)

def teepee(im, at, size):
    paste(im, load('buildings/hut_l1.png'), at=at, size=size)

def torch_post(im, at, flip=False):
    # torch post crop from hut left side
    part=load('buildings/hut_l1.png').crop((0,14,14,42))
    if flip: part=part.transpose(Image.FLIP_LEFT_RIGHT)
    im.alpha_composite(part,at)

def icon(im,name,at,size=None):
    p=os.path.join(ROOT,'icons',name+'.png')
    if os.path.exists(p): paste(im,Image.open(p).convert('RGBA'),at=at,size=size)

# ---------------- ANIMALS: recolour/reshape original deer/boar ----------------
def recolor(im, mapping):
    px=im.load()
    for y in range(im.height):
        for x in range(im.width):
            r,g,b,a=px[x,y]
            if a<50: continue
            # luminance-based remap into target ramp
            lum=(r*0.4+g*0.4+b*0.2)/255.0
            idx=min(len(mapping)-1,int(lum*len(mapping)))
            # keep darkest outline/shadow
            if (r,g,b) in [(15,5,1),(0,0,0),(38,21,10)] or lum<0.08:
                continue
            c=mapping[idx]; px[x,y]=(c[0],c[1],c[2],a)
    return im

def animal(kind):
    if kind=='buffalo':
        src=load('animals/boar_attack_d0_f0.png')  # side profile, head right
        im=src.resize((44,26),Image.NEAREST)
        recolor(im,[GREY_D,(74,66,58,255),GREY,(140,130,115,255)])
        d=ImageDraw.Draw(im)
        # curved horns hugging head (right side), bone colour
        d.arc([32,2,43,13],start=170,end=300,fill=BONE,width=2)
        d.point((40,10),fill=OD)
    elif kind=='cow':
        src=load('animals/boar_attack_d0_f0.png')
        im=Image.new('RGBA',(42,26),(0,0,0,0))
        body=src.resize((42,25),Image.NEAREST)
        recolor(body,[BROWN2,TAN,CREAM,BONE,(255,244,214,255)])
        im.alpha_composite(body,(0,1))
        d=ImageDraw.Draw(im)
        # brown patches like original dither clumps
        rnd=random.Random(5)
        for cx,cy in [(12,10),(24,13),(18,8)]:
            for _ in range(26):
                x=cx+rnd.randint(-5,5); y=cy+rnd.randint(-3,3)
                if 0<=x<42 and 0<=y<24 and im.getpixel((x,y))[3]>200:
                    d.point((x,y),fill=BROWN if rnd.random()<0.6 else BROWN2)
        # shave boar bristles, pink muzzle
        px=im.load()
        for yy in range(0,5):
            for xx in range(4,32):
                if px[xx,yy][3]>0 and yy<3: px[xx,yy]=(0,0,0,0)
        d.rectangle([37,11,41,16],fill=(220,160,140,255),outline=O)
        # horns + ear at head (right)
        d.line([(35,7),(33,3)],BONE,2); d.line([(39,7),(41,3)],BONE,2)
        d.ellipse([32,8,37,12],fill=TAN,outline=O)
        d.point((38,10),fill=OD)
        # udder
        d.ellipse([22,20,29,25],fill=(220,160,140,255),outline=O)
    else:  # goat: deer shrunk, pale grey-brown, beard + swept horns
        src=load('animals/boar_attack_d0_f0.png')  # side profile
        im=Image.new('RGBA',(36,24),(0,0,0,0))
        body=src.resize((36,24),Image.NEAREST)
        recolor(body,[GREY_D,GREY,(180,170,150,255),BONE])
        im.alpha_composite(body,(0,0))
        d=ImageDraw.Draw(im)
        d.arc([24,0,35,9],start=190,end=330,fill=WOOD_L,width=2)
        d.polygon([(32,11),(35,11),(34,17)],fill=GREY,outline=O)  # beard
        d.ellipse([27,6,32,10],fill=GREY,outline=O)  # floppy ear
        d.point((33,8),fill=OD)
        d.ellipse([18,18,24,23],fill=(220,160,140,255),outline=O)
    return save(im,kind)

# ---------------- BUILDINGS: original yards + props ----------------
def church():  # 66x64 rect in game
    im,d=yard(66,64,'buildings/sanctuary_l1.png')
    teepee(im,(16,4),(36,42))                 # straw chapel tent
    # wooden cross on top, original wood/gold
    d.line([(34,0),(34,9)],WOOD_D,2); d.line([(31,3),(37,3)],WOOD_D,2)
    d.point((34,3),fill=GOLD)
    # bone-white path stones + candles (fires already in sanctuary base)
    for x,y in [(30,46),(35,50),(31,54),(36,58)]:
        d.ellipse([x,y,x+5,y+3],fill=STONE_L,outline=STONE_X)
    return save(im,'church')

def shop():  # 66x48
    im,d=yard(66,48,'buildings/kitchen_l1.png')  # original awning yard
    # original goods icons on sandy yard
    icon(im,'hud_basket_food',(14,30)); icon(im,'hud_berries',(30,32))
    # clay jars, original browns
    for x in (48,55):
        d.ellipse([x,34,x+7,43],fill=TAN,outline=O); d.rectangle([x+2,32,x+5,35],fill=BROWN2,outline=O)
    return save(im,'shop')

def byre():  # 88x48
    im,d=yard(88,48,'buildings/nursery_l1.png')
    # wooden fence rails across front (store style)
    for y in (36,42): d.line([(8,y),(80,y)],WOOD_D,2)
    for x in range(10,82,12): d.rectangle([x,33,x+3,45],fill=WOOD2,outline=O)
    # hay piles + trough
    for cx in (20,64):
        d.polygon([(cx-9,34),(cx,24),(cx+9,34)],fill=STRAW2,outline=O)
        rnd=random.Random(cx)
        for _ in range(18):
            x=cx+rnd.randint(-7,7); y=rnd.randint(27,33); d.point((x,y),fill=STRAW if rnd.random()<.5 else STRAW_D)
    d.rectangle([38,36,52,42],fill=WOOD,outline=O)
    d.rectangle([40,37,50,39],fill=(70,110,160,255))
    return save(im,'byre')

def training():  # 110x64, gym yard + target/dummy
    im,d=yard(110,64,'buildings/gym_l1.png')
    # straw target on posts
    d.line([(78,44),(78,26)],WOOD_D,2); d.line([(92,44),(92,26)],WOOD_D,2)
    for r,c in [(11,STRAW2),(8,BONE),(5,RED),(2,GOLD)]:
        d.ellipse([85-r,30-r,85+r,30+r],fill=c,outline=O)
    # crossed spears
    d.line([(24,48),(34,24)],WOOD,2); d.polygon([(34,24),(37,18),(31,20)],fill=STONE,outline=O)
    d.line([(36,48),(26,24)],WOOD,2); d.polygon([(26,24),(23,18),(29,20)],fill=STONE,outline=O)
    return save(im,'training')

def long_hut():  # 88x32 hut rect: two teepees in stone ring
    im,d=yard(88,32,'buildings/armoury_l1.png')
    teepee(im,(8,-6),(34,38)); teepee(im,(44,-6),(34,38))
    torch_post(im,(0,8)); torch_post(im,(76,8),flip=True)
    return save(im,'long_hut')

def low_chief():  # 66x48 chief yard, smaller banner
    im,d=yard(66,48,'buildings/chief_hut_l1.png')
    # red-brown banner on pole (original torch cloth colours)
    d.line([(56,26),(56,4)],WOOD_D,2)
    d.polygon([(56,4),(66,8),(56,13)],fill=RED,outline=O)
    d.point((59,8),fill=GOLD)
    return save(im,'low_chief')

def father():  # villager-scale: elder body recomposed, white robe tint + staff
    # use elder frame if present
    cand=[f'villager2/elder_d2_f0.png',f'villager2/elder_d0_f0.png']
    src=None
    for c in cand:
        if os.path.exists(os.path.join(ROOT,c)): src=load(c); break
    if src is None: src=load('buildings/hut_l1.png').crop((15,20,35,50))
    bbox=src.getbbox(); src=src.crop(bbox) if bbox else src
    im=Image.new('RGBA',(src.width+8,src.height),(0,0,0,0)); im.alpha_composite(src,(0,0)); d=ImageDraw.Draw(im)
    # staff with small cross at side
    x=im.width-4
    d.line([(x,im.height-2),(x,6)],WOOD_D,2); d.line([(x-3,10),(x+3,10)],WOOD_D,2)
    return save(im,'father')

# ---------------- TILES 22x16 ----------------
def rice(ripe):
    im,d=canvas(22,16)
    # muddy water like original dirt/water tiles, no bright blue band
    d.rectangle([0,10,22,15],fill=(110,85,45,255))
    rnd=random.Random(9 if ripe else 8)
    for _ in range(26):
        d.point((rnd.randint(0,21),rnd.randint(11,15)),fill=(90,120,140,255) if rnd.random()<.4 else (80,60,30,255))
    for x in range(2,21,4):
        for dx in (-2,0,2):
            top=1+rnd.randint(0,3)
            d.line([(x,13),(x+dx,top+4)],GREEN_D if not ripe else STRAW_D,1)
            if ripe:
                for k in range(4): d.point((x+dx+k//2,top+k),fill=GOLD if k%2 else STRAW2)
            else:
                d.line([(x+dx,top+4),(x+dx+ (1 if dx>=0 else -1),top)],LEAF,1)
    return save(im,'rice_ripe' if ripe else 'rice_field')

def bridge():
    im,d=canvas(22,16)
    # top-down wooden planks, transparent at sides (water shows through)
    for i,x in enumerate(range(0,22,3)):
        d.rectangle([x,3,x+2,12],fill=WOOD_L if i%2 else TAN,outline=WOOD_D)
    for y in (3,11): d.line([(0,y),(21,y)],WOOD_D,2)
    for x in (1,7,13,19):
        d.rectangle([x,1,x+1,3],fill=WOOD2,outline=O)
        d.rectangle([x,12,x+1,14],fill=WOOD2,outline=O)
    rnd=random.Random(4)
    for _ in range(20): d.point((rnd.randint(0,21),rnd.randint(4,11)),fill=WOOD_D)
    return save(im,'bridge')

def grave():
    im,d=canvas(22,16)
    d.ellipse([1,9,21,15],fill=(110,85,45,255),outline=O)
    d.ellipse([4,8,18,14],fill=SAND,outline=None)
    # rough stone marker from original rock greys
    d.polygon([(8,11),(8,3),(11,1),(14,3),(14,11)],fill=STONE,outline=STONE_X)
    d.line([(11,4),(11,9)],STONE_X,1); d.line([(9,6),(13,6)],STONE_X,1)
    for x,y in [(3,11),(18,12),(5,13)]:
        d.point((x,y),fill=BONE); d.line([(x,y+1),(x,y+3)],GREEN_D,1)
    return save(im,'grave')

def cage():
    im,d=canvas(22,16)
    d.rectangle([2,3,20,14],fill=(45,30,16,255),outline=O)
    d.point((9,8),fill=GOLD); d.point((13,8),fill=GOLD)  # tiger eyes in dark
    for x in range(3,20,3): d.line([(x,2),(x,14)],WOOD_L,1)
    d.rectangle([1,1,21,3],fill=WOOD_D,outline=O); d.rectangle([1,13,21,15],fill=WOOD_D,outline=O)
    d.rectangle([15,7,18,10],fill=STONE_D,outline=O); d.point((16,8),fill=OD)
    return save(im,'cage')

def trap_pit():
    im,d=canvas(22,16)
    d.ellipse([1,4,21,15],fill=(80,58,28,255),outline=O)
    d.ellipse([4,6,18,14],fill=OD)
    for x in (6,9,12,15): d.polygon([(x,14),(x+1,8),(x+2,14)],fill=BONE,outline=O)
    rnd=random.Random(6)
    for _ in range(24):  # leaf litter original greens
        x,y=rnd.randint(0,20),rnd.choice([rnd.randint(2,6),rnd.randint(12,15)])
        d.point((x,y),fill=GREEN if rnd.random()<.5 else LEAF)
    d.line([(0,3),(7,7)],WOOD,1)
    return save(im,'trap_pit')

# ---------------- ITEMS 16x16, muted original palette ----------------
def drum():
    im,d=canvas(16,16)
    d.ellipse([2,2,14,7],fill=BONE,outline=O)
    d.rectangle([2,4,14,13],fill=BROWN2,outline=O)
    d.ellipse([2,11,14,15],fill=BROWN,outline=O)
    for x in (4,7,10,13):
        d.line([(x,5),(x-1,13)],STRAW3,1); d.line([(x,5),(x+1,13)],STRAW_D,1)
    d.line([(1,0),(6,4)],WOOD_L,1); d.line([(15,0),(10,4)],WOOD_L,1)
    return save(im,'drum')

def torch():
    im,d=canvas(16,16)
    d.line([(6,15),(9,7)],WOOD_D,3); d.line([(6,15),(9,7)],WOOD_L,1)
    d.polygon([(9,0),(12,5),(11,9),(6,9),(6,4)],fill=ORANGE,outline=O)
    d.polygon([(9,2),(11,5),(10,8),(7,8),(7,5)],fill=GOLD)
    d.point((9,6),fill=BONE)
    return save(im,'torch')

def bow():
    im,d=canvas(16,16)
    d.arc([1,0,15,16],start=300,end=60,fill=WOOD2,width=2)
    d.line([(11,1),(11,15)],BONE,1)
    d.line([(1,8),(15,8)],WOOD_D,1)
    d.polygon([(15,8),(12,6),(12,10)],fill=STONE,outline=O)
    d.polygon([(1,8),(4,6),(4,10)],fill=RED,outline=O)
    return save(im,'bow')

def shield():
    im,d=canvas(16,16)
    d.ellipse([2,1,14,15],fill=WOOD2,outline=O)
    d.ellipse([4,3,12,13],fill=TAN)
    d.line([(8,1),(8,15)],WOOD_D,2); d.line([(2,8),(14,8)],WOOD_D,1)
    d.ellipse([6,6,10,10],fill=STONE,outline=STONE_X)
    for a in range(0,360,60):
        d.point((int(8+5*math.cos(math.radians(a))),int(8+6*math.sin(math.radians(a)))),fill=GOLD)
    return save(im,'shield')

def knife():
    im,d=canvas(16,16)
    d.polygon([(3,13),(11,5),(14,2),(13,7),(7,13)],fill=BONE,outline=O)
    d.line([(5,11),(11,5)],STONE_D,1)
    d.rectangle([1,12,5,15],fill=WOOD_D,outline=O)
    return save(im,'bone_knife')

def sling():
    im,d=canvas(16,16)
    d.arc([2,1,14,13],start=20,end=300,fill=WOOD_L,width=1)
    d.ellipse([6,6,11,11],fill=LEAF,outline=O)  # pouch
    d.ellipse([7,7,10,10],fill=STONE,outline=STONE_X)
    d.line([(12,3),(15,1)],WOOD_D,1); d.line([(4,12),(2,15)],WOOD_D,1)
    return save(im,'sling')

def bamboo_spear():
    im,d=canvas(16,16)
    d.line([(2,14),(12,4)],(150,160,80,255),2)
    for t in (0.3,0.55,0.8):
        x,y=2+10*t,14-10*t; d.point((int(x),int(y)),fill=GREEN_D)
    d.polygon([(12,4),(15,1),(14,6)],fill=STONE,outline=O)
    return save(im,'bamboo_spear')

sprites={}
for k in ('cow','buffalo','goat'): sprites[k]=animal(k)
sprites['church']=church(); sprites['shop']=shop(); sprites['byre']=byre()
sprites['rice_field']=rice(False); sprites['rice_ripe']=rice(True)
sprites['bridge']=bridge(); sprites['grave']=grave(); sprites['cage']=cage(); sprites['trap_pit']=trap_pit()
sprites['training']=training(); sprites['long_hut']=long_hut(); sprites['low_chief']=low_chief()
sprites['father']=father()
sprites['drum']=drum(); sprites['torch']=torch(); sprites['bow']=bow(); sprites['shield']=shield()
sprites['bone_knife']=knife(); sprites['sling']=sling(); sprites['bamboo_spear']=bamboo_spear()

order=['cow','buffalo','goat','church','shop','byre','low_chief','long_hut','training',
'rice_field','rice_ripe','bridge','grave','cage','trap_pit','father','drum','torch','bow','shield','bone_knife','sling','bamboo_spear']
cols,cell_w,cell_h=5,320,240
rows=math.ceil(len(order)/cols)
sheet=Image.new('RGBA',(cols*cell_w,rows*cell_h),(74,128,44,255))
sd=ImageDraw.Draw(sheet)
try: font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',20)
except: font=ImageFont.load_default()
# grass checker like original bright green
for yy in range(0,sheet.height,22):
    for xx in range(0,sheet.width,22):
        if ((xx+yy)//22)%2==0: sd.rectangle([xx,yy,xx+21,yy+21],fill=(88,150,50,255))
for i,name in enumerate(order):
    cx,cy=(i%cols)*cell_w,(i//cols)*cell_h
    im=sprites[name]
    scale=max(1,min((cell_w-30)//im.width,(cell_h-60)//im.height))
    big=im.resize((im.width*scale,im.height*scale),Image.NEAREST)
    sheet.alpha_composite(big,(cx+(cell_w-big.width)//2,cy+(cell_h-34-big.height)//2))
    sd.rectangle([cx,cy+cell_h-34,cx+cell_w,cy+cell_h],fill=(30,30,30,255))
    sd.text((cx+12,cy+cell_h-28),f"{name}  {im.width}x{im.height}  x{scale}",font=font,fill=(255,255,255,255))
    sd.rectangle([cx,cy,cx+cell_w-1,cy+cell_h-1],outline=(20,20,20,255))
out=os.path.expanduser('~/workspace/prehistoric-tribes/analysis/new-sprites-contact-v2.png')
sheet.save(out)
for n in order: print(n,sprites[n].size)
print('contact',out,sheet.size)
