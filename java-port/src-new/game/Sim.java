package game;
import java.util.*; import java.io.*;
/** Playable original-faithful simulation. Tick = 1/20s of game time scaled by speed. */
public class Sim {
 public static final int TW=22,TH=16;
 public enum Task{IDLE,MOVE,WOOD,STONE,FOOD,FISH,HUNT,BUILD,REPAIR,COOK,EAT,SLEEP,DISCO,TRAIN,CRAFT,HEAL,GUARD,ATTACK,ATTACK_B,DEPOSIT,FLEE}
 public static class V{public int id,tribe,age,sex,weapon=-1,skill[]=new int[9],dir=0,frame=0;
  public double x,y,hp=50,maxhp=50,hunger=80,sleep=80,mood=50; public String name; public Task task=Task.IDLE;
  public double tx,ty,timer=0,cool=0; public int targetV=-1,targetB=-1,targetA=-1,cargo=-1,cargoN=0,homeB=-1,workB=-1;
  public boolean ordered=false,dead=false,sick=false,chief=false,inside=false; public List<int[]> path=new ArrayList<>(); public int pathI=0;
  public double px(){return x*TW;} public double py(){return y*TH;}}
 public static class Bld{public int id,type,tribe,tx,ty,level=1; public double hp,maxhp,progress=1; public boolean dead=false,upgrading=false;
  public double cx(){return tx+Data.B[type][0]/2.0;} public double cy(){return ty+Data.B[type][1]/2.0;}}
 public static class Ani{public int id,species,home; public double x,y,hp,tx,ty,timer=0,cool=0; public boolean dead=false; public int dir=0;}
 public static class Proj{public double x,y,tx,ty,t,dur; public int dmg,tribe,targetV=-1,targetA=-1,targetB=-1,weapon; public boolean dead=false;}
 public Data data; public Random rnd=new Random(12345);
 public int q,w,h,tick=0,difficulty=0; public int[] tiles; public int[] nodeAmt;
 public List<V> vs=new ArrayList<>(); public List<Bld> bs=new ArrayList<>(); public List<Ani> as=new ArrayList<>(); public List<Proj> ps=new ArrayList<>();
 public int[][] stock=new int[2][11]; public boolean[] explored;
 public String message=""; public int msgTick=0,score=0,kills=0,born=0,deaths=0,built=0;
 public boolean over=false,won=false; public double enemyTimer=20,waveTimer=240,breedTimer=60,animalTimer=30;
 int nextId=1;
 static final String[] NM={"Uurka","Mog","Boro","Kala","Rok","Joro","Goro","Tuku","Babu","Duma","Koro","Pako","Rudo","Tamo","Vek","Zoro","Hanu","Miro","Sago","Turo"};
 static final String[] NF={"Tara","Nila","Sima","Pila","Mina","Rani","Chini","Luma","Kira","Sona","Mala","Rina","Tila","Vina","Zara","Hina","Mira","Sela","Tuna","Ruma"};
 public Sim(Data d){data=d;}
 public void msg(String m){message=m;msgTick=tick;}
 public void start(int q,int diff){
  this.q=q;difficulty=diff;w=Data.LSIZE[q][0];h=Data.LSIZE[q][1];tiles=data.decodeMap(q);
  nodeAmt=new int[w*h]; explored=new boolean[w*h]; vs.clear();bs.clear();as.clear();ps.clear();tick=0;over=false;won=false;score=0;kills=born=deaths=built=0;
  for(int i=0;i<tiles.length;i++){int nt=Data.nodeType(tiles[i]);
   nodeAmt[i]= nt==10?30: nt==11?30: (nt>=1&&nt<=5)? data.r(110,nt):0;}
  for(int t=0;t<2;t++)for(int i=0;i<11;i++){int v=data.r(263,q*22+t*11+i); stock[t][i]= t==1? v*20: v;}
  // setup rec250+q column-major 5 arrays
  loadSetup(q,false);
  if(pop(0)==0&&(q==1||q==6)) loadSetup(q-1,true); // original carryover q0->q1, q5->q6; standalone: bring tribe
  // chief: oldest player villager; arm some enemy per M
  V chief=null; for(V v:vs) if(v.tribe==0&&(chief==null||v.age>chief.age))chief=v;
  if(chief!=null){chief.chief=true;chief.name="Chief "+chief.name;}
  int M=data.r(220,q),armed=0;
  for(V v:vs) if(v.tribe==1&&armed<M){if(v.weapon<0)v.weapon=rnd.nextInt(6);armed++;}
  for(V v:vs) if(v.weapon<0&&stock[v.tribe][5+rnd.nextInt(6)]>0){/* keep unarmed workers */}
  enemyTimer=15; waveTimer= q==0?1e9: 300-difficulty*60; breedTimer=50; animalTimer=20;
  msg(Data.LNAME[q]+" — "+objective());
  updateExplored();
 }
 void loadSetup(int qq,boolean playerOnly){
  int n=data.r(262,qq); byte[] rec=data.rec[250+qq];
  for(int i=0;i<n;i++){int v0=rec[i],v1=rec[n+i],x=rec[2*n+i]&255,y=rec[3*n+i]&255,v4=rec[4*n+i];
   if(v0==-1) continue;
   if(playerOnly&&((v1>=0&&(v0&1)!=0)||(v1==-1&&(v0&1)!=0)||v1==-2)) continue;
   if(v1>=0) addBuilding(v1,v0&1,x,y,Math.max(1,Math.min(3,v4)),1);
   else if(v1==-1){V v=addVillager(v0&1,x+0.5,y+0.5,Math.max(1,v4)); int prof=(v0&255)>>1;
    for(int s=0;s<9;s++)v.skill[s]=Math.min(9,(prof&7)+rnd.nextInt(3));
    if((prof&0x40)!=0) v.weapon=rnd.nextInt(6);}
   else if(v1==-2) addAnimal(1,x+0.5,y+0.5,v0);
  }
 }
 public String objectiveFor(int qq){int old=q;q=qq;String s=objective();q=old;return s;}
 public String objective(){
  if(q==0)return "tutorial: gather wood/food, build a store and hut";
  if(q==3)return "escape: keep your tribe alive and reach the far side";
  if(q==11)return "plot of land: destroy all enemy buildings";
  return "destroy all enemy buildings";
 }
 public V addVillager(int tribe,double x,double y,int age){
  V v=new V();v.id=nextId++;v.tribe=tribe;v.x=x;v.y=y;v.age=age;v.sex=rnd.nextInt(2);
  v.name=v.sex==0?NM[rnd.nextInt(NM.length)]:NF[rnd.nextInt(NF.length)];
  v.maxhp=age<12?30:50+rnd.nextInt(30);v.hp=v.maxhp;v.hunger=60+rnd.nextInt(40);v.sleep=60+rnd.nextInt(40);v.mood=40+rnd.nextInt(40);
  for(int s=0;s<9;s++)v.skill[s]=rnd.nextInt(4);
  vs.add(v);return v;
 }
 public Bld addBuilding(int type,int tribe,int tx,int ty,int level,double progress){
  Bld b=new Bld();b.id=nextId++;b.type=type;b.tribe=tribe;b.tx=tx;b.ty=ty;b.level=level;b.progress=progress;
  b.maxhp=Data.B[type][1+level];b.hp=b.maxhp*Math.max(.2,progress);bs.add(b);return b;
 }
 public Ani addAnimal(int sp,double x,double y,int home){
  Ani a=new Ani();a.id=nextId++;a.species=sp;a.x=a.tx=x;a.y=a.ty=y;a.home=home;a.hp=data.r(180,sp);as.add(a);return a;
 }
 public int pop(int t){int n=0;for(V v:vs)if(!v.dead&&v.tribe==t)n++;return n;}
 public int housing(int t){int n=5;for(Bld b:bs)if(!b.dead&&b.tribe==t&&b.progress>=1){if(b.type==2)n+=4;if(b.type==3)n+=4;if(b.type==10)n+=5;}return Math.min(50,n);}
 public Bld byIdB(int id){for(Bld b:bs)if(b.id==id&&!b.dead)return b;return null;}
 public V byIdV(int id){for(V v:vs)if(v.id==id&&!v.dead)return v;return null;}
 public Ani byIdA(int id){for(Ani a:as)if(a.id==id&&!a.dead)return a;return null;}
 public boolean walkable(int x,int y){
  if(x<1||y<1||x>=w-1||y>=h-1)return false;
  if(Data.blockedTile(tiles[y*w+x]))return false;
  for(Bld b:bs)if(!b.dead&&x>=b.tx&&x<b.tx+Data.B[b.type][0]&&y>=b.ty&&y<b.ty+Data.B[b.type][1])return false;
  return true;
 }
 public List<int[]> path(double sx,double sy,double gx,double gy){
  int sX=(int)sx,sY=(int)sy,gX=(int)gx,gY=(int)gy;
  if(!walkable(gX,gY)){ // nearest walkable ring
   outer:for(int r=1;r<6;r++)for(int dy=-r;dy<=r;dy++)for(int dx=-r;dx<=r;dx++)
    if(walkable(gX+dx,gY+dy)){gX+=dx;gY+=dy;break outer;}}
  if(!walkable(sX,sY)){outer:for(int r=1;r<6;r++)for(int dy=-r;dy<=r;dy++)for(int dx=-r;dx<=r;dx++)
    if(walkable(sX+dx,sY+dy)){sX+=dx;sY+=dy;break outer;}}
  // A*
  int N=w*h; int[] came=new int[N]; Arrays.fill(came,-2); double[] cost=new double[N]; Arrays.fill(cost,1e18);
  final int fgX=gX,fgY=gY; PriorityQueue<Integer> open=new PriorityQueue<>(Comparator.comparingDouble(i->cost[i]+Math.hypot(i%w-fgX,i/w-fgY)));
  int s=sY*w+sX,g=gY*w+gX; cost[s]=0;came[s]=-1;open.add(s);
  int[][] D={{1,0},{-1,0},{0,1},{0,-1},{1,1},{1,-1},{-1,1},{-1,-1}};
  while(!open.isEmpty()){int cur=open.poll(); if(cur==g)break; int cx=cur%w,cy=cur/w;
   for(int[] d:D){int nx=cx+d[0],ny=cy+d[1]; if(!walkable(nx,ny))continue;
    if(d[0]!=0&&d[1]!=0&&(!walkable(cx+d[0],cy)||!walkable(cx,cy+d[1])))continue;
    int ni=ny*w+nx; double nc=cost[cur]+Math.hypot(d[0],d[1]);
    if(nc<cost[ni]){cost[ni]=nc;came[ni]=cur;open.add(ni);}}}
  List<int[]> out=new ArrayList<>();
  if(came[g]==-2)return out;
  for(int cur=g;cur!=-1;cur=came[cur])out.add(new int[]{cur%w,cur/w});
  Collections.reverse(out); return out;
 }
 public void order(V v,Task t,double gx,double gy){
  v.task=t;v.tx=gx;v.ty=gy;v.ordered=true;v.inside=false;v.timer=0;
  v.path=path(v.x,v.y,gx,gy);v.pathI=0;
 }
 boolean moveAlong(V v,double dt,double speed){
  if(v.pathI>=v.path.size())return true;
  int[] n=v.path.get(v.pathI); double gx=n[0]+.5,gy=n[1]+.5;
  double dx=gx-v.x,dy=gy-v.y,dist=Math.hypot(dx,dy);
  if(dist<0.08){v.pathI++;return v.pathI>=v.path.size();}
  double step=speed*dt; v.x+=dx/dist*Math.min(step,dist); v.y+=dy/dist*Math.min(step,dist);
  v.dir=dir8(dx,dy); v.frame=(tick/5)%4; return false;
 }
 static int dir8(double dx,double dy){double a=Math.atan2(dy,dx);int d=(int)Math.round(a/(Math.PI/4));return ((d%8)+8)%8;}
 Bld nearestB(int tribe,int type,double x,double y,boolean builtOnly){
  Bld best=null;double bd=1e18;for(Bld b:bs)if(!b.dead&&b.tribe==tribe&&(type<0||b.type==type)&&(!builtOnly||b.progress>=1)){
   double d=Math.hypot(b.cx()-x,b.cy()-y);if(d<bd){bd=d;best=b;}}return best;}
 int[] nearestNode(int kind,double x,double y){
  int[] best=null;double bd=1e18;
  for(int yy=1;yy<h-1;yy++)for(int xx=1;xx<w-1;xx++){int i=yy*w+xx;if(nodeAmt[i]<=0)continue;int nt=Data.nodeType(tiles[i]);
   boolean ok= kind==10?nt==10: kind==11?nt==11: kind==1?(nt>=1&&nt<=4): kind==2?nt==5:false;
   if(!ok)continue;double d=Math.hypot(xx-x,yy-y);if(d<bd){bd=d;best=new int[]{xx,yy};}}
  return best;
 }
 public void tick(double dt){ // dt game-seconds
  if(over)return; tick++;
  for(V v:vs)if(!v.dead)tickV(v,dt);
  for(Ani a:as)if(!a.dead)tickA(a,dt);
  for(Proj p:ps)if(!p.dead){p.t+=dt;if(p.t>=p.dur){p.dead=true;hitProj(p);}}
  ps.removeIf(p->p.dead);
  enemyTimer-=dt; if(enemyTimer<=0){enemyTimer=6;enemyAI();}
  waveTimer-=dt; if(waveTimer<=0){waveTimer=240-difficulty*50;enemyWave();}
  breedTimer-=dt; if(breedTimer<=0){breedTimer=45;breed();}
  animalTimer-=dt; if(animalTimer<=0){animalTimer=25;spawnAnimals();}
  if(tick%20==0)updateExplored();
  checkEnd();
 }
 void tickV(V v,double dt){
  v.cool-=dt;
  v.hunger=Math.max(0,v.hunger-dt*0.12); v.sleep=Math.max(0,v.sleep-dt*0.09);
  v.mood=Math.max(0,Math.min(100,v.mood+dt*((v.hunger>30&&v.sleep>30)?0.15:-0.25)));
  if(v.sick){v.hp-=dt*0.25; if(rnd.nextDouble()<dt*0.002)v.sick=false;
   for(V o:vs)if(o!=v&&!o.dead&&Math.hypot(o.x-v.x,o.y-v.y)<1.5&&rnd.nextDouble()<dt*0.01)o.sick=true;}
  if(v.hunger<=0)v.hp-=dt*0.4; if(v.sleep<=0)v.hp-=dt*0.2;
  if(v.hp<=0){killV(v);return;}
  // urgent needs override unless fighting/ordered move
  if(v.task!=Task.ATTACK&&v.task!=Task.FLEE){
   if(v.sleep<=20&&v.task!=Task.SLEEP){Bld hut=nearestB(v.tribe,2,v.x,v.y,true); if(hut==null)hut=nearestB(v.tribe,3,v.x,v.y,true);
    if(hut!=null){order(v,Task.SLEEP,hut.cx(),hut.cy());v.ordered=false;v.targetB=hut.id;}}
   else if(v.hunger<=20&&v.task!=Task.EAT){Bld k=nearestB(v.tribe,4,v.x,v.y,true);
    if(k!=null&&(stock[v.tribe][0]>0)){order(v,Task.EAT,k.cx(),k.cy());v.ordered=false;v.targetB=k.id;}
    else if(stock[v.tribe][1]>0){v.hunger=Math.min(100,v.hunger+25);stock[v.tribe][1]--;}}
  }
  // flee tiger / stronger enemy if unarmed civilian
  if(v.weapon<0&&v.task!=Task.FLEE)for(Ani a:as)if(!a.dead&&a.species==1&&Math.hypot(a.x-v.x,a.y-v.y)<4){
   order(v,Task.FLEE,v.x+(v.x-a.x)*2,v.y+(v.y-a.y)*2);v.ordered=false;break;}
  switch(v.task){
   case IDLE: idleAI(v,dt); break;
   case MOVE: case FLEE: if(moveAlong(v,dt,1.5)){v.task=Task.IDLE;v.ordered=false;} break;
   case WOOD: case STONE: case FOOD: case FISH: gather(v,dt); break;
   case HUNT: hunt(v,dt); break;
   case BUILD: case REPAIR: buildTask(v,dt); break;
   case COOK: case CRAFT: case TRAIN: case DISCO: case HEAL: workBuilding(v,dt); break;
   case EAT: if(moveAlong(v,dt,1.5)){v.timer+=dt;v.inside=true;
     if(v.timer>3){if(stock[v.tribe][0]>0){stock[v.tribe][0]--;v.hunger=Math.min(100,v.hunger+55);v.mood=Math.min(100,v.mood+5);}v.task=Task.IDLE;v.inside=false;}} break;
   case SLEEP: if(moveAlong(v,dt,1.5)){v.inside=true;v.sleep=Math.min(100,v.sleep+dt*4);v.hp=Math.min(v.maxhp,v.hp+dt*0.5);
     if(v.sleep>=95){v.task=Task.IDLE;v.inside=false;}} break;
   case GUARD: guard(v,dt); break;
   case ATTACK: attackV(v,dt); break;
   case ATTACK_B: attackB(v,dt); break;
   case DEPOSIT: deposit(v,dt); break;
  }
 }
 void idleAI(V v,double dt){
  if(v.age<12){ // child stays near hut/nursery, wanders
   if(rnd.nextDouble()<dt*0.1){Bld b=nearestB(v.tribe,10,v.x,v.y,true);if(b==null)b=nearestB(v.tribe,2,v.x,v.y,true);
    if(b!=null)order(v,Task.MOVE,b.cx()+rnd.nextInt(5)-2,b.cy()+rnd.nextInt(5)-2);v.ordered=false;} return;}
  // auto-work (original villagers seek work): priority by stock need
  double r=rnd.nextDouble();
  if(v.tribe==1){enemyAssign(v);return;}
  Bld unfinished=null;for(Bld b:bs)if(!b.dead&&b.tribe==0&&b.progress<1){unfinished=b;break;}
  if(unfinished!=null&&r<0.5){order(v,Task.BUILD,unfinished.cx(),unfinished.cy());v.targetB=unfinished.id;v.ordered=false;return;}
  Bld kitchen=nearestB(0,4,v.x,v.y,true);
  if(kitchen!=null&&stock[0][1]>0&&stock[0][0]<pop(0)&&r<0.25){order(v,Task.COOK,kitchen.cx(),kitchen.cy());v.targetB=kitchen.id;v.ordered=false;return;}
  int kind= stock[0][2]<40?10: stock[0][3]<30?11: (stock[0][0]+stock[0][1]<pop(0)*2?1:10);
  int[] node=nearestNode(kind,v.x,v.y);
  if(node!=null){order(v,kind==10?Task.WOOD:kind==11?Task.STONE:Task.FOOD,node[0]+.5,node[1]+.5);v.ordered=false;return;}
  if(r<dt*0.05){order(v,Task.MOVE,v.x+rnd.nextInt(7)-3,v.y+rnd.nextInt(7)-3);v.ordered=false;}
 }
 void gather(V v,double dt){
  int kind=v.task==Task.WOOD?10:v.task==Task.STONE?11:v.task==Task.FISH?2:1;
  if(!moveAlong(v,dt,1.5))return;
  int tx=(int)v.tx,ty=(int)v.ty;
  // stand adjacent: if node tile blocked we are near it
  if(Math.hypot(tx+.5-v.x,ty+.5-v.y)>2.2){v.task=Task.IDLE;return;}
  v.timer+=dt; v.frame=(tick/4)%4;
  if(v.timer>=2.5){v.timer=0;int i=ty*w+tx;
   if(i>=0&&i<nodeAmt.length&&nodeAmt[i]>0){nodeAmt[i]--;v.cargo=kind==10?2:kind==11?3:1;v.cargoN=1;
    if(rnd.nextDouble()<0.15)v.skill[2]=Math.min(9,v.skill[2]+1);
    Bld store=nearestB(v.tribe,6,v.x,v.y,true); if(store==null)store=nearestB(v.tribe,3,v.x,v.y,true);
    if(store!=null){order(v,Task.DEPOSIT,store.cx(),store.cy());v.targetB=store.id;v.ordered=false;}
    else{stock[v.tribe][v.cargo]+=v.cargoN;v.cargo=-1;v.task=Task.IDLE;}
   } else v.task=Task.IDLE;
  }
 }
 void deposit(V v,double dt){
  if(!moveAlong(v,dt,1.6))return;
  if(v.cargo>=0)stock[v.tribe][v.cargo]+=v.cargoN;
  v.cargo=-1;v.cargoN=0;v.task=Task.IDLE;v.ordered=false;
 }
 void hunt(V v,double dt){
  Ani a=byIdA(v.targetA); if(a==null){v.task=Task.IDLE;return;}
  double d=Math.hypot(a.x-v.x,a.y-v.y); double range=v.weapon>=0&&Data.WRANGED[v.weapon]?5:1.2;
  if(d>range){if(v.pathI>=v.path.size()||tick%40==0){v.path=path(v.x,v.y,a.x,a.y);v.pathI=0;} moveAlong(v,dt,1.7);}
  else if(v.cool<=0){v.cool=1.2;strike(v,a.x,a.y,-1,a.id,-1);}
 }
 void strike(V v,double tx,double ty,int tv,int ta,int tb){
  int dmg=2+(v.weapon>=0?Data.WBONUS[v.weapon]:0)+v.skill[v.weapon>=0&&Data.WRANGED[v.weapon]?1:0]/2+rnd.nextInt(3);
  if(v.chief)dmg=(int)(dmg*1.5);
  if(v.weapon>=0&&Data.WRANGED[v.weapon]){Proj p=new Proj();p.x=v.x;p.y=v.y;p.tx=tx;p.ty=ty;p.dur=Math.max(.25,Math.hypot(tx-v.x,ty-v.y)/8);
   p.dmg=dmg;p.tribe=v.tribe;p.targetV=tv;p.targetA=ta;p.targetB=tb;p.weapon=v.weapon;ps.add(p);}
  else{ // melee immediate
   if(tv>=0){V t=byIdV(tv);if(t!=null)damageV(t,dmg,v.tribe);}
   if(ta>=0){Ani t=byIdA(ta);if(t!=null)damageA(t,dmg,v);}
   if(tb>=0){Bld t=byIdB(tb);if(t!=null)damageB(t,dmg);}
  }
 }
 void hitProj(Proj p){
  if(p.targetV>=0){V t=byIdV(p.targetV);if(t!=null)damageV(t,p.dmg,p.tribe);}
  if(p.targetA>=0){Ani t=byIdA(p.targetA);if(t!=null)damageA(t,p.dmg,null);}
  if(p.targetB>=0){Bld t=byIdB(p.targetB);if(t!=null)damageB(t,p.dmg);}
 }
 void damageV(V t,int dmg,int fromTribe){
  t.hp-=dmg; t.mood=Math.max(0,t.mood-5);
  if(t.hp<=0)killV(t);
  else if(t.task==Task.IDLE&&t.weapon>=0){ // fight back nearest enemy
   V best=null;double bd=1e9;for(V o:vs)if(!o.dead&&o.tribe==fromTribe){double d=Math.hypot(o.x-t.x,o.y-t.y);if(d<bd){bd=d;best=o;}}
   if(best!=null){order(t,Task.ATTACK,best.x,best.y);t.targetV=best.id;t.ordered=false;}}
 }
 void damageA(Ani a,int dmg,V from){
  a.hp-=dmg; if(a.hp<=0&&!a.dead){a.dead=true;
   int amt=data.r(183,a.species); // carcass meat
   if(from!=null){stock[from.tribe][1]+=amt/5;stock[from.tribe][4]+=2;if(from.tribe==0)msg("hunt successful: meat +"+(amt/5));}
  } else if(a.species!=2&&from!=null){a.tx=from.x;a.ty=from.y;}
 }
 void damageB(Bld b,int dmg){
  b.hp-=dmg; if(b.hp<=0&&!b.dead){b.dead=true;if(b.tribe==0)msg("building is lost!");else score+=100;}
 }
 void killV(V v){if(v.dead)return;v.dead=true;deaths++;if(v.tribe==0){msg(v.name+" is dead");score-=20;}else kills++;}
 void attackV(V v,double dt){
  V t=byIdV(v.targetV); if(t==null){v.task=Task.IDLE;return;}
  double d=Math.hypot(t.x-v.x,t.y-v.y); double range=v.weapon>=0&&Data.WRANGED[v.weapon]?5:1.2;
  if(d>range){if(v.pathI>=v.path.size()||tick%40==0){v.path=path(v.x,v.y,t.x,t.y);v.pathI=0;}moveAlong(v,dt,1.7);}
  else if(v.cool<=0){v.cool=1.1;v.dir=dir8(t.x-v.x,t.y-v.y);strike(v,t.x,t.y,t.id,-1,-1);}
 }
 void attackB(V v,double dt){
  Bld b=byIdB(v.targetB); if(b==null){v.task=Task.IDLE;return;}
  double d=Math.hypot(b.cx()-v.x,b.cy()-v.y); double range=v.weapon>=0&&Data.WRANGED[v.weapon]?5:Math.max(Data.B[b.type][0],Data.B[b.type][1])/2.0+1;
  if(d>range){if(v.pathI>=v.path.size()||tick%40==0){v.path=path(v.x,v.y,b.cx(),b.cy());v.pathI=0;}moveAlong(v,dt,1.7);}
  else if(v.cool<=0){v.cool=1.2;strike(v,b.cx(),b.cy(),-1,-1,b.id);}
 }
 void guard(V v,double dt){
  V best=null;double bd=9;
  for(V o:vs)if(!o.dead&&o.tribe!=v.tribe){double d=Math.hypot(o.x-v.x,o.y-v.y);if(d<bd){bd=d;best=o;}}
  if(best!=null){order(v,Task.ATTACK,best.x,best.y);v.targetV=best.id;v.ordered=false;return;}
  if(Math.hypot(v.tx-v.x,v.ty-v.y)>1)moveAlong(v,dt,1.4);
 }
 void buildTask(V v,double dt){
  Bld b=byIdB(v.targetB); if(b==null){v.task=Task.IDLE;return;}
  if(!moveAlong(v,dt,1.5))return;
  v.frame=(tick/4)%4;
  if(v.task==Task.REPAIR){b.hp=Math.min(b.maxhp,b.hp+dt*2);if(b.hp>=b.maxhp)v.task=Task.IDLE;return;}
  if(b.upgrading){b.progress=Math.min(1,b.progress+dt*0.02*(1+v.skill[2]*0.1));
   if(b.progress>=1){b.upgrading=false;b.maxhp=Data.B[b.type][1+b.level];b.hp=b.maxhp;if(b.tribe==0)msg(Data.BLABEL[b.type]+" upgraded");v.task=Task.IDLE;}return;}
  b.progress=Math.min(1,b.progress+dt*0.015*(1+v.skill[2]*0.1));
  b.hp=Math.max(b.hp,b.maxhp*b.progress);
  if(b.progress>=1){built++;if(b.tribe==0){msg("building is ready.");score+=25;}v.task=Task.IDLE;}
 }
 void workBuilding(V v,double dt){
  Bld b=byIdB(v.targetB); if(b==null||b.progress<1){v.task=Task.IDLE;return;}
  if(!moveAlong(v,dt,1.5))return;
  v.inside=true;v.timer+=dt;
  switch(v.task){
   case COOK: if(v.timer>4){v.timer=0;if(stock[v.tribe][1]>0){stock[v.tribe][1]--;stock[v.tribe][0]+=2;if(rnd.nextDouble()<.1)v.skill[4]=Math.min(9,v.skill[4]+1);}
     if(stock[v.tribe][1]<=0){v.task=Task.IDLE;v.inside=false;}} break;
   case CRAFT: if(v.timer>6){v.timer=0;craft(v,b);} break;
   case TRAIN: if(v.timer>5){v.timer=0;int sk=b.type==5?1:b.type==9?8:0;v.skill[sk]=Math.min(9,v.skill[sk]+1);
     if(v.skill[sk]>=9){v.task=Task.IDLE;v.inside=false;}} break;
   case DISCO: v.mood=Math.min(100,v.mood+dt*3); if(v.mood>=95||v.timer>20){v.task=Task.IDLE;v.inside=false;} break;
   case HEAL: // shaman in sanctuary heals sick/nearby, spells simplified
     for(V o:vs)if(!o.dead&&o.tribe==v.tribe&&Math.hypot(o.x-b.cx(),o.y-b.cy())<8){o.hp=Math.min(o.maxhp,o.hp+dt*1.5);if(rnd.nextDouble()<dt*0.05)o.sick=false;}
     if(v.timer>25){v.task=Task.IDLE;v.inside=false;} break;
   default: v.task=Task.IDLE;v.inside=false;
  }
 }
 void craft(V v,Bld armoury){
  // armoury level gating rec143/144 approx: L1 club/spear, L2 +axe/mace, L3 +tomahawk; stone never crafted
  int[] allowed=armoury.level==1?new int[]{0,2}:armoury.level==2?new int[]{0,2,3,4}:new int[]{0,2,3,4,5};
  for(int wi:allowed){int[] c=Data.WCOST[wi];
   if(stock[v.tribe][2]>=c[0]&&stock[v.tribe][3]>=c[1]&&stock[v.tribe][4]>=c[2]&&stock[v.tribe][5+wi]<10){
    stock[v.tribe][2]-=c[0];stock[v.tribe][3]-=c[1];stock[v.tribe][4]-=c[2];stock[v.tribe][5+wi]++;
    if(rnd.nextDouble()<.15)v.skill[3]=Math.min(9,v.skill[3]+1); return;}}
  v.task=Task.IDLE;v.inside=false;
 }
 public boolean canAfford(int tribe,int type,boolean upgrade){
  int o=upgrade?8:5;return stock[tribe][2]>=Data.B[type][o]&&stock[tribe][3]>=Data.B[type][o+1]&&stock[tribe][4]>=Data.B[type][o+2];
 }
 public Bld placeBuilding(int tribe,int type,int tx,int ty){
  if(!canAfford(tribe,type,false))return null;
  for(int y=ty;y<ty+Data.B[type][1];y++)for(int x=tx;x<tx+Data.B[type][0];x++)if(!walkable(x,y))return null;
  int cnt=0;for(Bld b:bs)if(!b.dead&&b.tribe==tribe)cnt++; if(cnt>=30)return null;
  stock[tribe][2]-=Data.B[type][5];stock[tribe][3]-=Data.B[type][6];stock[tribe][4]-=Data.B[type][7];
  return addBuilding(type,tribe,tx,ty,1,0.05);
 }
 public boolean upgrade(Bld b){
  if(b.level>=3||b.progress<1||!canAfford(b.tribe,b.type,true))return false;
  stock[b.tribe][2]-=Data.B[b.type][8];stock[b.tribe][3]-=Data.B[b.type][9];stock[b.tribe][4]-=Data.B[b.type][10];
  b.level++;b.upgrading=true;b.progress=0.7;return true;
 }
 void tickA(Ani a,double dt){
  a.cool-=dt;a.timer-=dt;
  int aggro=data.r(181,a.species);
  V prey=null;double bd=aggro>=100?7:3;
  for(V v:vs)if(!v.dead){double d=Math.hypot(v.x-a.x,v.y-a.y);if(d<bd){bd=d;prey=v;}}
  if(a.species==2&&prey!=null&&bd<3){a.tx=a.x+(a.x-prey.x)*2;a.ty=a.y+(a.y-prey.y)*2;} // deer flees
  else if(aggro>0&&prey!=null){a.tx=prey.x;a.ty=prey.y;
   if(bd<1.1&&a.cool<=0){a.cool=1.3;damageV(prey,data.r(182,a.species),1-a.species%2==0?1:0);if(prey.tribe==0)msg("enemy sighted!");}}
  else if(a.timer<=0){a.timer=3+rnd.nextDouble()*5;a.tx=a.x+rnd.nextInt(9)-4;a.ty=a.y+rnd.nextInt(9)-4;}
  double dx=a.tx-a.x,dy=a.ty-a.y,d=Math.hypot(dx,dy);
  if(d>0.2){double sp=a.species==1?1.6:1.1;a.x+=dx/d*Math.min(sp*dt,d);a.y+=dy/d*Math.min(sp*dt,d);a.dir=dx<0?1:0;
   a.x=Math.max(1,Math.min(w-2,a.x));a.y=Math.max(1,Math.min(h-2,a.y));}
 }
 void spawnAnimals(){
  int homes=data.r(202,q),cap=data.r(205,q);
  long alive=as.stream().filter(a->!a.dead).count();
  if(alive>=Math.max(2,homes*cap))return;
  // species mix rec265 5 per q
  int sp=data.r(265,q*5+rnd.nextInt(5));
  for(int tries=0;tries<30;tries++){int x=2+rnd.nextInt(Math.max(1,w-4)),y=2+rnd.nextInt(Math.max(1,h-4));
   if(walkable(x,y)){addAnimal(sp,x+.5,y+.5,rnd.nextInt(Math.max(1,homes)));return;}}
 }
 void breed(){
  for(int t=0;t<2;t++){
   if(pop(t)>=housing(t)||pop(t)>=50)continue;
   V m=null,f=null;
   for(V v:vs)if(!v.dead&&v.tribe==t&&v.age>=14&&v.age<55&&v.mood>30){if(v.sex==0&&m==null)m=v;if(v.sex==1&&f==null)f=v;}
   Bld hut=nearestB(t,2,vs.isEmpty()?0:vs.get(0).x,vs.isEmpty()?0:vs.get(0).y,true);
   if(m!=null&&f!=null&&hut!=null&&rnd.nextDouble()<0.6){
    V baby=addVillager(t,hut.cx(),hut.cy(),0);baby.maxhp=25;baby.hp=25;born++;
    if(t==0)msg(baby.name+" is born");}
  }
  // ageing: 1 year per ~60 game-sec (original time compressed for playability)
  if(tick%1200==0)for(V v:vs)if(!v.dead){v.age++;if(v.age>=100)killV(v);else if(v.age==12){v.maxhp=50;}}
 }
 void enemyAssign(V v){
  if(v.age<12)return;
  Bld un=null;for(Bld b:bs)if(!b.dead&&b.tribe==1&&b.progress<1){un=b;break;}
  if(un!=null){order(v,Task.BUILD,un.cx(),un.cy());v.targetB=un.id;v.ordered=false;return;}
  Bld kitchen=nearestB(1,4,v.x,v.y,true);
  if(kitchen!=null&&stock[1][1]>0&&stock[1][0]<pop(1)&&rnd.nextDouble()<0.3){order(v,Task.COOK,kitchen.cx(),kitchen.cy());v.targetB=kitchen.id;v.ordered=false;return;}
  int kind=stock[1][2]<50?10:stock[1][3]<40?11:1;
  int[] node=nearestNode(kind,v.x,v.y);
  if(node!=null){order(v,kind==10?Task.WOOD:kind==11?Task.STONE:Task.FOOD,node[0]+.5,node[1]+.5);v.ordered=false;}
 }
 void enemyAI(){
  if(pop(1)==0)return;
  // arm idle enemy from stock
  for(V v:vs)if(!v.dead&&v.tribe==1&&v.age>=14&&v.weapon<0)
   for(int wi=5;wi>=0;wi--)if(stock[1][5+wi]>0){stock[1][5+wi]--;v.weapon=wi;break;}
  // build order store,gym,range,kitchen,armoury,tower,tower,hut...
  int[] order={6,1,5,4,0,11,11,2,2,7,8,10,2,11,6};
  for(int type:order){
   long have=bs.stream().filter(b->!b.dead&&b.tribe==1&&b.type==type).count();
   long want=Arrays.stream(order).filter(x->x==type).count();
   if(have>=want)continue;
   if(!canAfford(1,type,false))break;
   Bld centre=nearestB(1,3,0,0,false); if(centre==null)centre=nearestB(1,-1,w/2,h/2,false); if(centre==null)break;
   boolean placed=false;
   for(int tries=0;tries<80&&!placed;tries++){
    int tx=(int)centre.cx()+rnd.nextInt(21)-10,ty=(int)centre.cy()+rnd.nextInt(17)-8;
    Bld b=placeBuilding(1,type,tx,ty); if(b!=null)placed=true;}
   break;
  }
  // repair damaged
  for(Bld b:bs)if(!b.dead&&b.tribe==1&&b.hp<b.maxhp/4&&b.progress>=1){
   for(V v:vs)if(!v.dead&&v.tribe==1&&v.task==Task.IDLE){order(v,Task.REPAIR,b.cx(),b.cy());v.targetB=b.id;v.ordered=false;break;}break;}
  // defend: armed enemy near player units attack
  for(V v:vs)if(!v.dead&&v.tribe==1&&v.weapon>=0&&v.task==Task.IDLE){
   for(V p:vs)if(!p.dead&&p.tribe==0&&Math.hypot(p.x-v.x,p.y-v.y)<8){order(v,Task.ATTACK,p.x,p.y);v.targetV=p.id;v.ordered=false;break;}}
 }
 void enemyWave(){
  int M=data.r(220,q); if(M==0||pop(1)==0)return;
  int n=Math.min(M,2+rnd.nextInt(4)+difficulty*2),sent=0;
  Bld target=null;for(Bld b:bs)if(!b.dead&&b.tribe==0&&(target==null||b.type==3))target=b;
  if(target==null)return;
  msg("we're under attack!");
  for(V v:vs)if(!v.dead&&v.tribe==1&&v.age>=14&&sent<n){
   if(v.weapon<0)for(int wi=5;wi>=0;wi--)if(stock[1][5+wi]>0){stock[1][5+wi]--;v.weapon=wi;break;}
   if(v.weapon<0)v.weapon=0;
   order(v,Task.ATTACK_B,target.cx(),target.cy());v.targetB=target.id;v.ordered=false;sent++;}
 }
 void updateExplored(){
  for(V v:vs)if(!v.dead&&v.tribe==0)reveal((int)v.x,(int)v.y,9);
  for(Bld b:bs)if(!b.dead&&b.tribe==0)reveal((int)b.cx(),(int)b.cy(),10);
 }
 void reveal(int cx,int cy,int r){for(int y=Math.max(0,cy-r);y<Math.min(h,cy+r);y++)for(int x=Math.max(0,cx-r);x<Math.min(w,cx+r);x++)
  if(Math.hypot(x-cx,y-cy)<=r)explored[y*w+x]=true;}
 void checkEnd(){
  if(pop(0)==0){over=true;won=false;return;}
  int flags=data.r(279,q);
  if((flags&2)!=0)for(Bld b:bs)if(!b.dead&&b.tribe==0&&b.type==3&&false){}
  // lose if chief hut destroyed (slot1 approx) when flag bit2, except q0 tutorial
  if(q!=0&&(flags&2)!=0){
   boolean hadChief=false,aliveChief=false;
   // setup had chief hut if any dead chief hut exists or alive
   for(Bld b:bs)if(b.tribe==0&&b.type==3){hadChief=true;if(!b.dead)aliveChief=true;}
   if(hadChief&&!aliveChief){over=true;won=false;return;}
  }
  if(q==0){ // tutorial win: store+hut built and pop>=9
   boolean store=false,hut=false;for(Bld b:bs)if(!b.dead&&b.tribe==0&&b.progress>=1){if(b.type==6)store=true;if(b.type==2)hut=true;}
   if(store&&hut){over=true;won=true;}return;}
  if(q==3){ // escape: any villager reaches far east edge alive after tick>...
   for(V v:vs)if(!v.dead&&v.tribe==0&&v.x>w-4){over=true;won=true;return;}return;}
  boolean enemyB=false,enemyP=pop(1)>0;
  for(Bld b:bs)if(!b.dead&&b.tribe==1)enemyB=true;
  if(!enemyB&&!enemyP&&(flags&1)!=0){over=true;won=true;score+=500;}
 }
 // save/load text
 public void save(File f)throws Exception{
  try(PrintWriter p=new PrintWriter(f)){
   p.println(q+" "+difficulty+" "+tick+" "+score+" "+kills+" "+born+" "+deaths);
   for(int t=0;t<2;t++)p.println(Arrays.toString(stock[t]).replaceAll("[\\[\\],]",""));
   p.println(vs.size());
   for(V v:vs)p.printf(Locale.US,"%d %d %.2f %.2f %.1f %.1f %d %d %d %.0f %.0f %.0f %s %b %b%n",v.id,v.tribe,v.x,v.y,v.hp,v.maxhp,v.age,v.sex,v.weapon,v.hunger,v.sleep,v.mood,v.name.replace(" ","_"),v.chief,v.dead);
   p.println(bs.size());
   for(Bld b:bs)p.printf(Locale.US,"%d %d %d %d %d %d %.1f %.3f %b%n",b.id,b.type,b.tribe,b.tx,b.ty,b.level,b.hp,b.progress,b.dead);
   p.println(as.size());
   for(Ani a:as)p.printf(Locale.US,"%d %d %.2f %.2f %.1f %b%n",a.id,a.species,a.x,a.y,a.hp,a.dead);
  }
 }
 public void load(File f)throws Exception{
  List<String> L=java.nio.file.Files.readAllLines(f.toPath());int i=0;
  String[] h0=L.get(i++).split(" ");start(Integer.parseInt(h0[0]),Integer.parseInt(h0[1]));
  tick=Integer.parseInt(h0[2]);score=Integer.parseInt(h0[3]);
  for(int t=0;t<2;t++){String[] s=L.get(i++).trim().split("\\s+");for(int k=0;k<11;k++)stock[t][k]=Integer.parseInt(s[k]);}
  vs.clear();int nv=Integer.parseInt(L.get(i++).trim());
  for(int k=0;k<nv;k++){String[] s=L.get(i++).trim().split("\\s+");V v=new V();v.id=Integer.parseInt(s[0]);v.tribe=Integer.parseInt(s[1]);
   v.x=Double.parseDouble(s[2]);v.y=Double.parseDouble(s[3]);v.hp=Double.parseDouble(s[4]);v.maxhp=Double.parseDouble(s[5]);
   v.age=Integer.parseInt(s[6]);v.sex=Integer.parseInt(s[7]);v.weapon=Integer.parseInt(s[8]);v.hunger=Double.parseDouble(s[9]);
   v.sleep=Double.parseDouble(s[10]);v.mood=Double.parseDouble(s[11]);v.name=s[12];v.chief=Boolean.parseBoolean(s[13]);v.dead=Boolean.parseBoolean(s[14]);vs.add(v);}
  bs.clear();int nb=Integer.parseInt(L.get(i++).trim());
  for(int k=0;k<nb;k++){String[] s=L.get(i++).trim().split("\\s+");Bld b=new Bld();b.id=Integer.parseInt(s[0]);b.type=Integer.parseInt(s[1]);
   b.tribe=Integer.parseInt(s[2]);b.tx=Integer.parseInt(s[3]);b.ty=Integer.parseInt(s[4]);b.level=Integer.parseInt(s[5]);
   b.hp=Double.parseDouble(s[6]);b.progress=Double.parseDouble(s[7]);b.dead=Boolean.parseBoolean(s[8]);b.maxhp=Data.B[b.type][1+b.level];bs.add(b);}
  as.clear();int na=Integer.parseInt(L.get(i++).trim());
  for(int k=0;k<na;k++){String[] s=L.get(i++).trim().split("\\s+");Ani a=new Ani();a.id=Integer.parseInt(s[0]);a.species=Integer.parseInt(s[1]);
   a.x=a.tx=Double.parseDouble(s[2]);a.y=a.ty=Double.parseDouble(s[3]);a.hp=Double.parseDouble(s[4]);a.dead=Boolean.parseBoolean(s[5]);as.add(a);}
  over=false;updateExplored();
 }
}
