from PIL import Image, ImageDraw, ImageFont
import os, random, math
OUT=os.path.expanduser('~/workspace/prehistoric-tribes/repo/game/assets_local/new')
os.makedirs(OUT,exist_ok=True)
# original palette sampled from pi0/01,19,21-23 + tiles
O=(38,21,10,255); OD=(15,5,1,255)
STRAW=(213,188,48,255); STRAW2=(185,163,41,255); STRAW3=(151,132,22,255); STRAW_D=(93,73,19,255)
MUD=(202,179,124,255); MUD2=(171,140,90,255); MUD_D=(116,85,39,255)
WOOD=(133,78,0,255); WOOD2=(98,58,0,255); WOOD_D=(64,43,29,255); WOOD_L=(179,124,45,255)
CREAM=(245,213,181,255); WHITE=(255,244,214,255); PINK=(255,178,160,255)
BROWN=(151,50,0,255); BROWN2=(105,38,23,255); TAN=(199,102,54,255)
GREY=(110,100,90,255); GREY_D=(64,56,48,255); GREY_L=(170,160,145,255)
GREEN=(81,172,27,255); GREEN_D=(5,86,5,255); GREEN_L=(140,210,60,255)
BLUE=(0,92,210,255); BLUE_L=(90,180,255,255)
RED=(180,40,25,255); RED_D=(110,20,10,255)
GOLD=(251,214,8,255); ORANGE=(244,123,17,255); YELLOW=(255,220,80,255)
STONE=(150,145,135,255); STONE_D=(95,90,80,255)

def canvas(w,h): 
    im=Image.new('RGBA',(w,h),(0,0,0,0)); return im,ImageDraw.Draw(im)
def save(im,name):
    # subtle dither inside opaque non-outline pixels
    rnd=random.Random(name)
    px=im.load()
    for y in range(im.height):
        for x in range(im.width):
            r,g,b,a=px[x,y]
            if a and (r,g,b) not in [(38,21,10),(15,5,1)] and rnd.random()<0.06:
                f=0.88 if rnd.random()<0.5 else 1.10
                px[x,y]=(min(255,int(r*f)),min(255,int(g*f)),min(255,int(b*f)),a)
    im.save(os.path.join(OUT,name+'.png')); return im
def rect(d,box,fill,outline=O): d.rectangle(box,fill=fill,outline=outline)
def poly(d,pts,fill,outline=O): d.polygon(pts,fill=fill,outline=outline)
def line(d,pts,fill,width=1): d.line(pts,fill=fill,width=width)
def ell(d,box,fill,outline=O): d.ellipse(box,fill=fill,outline=outline)

# ---------- ANIMALS 28x20 ----------
def animal(kind):
    im,d=canvas(28,20)
    if kind=='cow': body,body2,leg=WHITE,MUD,CREAM
    elif kind=='buffalo': body,body2,leg=GREY_D,(50,44,40,255),GREY_D
    else: body,body2,leg=(235,230,215,255),GREY_L,(220,212,195,255)
    # tail
    line(d,[(3,6),(1,12)],body2,2); ell(d,[0,11,3,15],WOOD_D,None)
    # legs
    for x in (6,10,18,21):
        rect(d,[x,13,x+2,18],leg); rect(d,[x,18,x+2,19],OD,None)
    # body
    ell(d,[3,4,22,15],body)
    rect(d,[6,5,19,13],body,None)
    line(d,[(5,14),(20,14)],body2,1)
    if kind=='cow':
        ell(d,[7,6,13,11],BROWN,None); ell(d,[15,9,20,13],TAN,None); ell(d,[11,11,15,14],BROWN,None)
        ell(d,[14,13,19,17],PINK)  # udder
    if kind=='buffalo':
        ell(d,[5,2,14,8],body,None)  # hump
        line(d,[(6,5),(18,5)],GREY,1)
    if kind=='goat':
        ell(d,[8,7,14,12],GREY_L,None)
        ell(d,[15,13,19,16],PINK)
    # head right
    if kind=='buffalo':
        ell(d,[19,5,27,14],GREY)
        # curved horns hugging head
        d.arc([18,3,25,10],start=200,end=330,fill=MUD2,width=2)
        line(d,[(19,5),(17,4)],MUD2,1); line(d,[(24,5),(26,4)],MUD2,1)
        ell(d,[22,10,27,14],GREY_L,None)
    elif kind=='cow':
        ell(d,[20,4,27,12],body)
        line(d,[(21,4),(19,1)],CREAM,2); line(d,[(25,4),(27,1)],CREAM,2)  # horns
        ell(d,[19,5,22,8],PINK,None)  # ear
        ell(d,[23,8,27,12],PINK,None)  # muzzle
    else:
        ell(d,[20,3,27,11],body)
        d.arc([18,0,26,7],start=200,end=340,fill=MUD2,width=2)  # swept horns
        ell(d,[19,5,22,9],GREY_L,None)  # floppy ear
        poly(d,[(24,10),(26,10),(25,15)],GREY_L)  # beard
        ell(d,[24,8,27,11],PINK,None)
    d.point((24,7),fill=OD); d.point((26,10),fill=OD)
    return save(im,kind)

