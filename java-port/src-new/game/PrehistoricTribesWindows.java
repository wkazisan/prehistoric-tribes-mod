package game;
import javax.swing.*; import java.awt.*; import java.awt.event.*; import java.awt.image.BufferedImage;
import java.io.*; import java.util.*; import javax.sound.midi.*;
/** Desktop window: menus, parchment HUD, BUILD bar, mouse orders, music, save/load. */
public class PrehistoricTribesWindows extends JPanel implements MouseListener,MouseMotionListener,MouseWheelListener,KeyListener{
 enum Scr{SPLASH,MENU,LEVELS,OPTIONS,HELP,ABOUT,STORY,GAME,PAUSE,SAVE,LOAD,END}
 Data data=new Data(); Sim sim; Scr scr=Scr.SPLASH; int splashT=0,menuSel=0,levelSel=0,diff=0,pendingQ=0;
 boolean musicOn=true,hintsOn=true,saving=true; int speed=1; double zoom=3,camX=0,camY=0;
 java.util.List<Sim.V> sel=new ArrayList<>(); Sim.Bld selB=null;
 Point dragStart=null,dragNow=null,mouse=new Point(); int buildType=-1; boolean buildMenu=false,fullMap=false;
 javax.swing.Timer timer; Sequencer seq; int song=-1; long lastNs=System.nanoTime();
 static final Color PARCH=new Color(222,184,120),PARCH2=new Color(196,152,84),INK=new Color(60,38,14),YEL=new Color(255,210,40);
 public PrehistoricTribesWindows(){
  data.load(); sim=new Sim(data); setPreferredSize(new Dimension(1280,800)); setFocusable(true);
  addMouseListener(this);addMouseMotionListener(this);addMouseWheelListener(this);addKeyListener(this);
  timer=new javax.swing.Timer(50,e->{step();repaint();});timer.start();
  playSong(0);
 }
 void step(){
  if(scr==Scr.SPLASH){if(++splashT>40)scr=Scr.MENU;return;}
  if(scr==Scr.GAME){for(int i=0;i<speed;i++)sim.tick(0.05);
   // camera keys handled in keyPressed sets; edge scroll
   if(mouse.x<8)camX-=6; if(mouse.x>getWidth()-8)camX+=6; if(mouse.y<40)camY-=6; if(mouse.y>getHeight()-8)camY+=6;
   clampCam();
   if(sim.over)scr=Scr.END;
  }
 }
 void clampCam(){camX=Math.max(0,Math.min(Math.max(0,sim.w*Sim.TW*zoom-getWidth()),camX));
  camY=Math.max(0,Math.min(Math.max(0,sim.h*Sim.TH*zoom-getHeight()),camY));}
 void startGame(int q){pendingQ=q;scr=Scr.STORY;playSong(1);}
 void beginLevel(){sim.start(pendingQ,diff);sel.clear();selB=null;buildMenu=false;buildType=-1;
  camX=Math.max(0,(data.r(150,pendingQ*2)*Sim.TW)*zoom-getWidth()/2.0);
  camY=Math.max(0,(data.r(150,pendingQ*2+1)*Sim.TH)*zoom-getHeight()/2.0);clampCam();scr=Scr.GAME;}
 // ---------- music (original sa MIDI) ----------
 void playSong(int idx){
  if(!musicOn||data.rawSA==null)return; if(song==idx&&seq!=null&&seq.isRunning())return;
  int[] off={0,8014,14329,19977,23382},len={8014,6315,5648,3405,3234};
  try{if(seq!=null){seq.stop();seq.close();}
   seq=MidiSystem.getSequencer();seq.open();
   seq.setSequence(new ByteArrayInputStream(data.rawSA,off[idx],len[idx]));
   seq.setLoopCount(Sequencer.LOOP_CONTINUOUSLY);seq.start();song=idx;
  }catch(Exception e){System.err.println("music: "+e.getMessage());}
 }
 void stopMusic(){if(seq!=null)seq.stop();song=-1;}
 // ---------- painting ----------
 protected void paintComponent(Graphics g0){
  super.paintComponent(g0);Graphics2D g=(Graphics2D)g0;
  g.setRenderingHint(RenderingHints.KEY_INTERPOLATION,RenderingHints.VALUE_INTERPOLATION_NEAREST_NEIGHBOR);
  switch(scr){
   case SPLASH: splash(g);break;
   case MENU: menu(g);break;
   case LEVELS: levels(g);break;
   case OPTIONS: options(g);break;
   case HELP: help(g);break;
   case ABOUT: about(g);break;
   case STORY: story(g);break;
   case GAME: case PAUSE: case SAVE: case LOAD: game(g);
     if(scr==Scr.PAUSE)pauseMenu(g); if(scr==Scr.SAVE||scr==Scr.LOAD)saveMenu(g); break;
   case END: game(g); endScreen(g);break;
  }
 }
 void bg(Graphics2D g){BufferedImage im=data.image("menu/background_pi8.png");
  g.setColor(new Color(24,40,24));g.fillRect(0,0,getWidth(),getHeight());
  if(im!=null)g.drawImage(im,0,0,getWidth(),getHeight(),null);
  g.setColor(new Color(0,0,0,90));g.fillRect(0,0,getWidth(),getHeight());}
 void parch(Graphics2D g,int x,int y,int w,int h){
  g.setColor(PARCH);g.fillRoundRect(x,y,w,h,14,14);g.setColor(PARCH2);g.drawRoundRect(x,y,w,h,14,14);
  g.setColor(new Color(160,116,52));g.drawRoundRect(x+3,y+3,w-6,h-6,10,10);}
 void title(Graphics2D g,String s,int x,int y,int size){g.setFont(new Font("SansSerif",Font.BOLD,size));
  g.setColor(Color.BLACK);g.drawString(s,x+2,y+2);g.setColor(YEL);g.drawString(s,x,y);}
 void center(Graphics2D g,String s,int y,int size,Color c){g.setFont(new Font("SansSerif",Font.BOLD,size));
  g.setColor(c);g.drawString(s,(getWidth()-g.getFontMetrics().stringWidth(s))/2,y);}
 void splash(Graphics2D g){g.setColor(Color.WHITE);g.fillRect(0,0,getWidth(),getHeight());
  BufferedImage im=data.image(splashT<14?"menu/l0.png":splashT<28?"menu/l1.png":"menu/l2.png");
  if(im==null)im=data.image("menu/title_art.png");
  if(im!=null){int h=getHeight()*3/4,w=im.getWidth()*h/im.getHeight();g.drawImage(im,(getWidth()-w)/2,getHeight()/8,w,h,null);}}
 String[] menuItems={"PLAY","HELP","OPTIONS","ABOUT","EXIT"};
 void menu(Graphics2D g){bg(g);
  BufferedImage t=data.image("menu/title_art.png");
  if(t!=null)g.drawImage(t,getWidth()/2-180,30,360,220,null);
  
  int x=getWidth()/2-160,y=340;
  parch(g,x-30,y-40,380,330);
  for(int i=0;i<menuItems.length;i++){int yy=y+i*58;
   if(i==menuSel){g.setColor(new Color(120,80,30));g.fillRoundRect(x-10,yy-34,340,46,10,10);}
   g.setFont(new Font("SansSerif",Font.BOLD,30));g.setColor(i==menuSel?YEL:INK);
   g.drawString(menuItems[i],x+20,yy);}
  center(g,"mouse / arrows + Enter",getHeight()-30,16,Color.WHITE);}
 void levels(Graphics2D g){bg(g);title(g,"SELECT LEVEL  (all unlocked)",getWidth()/2-300,70,36);
  int x=getWidth()/2-360,y=110;parch(g,x-20,y-30,760,600);
  for(int q=0;q<12;q++){int yy=y+q*46;
   if(q==levelSel){g.setColor(new Color(120,80,30));g.fillRoundRect(x-5,yy-30,730,40,8,8);}
   g.setFont(new Font("SansSerif",Font.BOLD,22));g.setColor(q==levelSel?YEL:INK);
   String kind=q<8?"Campaign "+(q+1):"Custom";
   g.drawString(kind+"  —  "+Data.LNAME[q]+"   "+Data.LSIZE[q][0]+"x"+Data.LSIZE[q][1],x+15,yy);}
  g.setFont(new Font("SansSerif",Font.BOLD,20));g.setColor(INK);
  g.drawString("Difficulty: "+(diff==0?"EASY":"HARD")+"   (D to change, Esc back)",x+15,y+12*46+8);}
 void options(Graphics2D g){bg(g);int x=getWidth()/2-260,y=180;parch(g,x,y,520,360);
  title(g,"OPTIONS",x+150,y+60,36);g.setFont(new Font("SansSerif",Font.BOLD,26));g.setColor(INK);
  g.drawString("MUSIC   "+(musicOn?"ON":"OFF"),x+80,y+140);
  g.drawString("HINTS   "+(hintsOn?"ON":"OFF"),x+80,y+200);
  g.drawString("SPEED   x"+speed,x+80,y+260);
  g.setFont(new Font("SansSerif",Font.PLAIN,18));g.drawString("click row to change, Esc back",x+80,y+320);}
 void help(Graphics2D g){bg(g);int x=getWidth()/2-430,y=70;parch(g,x,y,860,640);
  title(g,"HELP",x+350,y+55,36);g.setFont(new Font("SansSerif",Font.PLAIN,21));g.setColor(INK);
  String[] L={"Left click / drag: select villagers.  Right click: move / gather / hunt / attack.",
   "Right click tree = wood, stone pile = stone, bush = food, shore fish = fish, animal = hunt.",
   "Q or BUILD button: build menu. Choose building, click ground to place. Workers build it.",
   "Kitchen needs a cook (select villager, right-click kitchen). Raw food -> cooked food.",
   "Villagers eat, sleep in huts, dance at disco, train at gym/range, craft at armoury.",
   "Arm villagers from weapon stock (select, press A). Call to arms: C. Guard: G.",
   "Camera: WASD/arrows, edge scroll, mouse wheel zoom, minimap click, M full map.",
   "Esc: pause (save/load/options).  +/- game speed.  F5 quick save, F9 quick load.",
   "Win: destroy enemy buildings (tutorial/escape/peaceful differ). Lose: tribe or chief's hut falls.",
   "","Buildings: "+String.join(", ",Data.BLABEL)};
  int yy=y+110;for(String s:L){g.drawString(s,x+35,yy);yy+=34;}}
 void about(Graphics2D g){bg(g);int x=getWidth()/2-360,y=150;parch(g,x,y,720,420);
  title(g,"ABOUT",x+260,y+60,36);g.setFont(new Font("SansSerif",Font.PLAIN,22));g.setColor(INK);
  g.drawString("Prehistoric Tribes (2008) — private Java port for Zisan.",x+50,y+140);
  g.drawString("Personal fun/education only. Not for sale or distribution.",x+50,y+185);
  g.drawString("Original data/sprites/music from his v0.0.20 JAR.",x+50,y+230);
  g.drawString("Esc back",x+50,y+320);}
 void story(Graphics2D g){bg(g);
  BufferedImage im=data.pi8!=null&&data.pi8.length>pendingQ%10?data.pi8[pendingQ%10]:null;
  if(im!=null)g.drawImage(im,getWidth()/2-440,60,880,475,null);
  int x=getWidth()/2-440,y=555;parch(g,x,y,880,150);
  title(g,Data.LNAME[pendingQ].toUpperCase(),x+30,y+50,32);
  g.setFont(new Font("SansSerif",Font.PLAIN,22));g.setColor(INK);
  g.drawString(sim.objectiveFor(pendingQ),x+30,y+95);
  g.drawString("Click / Enter to play",x+30,y+130);}
 // ----- game rendering -----
 int sx(double wx){return (int)(wx*Sim.TW*zoom-camX);}
 int sy(double wy){return (int)(wy*Sim.TH*zoom-camY);}
 void game(Graphics2D g){
  g.setColor(Color.BLACK);g.fillRect(0,0,getWidth(),getHeight());
  int x0=Math.max(0,(int)(camX/(Sim.TW*zoom))-2),x1=Math.min(sim.w-1,(int)((camX+getWidth())/(Sim.TW*zoom))+2);
  int y0=Math.max(0,(int)(camY/(Sim.TH*zoom))-4),y1=Math.min(sim.h-1,(int)((camY+getHeight())/(Sim.TH*zoom))+2);
  // ground
  for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++){
   int t=sim.tiles[y*sim.w+x];
   if(!sim.explored[y*sim.w+x])continue;
   BufferedImage im=data.image(String.format("tiles/tile_%03d.png",t));
   if(im!=null)g.drawImage(im,sx(x)- (int)(22*zoom)+ (int)(22*zoom),sy(y)-(int)(48*zoom),(int)(66*zoom),(int)(80*zoom),null);
   // tile image anchor (22,48) in 66x80: draw so tile cell at sx,sy
   // (above simplified: offset corrected below by overdraw order)
  }
  // objects sorted by y: buildings, animals, villagers, projectiles
  java.util.List<Object[]> objs=new ArrayList<>();
  for(Sim.Bld b:sim.bs)if(!b.dead&&sim.explored[Math.min(sim.h-1,b.ty)*sim.w+Math.min(sim.w-1,b.tx)])objs.add(new Object[]{b.ty+Data.B[b.type][1],b});
  for(Sim.Ani a:sim.as)if(!a.dead&&exploredAt(a.x,a.y))objs.add(new Object[]{a.y,a});
  for(Sim.V v:sim.vs)if(!v.dead&&!v.inside&&(v.tribe==0||exploredAt(v.x,v.y)))objs.add(new Object[]{v.y,v});
  objs.sort(Comparator.comparingDouble(o->((Number)o[0]).doubleValue()));
  for(Object[] o:objs){Object e=o[1];
   if(e instanceof Sim.Bld)drawBuilding(g,(Sim.Bld)e);
   else if(e instanceof Sim.Ani)drawAnimal(g,(Sim.Ani)e);
   else drawVillager(g,(Sim.V)e);}
  for(Sim.Proj p:sim.ps){double px=p.x+(p.tx-p.x)*(p.t/p.dur),py=p.y+(p.ty-p.y)*(p.t/p.dur)-Math.sin(Math.PI*p.t/p.dur)*1.2;
   g.setColor(Color.DARK_GRAY);g.fillOval(sx(px),sy(py),(int)(4*zoom),(int)(4*zoom));}
  // fog unexplored
  g.setColor(Color.BLACK);
  for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++)if(!sim.explored[y*sim.w+x])
   g.fillRect(sx(x),sy(y),(int)(Sim.TW*zoom)+1,(int)(Sim.TH*zoom)+1);
  if(buildType>=0){int tx=(int)((mouse.x+camX)/(Sim.TW*zoom)),ty=(int)((mouse.y+camY)/(Sim.TH*zoom));
   g.setColor(new Color(0,255,0,110));g.fillRect(sx(tx),sy(ty),(int)(Data.B[buildType][0]*Sim.TW*zoom),(int)(Data.B[buildType][1]*Sim.TH*zoom));}
  if(dragStart!=null&&dragNow!=null){g.setColor(Color.GREEN);
   g.drawRect(Math.min(dragStart.x,dragNow.x),Math.min(dragStart.y,dragNow.y),
    Math.abs(dragNow.x-dragStart.x),Math.abs(dragNow.y-dragStart.y));}
  hud(g); if(buildMenu)buildBar(g); minimap(g,fullMap);
  if(selB!=null&&!selB.dead)buildingPanel(g);
  else if(!sel.isEmpty())villagerPanel(g);
 }
 boolean exploredAt(double x,double y){int xi=(int)x,yi=(int)y;return xi>=0&&yi>=0&&xi<sim.w&&yi<sim.h&&sim.explored[yi*sim.w+xi];}
 void drawBuilding(Graphics2D g,Sim.Bld b){
  String name=Data.BNAME[b.type];
  BufferedImage im=data.image("buildings/"+name+"_l"+b.level+".png");
  if(b.progress<1){BufferedImage c=data.image("buildings/construction_"+Data.B[b.type][0]+"x"+Data.B[b.type][1]+".png");if(c!=null)im=c;}
  int bw=(int)(Data.B[b.type][0]*Sim.TW*zoom),bh=(int)(Data.B[b.type][1]*Sim.TH*zoom);
  if(im!=null){int ih=(int)(im.getHeight()*zoom),iw=(int)(im.getWidth()*zoom);
   g.drawImage(im,sx(b.tx)+(bw-iw)/2,sy(b.ty)+bh-ih,iw,ih,null);}
  if(selB==b){g.setColor(Color.GREEN);g.drawRect(sx(b.tx),sy(b.ty),bw,bh);}
  if(b.hp<b.maxhp||b.progress<1){g.setColor(Color.BLACK);g.fillRect(sx(b.tx),sy(b.ty)-8,bw,5);
   g.setColor(b.progress<1?Color.ORANGE:Color.GREEN);g.fillRect(sx(b.tx),sy(b.ty)-8,(int)(bw*(b.progress<1?b.progress:b.hp/b.maxhp)),5);}
 }
 void drawVillager(Graphics2D g,Sim.V v){
  String kind=v.age<12?"child":v.age>60?"elder":v.sex==0?"male":"female";
  int d=((v.dir%8)+8)%8; // dir8: 0=E.. map roughly to sprite dirs
  BufferedImage im=data.image("villager/"+kind+"_d"+d+"_f"+v.frame+".png");
  if(im==null)im=data.image("villager/male_d0_f0.png");
  int s=(int)(48*zoom*0.75);
  if(sel.contains(v)){g.setColor(Color.GREEN);g.drawOval(sx(v.x)-s/3,sy(v.y)-s/6,s*2/3,s/3);}
  if(im!=null)g.drawImage(im,sx(v.x)-s/2,sy(v.y)-s+ (int)(6*zoom),s,s,null);
  if(v.tribe==1){g.setColor(Color.RED);g.fillRect(sx(v.x)-2,sy(v.y)-s,4,4);}
  if(v.chief){g.setColor(YEL);g.setFont(new Font("SansSerif",Font.BOLD,(int)(10*zoom)));g.drawString("*",sx(v.x)-3,sy(v.y)-s-2);}
  if(v.hp<v.maxhp){g.setColor(Color.BLACK);g.fillRect(sx(v.x)-12,sy(v.y)-s-6,24,4);
   g.setColor(Color.GREEN);g.fillRect(sx(v.x)-12,sy(v.y)-s-6,(int)(24*v.hp/v.maxhp),4);}
  String icon=taskIcon(v.task);
  if(icon!=null){BufferedImage ii=data.image("icons/"+icon+".png");
   if(ii!=null)g.drawImage(ii,sx(v.x)+8,sy(v.y)-s-10,22,22,null);}
  if(v.sick){g.setColor(new Color(180,0,0));g.drawString("!",sx(v.x)+10,sy(v.y)-s);}
 }
 String taskIcon(Sim.Task t){
  switch(t){case WOOD:return "task_cat13_tree";case STONE:return "task_cat05_stone_pot";
   case FOOD:return "task_cat07_basket";case FISH:return "task_cat15_fish";case HUNT:return "task_cat11_animal_head";
   case BUILD:case REPAIR:return "task_cat10_tent";case COOK:return "task_cat01_pot";
   case EAT:return "task_bubble_food_meat";case SLEEP:return "task_bubble_sleep_zzz";
   case DISCO:return "task_bubble_happy";case TRAIN:return "task_cat14_spear";
   case CRAFT:return "task_cat08_axe";case HEAL:return "task_bubble_heal_cross";
   case ATTACK:case ATTACK_B:return "task_bubble_weapon_club";case GUARD:return "task_cat16_eyes";
   case DEPOSIT:return "task_cat02_basket_hut";default:return null;}}
 void drawAnimal(Graphics2D g,Sim.Ani a){
  String sp=a.species==0?"boar":a.species==1?"saber":"deer";
  int frames=a.species==1?8:5;
  BufferedImage im=data.image("animals/"+sp+"_idle_a_d"+a.dir+"_f"+((sim.tick/6)%frames)+".png");
  if(im!=null){int iw=(int)(im.getWidth()*zoom),ih=(int)(im.getHeight()*zoom);
   g.drawImage(im,sx(a.x)-iw/2,sy(a.y)-ih,iw,ih,null);}
 }
 void hud(Graphics2D g){
  g.setColor(PARCH);g.fillRect(0,0,getWidth(),38);g.setColor(PARCH2);g.drawLine(0,38,getWidth(),38);
  g.setFont(new Font("SansSerif",Font.BOLD,19));g.setColor(INK);
  int[] st=sim.stock[0];
  String s="Villagers "+sim.pop(0)+"/"+sim.housing(0)+"   Food "+st[0]+"+"+st[1]+"   Wood "+st[2]+"   Stone "+st[3]+"   Bones "+st[4]
   +"   Weapons "+(st[5]+st[6]+st[7]+st[8]+st[9]+st[10])+"   "+Data.LNAME[sim.q]+"   x"+speed;
  g.drawString(s,14,26);
  g.setColor(new Color(120,80,30));g.fillRoundRect(getWidth()-250,4,110,30,8,8);
  g.setColor(YEL);g.drawString("BUILD (Q)",getWidth()-238,26);
  g.setColor(new Color(120,80,30));g.fillRoundRect(getWidth()-130,4,110,30,8,8);
  g.setColor(YEL);g.drawString("PAUSE",getWidth()-105,26);
  if(hintsOn&&sim.tick-sim.msgTick<400&&!sim.message.isEmpty()){
   parch(g,14,getHeight()-64,Math.min(760,30+sim.message.length()*11),44);
   g.setFont(new Font("SansSerif",Font.BOLD,20));g.setColor(INK);g.drawString(sim.message,30,getHeight()-36);}
 }
 void buildBar(Graphics2D g){ // his screenshot: tan bar, yellow BUILD, square icons, green check / red X
  int bh=190,y=getHeight()-bh;g.setColor(PARCH);g.fillRect(0,y,getWidth(),bh);
  g.setColor(PARCH2);g.drawLine(0,y,getWidth(),y);
  title(g,buildType>=0?Data.BLABEL[buildType].toUpperCase():"BUILD",getWidth()/2-70,y+42,34);
  int bw=86,gap=10,total=12*(bw+gap),x0=(getWidth()-total)/2;
  for(int i=0;i<12;i++){int x=x0+i*(bw+gap),yy=y+58;
   g.setColor(buildType==i?new Color(255,240,190):new Color(240,214,160));g.fillRect(x,yy,bw,86);
   g.setColor(INK);g.drawRect(x,yy,bw,86);
   BufferedImage im=data.image("buildings/"+Data.BNAME[i]+"_l1.png");
   if(im!=null)g.drawImage(im,x+8,yy+4,bw-16,52,null);
   g.setFont(new Font("SansSerif",Font.BOLD,12));g.setColor(INK);
   g.drawString(Data.BLABEL[i],x+4,yy+68);
   g.setFont(new Font("SansSerif",Font.PLAIN,12));
   g.drawString(Data.B[i][5]+"w "+Data.B[i][6]+"s"+(Data.B[i][7]>0?" "+Data.B[i][7]+"b":""),x+4,yy+82);}
  g.setColor(new Color(40,160,40));g.fillRect(14,y+bh-52,54,42);
  g.setColor(Color.WHITE);g.setFont(new Font("SansSerif",Font.BOLD,30));g.drawString("✓",28,y+bh-20);
  g.setColor(new Color(190,40,40));g.fillRect(getWidth()-68,y+bh-52,54,42);
  g.setColor(Color.WHITE);g.drawString("✕",getWidth()-54,y+bh-20);
  g.setFont(new Font("SansSerif",Font.PLAIN,16));g.setColor(INK);
  g.drawString(buildType>=0?"click ground to place (right-click/Esc cancel)":"choose a building",getWidth()/2-150,y+bh-22);
 }
 void minimap(Graphics2D g,boolean full){
  int mw=full?getWidth()-200:220,mh=full?getHeight()-160:(int)(220.0*sim.h/sim.w);
  int x=full?100:getWidth()-mw-12,y=full?80:48;
  parch(g,x-6,y-6,mw+12,mh+12);
  for(int ty=0;ty<sim.h;ty++)for(int tx=0;tx<sim.w;tx++){if(!sim.explored[ty*sim.w+tx])continue;
   int t=sim.tiles[ty*sim.w+tx];
   g.setColor(t>=6&&t<=8?new Color(40,90,200):t>=180&&t<=231?new Color(30,110,40):t<=2?new Color(110,190,70):new Color(210,170,90));
   g.fillRect(x+tx*mw/sim.w,y+ty*mh/sim.h,Math.max(1,mw/sim.w),Math.max(1,mh/sim.h));}
  for(Sim.Bld b:sim.bs)if(!b.dead&&(b.tribe==0||sim.explored[Math.min(sim.h-1,b.ty)*sim.w+Math.min(sim.w-1,b.tx)])){g.setColor(b.tribe==0?Color.WHITE:Color.RED);
   g.fillRect(x+b.tx*mw/sim.w,y+b.ty*mh/sim.h,4,4);}
  for(Sim.V v:sim.vs)if(!v.dead&&v.tribe==0){g.setColor(Color.YELLOW);g.fillRect(x+(int)(v.x*mw/sim.w),y+(int)(v.y*mh/sim.h),3,3);}
  g.setColor(Color.GREEN);g.drawRect(x+(int)(camX/(Sim.TW*zoom)*mw/sim.w),y+(int)(camY/(Sim.TH*zoom)*mh/sim.h),
   (int)(getWidth()/(Sim.TW*zoom)*mw/sim.w),(int)(getHeight()/(Sim.TH*zoom)*mh/sim.h));
 }
 void villagerPanel(Graphics2D g){Sim.V v=sel.get(0);int x=14,y=48;parch(g,x,y,330,150);
  g.setFont(new Font("SansSerif",Font.BOLD,22));g.setColor(INK);
  g.drawString(v.name+"  age "+v.age+(v.sex==0?"  male":"  female"),x+16,y+34);
  g.setFont(new Font("SansSerif",Font.PLAIN,18));
  g.drawString("HP "+(int)v.hp+"/"+(int)v.maxhp+"  mood "+(int)v.mood+"  "+v.task,x+16,y+64);
  g.drawString("hunger "+(int)v.hunger+"  sleep "+(int)v.sleep+"  weapon "+(v.weapon>=0?Data.WNAME[v.weapon]:"none"),x+16,y+92);
  g.drawString("selected "+sel.size()+"   A arm  G guard  C call to arms",x+16,y+122);}
 void buildingPanel(Graphics2D g){Sim.Bld b=selB;int x=14,y=48;parch(g,x,y,360,150);
  g.setFont(new Font("SansSerif",Font.BOLD,22));g.setColor(INK);
  g.drawString(Data.BLABEL[b.type]+"  level "+b.level,x+16,y+34);
  g.setFont(new Font("SansSerif",Font.PLAIN,18));
  g.drawString("HP "+(int)b.hp+"/"+(int)b.maxhp+(b.progress<1?"  building "+(int)(b.progress*100)+"%":""),x+16,y+64);
  g.drawString("U upgrade ("+Data.B[b.type][8]+"w "+Data.B[b.type][9]+"s)   R repair",x+16,y+94);
  g.drawString("right-click with villagers selected = work here",x+16,y+124);}
 void pauseMenu(Graphics2D g){g.setColor(new Color(0,0,0,120));g.fillRect(0,0,getWidth(),getHeight());
  int x=getWidth()/2-200,y=170;parch(g,x,y,400,430);title(g,"PAUSE",x+120,y+55,36);
  String[] it={"RESUME","SAVE","LOAD","OPTIONS","HELP","QUIT"};
  g.setFont(new Font("SansSerif",Font.BOLD,28));g.setColor(INK);
  for(int i=0;i<it.length;i++)g.drawString(it[i],x+90,y+120+i*52);}
 void saveMenu(Graphics2D g){g.setColor(new Color(0,0,0,120));g.fillRect(0,0,getWidth(),getHeight());
  int x=getWidth()/2-220,y=150;parch(g,x,y,440,470);title(g,saving?"SAVE":"LOAD",x+160,y+55,36);
  g.setFont(new Font("SansSerif",Font.BOLD,24));g.setColor(INK);
  for(int i=1;i<=6;i++){File f=slotFile(i);
   g.drawString("Slot "+i+(f.exists()?"  —  "+new Date(f.lastModified()):"  —  empty"),x+50,y+110+i*52);}}
 void endScreen(Graphics2D g){g.setColor(new Color(0,0,0,140));g.fillRect(0,0,getWidth(),getHeight());
  BufferedImage im=data.pi8!=null&&data.pi8.length>11?data.pi8[sim.won?10:11]:null;
  if(im!=null)g.drawImage(im,getWidth()/2-310,70,620,420,null);
  center(g,sim.won?"VICTORY!":"DEFEAT",560,52,YEL);
  center(g,"Score "+(sim.score+sim.pop(0)*10+sim.built*25)+"   kills "+sim.kills+"   born "+sim.born+"   deaths "+sim.deaths,610,26,Color.WHITE);
  center(g,"Click / Enter — main menu",670,22,Color.WHITE);}
 File slotFile(int i){File d=new File(System.getProperty("user.home"),".prehistoric-tribes-java");d.mkdirs();return new File(d,"slot"+i+".sav");}
 void doSave(int i){try{sim.save(slotFile(i));sim.msg("GAME SAVED.");}catch(Exception e){sim.msg("save failed");}}
 void doLoad(int i){try{sim.load(slotFile(i));sel.clear();selB=null;scr=Scr.GAME;sim.msg("loaded");}catch(Exception e){sim.msg("load failed");}}
 // ---------- input ----------
 public void mousePressed(MouseEvent e){requestFocusInWindow();mouse=e.getPoint();
  int mx=e.getX(),my=e.getY();
  if(scr==Scr.SPLASH){scr=Scr.MENU;return;}
  if(scr==Scr.MENU){int x=getWidth()/2-160,y=340;
   for(int i=0;i<5;i++)if(mx>x-40&&mx<x+360&&my>y+i*58-40&&my<y+i*58+12){menuSel=i;menuAction();}return;}
  if(scr==Scr.LEVELS){int x=getWidth()/2-360,y=110;
   for(int q=0;q<12;q++)if(my>y+q*46-34&&my<y+q*46+8&&mx>x-20&&mx<x+740){levelSel=q;startGame(q);return;}
   if(my>y+12*46-20){diff=1-diff;}return;}
  if(scr==Scr.OPTIONS){int x=getWidth()/2-260,y=180;
   if(my>y+105&&my<y+155){musicOn=!musicOn;if(musicOn)playSong(0);else stopMusic();}
   else if(my>y+165&&my<y+215)hintsOn=!hintsOn;
   else if(my>y+225&&my<y+275)speed=speed%4+1;return;}
  if(scr==Scr.HELP||scr==Scr.ABOUT){scr=Scr.MENU;return;}
  if(scr==Scr.STORY){beginLevel();return;}
  if(scr==Scr.END){scr=Scr.MENU;playSong(0);return;}
  if(scr==Scr.PAUSE){int x=getWidth()/2-200,y=170;
   String[] it={"RESUME","SAVE","LOAD","OPTIONS","HELP","QUIT"};
   for(int i=0;i<it.length;i++)if(my>y+120+i*52-36&&my<y+120+i*52+10&&mx>x&&mx<x+400){
    if(i==0)scr=Scr.GAME;else if(i==1){saving=true;scr=Scr.SAVE;}else if(i==2){saving=false;scr=Scr.LOAD;}
    else if(i==3)scr=Scr.OPTIONS;else if(i==4)scr=Scr.HELP;else{scr=Scr.MENU;playSong(0);}}return;}
  if(scr==Scr.SAVE||scr==Scr.LOAD){int x=getWidth()/2-220,y=150;
   for(int i=1;i<=6;i++)if(my>y+110+i*52-36&&my<y+110+i*52+10&&mx>x&&mx<x+440){
    if(saving){doSave(i);scr=Scr.GAME;}else doLoad(i);return;}
   scr=Scr.PAUSE;return;}
  if(scr!=Scr.GAME)return;
  // HUD buttons
  if(my<38){if(mx>getWidth()-250&&mx<getWidth()-140)buildMenu=!buildMenu;
   else if(mx>getWidth()-130)scr=Scr.PAUSE;return;}
  // minimap click
  int mw=220,mh=(int)(220.0*sim.h/sim.w),mmx=getWidth()-mw-12,mmy=48;
  if(!fullMap&&mx>=mmx&&mx<=mmx+mw&&my>=mmy&&my<=mmy+mh){
   camX=(mx-mmx)*1.0/mw*sim.w*Sim.TW*zoom-getWidth()/2.0;camY=(my-mmy)*1.0/mh*sim.h*Sim.TH*zoom-getHeight()/2.0;clampCam();return;}
  if(buildMenu&&my>getHeight()-190){buildBarClick(mx,my);return;}
  double wx=(mx+camX)/(Sim.TW*zoom),wy=(my+camY)/(Sim.TH*zoom);
  if(SwingUtilities.isRightMouseButton(e)){rightClick(wx,wy);return;}
  if(buildType>=0){int tx=(int)wx,ty=(int)wy;
   Sim.Bld b=sim.placeBuilding(0,buildType,tx,ty);
   if(b!=null){for(Sim.V v:sel){sim.order(v,Sim.Task.BUILD,b.cx(),b.cy());v.targetB=b.id;}
    if(sel.isEmpty())sim.msg("building placed — villagers will build it");
    buildType=-1;buildMenu=false;}
   else sim.msg("need resources / blocked / max buildings");
   return;}
  dragStart=e.getPoint();dragNow=e.getPoint();
 }
 void buildBarClick(int mx,int my){
  int bh=190,y=getHeight()-bh;
  if(mx<80&&my>y+bh-60){if(buildType>=0)buildMenu=false;return;}
  if(mx>getWidth()-80&&my>y+bh-60){buildMenu=false;buildType=-1;return;}
  int bw=86,gap=10,total=12*(bw+gap),x0=(getWidth()-total)/2;
  for(int i=0;i<12;i++){int x=x0+i*(bw+gap);
   if(mx>=x&&mx<x+bw&&my>=y+58&&my<y+144){buildType=i;return;}}
 }
 void rightClick(double wx,double wy){
  if(buildType>=0){buildType=-1;return;}
  if(sel.isEmpty())return;
  // enemy villager?
  for(Sim.V o:sim.vs)if(!o.dead&&o.tribe==1&&Math.hypot(o.x-wx,o.y-wy)<1.2){
   for(Sim.V v:sel){sim.order(v,Sim.Task.ATTACK,o.x,o.y);v.targetV=o.id;}sim.msg("attack!");return;}
  for(Sim.Ani a:sim.as)if(!a.dead&&Math.hypot(a.x-wx,a.y-wy)<1.4){
   for(Sim.V v:sel){sim.order(v,Sim.Task.HUNT,a.x,a.y);v.targetA=a.id;}sim.msg("hunt");return;}
  for(Sim.Bld b:sim.bs)if(!b.dead&&wx>=b.tx&&wx<b.tx+Data.B[b.type][0]&&wy>=b.ty&&wy<b.ty+Data.B[b.type][1]){
   if(b.tribe==1){for(Sim.V v:sel){sim.order(v,Sim.Task.ATTACK_B,b.cx(),b.cy());v.targetB=b.id;}sim.msg("attack building!");}
   else for(Sim.V v:sel){ // work here
     Sim.Task t=b.progress<1?Sim.Task.BUILD:b.type==4?Sim.Task.COOK:b.type==0?Sim.Task.CRAFT:
      (b.type==1||b.type==5||b.type==9)?Sim.Task.TRAIN:b.type==7?Sim.Task.DISCO:b.type==8?Sim.Task.HEAL:
      b.type==2||b.type==3?Sim.Task.SLEEP:Sim.Task.MOVE;
     sim.order(v,t,b.cx(),b.cy());v.targetB=b.id;}
   return;}
  int tx=(int)wx,ty=(int)wy;
  if(tx>=0&&ty>=0&&tx<sim.w&&ty<sim.h){int nt=Data.nodeType(sim.tiles[ty*sim.w+tx]);
   if(nt!=0&&sim.nodeAmt[ty*sim.w+tx]>0){
    Sim.Task t=nt==10?Sim.Task.WOOD:nt==11?Sim.Task.STONE:nt==5?Sim.Task.FISH:Sim.Task.FOOD;
    for(Sim.V v:sel)sim.order(v,t,tx+.5,ty+.5);return;}}
  int i=0;for(Sim.V v:sel)sim.order(v,Sim.Task.MOVE,wx+(i%3-1),wy+(i++/3));
 }
 public void mouseReleased(MouseEvent e){
  if(scr!=Scr.GAME||dragStart==null)return;
  int x1=Math.min(dragStart.x,e.getX()),x2=Math.max(dragStart.x,e.getX());
  int y1=Math.min(dragStart.y,e.getY()),y2=Math.max(dragStart.y,e.getY());
  sel.clear();selB=null;
  if(x2-x1<6&&y2-y1<6){ // click select nearest player villager / building
   double wx=(e.getX()+camX)/(Sim.TW*zoom),wy=(e.getY()+camY)/(Sim.TH*zoom);
   Sim.V best=null;double bd=1.6;
   for(Sim.V v:sim.vs)if(!v.dead&&v.tribe==0){double d=Math.hypot(v.x-wx,v.y-wy);if(d<bd){bd=d;best=v;}}
   if(best!=null)sel.add(best);
   else for(Sim.Bld b:sim.bs)if(!b.dead&&b.tribe==0&&wx>=b.tx&&wx<b.tx+Data.B[b.type][0]&&wy>=b.ty&&wy<b.ty+Data.B[b.type][1])selB=b;
  }else for(Sim.V v:sim.vs)if(!v.dead&&v.tribe==0){
   int px=sx(v.x),py=sy(v.y);if(px>=x1&&px<=x2&&py>=y1-30&&py<=y2)sel.add(v);}
  dragStart=dragNow=null;
 }
 public void mouseMoved(MouseEvent e){mouse=e.getPoint();}
 public void mouseDragged(MouseEvent e){mouse=e.getPoint();dragNow=e.getPoint();}
 public void mouseWheelMoved(MouseWheelEvent e){
  if(scr!=Scr.GAME)return;double old=zoom;zoom=Math.max(1.5,Math.min(6,zoom-e.getWheelRotation()*0.5));
  camX=(camX+e.getX())*zoom/old-e.getX();camY=(camY+e.getY())*zoom/old-e.getY();clampCam();}
 public void mouseClicked(MouseEvent e){}public void mouseEntered(MouseEvent e){}public void mouseExited(MouseEvent e){}
 void menuAction(){switch(menuSel){case 0:scr=Scr.LEVELS;break;case 1:scr=Scr.HELP;break;
  case 2:scr=Scr.OPTIONS;break;case 3:scr=Scr.ABOUT;break;case 4:System.exit(0);}}
 public void keyPressed(KeyEvent e){int k=e.getKeyCode();
  if(scr==Scr.SPLASH){scr=Scr.MENU;return;}
  if(scr==Scr.MENU){if(k==KeyEvent.VK_UP)menuSel=(menuSel+4)%5;if(k==KeyEvent.VK_DOWN)menuSel=(menuSel+1)%5;
   if(k==KeyEvent.VK_ENTER)menuAction();return;}
  if(scr==Scr.LEVELS){if(k==KeyEvent.VK_UP)levelSel=(levelSel+11)%12;if(k==KeyEvent.VK_DOWN)levelSel=(levelSel+1)%12;
   if(k==KeyEvent.VK_D)diff=1-diff;if(k==KeyEvent.VK_ENTER)startGame(levelSel);
   if(k==KeyEvent.VK_ESCAPE)scr=Scr.MENU;return;}
  if(scr==Scr.STORY){beginLevel();return;}
  if(scr==Scr.END){scr=Scr.MENU;return;}
  if(k==KeyEvent.VK_ESCAPE){
   if(buildType>=0)buildType=-1;else if(buildMenu)buildMenu=false;
   else if(scr==Scr.GAME)scr=Scr.PAUSE;else if(scr==Scr.PAUSE)scr=Scr.GAME;else scr=Scr.MENU;return;}
  if(scr!=Scr.GAME)return;
  switch(k){
   case KeyEvent.VK_Q:buildMenu=!buildMenu;break;
   case KeyEvent.VK_M:fullMap=!fullMap;break;
   case KeyEvent.VK_W:case KeyEvent.VK_UP:camY-=40;break;
   case KeyEvent.VK_S:case KeyEvent.VK_DOWN:camY+=40;break;
   case KeyEvent.VK_A: // arm selected (also camera left with shift)
     if(e.isShiftDown()){camX-=40;break;}
     for(Sim.V v:sel)if(v.weapon<0)for(int wi=5;wi>=0;wi--)if(sim.stock[0][5+wi]>0){sim.stock[0][5+wi]--;v.weapon=wi;break;}
     sim.msg("armed");break;
   case KeyEvent.VK_LEFT:camX-=40;break;
   case KeyEvent.VK_D:case KeyEvent.VK_RIGHT:camX+=40;break;
   case KeyEvent.VK_G:for(Sim.V v:sel){sim.order(v,Sim.Task.GUARD,v.x,v.y);}break;
   case KeyEvent.VK_C:sel.clear();for(Sim.V v:sim.vs)if(!v.dead&&v.tribe==0&&v.age>=14){sel.add(v);
     if(v.weapon<0)for(int wi=5;wi>=0;wi--)if(sim.stock[0][5+wi]>0){sim.stock[0][5+wi]--;v.weapon=wi;break;}}
     sim.msg("call to arms! "+sel.size());break;
   case KeyEvent.VK_U:if(selB!=null)sim.msg(sim.upgrade(selB)?"upgrading":"cannot upgrade");break;
   case KeyEvent.VK_R:if(selB!=null)for(Sim.V v:sel){sim.order(v,Sim.Task.REPAIR,selB.cx(),selB.cy());v.targetB=selB.id;}break;
   case KeyEvent.VK_PLUS:case KeyEvent.VK_EQUALS:speed=Math.min(4,speed+1);break;
   case KeyEvent.VK_MINUS:speed=Math.max(1,speed-1);break;
   case KeyEvent.VK_F5:doSave(1);break;
   case KeyEvent.VK_F9:doLoad(1);break;
  }clampCam();
 }
 public void keyReleased(KeyEvent e){}public void keyTyped(KeyEvent e){}
 // ---------- headless test / screenshots ----------
 BufferedImage shot(){BufferedImage im=new BufferedImage(1280,800,BufferedImage.TYPE_INT_RGB);
  setSize(1280,800);Graphics2D g=im.createGraphics();paintComponent(g);g.dispose();return im;}
 static void savePng(BufferedImage im,String f)throws Exception{javax.imageio.ImageIO.write(im,"png",new File(f));System.out.println("shot "+f);}
 static int test()throws Exception{
  PrehistoricTribesWindows p=new PrehistoricTribesWindows();p.timer.stop();p.stopMusic();
  int fail=0;
  // all levels load
  for(int q=0;q<12;q++){p.sim.start(q,0);
   boolean ok=p.sim.pop(0)>0&&p.sim.tiles.length==Data.LSIZE[q][0]*Data.LSIZE[q][1];
   System.out.println("level q"+q+" pop0="+p.sim.pop(0)+" pop1="+p.sim.pop(1)+" buildings="+p.sim.bs.size()+" animals="+p.sim.as.size()+" "+(ok?"OK":"FAIL"));
   if(!ok)fail++;}
  // sim systems q1: gather/build/cook/combat/enemy/save
  p.pendingQ=1;p.beginLevel();
  for(int i=0;i<2000;i++)p.sim.tick(0.05);
  System.out.println("after 100s q1 pop0="+p.sim.pop(0)+" pop1="+p.sim.pop(1)+" stock0="+Arrays.toString(p.sim.stock[0]));
  // force combat
  Sim.V a=null,b=null;for(Sim.V v:p.sim.vs){if(v.tribe==0&&a==null)a=v;if(v.tribe==1&&b==null)b=v;}
  if(a!=null&&b!=null){a.weapon=2;b.x=a.x+3;b.y=a.y;double hp=b.hp;
   p.sim.order(a,Sim.Task.ATTACK,b.x,b.y);a.targetV=b.id;
   for(int i=0;i<200;i++)p.sim.tick(0.05);
   System.out.println("combat enemy hp "+hp+" -> "+b.hp+" dead="+b.dead);if(b.hp>=hp&&!b.dead)fail++;}
  // build
  p.sim.stock[0][2]+=100;p.sim.stock[0][3]+=100;
  Sim.Bld nb=null;outer:for(int y=5;y<p.sim.h-5;y++)for(int x=5;x<p.sim.w-5;x++){
   nb=p.sim.placeBuilding(0,2,x,y);if(nb!=null)break outer;}
  System.out.println("build hut "+(nb!=null?"OK":"FAIL"));if(nb==null)fail++;
  if(nb!=null&&a!=null&&!a.dead){p.sim.order(a,Sim.Task.BUILD,nb.cx(),nb.cy());a.targetB=nb.id;
   for(int i=0;i<3000&&nb.progress<1;i++)p.sim.tick(0.05);
   System.out.println("construction progress="+nb.progress);if(nb.progress<1)fail++;}
  // save/load roundtrip
  File tmp=File.createTempFile("ptsave",".sav");p.sim.save(tmp);int pop=p.sim.pop(0);
  p.sim.load(tmp);System.out.println("save/load pop "+pop+" -> "+p.sim.pop(0));if(p.sim.pop(0)!=pop)fail++;
  // screenshots
  p.scr=Scr.MENU;savePng(p.shot(),"screenshot-menu.png");
  p.pendingQ=0;p.beginLevel();for(int i=0;i<200;i++)p.sim.tick(0.05);savePng(p.shot(),"screenshot-game.png");
  p.buildMenu=true;savePng(p.shot(),"screenshot-build.png");p.buildMenu=false;
  p.pendingQ=10;p.beginLevel();
  // stage combat shot: teleport armies together
  Sim.V pa=null;for(Sim.V v:p.sim.vs)if(v.tribe==0){pa=v;break;}
  if(pa!=null){p.camX=Math.max(0,pa.x*Sim.TW*p.zoom-640);p.camY=Math.max(0,pa.y*Sim.TH*p.zoom-400);
   int n=0;for(Sim.V v:p.sim.vs)if(v.tribe==1&&n<6){v.x=pa.x+3+n%3;v.y=pa.y+n/3;v.weapon=0;n++;}
   for(Sim.V v:p.sim.vs)if(v.tribe==0)v.weapon=2;
   for(int i=0;i<60;i++)p.sim.tick(0.05);}
  savePng(p.shot(),"screenshot-combat.png");
  System.out.println(fail==0?"HEADLESS TEST OK":"HEADLESS TEST FAILURES="+fail);
  return fail;
 }
 public static void main(String[] args)throws Exception{
  for(String a:args)if(a.equals("--test"))System.exit(test());
  SwingUtilities.invokeLater(()->{JFrame f=new JFrame("Prehistoric Tribes");
   PrehistoricTribesWindows p=new PrehistoricTribesWindows();f.add(p);f.pack();
   f.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);f.setLocationRelativeTo(null);f.setVisible(true);p.requestFocusInWindow();});
 }
}