# ---------- BUILDINGS 66x48 ----------
def hut_base(d,wall=MUD,roof=STRAW2,roof2=STRAW_D,x0=3,x1=62,wall_top=24):
    # side wall (right, darker) for slight iso feel
    poly(d,[(x1-8,wall_top),(x1,wall_top-5),(x1,42),(x1-8,46)],MUD2)
    rect(d,[x0,wall_top,x1-8,46],wall)
    # mud brick speckle lines
    for y in range(wall_top+5,45,6): line(d,[(x0+2,y),(x1-11,y)],MUD2,1)
    # thatch roof
    poly(d,[(x0-2,wall_top+2),(14,6),(x1-14,6),(x1+1,wall_top-3),(x1-8,wall_top+2)],roof)
    poly(d,[(x1-14,6),(x1+1,wall_top-3),(x1-8,wall_top+2),(x1-14,wall_top+2)],roof2,None)
    # thatch strokes
    rnd=random.Random(x1)
    for i in range(46):
        x=rnd.randint(x0+2,x1-12); y=rnd.randint(9,wall_top-2)
        line(d,[(x,y),(x-2,y+4)],STRAW3 if i%2 else STRAW,1)
    line(d,[(x0-2,wall_top+2),(x1-8,wall_top+2)],STRAW_D,2)
    # ground shadow
    ell(d,[x0,44,x1,48],(0,0,0,70),None)

def door(d,x,y=32,w=9,h=14):
    rect(d,[x,y,x+w,y+h],WOOD_D); line(d,[(x+w//2,y),(x+w//2,y+h)],WOOD2,1)
    d.point((x+w-2,y+h//2),fill=GOLD)
def window(d,x,y,w=8,h=8,fill=(60,40,20,255)):
    rect(d,[x,y,x+w,y+h],fill); line(d,[(x+w//2,y),(x+w//2,y+h)],WOOD2,1); line(d,[(x,y+h//2),(x+w,y+h//2)],WOOD2,1)

def church():
    im,d=canvas(66,48)
    ell(d,[2,44,64,48],(0,0,0,70),None)
    # tower left
    rect(d,[6,14,20,46],WHITE); rect(d,[6,14,20,18],MUD,None)
    poly(d,[(4,15),(13,3),(22,15)],RED_D)
    # cross on tower
    line(d,[(13,0),(13,5)],GOLD,2); line(d,[(11,2),(15,2)],GOLD,2)
    window(d,10,20,7,10,BLUE_L)
    # nave
    rect(d,[20,24,58,46],WHITE)
    poly(d,[(18,25),(39,10),(60,25)],RED)
    for x in range(24,56,6): line(d,[(x,22),(x+4,14)],RED_D,1)
    line(d,[(39,5),(39,11)],GOLD,2); line(d,[(37,7),(41,7)],GOLD,2)
    # arched door + windows
    rect(d,[34,32,44,46],WOOD_D); d.pieslice([34,27,44,37],180,360,fill=WOOD_D,outline=O)
    line(d,[(39,29),(39,46)],WOOD2,1)
    window(d,24,30,7,10,BLUE_L); window(d,48,30,7,10,BLUE_L)
    return save(im,'church')

def shop():
    im,d=canvas(66,48); hut_base(d)
    # striped awning
    for i,x in enumerate(range(8,54,7)):
        poly(d,[(x,25),(x+7,25),(x+9,32),(x+2,32)],RED if i%2==0 else CREAM)
    line(d,[(8,32),(56,32)],O,1)
    # counter
    rect(d,[10,38,52,46],WOOD); line(d,[(10,41),(52,41)],WOOD_L,1)
    for x in (16,26,36,46): line(d,[(x,38),(x,46)],WOOD_D,1)
    # goods: jars, sacks, fruit
    ell(d,[13,31,19,39],TAN); rect(d,[15,29,17,32],BROWN2)
    ell(d,[22,32,29,39],MUD); line(d,[(24,32),(27,32)],WOOD_D,2)
    for cx,cy,c in [(35,35,RED),(39,34,ORANGE),(37,31,GOLD),(43,35,GREEN),(47,33,RED)]:
        ell(d,[cx-3,cy-3,cx+3,cy+3],c)
    # hanging sign
    line(d,[(56,24),(56,29)],O,1); rect(d,[51,29,61,36],WOOD_L); ell(d,[54,30,58,34],GOLD,None)
    return save(im,'shop')

def byre():
    im,d=canvas(66,48)
    ell(d,[2,44,64,48],(0,0,0,70),None)
    rect(d,[6,24,58,46],(70,50,30,255))  # dark interior
    poly(d,[(2,26),(16,7),(50,7),(64,26)],STRAW2)
    rnd=random.Random(7)
    for i in range(50):
        x=rnd.randint(8,56); y=rnd.randint(10,23); line(d,[(x,y),(x-2,y+4)],STRAW3 if i%2 else STRAW,1)
    line(d,[(2,26),(64,26)],STRAW_D,2)
    for x in (6,24,42,56): rect(d,[x,26,x+3,46],WOOD_D)  # posts
    # cow inside (head+body hint)
    ell(d,[10,30,36,43],WHITE); ell(d,[15,32,25,40],BROWN,None)
    ell(d,[33,27,45,38],WHITE); ell(d,[39,33,45,38],PINK,None)
    line(d,[(34,27),(32,24)],CREAM,2); line(d,[(43,27),(45,24)],CREAM,2)
    d.point((40,31),fill=OD)
    # hay pile + fence
    poly(d,[(50,46),(56,38),(62,46)],STRAW); 
    for i in range(8): line(d,[(48+i,44),(50+i,38)],STRAW3,1)
    line(d,[(4,44),(62,44)],WOOD,1)
    for x in range(6,62,9): rect(d,[x,39,x+2,46],WOOD2)
    return save(im,'byre')

def training():
    im,d=canvas(66,48); hut_base(d,wall=MUD2)
    door(d,8,32,9,14)
    # target on wall
    for r,c in [(8,WHITE),(6,RED),(4,WHITE),(2,RED)]:
        ell(d,[33-r,36-r,33+r,36+r],c)
    d.point((33,36),fill=GOLD)
    line(d,[(33,36),(42,30)],WOOD_D,1); poly(d,[(42,30),(45,27),(44,32)],BLUE_L)
    # training dummy right
    line(d,[(52,46),(52,30)],WOOD_D,3); line(d,[(46,34),(58,34)],WOOD_D,3)
    ell(d,[49,24,55,31],STRAW); rect(d,[48,31,56,40],MUD2)
    line(d,[(48,36),(56,36)],RED_D,2)
    # crossed spears left of door
    line(d,[(22,46),(28,28)],WOOD,2); poly(d,[(28,28),(30,23),(26,25)],STONE)
    line(d,[(30,46),(24,28)],WOOD,2); poly(d,[(24,28),(22,23),(26,25)],STONE)
    return save(im,'training')

def long_hut():
    im,d=canvas(66,48); hut_base(d,x0=2,x1=64,wall_top=26)
    for x in (8,28,46): door(d,x,33,8,13)
    window(d,19,32,7,7); window(d,38,32,7,7)
    # smoke + chimney stones
    rect(d,[50,4,55,10],STONE_D)
    ell(d,[50,0,56,5],(200,200,200,180),None); ell(d,[54,-2,61,4],(220,220,220,140),None)
    # pots by doors
    ell(d,[17,41,22,46],TAN); ell(d,[55,41,60,46],BROWN)
    return save(im,'long_hut')

# ---------- TILES 22x16 ----------
def rice(ripe):
    im,d=canvas(22,16)
    rect(d,[0,9,22,15],(90,65,35,255),None)  # mud/water base
    line(d,[(0,11),(22,11)],BLUE,1); line(d,[(0,14),(22,14)],BLUE_L,1)
    rnd=random.Random(3 if ripe else 4)
    for x in range(2,21,4):
        for dx in (-1,0,1):
            top=2+rnd.randint(0,3)
            line(d,[(x,13),(x+dx*2,top+4)],GREEN_D if not ripe else STRAW3,1)
            if ripe:
                # drooping golden head
                for k in range(4): d.point((x+dx*2+k//2,top+k),fill=GOLD if k%2 else STRAW)
            else:
                line(d,[(x+dx*2,top+4),(x+dx*3,top)],GREEN_L,1)
    return save(im,'rice_ripe' if ripe else 'rice_field')

def bridge():
    im,d=canvas(22,16)
    rect(d,[0,12,22,15],BLUE,None); line(d,[(2,13),(8,13)],BLUE_L,1); line(d,[(13,14),(20,14)],BLUE_L,1)
    # supports
    rect(d,[3,9,5,14],WOOD_D); rect(d,[17,9,19,14],WOOD_D)
    # gently arched plank deck (light, readable)
    for i,x in enumerate(range(0,22,3)):
        y=9-int(2*math.sin(math.pi*(x+1)/22))
        rect(d,[x,y,x+2,y+2],WOOD_L if i%2 else TAN)
    # thin handrail
    pts=[(x,5-int(2*math.sin(math.pi*x/22))) for x in range(0,23,2)]
    line(d,pts,WOOD,1)
    for x in (1,6,11,16,20):
        y=9-int(2*math.sin(math.pi*x/22)); line(d,[(x,y),(x,y-4)],WOOD_D,1)
    return save(im,'bridge')

def grave():
    im,d=canvas(22,16)
    ell(d,[1,10,21,15],(90,65,35,255))  # mound
    ell(d,[4,8,18,14],MUD2,None)
    # headstone
    rect(d,[8,2,14,11],STONE); d.pieslice([8,0,14,6],180,360,fill=STONE,outline=O)
    line(d,[(11,4),(11,9)],STONE_D,1); line(d,[(9,6),(13,6)],STONE_D,1)
    for x,y,c in [(3,11,RED),(5,13,WHITE),(17,12,GOLD),(19,10,PINK)]:
        d.point((x,y),fill=c); line(d,[(x,y+1),(x,y+3)],GREEN_D,1)
    return save(im,'grave')

def cage():
    im,d=canvas(22,16)
    rect(d,[2,2,20,14],(35,24,14,255))
    # eyes inside
    d.point((9,8),fill=GOLD); d.point((13,8),fill=GOLD)
    ell(d,[7,10,15,13],GREY_D,None)
    for x in range(2,21,3): rect(d,[x,2,x+1,14],WOOD_L,None)
    rect(d,[1,1,21,3],WOOD_D); rect(d,[1,13,21,15],WOOD_D)
    rect(d,[15,6,18,9],STONE_D)  # lock
    d.point((16,7),fill=OD)
    return save(im,'cage')

def trap_pit():
    im,d=canvas(22,16)
    ell(d,[1,4,21,15],(60,40,20,255))
    ell(d,[4,6,18,14],OD,None)
    for x in (6,9,12,15): poly(d,[(x,14),(x+1,8),(x+2,14)],CREAM)  # spikes
    # leaf cover edges
    for x,y in [(1,5),(4,3),(9,2),(15,3),(19,5),(2,12),(19,12)]:
        ell(d,[x,y,x+4,y+3],GREEN); line(d,[(x,y+1),(x+3,y+1)],GREEN_D,1)
    line(d,[(0,3),(7,7)],WOOD,1)  # trip rope
    return save(im,'trap_pit')

# ---------- ITEMS 16x16 ----------
def drum():
    im,d=canvas(16,16)
    ell(d,[2,2,14,7],CREAM)
    rect(d,[2,4,14,13],BROWN); ell(d,[2,11,14,15],BROWN2)
    ell(d,[3,2,13,6],WHITE,None)
    for x in (4,7,10,13):
        line(d,[(x,5),(x-1,13)],STRAW,1); line(d,[(x,5),(x+1,13)],STRAW3,1)
    line(d,[(2,8),(14,8)],RED_D,1)
    # sticks
    line(d,[(1,0),(6,4)],WOOD_L,1); line(d,[(15,0),(10,4)],WOOD_L,1); d.point((1,0),fill=CREAM); d.point((15,0),fill=CREAM)
    return save(im,'drum')

def torch():
    im,d=canvas(16,16)
    line(d,[(6,15),(9,7)],WOOD_D,3); line(d,[(6,15),(9,7)],WOOD_L,1)
    rect(d,[7,6,11,9],WOOD2)
    poly(d,[(9,0),(13,5),(11,9),(6,9),(5,4)],ORANGE,ORANGE)
    poly(d,[(9,2),(11,5),(10,9),(7,9),(7,5)],YELLOW,YELLOW)
    d.point((9,6),fill=WHITE); d.point((13,2),fill=ORANGE); d.point((4,3),fill=GOLD)
    return save(im,'torch')

def bow():
    im,d=canvas(16,16)
    d.arc([1,0,15,16],start=300,end=60,fill=WOOD,width=2)
    d.arc([2,1,14,15],start=300,end=60,fill=WOOD_L,width=1)
    line(d,[(11,1),(11,15)],CREAM,1)  # string (approx chord)
    line(d,[(1,8),(15,8)],WOOD_D,1)  # arrow pointing right
    poly(d,[(15,8),(12,6),(12,10)],STONE)
    poly(d,[(1,8),(4,6),(4,8)],RED); poly(d,[(1,8),(4,10),(4,8)],RED_D)
    return save(im,'bow')

def shield():
    im,d=canvas(16,16)
    ell(d,[2,1,14,15],WOOD)
    ell(d,[4,3,12,13],WOOD_L,None)
    line(d,[(8,1),(8,15)],WOOD_D,2); line(d,[(2,8),(14,8)],WOOD_D,1)
    ell(d,[6,6,10,10],STONE); d.point((8,8),fill=WHITE)
    for a in range(0,360,45):
        x=int(8+5.5*math.cos(math.radians(a))); y=int(8+6.5*math.sin(math.radians(a)))
        d.point((x,y),fill=GOLD)
    return save(im,'shield')

sprites={}
for k in ('cow','buffalo','goat'): sprites[k]=animal(k)
sprites['church']=church(); sprites['shop']=shop(); sprites['byre']=byre()
sprites['rice_field']=rice(False); sprites['rice_ripe']=rice(True)
sprites['bridge']=bridge(); sprites['grave']=grave(); sprites['cage']=cage(); sprites['trap_pit']=trap_pit()
sprites['training']=training(); sprites['long_hut']=long_hut()
sprites['drum']=drum(); sprites['torch']=torch(); sprites['bow']=bow(); sprites['shield']=shield()

order=['cow','buffalo','goat','church','shop','byre','rice_field','rice_ripe','bridge','grave','cage','trap_pit','training','long_hut','drum','torch','bow','shield']
# contact sheet
cols,cell_w,cell_h=5,300,230
rows=math.ceil(len(order)/cols)
sheet=Image.new('RGBA',(cols*cell_w,rows*cell_h),(46,74,38,255))
sd=ImageDraw.Draw(sheet)
try: font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',20)
except: font=ImageFont.load_default()
for i,name in enumerate(order):
    cx,cy=(i%cols)*cell_w,(i//cols)*cell_h
    # checker-ish grass tile bg
    for yy in range(0,cell_h-34,22):
        for xx in range(0,cell_w,22):
            if ((xx+yy)//22)%2==0: sd.rectangle([cx+xx,cy+yy,cx+xx+21,cy+yy+21],fill=(56,88,44,255))
    im=sprites[name]
    scale=max(1,min((cell_w-30)//im.width,(cell_h-60)//im.height))
    big=im.resize((im.width*scale,im.height*scale),Image.NEAREST)
    sheet.alpha_composite(big,(cx+(cell_w-big.width)//2,cy+(cell_h-34-big.height)//2))
    sd.rectangle([cx,cy+cell_h-34,cx+cell_w,cy+cell_h],fill=(30,30,30,255))
    sd.text((cx+12,cy+cell_h-28),f"{name}  {im.width}x{im.height}  x{scale}",font=font,fill=(255,255,255,255))
    sd.rectangle([cx,cy,cx+cell_w-1,cy+cell_h-1],outline=(20,20,20,255))
sheet_path=os.path.expanduser('~/workspace/prehistoric-tribes/analysis/new-sprites-contact.png')
sheet.save(sheet_path)
for n in order:
    p=os.path.join(OUT,n+'.png'); im=Image.open(p)
    print(n,im.size,im.mode,os.path.getsize(p),'alpha_range',im.convert('RGBA').getchannel('A').getextrema())
print('contact',sheet_path,sheet.size)
