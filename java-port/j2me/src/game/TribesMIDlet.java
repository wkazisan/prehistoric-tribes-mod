package game;
import java.io.InputStream;
import java.util.Random;
import javax.microedition.lcdui.Canvas;
import javax.microedition.lcdui.Display;
import javax.microedition.lcdui.Font;
import javax.microedition.lcdui.Graphics;
import javax.microedition.lcdui.Image;
import javax.microedition.midlet.MIDlet;
import javax.microedition.rms.RecordStore;

/** Prehistoric Tribes - complete J2ME (MIDP-2.0/CLDC-1.0) build.
    Original v0.0.20 data (/a, /ma), original sprites, all 12 levels,
    villager/enemy/animal AI. Private personal use only. Java 1.4 source. */
public class TribesMIDlet extends MIDlet {
  private GameCanvas canvas;
  protected void startApp() {
    if (canvas == null) canvas = new GameCanvas(this);
    Display.getDisplay(this).setCurrent(canvas);
    canvas.start();
  }
  protected void pauseApp() { if (canvas != null) canvas.stop(); }
  protected void destroyApp(boolean u) { if (canvas != null) canvas.stop(); }
  void exit() { destroyApp(true); notifyDestroyed(); }
}

class GameCanvas extends Canvas implements Runnable {
  // states
  static final int MENU=0, LEVELS=1, HELP=2, OPTIONS=3, STORY=4, GAME=5,
                   BUILD=6, PAUSE=7, INFO=8, END=9, SAVES=10, PLACE=11;
  // tasks
  static final int T_IDLE=0,T_MOVE=1,T_WOOD=2,T_STONE=3,T_FOOD=4,T_FISH=5,
    T_HUNT=6,T_BUILD=7,T_REPAIR=8,T_COOK=9,T_EAT=10,T_SLEEP=11,T_DISCO=12,
    T_TRAIN=13,T_CRAFT=14,T_HEAL=15,T_GUARD=16,T_ATTACK=17,T_ATTACKB=18,
    T_DEPOSIT=19,T_FLEE=20;
  static final String[] BNAME={"Armoury","Gym","Hut","Chief's Hut","Kitchen",
    "Range","Store","Disco","Sanctuary","PIA Centre","Nursery","Tower"};
  static final String[] BFILE={"armoury","gym","hut","chief_hut","kitchen",
    "range","store","disco","sanctuary","pia","nursery","tower"};
  // w,h,hp1,hp2,hp3,costW,costS,costB,upW,upS,upB,workerCap
  static final int[][] BD={
    {3,2,40,55,70,10,5,0,20,10,0,3},{5,4,70,100,90,15,15,0,40,30,0,7},
    {2,2,25,40,90,5,10,0,15,5,0,3},{4,4,120,70,90,50,50,0,30,20,0,5},
    {4,3,60,80,90,10,20,0,30,20,0,5},{6,4,70,100,90,15,15,0,40,30,0,7},
    {3,3,50,70,90,18,18,0,25,20,0,5},{5,4,90,110,90,10,25,0,35,25,0,6},
    {3,3,50,60,90,10,0,10,0,20,10,3},{4,4,60,80,90,10,15,0,30,15,0,5},
    {4,4,40,50,90,10,5,0,20,10,0,3},{1,1,50,70,90,10,10,0,10,10,0,2}};
  static final String[] WNAME={"club","stone","spear","stone axe","bone mace","tomahawk"};
  static final int[] WBONUS={1,1,2,3,5,3};
  static final boolean[] WRANGED={false,true,true,false,false,true};
  static final int[][] WCOST={{5,0,0},{0,5,0},{5,2,0},{4,4,0},{5,0,3},{4,0,4}};
  static final String[] LNAME={"outside","outside","revenge","escape","wastelands",
    "a new home","a new home","the end","desert pass","forest belt","slaughter","plot of land"};
  static final int[][] LSIZE={{40,32},{64,48},{64,80},{64,64},{64,96},{64,96},
    {96,96},{96,64},{80,80},{96,48},{48,96},{64,64}};
  static final int[] MAOFF={0,2545,6965,10649,15487,22633,27261,31708,35466,39214};
  static final String[] NM={"Uurka","Mog","Boro","Kala","Rok","Joro","Goro","Tuku","Babu","Duma","Koro","Pako","Rudo","Tamo","Vek","Zoro"};
  static final String[] NF={"Tara","Nila","Sima","Pila","Mina","Rani","Chini","Luma","Kira","Sona","Mala","Rina","Tila","Vina","Zara","Hina"};
  static final int TW=22, TH=16, MAXV=140, MAXB=80, MAXA=40, MAXP=60;

  final TribesMIDlet midlet;
  final Random rnd=new Random(12345);
  int state=MENU, menuSel=0, levelSel=0, optSel=0, pauseSel=0, saveSel=0, saveMode=0;
  int difficulty=0, speed=1, hints=1, music=1;
  volatile boolean running=false;
  // data
  byte[][] rec; byte[] maData;
  // level
  int q=0,w=40,h=32,tick=0,score=0,kills=0,born=0,deaths=0,built=0;
  int[] tiles, nodeAmt; boolean[] explored;
  int[][] stock=new int[2][11];
  boolean over=false,won=false;
  int enemyTimer=300,waveTimer=6000,breedTimer=900,animalTimer=400,ageTimer=1200;
  String msg=""; int msgTick=-999;
  // villagers (positions in 1/100 tile)
  int nv=0; int[] vTribe=new int[MAXV],vX=new int[MAXV],vY=new int[MAXV],
    vHp=new int[MAXV],vMax=new int[MAXV],vAge=new int[MAXV],vSex=new int[MAXV],
    vWeapon=new int[MAXV],vTask=new int[MAXV],vTx=new int[MAXV],vTy=new int[MAXV],
    vTarget=new int[MAXV],vCargo=new int[MAXV],vCargoN=new int[MAXV],
    vDir=new int[MAXV],vTimer=new int[MAXV],vCool=new int[MAXV],
    vHunger=new int[MAXV],vSleep=new int[MAXV],vMood=new int[MAXV],vSkill=new int[MAXV];
  boolean[] vDead=new boolean[MAXV],vChief=new boolean[MAXV],vSick=new boolean[MAXV],
    vInside=new boolean[MAXV],vOrdered=new boolean[MAXV],vSel=new boolean[MAXV];
  String[] vName=new String[MAXV];
  short[][] vPath=new short[MAXV][]; int[] vPathI=new int[MAXV];
  // buildings
  int nb=0; int[] bType=new int[MAXB],bTribe=new int[MAXB],bX=new int[MAXB],
    bY=new int[MAXB],bLevel=new int[MAXB],bHp=new int[MAXB],bMax=new int[MAXB],
    bProg=new int[MAXB]; boolean[] bDead=new boolean[MAXB],bUp=new boolean[MAXB];
  // animals species 0 boar 1 saber 2 deer (original slots)
  int na=0; int[] aSp=new int[MAXA],aX=new int[MAXA],aY=new int[MAXA],
    aHp=new int[MAXA],aTx=new int[MAXA],aTy=new int[MAXA],aTimer=new int[MAXA],
    aCool=new int[MAXA],aDir=new int[MAXA]; boolean[] aDead=new boolean[MAXA];
  // projectiles
  int np=0; int[] pX=new int[MAXP],pY=new int[MAXP],pTx=new int[MAXP],pTy=new int[MAXP],
    pT=new int[MAXP],pDur=new int[MAXP],pDmg=new int[MAXP],pTribe=new int[MAXP],
    pTV=new int[MAXP],pTA=new int[MAXP],pTB=new int[MAXP];
  boolean[] pDead=new boolean[MAXP];
  // view / input
  int camX=0,camY=0,curX=20,curY=16,buildSel=2,placeType=2,selCount=0,infoV=-1;
  boolean showMap=false;
  int dragX=-1,dragY=-1,dragX2=-1,dragY2=-1;
  // images (lazy)
  Image[] tileIm=new Image[243]; boolean[] tileTried=new boolean[243];
  Image[][] bldIm=new Image[12][3];
  Image[][][] villIm=new Image[4][8][4]; // male female child elder
  Image[][][] aniIm=new Image[3][2][5];
  Image titleIm,storyIm,parchIm; int storyQ=-1;
  Image[] iconIm=new Image[6];
  // BFS scratch
  int[] bfsFrom=new int[96*96], bfsQ=new int[96*96];

  GameCanvas(TribesMIDlet m){
    midlet=m; setFullScreenMode(true);
    loadData();
    titleIm=img("/title.png"); parchIm=img("/parchment.png");
    String[] ic={"pop","food","wood","stone","bone","mood"};
    for(int i=0;i<6;i++) iconIm[i]=img("/ic_"+ic[i]+".png");
  }
  Image img(String p){ try{return Image.createImage(p);}catch(Exception e){return null;} }
  void start(){ if(!running){running=true; new Thread(this).start();} }
  void stop(){ running=false; }
  public void run(){
    while(running){
      if(state==GAME||state==BUILD||state==PLACE){
        for(int i=0;i<speed;i++) tickGame();
      }
      repaint();
      try{Thread.sleep(100);}catch(InterruptedException e){}
    }
  }
  byte[] res(String p){
    try{
      InputStream in=getClass().getResourceAsStream(p);
      if(in==null) return null;
      byte[] buf=new byte[131072]; int n=0,r;
      while((r=in.read(buf,n,buf.length-n))>0) n+=r;
      in.close(); byte[] out=new byte[n];
      System.arraycopy(buf,0,out,0,n); return out;
    }catch(Exception e){return null;}
  }
  void loadData(){
    byte[] a=res("/a"); maData=res("/ma");
    rec=new byte[312][];
    if(a==null) return;
    int o=0;
    for(int i=0;i<312;i++){
      int l=(a[o]&255)|((a[o+1]&255)<<8); o+=2;
      rec[i]=new byte[l]; System.arraycopy(a,o,rec[i],0,l); o+=l;
    }
  }
  int r(int rn,int i){ return (rec[rn]==null||i>=rec[rn].length)?0:rec[rn][i]; }
  void msg(String s){ msg=s; msgTick=tick; }

  // ---------- level setup ----------
  int[] decodeMap(int qq){
    int piece=r(248,qq), ww=LSIZE[qq][0], hh=LSIZE[qq][1];
    int[] t=new int[ww*hh];
    int[] runLen={4,4,2,2,2,2}, runTile={3,0,43,6,3,0};
    int o=MAOFF[piece], idx=0;
    while(idx<t.length && o<maData.length){
      int b=maData[o++]&255;
      if(b<250) t[idx++]=b;
      else { int k=b-250; for(int i=0;i<runLen[k]&&idx<t.length;i++) t[idx++]=runTile[k]; }
    }
    return t;
  }
  static boolean blockedTile(int t){
    return (t>=6&&t<=8)||(t>=29&&t<=75)||(t>=115&&t<=127)||(t>=135&&t<=176)||(t>=183&&t<=215)||t==243;
  }
  static int nodeType(int t){
    if(t>=175&&t<=179) return t-174;
    if(t>=180&&t<=231) return 10;
    if((t>=63&&t<=75)||(t>=115&&t<=127)) return 11;
    return 0;
  }
  void startLevel(int qq){
    q=qq; w=LSIZE[q][0]; h=LSIZE[q][1]; tiles=decodeMap(q);
    nodeAmt=new int[w*h]; explored=new boolean[w*h];
    nv=0; nb=0; na=0; np=0; tick=0; over=false; won=false;
    score=0; kills=0; born=0; deaths=0; built=0; selCount=0;
    for(int i=0;i<tiles.length;i++){
      int nt=nodeType(tiles[i]);
      nodeAmt[i]= nt==10?30 : nt==11?30 : (nt>=1&&nt<=5)? Math.max(1,r(110,nt)) : 0;
    }
    for(int t=0;t<2;t++) for(int i=0;i<11;i++){
      int v=r(263,q*22+t*11+i); stock[t][i]= t==1? v*20 : v;
    }
    loadSetup(q,false);
    if(pop(0)==0&&(q==1||q==6)) loadSetup(q-1,true);
    int chief=-1;
    for(int i=0;i<nv;i++) if(vTribe[i]==0&&(chief<0||vAge[i]>vAge[chief])) chief=i;
    if(chief>=0){ vChief[chief]=true; vName[chief]="Chief "+vName[chief]; curX=vX[chief]/100; curY=vY[chief]/100; }
    int m=r(220,q), armed=0;
    for(int i=0;i<nv&&armed<m;i++) if(vTribe[i]==1){
      if(vWeapon[i]<0) vWeapon[i]=rnd.nextInt(6); armed++;
    }
    enemyTimer=300; waveTimer= q==0?999999:6000-difficulty*1200;
    breedTimer=900; animalTimer=400;
    storyIm=img("/story"+q+".png"); storyQ=q;
    msg(LNAME[q]+" - "+objective());
    updateExplored(); centerCam();
  }
  void loadSetup(int qq,boolean playerOnly){
    int n=r(262,qq); byte[] rc=rec[250+qq];
    if(rc==null) return;
    for(int i=0;i<n;i++){
      int v0=rc[i], v1=rc[n+i], x=rc[2*n+i]&255, y=rc[3*n+i]&255, v4=rc[4*n+i];
      if(v0==-1) continue;
      if(playerOnly && (v0&1)!=0) continue;
      if(v1>=0) addBuilding(v1,v0&1,x,y,Math.max(1,Math.min(3,v4)),100);
      else if(v1==-1){
        int v=addVillager(v0&1,x*100+50,y*100+50,Math.max(1,v4));
        if(v>=0){
          int prof=(v0&255)>>1;
          vSkill[v]=Math.min(9,(prof&7)+rnd.nextInt(3));
          if((prof&0x40)!=0) vWeapon[v]=rnd.nextInt(6);
        }
      }
      else if(v1==-2) addAnimal(1,x*100+50,y*100+50);
    }
  }
  String objective(){
    if(q==0) return "gather, build store+hut";
    if(q==3) return "escape to far side";
    return "destroy enemy buildings";
  }
  int addVillager(int tribe,int x,int y,int age){
    if(nv>=MAXV) return -1;
    int i=nv++;
    vTribe[i]=tribe; vX[i]=x; vY[i]=y; vAge[i]=age; vSex[i]=rnd.nextInt(2);
    vName[i]= vSex[i]==0? NM[rnd.nextInt(16)] : NF[rnd.nextInt(16)];
    vMax[i]= age<12?30:50+rnd.nextInt(30); vHp[i]=vMax[i];
    vHunger[i]=6000+rnd.nextInt(4000); vSleep[i]=6000+rnd.nextInt(4000);
    vMood[i]=40+rnd.nextInt(40); vWeapon[i]=-1; vTask[i]=T_IDLE;
    vTarget[i]=-1; vCargo[i]=-1; vCargoN[i]=0; vSkill[i]=rnd.nextInt(4);
    vDead[i]=false; vChief[i]=false; vSick[i]=false; vInside[i]=false;
    vOrdered[i]=false; vSel[i]=false; vPath[i]=null; vPathI[i]=0; vTimer[i]=0; vCool[i]=0;
    return i;
  }
  int addBuilding(int type,int tribe,int tx,int ty,int level,int prog){
    if(nb>=MAXB||type<0||type>11) return -1;
    int i=nb++;
    bType[i]=type; bTribe[i]=tribe; bX[i]=tx; bY[i]=ty; bLevel[i]=level;
    bMax[i]=BD[type][1+level]; bProg[i]=prog;
    bHp[i]=Math.max(1,bMax[i]*Math.max(20,prog)/100);
    bDead[i]=false; bUp[i]=false;
    return i;
  }
  int addAnimal(int sp,int x,int y){
    if(na>=MAXA) return -1;
    int i=na++;
    aSp[i]=Math.max(0,Math.min(2,sp)); aX[i]=aTx[i]=x; aY[i]=aTy[i]=y;
    int hp=r(180,aSp[i]); aHp[i]= hp>0?hp:(aSp[i]==1?50:aSp[i]==0?30:20);
    aDead[i]=false; aTimer[i]=0; aCool[i]=0; aDir[i]=0;
    return i;
  }
  int pop(int t){ int n=0; for(int i=0;i<nv;i++) if(!vDead[i]&&vTribe[i]==t) n++; return n; }
  int housing(int t){
    int n=5;
    for(int i=0;i<nb;i++) if(!bDead[i]&&bTribe[i]==t&&bProg[i]>=100){
      if(bType[i]==2) n+=4; if(bType[i]==3) n+=4; if(bType[i]==10) n+=5;
    }
    return n>50?50:n;
  }
  boolean walkable(int x,int y){
    if(x<1||y<1||x>=w-1||y>=h-1) return false;
    if(blockedTile(tiles[y*w+x])) return false;
    for(int i=0;i<nb;i++) if(!bDead[i]&&x>=bX[i]&&x<bX[i]+BD[bType[i]][0]
        &&y>=bY[i]&&y<bY[i]+BD[bType[i]][1]) return false;
    return true;
  }
  int bcx(int b){ return (bX[b]*2+BD[bType[b]][0])*50; }
  int bcy(int b){ return (bY[b]*2+BD[bType[b]][1])*50; }
  int nearestB(int tribe,int type,int x,int y,boolean builtOnly){
    int best=-1; long bd=Long.MAX_VALUE;
    for(int i=0;i<nb;i++){
      if(bDead[i]||bTribe[i]!=tribe) continue;
      if(type>=0&&bType[i]!=type) continue;
      if(builtOnly&&bProg[i]<100) continue;
      long dx=bcx(i)-x, dy=bcy(i)-y, d=dx*dx+dy*dy;
      if(d<bd){bd=d;best=i;}
    }
    return best;
  }
  int nearestNode(int kind,int x,int y){
    int best=-1; long bd=Long.MAX_VALUE;
    for(int yy=1;yy<h-1;yy++) for(int xx=1;xx<w-1;xx++){
      int i=yy*w+xx; if(nodeAmt[i]<=0) continue;
      int nt=nodeType(tiles[i]);
      boolean ok= kind==10?nt==10 : kind==11?nt==11 : kind==1?(nt>=1&&nt<=4) : kind==2?nt==5:false;
      if(!ok) continue;
      long dx=xx*100-x, dy=yy*100-y, d=dx*dx+dy*dy;
      if(d<bd){bd=d;best=i;}
    }
    return best;
  }
  // BFS path, returns tile indices
  short[] findPath(int sx,int sy,int gx,int gy){
    if(!walkable(gx,gy)){
      boolean found=false;
      for(int rr=1;rr<7&&!found;rr++)
        for(int dy=-rr;dy<=rr&&!found;dy++) for(int dx=-rr;dx<=rr;dx++)
          if(walkable(gx+dx,gy+dy)){gx+=dx;gy+=dy;found=true;break;}
      if(!found) return null;
    }
    if(!walkable(sx,sy)){
      boolean found=false;
      for(int rr=1;rr<7&&!found;rr++)
        for(int dy=-rr;dy<=rr&&!found;dy++) for(int dx=-rr;dx<=rr;dx++)
          if(walkable(sx+dx,sy+dy)){sx+=dx;sy+=dy;found=true;break;}
      if(!found) return null;
    }
    int n=w*h;
    for(int i=0;i<n;i++) bfsFrom[i]=-2;
    int qh=0,qt=0,s=sy*w+sx,g=gy*w+gx;
    bfsFrom[s]=-1; bfsQ[qt++]=s;
    int[] dxs={1,-1,0,0,1,1,-1,-1}, dys={0,0,1,-1,1,-1,1,-1};
    while(qh<qt){
      int cur=bfsQ[qh++]; if(cur==g) break;
      int cx=cur%w, cy=cur/w;
      for(int d=0;d<8;d++){
        int nx=cx+dxs[d], ny=cy+dys[d];
        if(nx<0||ny<0||nx>=w||ny>=h) continue;
        int ni=ny*w+nx;
        if(bfsFrom[ni]!=-2||!walkable(nx,ny)) continue;
        if(dxs[d]!=0&&dys[d]!=0&&(!walkable(cx+dxs[d],cy)||!walkable(cx,cy+dys[d]))) continue;
        bfsFrom[ni]=cur; bfsQ[qt++]=ni;
      }
    }
    if(bfsFrom[g]==-2) return null;
    int len=0; for(int c=g;c!=-1;c=bfsFrom[c]) len++;
    short[] path=new short[len];
    int i=len-1; for(int c=g;c!=-1;c=bfsFrom[c]) path[i--]=(short)c;
    return path;
  }
  void order(int v,int task,int gx,int gy){
    vTask[v]=task; vTx[v]=gx; vTy[v]=gy; vOrdered[v]=true;
    vInside[v]=false; vTimer[v]=0;
    vPath[v]=findPath(vX[v]/100,vY[v]/100,gx/100,gy/100);
    vPathI[v]=0;
  }
  boolean moveAlong(int v,int spd){
    if(vPath[v]==null||vPathI[v]>=vPath[v].length) return true;
    int node=vPath[v][vPathI[v]];
    int gx=(node%w)*100+50, gy=(node/w)*100+50;
    int dx=gx-vX[v], dy=gy-vY[v];
    int dist=(int)Math.sqrt(dx*dx+dy*dy);
    if(dist<12){ vPathI[v]++; return vPathI[v]>=vPath[v].length; }
    int step=Math.min(spd,dist);
    vX[v]+=dx*step/dist; vY[v]+=dy*step/dist;
    vDir[v]=dir8(dx,dy);
    return false;
  }
  static int dir8(int dx,int dy){
    // 0=E 1=SE 2=S 3=SW 4=W 5=NW 6=N 7=NE (asset order checked in INDEX)
    int ax=Math.abs(dx), ay=Math.abs(dy);
    if(ax>ay*2) return dx>0?0:4;
    if(ay>ax*2) return dy>0?2:6;
    if(dx>0) return dy>0?1:7;
    return dy>0?3:5;
  }
  int dist2(int x1,int y1,int x2,int y2){
    int dx=x1-x2,dy=y1-y2; return (int)Math.sqrt(dx*dx+dy*dy);
  }

  // ---------- simulation (10 ticks/sec) ----------
  void tickGame(){
    if(over) return;
    tick++;
    for(int i=0;i<nv;i++) if(!vDead[i]) tickV(i);
    for(int i=0;i<na;i++) if(!aDead[i]) tickA(i);
    for(int i=0;i<np;i++) if(!pDead[i]){
      pT[i]++;
      if(pT[i]>=pDur[i]){ pDead[i]=true; hitProj(i); }
    }
    if(--enemyTimer<=0){ enemyTimer=60; enemyAI(); }
    if(--waveTimer<=0){ waveTimer=2400-difficulty*500; enemyWave(); }
    if(--breedTimer<=0){ breedTimer=450; breed(); }
    if(--animalTimer<=0){ animalTimer=250; spawnAnimals(); }
    if(--ageTimer<=0){
      ageTimer=1200;
      for(int i=0;i<nv;i++) if(!vDead[i]){
        vAge[i]++;
        if(vAge[i]>=100) killV(i);
        else if(vAge[i]==12) vMax[i]=50;
      }
    }
    if(tick%20==0) updateExplored();
    checkEnd();
  }
  void tickV(int v){
    if(vCool[v]>0) vCool[v]--;
    vHunger[v]=Math.max(0,vHunger[v]-2);
    vSleep[v]=Math.max(0,vSleep[v]-1);
    if(tick%10==0) vMood[v]=Math.max(0,Math.min(100,
      vMood[v]+((vHunger[v]>3000&&vSleep[v]>3000)?1:-2)));
    if(vSick[v]){
      if(tick%40==0) vHp[v]--;
      if(rnd.nextInt(5000)==0) vSick[v]=false;
      if(tick%20==0) for(int o=0;o<nv;o++)
        if(o!=v&&!vDead[o]&&dist2(vX[o],vY[o],vX[v],vY[v])<150&&rnd.nextInt(100)<2) vSick[o]=true;
    }
    if(vHunger[v]<=0&&tick%25==0) vHp[v]--;
    if(vSleep[v]<=0&&tick%50==0) vHp[v]--;
    if(vHp[v]<=0){ killV(v); return; }
    if(vTask[v]!=T_ATTACK&&vTask[v]!=T_FLEE){
      if(vSleep[v]<=2000&&vTask[v]!=T_SLEEP){
        int hut=nearestB(vTribe[v],2,vX[v],vY[v],true);
        if(hut<0) hut=nearestB(vTribe[v],3,vX[v],vY[v],true);
        if(hut>=0){ order(v,T_SLEEP,bcx(hut),bcy(hut)); vOrdered[v]=false; vTarget[v]=hut; }
      } else if(vHunger[v]<=2000&&vTask[v]!=T_EAT){
        int k=nearestB(vTribe[v],4,vX[v],vY[v],true);
        if(k>=0&&stock[vTribe[v]][0]>0){
          order(v,T_EAT,bcx(k),bcy(k)); vOrdered[v]=false; vTarget[v]=k;
        } else if(stock[vTribe[v]][1]>0){
          vHunger[v]=Math.min(10000,vHunger[v]+2500); stock[vTribe[v]][1]--;
        }
      } else if(vMood[v]<=25&&vTask[v]==T_IDLE){
        int d=nearestB(vTribe[v],7,vX[v],vY[v],true);
        if(d>=0){ order(v,T_DISCO,bcx(d),bcy(d)); vOrdered[v]=false; vTarget[v]=d; }
      } else if(vSick[v]&&vTask[v]==T_IDLE){
        int s=nearestB(vTribe[v],8,vX[v],vY[v],true);
        if(s>=0){ order(v,T_HEAL,bcx(s),bcy(s)); vOrdered[v]=false; vTarget[v]=s; }
      }
    }
    if(vWeapon[v]<0&&vTask[v]!=T_FLEE)
      for(int i=0;i<na;i++) if(!aDead[i]&&aSp[i]==1&&dist2(aX[i],aY[i],vX[v],vY[v])<400){
        order(v,T_FLEE,vX[v]+(vX[v]-aX[i])*2,vY[v]+(vY[v]-aY[i])*2);
        vOrdered[v]=false; break;
      }
    switch(vTask[v]){
      case T_IDLE: idleAI(v); break;
      case T_MOVE: case T_FLEE:
        if(moveAlong(v,15)){ vTask[v]=T_IDLE; vOrdered[v]=false; } break;
      case T_WOOD: case T_STONE: case T_FOOD: case T_FISH: gather(v); break;
      case T_HUNT: hunt(v); break;
      case T_BUILD: case T_REPAIR: buildTask(v); break;
      case T_COOK: case T_CRAFT: case T_TRAIN: case T_DISCO: case T_HEAL:
        workBuilding(v); break;
      case T_EAT:
        if(moveAlong(v,15)){
          vInside[v]=true; vTimer[v]++;
          if(vTimer[v]>30){
            if(stock[vTribe[v]][0]>0){
              stock[vTribe[v]][0]--;
              vHunger[v]=Math.min(10000,vHunger[v]+5500);
              vMood[v]=Math.min(100,vMood[v]+5);
            }
            vTask[v]=T_IDLE; vInside[v]=false;
          }
        } break;
      case T_SLEEP:
        if(moveAlong(v,15)){
          vInside[v]=true;
          vSleep[v]=Math.min(10000,vSleep[v]+40);
          if(tick%20==0) vHp[v]=Math.min(vMax[v],vHp[v]+1);
          if(vSleep[v]>=9500){ vTask[v]=T_IDLE; vInside[v]=false; }
        } break;
      case T_GUARD: guard(v); break;
      case T_ATTACK: attackV(v); break;
      case T_ATTACKB: attackB(v); break;
      case T_DEPOSIT:
        if(moveAlong(v,16)){
          if(vCargo[v]>=0) stock[vTribe[v]][vCargo[v]]+=vCargoN[v];
          vCargo[v]=-1; vCargoN[v]=0; vTask[v]=T_IDLE; vOrdered[v]=false;
        } break;
    }
  }
  void idleAI(int v){
    if(vAge[v]<12){
      if(rnd.nextInt(100)<2){
        int b=nearestB(vTribe[v],10,vX[v],vY[v],true);
        if(b<0) b=nearestB(vTribe[v],2,vX[v],vY[v],true);
        if(b>=0){
          order(v,T_MOVE,bcx(b)+(rnd.nextInt(5)-2)*100,bcy(b)+(rnd.nextInt(5)-2)*100);
          vOrdered[v]=false;
        }
      }
      return;
    }
    if(vTribe[v]==1){ enemyAssign(v); return; }
    int un=-1;
    for(int i=0;i<nb;i++) if(!bDead[i]&&bTribe[i]==0&&bProg[i]<100){ un=i; break; }
    if(un>=0&&rnd.nextInt(100)<60){
      order(v,T_BUILD,bcx(un),bcy(un)); vTarget[v]=un; vOrdered[v]=false; return;
    }
    int kitchen=nearestB(0,4,vX[v],vY[v],true);
    if(kitchen>=0&&stock[0][1]>0&&stock[0][0]<pop(0)&&rnd.nextInt(100)<30){
      order(v,T_COOK,bcx(kitchen),bcy(kitchen)); vTarget[v]=kitchen; vOrdered[v]=false; return;
    }
    int kind= stock[0][2]<40?10 : stock[0][3]<30?11 :
      (stock[0][0]+stock[0][1]<pop(0)*2?1:10);
    int node=nearestNode(kind,vX[v],vY[v]);
    if(node>=0){
      order(v,kind==10?T_WOOD:kind==11?T_STONE:T_FOOD,(node%w)*100+50,(node/w)*100+50);
      vOrdered[v]=false; return;
    }
    if(rnd.nextInt(200)==0){
      order(v,T_MOVE,vX[v]+(rnd.nextInt(7)-3)*100,vY[v]+(rnd.nextInt(7)-3)*100);
      vOrdered[v]=false;
    }
  }
  void gather(int v){
    if(!moveAlong(v,15)) return;
    int tx=vTx[v]/100, ty=vTy[v]/100;
    if(dist2(tx*100+50,ty*100+50,vX[v],vY[v])>220){ vTask[v]=T_IDLE; return; }
    vDir[v]=dir8(tx*100+50-vX[v],ty*100+50-vY[v]);
    vTimer[v]++;
    if(vTimer[v]>=25){
      vTimer[v]=0;
      int i=ty*w+tx;
      if(i>=0&&i<nodeAmt.length&&nodeAmt[i]>0){
        nodeAmt[i]--;
        int kind= vTask[v]==T_WOOD?2 : vTask[v]==T_STONE?3 : 1;
        vCargo[v]=kind; vCargoN[v]=1;
        if(rnd.nextInt(100)<15) vSkill[v]=Math.min(9,vSkill[v]+1);
        int store=nearestB(vTribe[v],6,vX[v],vY[v],true);
        if(store<0) store=nearestB(vTribe[v],3,vX[v],vY[v],true);
        if(store>=0){
          order(v,T_DEPOSIT,bcx(store),bcy(store)); vTarget[v]=store; vOrdered[v]=false;
        } else {
          stock[vTribe[v]][vCargo[v]]+=vCargoN[v];
          vCargo[v]=-1; vTask[v]=T_IDLE;
        }
      } else vTask[v]=T_IDLE;
    }
  }
  void hunt(int v){
    int a=vTarget[v];
    if(a<0||a>=na||aDead[a]){ vTask[v]=T_IDLE; return; }
    int d=dist2(aX[a],aY[a],vX[v],vY[v]);
    int range=(vWeapon[v]>=0&&WRANGED[vWeapon[v]])?500:120;
    if(d>range){
      if(vPath[v]==null||vPathI[v]>=vPath[v].length||tick%40==0){
        vPath[v]=findPath(vX[v]/100,vY[v]/100,aX[a]/100,aY[a]/100); vPathI[v]=0;
      }
      moveAlong(v,17);
    } else if(vCool[v]<=0){
      vCool[v]=12; vDir[v]=dir8(aX[a]-vX[v],aY[a]-vY[v]);
      strike(v,aX[a],aY[a],-1,a,-1);
    }
  }
  void strike(int v,int tx,int ty,int tv,int ta,int tb){
    int dmg=2+(vWeapon[v]>=0?WBONUS[vWeapon[v]]:0)+vSkill[v]/2+rnd.nextInt(3);
    if(vChief[v]) dmg=dmg*3/2;
    if(vWeapon[v]>=0&&WRANGED[vWeapon[v]]&&np<MAXP){
      int i=np++;
      pX[i]=vX[v]; pY[i]=vY[v]; pTx[i]=tx; pTy[i]=ty; pT[i]=0;
      pDur[i]=Math.max(3,dist2(tx,ty,vX[v],vY[v])/80);
      pDmg[i]=dmg; pTribe[i]=vTribe[v]; pTV[i]=tv; pTA[i]=ta; pTB[i]=tb;
      pDead[i]=false;
    } else {
      if(tv>=0) damageV(tv,dmg,vTribe[v]);
      if(ta>=0) damageA(ta,dmg,v);
      if(tb>=0) damageB(tb,dmg);
    }
  }
  void hitProj(int i){
    if(pTV[i]>=0&&pTV[i]<nv&&!vDead[pTV[i]]) damageV(pTV[i],pDmg[i],pTribe[i]);
    if(pTA[i]>=0&&pTA[i]<na&&!aDead[pTA[i]]) damageA(pTA[i],pDmg[i],-1);
    if(pTB[i]>=0&&pTB[i]<nb&&!bDead[pTB[i]]) damageB(pTB[i],pDmg[i]);
  }
  void damageV(int t,int dmg,int fromTribe){
    vHp[t]-=dmg; vMood[t]=Math.max(0,vMood[t]-5);
    if(vHp[t]<=0){ killV(t); return; }
    if(vTask[t]==T_IDLE&&vWeapon[t]>=0){
      int best=-1,bd=100000;
      for(int o=0;o<nv;o++) if(!vDead[o]&&vTribe[o]==fromTribe){
        int d=dist2(vX[o],vY[o],vX[t],vY[t]);
        if(d<bd){bd=d;best=o;}
      }
      if(best>=0){
        order(t,T_ATTACK,vX[best],vY[best]); vTarget[t]=best; vOrdered[t]=false;
      }
    }
  }
  void damageA(int a,int dmg,int from){
    aHp[a]-=dmg;
    if(aHp[a]<=0&&!aDead[a]){
      aDead[a]=true;
      int amt=r(183,aSp[a]); if(amt<=0) amt=25;
      if(from>=0){
        stock[vTribe[from]][1]+=amt/5; stock[vTribe[from]][4]+=2;
        if(vTribe[from]==0) msg("hunt: meat +"+(amt/5));
      }
    } else if(aSp[a]!=2&&from>=0){ aTx[a]=vX[from]; aTy[a]=vY[from]; }
  }
  void damageB(int b,int dmg){
    bHp[b]-=dmg;
    if(bHp[b]<=0&&!bDead[b]){
      bDead[b]=true;
      if(bTribe[b]==0) msg(BNAME[bType[b]]+" is lost!");
      else score+=100;
    }
  }
  void killV(int v){
    if(vDead[v]) return;
    vDead[v]=true; vSel[v]=false; deaths++;
    if(vTribe[v]==0){ msg(vName[v]+" is dead"); score-=20; }
    else kills++;
  }
  void attackV(int v){
    int t=vTarget[v];
    if(t<0||t>=nv||vDead[t]){ vTask[v]=T_IDLE; return; }
    int d=dist2(vX[t],vY[t],vX[v],vY[v]);
    int range=(vWeapon[v]>=0&&WRANGED[vWeapon[v]])?500:120;
    if(d>range){
      if(vPath[v]==null||vPathI[v]>=vPath[v].length||tick%40==0){
        vPath[v]=findPath(vX[v]/100,vY[v]/100,vX[t]/100,vY[t]/100); vPathI[v]=0;
      }
      moveAlong(v,17);
    } else if(vCool[v]<=0){
      vCool[v]=11; vDir[v]=dir8(vX[t]-vX[v],vY[t]-vY[v]);
      strike(v,vX[t],vY[t],t,-1,-1);
    }
  }
  void attackB(int v){
    int b=vTarget[v];
    if(b<0||b>=nb||bDead[b]){ vTask[v]=T_IDLE; return; }
    int d=dist2(bcx(b),bcy(b),vX[v],vY[v]);
    int range=(vWeapon[v]>=0&&WRANGED[vWeapon[v]])?500:
      Math.max(BD[bType[b]][0],BD[bType[b]][1])*50+100;
    if(d>range){
      if(vPath[v]==null||vPathI[v]>=vPath[v].length||tick%40==0){
        vPath[v]=findPath(vX[v]/100,vY[v]/100,bcx(b)/100,bcy(b)/100); vPathI[v]=0;
      }
      moveAlong(v,17);
    } else if(vCool[v]<=0){
      vCool[v]=12; vDir[v]=dir8(bcx(b)-vX[v],bcy(b)-vY[v]);
      strike(v,bcx(b),bcy(b),-1,-1,b);
    }
  }
  void guard(int v){
    int best=-1,bd=900;
    for(int o=0;o<nv;o++) if(!vDead[o]&&vTribe[o]!=vTribe[v]){
      int d=dist2(vX[o],vY[o],vX[v],vY[v]);
      if(d<bd){bd=d;best=o;}
    }
    if(best>=0){
      order(v,T_ATTACK,vX[best],vY[best]); vTarget[v]=best; vOrdered[v]=false; return;
    }
    if(dist2(vTx[v],vTy[v],vX[v],vY[v])>100) moveAlong(v,14);
  }
  void buildTask(int v){
    int b=vTarget[v];
    if(b<0||b>=nb||bDead[b]){ vTask[v]=T_IDLE; return; }
    if(!moveAlong(v,15)) return;
    if(vTask[v]==T_REPAIR){
      if(tick%5==0) bHp[b]=Math.min(bMax[b],bHp[b]+1);
      if(bHp[b]>=bMax[b]) vTask[v]=T_IDLE;
      return;
    }
    vTimer[v]++;
    int rate=1+vSkill[v]/3;
    if(vTimer[v]>=10){
      vTimer[v]=0;
      bProg[b]=Math.min(100,bProg[b]+rate);
      bHp[b]=Math.max(bHp[b],bMax[b]*bProg[b]/100);
      if(bProg[b]>=100){
        if(bUp[b]){
          bUp[b]=false; bMax[b]=BD[bType[b]][1+bLevel[b]]; bHp[b]=bMax[b];
          if(bTribe[b]==0) msg(BNAME[bType[b]]+" upgraded");
        } else {
          built++;
          if(bTribe[b]==0){ msg("building is ready."); score+=25; }
        }
        vTask[v]=T_IDLE;
      }
    }
  }
  void workBuilding(int v){
    int b=vTarget[v];
    if(b<0||b>=nb||bDead[b]||bProg[b]<100){ vTask[v]=T_IDLE; vInside[v]=false; return; }
    if(!moveAlong(v,15)) return;
    vInside[v]=true; vTimer[v]++;
    if(vTask[v]==T_COOK){
      if(vTimer[v]>40){
        vTimer[v]=0;
        if(stock[vTribe[v]][1]>0){
          stock[vTribe[v]][1]--; stock[vTribe[v]][0]+=2;
          if(rnd.nextInt(100)<10) vSkill[v]=Math.min(9,vSkill[v]+1);
        }
        if(stock[vTribe[v]][1]<=0){ vTask[v]=T_IDLE; vInside[v]=false; }
      }
    } else if(vTask[v]==T_CRAFT){
      if(vTimer[v]>60){ vTimer[v]=0; craft(v,b); }
    } else if(vTask[v]==T_TRAIN){
      if(vTimer[v]>50){
        vTimer[v]=0; vSkill[v]=Math.min(9,vSkill[v]+1);
        if(vWeapon[v]<0) for(int wi=5;wi>=0;wi--)
          if(stock[vTribe[v]][5+wi]>0){ stock[vTribe[v]][5+wi]--; vWeapon[v]=wi; break; }
        if(vSkill[v]>=9){ vTask[v]=T_IDLE; vInside[v]=false; }
      }
    } else if(vTask[v]==T_DISCO){
      if(tick%3==0) vMood[v]=Math.min(100,vMood[v]+1);
      if(vMood[v]>=95||vTimer[v]>200){ vTask[v]=T_IDLE; vInside[v]=false; }
    } else if(vTask[v]==T_HEAL){
      // shaman (or patient) in sanctuary: heal tribe nearby, cure disease
      for(int o=0;o<nv;o++)
        if(!vDead[o]&&vTribe[o]==vTribe[v]&&dist2(vX[o],vY[o],bcx(b),bcy(b))<800){
          if(tick%7==0) vHp[o]=Math.min(vMax[o],vHp[o]+1);
          if(rnd.nextInt(200)==0) vSick[o]=false;
        }
      if(vTimer[v]>250){ vTask[v]=T_IDLE; vInside[v]=false; }
    }
  }
  void craft(int v,int armoury){
    int[] allowed= bLevel[armoury]==1? new int[]{0,2} :
      bLevel[armoury]==2? new int[]{0,2,3,4} : new int[]{0,2,3,4,5};
    for(int k=0;k<allowed.length;k++){
      int wi=allowed[k];
      if(stock[vTribe[v]][2]>=WCOST[wi][0]&&stock[vTribe[v]][3]>=WCOST[wi][1]
         &&stock[vTribe[v]][4]>=WCOST[wi][2]&&stock[vTribe[v]][5+wi]<10){
        stock[vTribe[v]][2]-=WCOST[wi][0];
        stock[vTribe[v]][3]-=WCOST[wi][1];
        stock[vTribe[v]][4]-=WCOST[wi][2];
        stock[vTribe[v]][5+wi]++;
        if(rnd.nextInt(100)<15) vSkill[v]=Math.min(9,vSkill[v]+1);
        return;
      }
    }
    vTask[v]=T_IDLE; vInside[v]=false;
  }
  boolean canAfford(int tribe,int type,boolean upgrade){
    int o=upgrade?8:5;
    return stock[tribe][2]>=BD[type][o]&&stock[tribe][3]>=BD[type][o+1]
        &&stock[tribe][4]>=BD[type][o+2];
  }
  int placeBuilding(int tribe,int type,int tx,int ty){
    if(!canAfford(tribe,type,false)) return -1;
    for(int y=ty;y<ty+BD[type][1];y++) for(int x=tx;x<tx+BD[type][0];x++)
      if(x<1||y<1||x>=w-1||y>=h-1||blockedTile(tiles[y*w+x])) return -1;
    for(int i=0;i<nb;i++) if(!bDead[i]
        &&tx<bX[i]+BD[bType[i]][0]&&tx+BD[type][0]>bX[i]
        &&ty<bY[i]+BD[bType[i]][1]&&ty+BD[type][1]>bY[i]) return -1;
    int cnt=0;
    for(int i=0;i<nb;i++) if(!bDead[i]&&bTribe[i]==tribe) cnt++;
    if(cnt>=30) return -1;
    stock[tribe][2]-=BD[type][5]; stock[tribe][3]-=BD[type][6]; stock[tribe][4]-=BD[type][7];
    return addBuilding(type,tribe,tx,ty,1,5);
  }
  boolean upgradeB(int b){
    if(bLevel[b]>=3||bProg[b]<100||!canAfford(bTribe[b],bType[b],true)) return false;
    stock[bTribe[b]][2]-=BD[bType[b]][8];
    stock[bTribe[b]][3]-=BD[bType[b]][9];
    stock[bTribe[b]][4]-=BD[bType[b]][10];
    bLevel[b]++; bUp[b]=true; bProg[b]=70;
    return true;
  }

  void tickA(int a){
    if(aCool[a]>0) aCool[a]--;
    if(aTimer[a]>0) aTimer[a]--;
    int aggro=r(181,aSp[a]);
    int prey=-1, bd= aggro>=100?700:300;
    for(int v=0;v<nv;v++) if(!vDead[v]&&!vInside[v]){
      int d=dist2(vX[v],vY[v],aX[a],aY[a]);
      if(d<bd){bd=d;prey=v;}
    }
    if(aSp[a]==2&&prey>=0&&bd<300){
      aTx[a]=aX[a]+(aX[a]-vX[prey])*2; aTy[a]=aY[a]+(aY[a]-vY[prey])*2;
    } else if(aggro>0&&prey>=0){
      aTx[a]=vX[prey]; aTy[a]=vY[prey];
      if(bd<110&&aCool[a]<=0){
        aCool[a]=13;
        int dmg=r(182,aSp[a]); if(dmg<=0) dmg= aSp[a]==1?4:2;
        damageV(prey,dmg,1-vTribe[prey]);
        if(vTribe[prey]==0) msg("wild animal attack!");
      }
    } else if(aTimer[a]<=0){
      aTimer[a]=30+rnd.nextInt(50);
      aTx[a]=aX[a]+(rnd.nextInt(9)-4)*100;
      aTy[a]=aY[a]+(rnd.nextInt(9)-4)*100;
    }
    int dx=aTx[a]-aX[a], dy=aTy[a]-aY[a];
    int d=dist2(aTx[a],aTy[a],aX[a],aY[a]);
    if(d>20){
      int sp= aSp[a]==1?16:11;
      int step=Math.min(sp,d);
      aX[a]+=dx*step/d; aY[a]+=dy*step/d;
      aDir[a]= dx<0?1:0;
      aX[a]=Math.max(100,Math.min((w-2)*100,aX[a]));
      aY[a]=Math.max(100,Math.min((h-2)*100,aY[a]));
    }
  }
  void spawnAnimals(){
    int homes=r(202,q), cap=r(205,q);
    int alive=0; for(int i=0;i<na;i++) if(!aDead[i]) alive++;
    if(alive>=Math.max(2,homes*cap)||alive>=22) return;
    int sp=r(265,q*5+rnd.nextInt(5));
    for(int t=0;t<30;t++){
      int x=2+rnd.nextInt(Math.max(1,w-4)), y=2+rnd.nextInt(Math.max(1,h-4));
      if(walkable(x,y)){ addAnimal(sp,x*100+50,y*100+50); return; }
    }
  }
  void breed(){
    for(int t=0;t<2;t++){
      if(pop(t)>=housing(t)||pop(t)>=50) continue;
      boolean m=false,f=false;
      for(int i=0;i<nv;i++)
        if(!vDead[i]&&vTribe[i]==t&&vAge[i]>=14&&vAge[i]<55&&vMood[i]>30){
          if(vSex[i]==0) m=true; else f=true;
        }
      int hut=nearestB(t,2,w*50,h*50,true);
      if(m&&f&&hut>=0&&rnd.nextInt(100)<60){
        int baby=addVillager(t,bcx(hut),bcy(hut),0);
        if(baby>=0){
          vMax[baby]=25; vHp[baby]=25; born++;
          if(t==0) msg(vName[baby]+" is born");
        }
      }
    }
  }
  void enemyAssign(int v){
    if(vAge[v]<12) return;
    int un=-1;
    for(int i=0;i<nb;i++) if(!bDead[i]&&bTribe[i]==1&&bProg[i]<100){ un=i; break; }
    if(un>=0){
      order(v,T_BUILD,bcx(un),bcy(un)); vTarget[v]=un; vOrdered[v]=false; return;
    }
    int kitchen=nearestB(1,4,vX[v],vY[v],true);
    if(kitchen>=0&&stock[1][1]>0&&stock[1][0]<pop(1)&&rnd.nextInt(100)<30){
      order(v,T_COOK,bcx(kitchen),bcy(kitchen)); vTarget[v]=kitchen; vOrdered[v]=false; return;
    }
    int armoury=nearestB(1,0,vX[v],vY[v],true);
    if(armoury>=0&&rnd.nextInt(100)<15){
      order(v,T_CRAFT,bcx(armoury),bcy(armoury)); vTarget[v]=armoury; vOrdered[v]=false; return;
    }
    int kind= stock[1][2]<50?10 : stock[1][3]<40?11 : 1;
    int node=nearestNode(kind,vX[v],vY[v]);
    if(node>=0){
      order(v,kind==10?T_WOOD:kind==11?T_STONE:T_FOOD,(node%w)*100+50,(node/w)*100+50);
      vOrdered[v]=false;
    }
  }
  void enemyAI(){
    if(pop(1)==0) return;
    for(int v=0;v<nv;v++)
      if(!vDead[v]&&vTribe[v]==1&&vAge[v]>=14&&vWeapon[v]<0)
        for(int wi=5;wi>=0;wi--)
          if(stock[1][5+wi]>0){ stock[1][5+wi]--; vWeapon[v]=wi; break; }
    int[] bord={6,1,5,4,0,11,11,2,2,7,8,10,2,11,6};
    for(int k=0;k<bord.length;k++){
      int type=bord[k], have=0, want=0;
      for(int i=0;i<nb;i++) if(!bDead[i]&&bTribe[i]==1&&bType[i]==type) have++;
      for(int i=0;i<bord.length;i++) if(bord[i]==type) want++;
      if(have>=want) continue;
      if(!canAfford(1,type,false)) break;
      int centre=nearestB(1,3,0,0,false);
      if(centre<0) centre=nearestB(1,-1,w*50,h*50,false);
      if(centre<0) break;
      for(int t=0;t<80;t++){
        int tx=bcx(centre)/100+rnd.nextInt(21)-10;
        int ty=bcy(centre)/100+rnd.nextInt(17)-8;
        if(placeBuilding(1,type,tx,ty)>=0) break;
      }
      break;
    }
    for(int b=0;b<nb;b++)
      if(!bDead[b]&&bTribe[b]==1&&bHp[b]<bMax[b]/4&&bProg[b]>=100){
        for(int v=0;v<nv;v++)
          if(!vDead[v]&&vTribe[v]==1&&vTask[v]==T_IDLE){
            order(v,T_REPAIR,bcx(b),bcy(b)); vTarget[v]=b; vOrdered[v]=false; break;
          }
        break;
      }
    for(int v=0;v<nv;v++)
      if(!vDead[v]&&vTribe[v]==1&&vWeapon[v]>=0&&vTask[v]==T_IDLE)
        for(int p=0;p<nv;p++)
          if(!vDead[p]&&vTribe[p]==0&&dist2(vX[p],vY[p],vX[v],vY[v])<800){
            order(v,T_ATTACK,vX[p],vY[p]); vTarget[v]=p; vOrdered[v]=false; break;
          }
  }
  void enemyWave(){
    int m=r(220,q);
    if(m==0||pop(1)==0) return;
    int n=Math.min(m,2+rnd.nextInt(4)+difficulty*2), sent=0, target=-1;
    for(int i=0;i<nb;i++)
      if(!bDead[i]&&bTribe[i]==0&&(target<0||bType[i]==3)) target=i;
    if(target<0) return;
    msg("we're under attack!");
    for(int v=0;v<nv&&sent<n;v++)
      if(!vDead[v]&&vTribe[v]==1&&vAge[v]>=14){
        if(vWeapon[v]<0) for(int wi=5;wi>=0;wi--)
          if(stock[1][5+wi]>0){ stock[1][5+wi]--; vWeapon[v]=wi; break; }
        if(vWeapon[v]<0) vWeapon[v]=0;
        order(v,T_ATTACKB,bcx(target),bcy(target));
        vTarget[v]=target; vOrdered[v]=false; sent++;
      }
  }
  void updateExplored(){
    for(int v=0;v<nv;v++) if(!vDead[v]&&vTribe[v]==0) reveal(vX[v]/100,vY[v]/100,9);
    for(int b=0;b<nb;b++) if(!bDead[b]&&bTribe[b]==0) reveal(bcx(b)/100,bcy(b)/100,10);
  }
  void reveal(int cx,int cy,int rr){
    for(int y=Math.max(0,cy-rr);y<Math.min(h,cy+rr);y++)
      for(int x=Math.max(0,cx-rr);x<Math.min(w,cx+rr);x++){
        int dx=x-cx,dy=y-cy;
        if(dx*dx+dy*dy<=rr*rr) explored[y*w+x]=true;
      }
  }
  void checkEnd(){
    if(pop(0)==0){ over=true; won=false; state=END; return; }
    int flags=r(279,q);
    if(q!=0&&(flags&2)!=0){
      boolean had=false,alive=false;
      for(int i=0;i<nb;i++) if(bTribe[i]==0&&bType[i]==3){
        had=true; if(!bDead[i]) alive=true;
      }
      if(had&&!alive){ over=true; won=false; state=END; return; }
    }
    if(q==0){
      boolean store=false,hut=false;
      for(int i=0;i<nb;i++) if(!bDead[i]&&bTribe[i]==0&&bProg[i]>=100){
        if(bType[i]==6) store=true;
        if(bType[i]==2) hut=true;
      }
      if(store&&hut){ over=true; won=true; score+=500; state=END; }
      return;
    }
    if(q==3){
      for(int v=0;v<nv;v++)
        if(!vDead[v]&&vTribe[v]==0&&vX[v]>(w-4)*100){
          over=true; won=true; score+=500; state=END; return;
        }
      return;
    }
    boolean enemyB=false;
    for(int i=0;i<nb;i++) if(!bDead[i]&&bTribe[i]==1) enemyB=true;
    if(!enemyB&&pop(1)==0&&(flags&1)!=0){
      over=true; won=true; score+=500; state=END;
    }
  }
  // ---------- RMS save/load (3 slots) ----------
  void saveGame(int slot){
    try{
      int[] buf=new int[20000]; int n=0;
      buf[n++]=q; buf[n++]=difficulty; buf[n++]=tick; buf[n++]=score;
      buf[n++]=kills; buf[n++]=born; buf[n++]=deaths; buf[n++]=built;
      for(int t=0;t<2;t++) for(int i=0;i<11;i++) buf[n++]=stock[t][i];
      buf[n++]=nv;
      for(int i=0;i<nv;i++){
        buf[n++]=vTribe[i]; buf[n++]=vX[i]; buf[n++]=vY[i]; buf[n++]=vHp[i];
        buf[n++]=vMax[i]; buf[n++]=vAge[i]; buf[n++]=vSex[i]; buf[n++]=vWeapon[i];
        buf[n++]=vHunger[i]; buf[n++]=vSleep[i]; buf[n++]=vMood[i]; buf[n++]=vSkill[i];
        buf[n++]=(vDead[i]?1:0)|(vChief[i]?2:0)|(vSick[i]?4:0);
      }
      buf[n++]=nb;
      for(int i=0;i<nb;i++){
        buf[n++]=bType[i]; buf[n++]=bTribe[i]; buf[n++]=bX[i]; buf[n++]=bY[i];
        buf[n++]=bLevel[i]; buf[n++]=bHp[i]; buf[n++]=bProg[i];
        buf[n++]=bDead[i]?1:0;
      }
      buf[n++]=na;
      for(int i=0;i<na;i++){
        buf[n++]=aSp[i]; buf[n++]=aX[i]; buf[n++]=aY[i]; buf[n++]=aHp[i];
        buf[n++]=aDead[i]?1:0;
      }
      byte[] data=new byte[n*4];
      for(int i=0;i<n;i++){
        data[i*4]=(byte)(buf[i]>>24); data[i*4+1]=(byte)(buf[i]>>16);
        data[i*4+2]=(byte)(buf[i]>>8); data[i*4+3]=(byte)buf[i];
      }
      RecordStore rs=RecordStore.openRecordStore("tribes"+slot,true);
      if(rs.getNumRecords()>0) rs.setRecord(1,data,0,data.length);
      else rs.addRecord(data,0,data.length);
      rs.closeRecordStore();
      msg("GAME SAVED.");
    }catch(Exception e){ msg("save failed"); }
  }
  boolean loadGame(int slot){
    try{
      RecordStore rs=RecordStore.openRecordStore("tribes"+slot,false);
      byte[] data=rs.getRecord(1);
      rs.closeRecordStore();
      int[] buf=new int[data.length/4];
      for(int i=0;i<buf.length;i++)
        buf[i]=((data[i*4]&255)<<24)|((data[i*4+1]&255)<<16)
              |((data[i*4+2]&255)<<8)|(data[i*4+3]&255);
      int n=0;
      int qq=buf[n++]; difficulty=buf[n++];
      startLevel(qq);
      tick=buf[n++]; score=buf[n++]; kills=buf[n++]; born=buf[n++];
      deaths=buf[n++]; built=buf[n++];
      for(int t=0;t<2;t++) for(int i=0;i<11;i++) stock[t][i]=buf[n++];
      nv=buf[n++];
      for(int i=0;i<nv;i++){
        vTribe[i]=buf[n++]; vX[i]=buf[n++]; vY[i]=buf[n++]; vHp[i]=buf[n++];
        vMax[i]=buf[n++]; vAge[i]=buf[n++]; vSex[i]=buf[n++]; vWeapon[i]=buf[n++];
        vHunger[i]=buf[n++]; vSleep[i]=buf[n++]; vMood[i]=buf[n++]; vSkill[i]=buf[n++];
        int f=buf[n++];
        vDead[i]=(f&1)!=0; vChief[i]=(f&2)!=0; vSick[i]=(f&4)!=0;
        vName[i]= vSex[i]==0? NM[i%16] : NF[i%16];
        if(vChief[i]) vName[i]="Chief "+vName[i];
        vTask[i]=T_IDLE; vTarget[i]=-1; vCargo[i]=-1; vSel[i]=false;
        vInside[i]=false; vPath[i]=null;
      }
      nb=buf[n++];
      for(int i=0;i<nb;i++){
        bType[i]=buf[n++]; bTribe[i]=buf[n++]; bX[i]=buf[n++]; bY[i]=buf[n++];
        bLevel[i]=buf[n++]; bHp[i]=buf[n++]; bProg[i]=buf[n++];
        bDead[i]=buf[n++]==1; bMax[i]=BD[bType[i]][1+bLevel[i]]; bUp[i]=false;
      }
      na=buf[n++];
      for(int i=0;i<na;i++){
        aSp[i]=buf[n++]; aX[i]=aTx[i]=buf[n++]; aY[i]=aTy[i]=buf[n++];
        aHp[i]=buf[n++]; aDead[i]=buf[n++]==1;
      }
      np=0; over=false; updateExplored(); centerCam();
      msg("GAME LOADED.");
      return true;
    }catch(Exception e){ msg("no save in slot"); return false; }
  }

  // ---------- input ----------
  void centerCam(){
    int vw=getWidth()/TW, vh=(getHeight()-42)/TH;
    camX=curX-vw/2; camY=curY-vh/2;
    if(camX<0)camX=0; if(camY<0)camY=0;
    if(camX>w-vw)camX=Math.max(0,w-vw);
    if(camY>h-vh)camY=Math.max(0,h-vh);
  }
  protected void keyPressed(int key){
    int act=getGameAction(key);
    if(state==MENU){
      String[] items=menuItems();
      if(act==UP||key==KEY_NUM2) menuSel=(menuSel+items.length-1)%items.length;
      else if(act==DOWN||key==KEY_NUM8) menuSel=(menuSel+1)%items.length;
      else if(act==FIRE||key==KEY_NUM5) menuAction();
    } else if(state==LEVELS){
      if(act==UP||key==KEY_NUM2) levelSel=(levelSel+11)%12;
      else if(act==DOWN||key==KEY_NUM8) levelSel=(levelSel+1)%12;
      else if(act==FIRE||key==KEY_NUM5){ startLevel(levelSel); state=STORY; }
      else if(key==KEY_STAR) state=MENU;
    } else if(state==HELP||state==STORY){
      if(state==STORY&&(act==FIRE||key==KEY_NUM5)) state=GAME;
      else if(state==HELP) state=MENU;
    } else if(state==OPTIONS){
      if(act==UP||key==KEY_NUM2) optSel=(optSel+4)%5;
      else if(act==DOWN||key==KEY_NUM8) optSel=(optSel+1)%5;
      else if(act==LEFT||key==KEY_NUM4||act==RIGHT||key==KEY_NUM6||act==FIRE||key==KEY_NUM5){
        if(optSel==0) difficulty=1-difficulty;
        else if(optSel==1) speed= speed>=3?1:speed+1;
        else if(optSel==2) hints=1-hints;
        else if(optSel==3) music=1-music;
        else state=MENU;
      }
      else if(key==KEY_STAR) state=MENU;
    } else if(state==PAUSE){
      if(act==UP||key==KEY_NUM2) pauseSel=(pauseSel+5)%6;
      else if(act==DOWN||key==KEY_NUM8) pauseSel=(pauseSel+1)%6;
      else if(act==FIRE||key==KEY_NUM5){
        if(pauseSel==0) state=GAME;
        else if(pauseSel==1){ saveMode=0; saveSel=0; state=SAVES; }
        else if(pauseSel==2){ saveMode=1; saveSel=0; state=SAVES; }
        else if(pauseSel==3) state=OPTIONS;
        else if(pauseSel==4) state=HELP;
        else state=MENU;
      }
    } else if(state==SAVES){
      if(act==UP||key==KEY_NUM2) saveSel=(saveSel+2)%3;
      else if(act==DOWN||key==KEY_NUM8) saveSel=(saveSel+1)%3;
      else if(act==FIRE||key==KEY_NUM5){
        if(saveMode==0){ saveGame(saveSel); state=GAME; }
        else if(loadGame(saveSel)) state=GAME;
      }
      else if(key==KEY_STAR) state=PAUSE;
    } else if(state==INFO){
      state=GAME;
    } else if(state==END){
      if(act==FIRE||key==KEY_NUM5||key==KEY_STAR) state=MENU;
    } else if(state==BUILD){
      if(act==LEFT||key==KEY_NUM4) buildSel=(buildSel+11)%12;
      else if(act==RIGHT||key==KEY_NUM6) buildSel=(buildSel+1)%12;
      else if(act==FIRE||key==KEY_NUM5){ placeType=buildSel; state=PLACE; }
      else if(key==KEY_STAR||key==KEY_POUND) state=GAME;
    } else { // GAME / PLACE
      if(act==UP||key==KEY_NUM2){ if(curY>0)curY--; }
      else if(act==DOWN||key==KEY_NUM8){ if(curY<h-1)curY++; }
      else if(act==LEFT||key==KEY_NUM4){ if(curX>0)curX--; }
      else if(act==RIGHT||key==KEY_NUM6){ if(curX<w-1)curX++; }
      else if(act==FIRE||key==KEY_NUM5){
        if(state==PLACE) doPlace(); else doOrder();
      }
      else if(key==KEY_STAR){
        if(state==PLACE) state=BUILD; else state=BUILD;
      }
      else if(key==KEY_POUND) state=PAUSE;
      else if(key==KEY_NUM0) showMap=!showMap;
      else if(key==49) callToArms();       // 1
      else if(key==51) formUp();           // 3
      else if(key==55) upgradeAtCursor();  // 7
      else if(key==57) demolishAtCursor(); // 9
      centerCam();
    }
    repaint();
  }
  String[] menuItems(){
    return new String[]{"PLAY","CAMPAIGN","CUSTOM GAME","LOAD","OPTIONS","HELP","EXIT"};
  }
  void menuAction(){
    if(menuSel==0){ startLevel(levelSel); state=STORY; }
    else if(menuSel==1||menuSel==2) state=LEVELS;
    else if(menuSel==3){ saveMode=1; saveSel=0; state=SAVES; }
    else if(menuSel==4) state=OPTIONS;
    else if(menuSel==5) state=HELP;
    else midlet.exit();
  }
  int buildingAt(int tx,int ty){
    for(int i=0;i<nb;i++)
      if(!bDead[i]&&tx>=bX[i]&&tx<bX[i]+BD[bType[i]][0]
         &&ty>=bY[i]&&ty<bY[i]+BD[bType[i]][1]) return i;
    return -1;
  }
  int villagerAt(int tx,int ty,int tribe){
    int best=-1,bd=10000;
    for(int i=0;i<nv;i++) if(!vDead[i]&&(tribe<0||vTribe[i]==tribe)){
      int d=dist2(vX[i],vY[i],tx*100+50,ty*100+50);
      if(d<bd){bd=d;best=i;}
    }
    return bd<120?best:-1;
  }
  int animalAt(int tx,int ty){
    int best=-1,bd=10000;
    for(int i=0;i<na;i++) if(!aDead[i]){
      int d=dist2(aX[i],aY[i],tx*100+50,ty*100+50);
      if(d<bd){bd=d;best=i;}
    }
    return bd<150?best:-1;
  }
  void doOrder(){
    int own=villagerAt(curX,curY,0);
    if(own>=0){
      for(int i=0;i<nv;i++) vSel[i]=false;
      vSel[own]=true; selCount=1; infoV=own;
      msg(vName[own]+" age "+vAge[own]+" hp "+vHp[own]);
      return;
    }
    if(selCount==0){
      // pick nearest idle adult
      int best=-1,bd=100000;
      for(int i=0;i<nv;i++)
        if(!vDead[i]&&vTribe[i]==0&&vAge[i]>=12){
          int d=dist2(vX[i],vY[i],curX*100,curY*100);
          if(d<bd){bd=d;best=i;}
        }
      if(best<0) return;
      vSel[best]=true; selCount=1;
    }
    int b=buildingAt(curX,curY);
    int enemy=villagerAt(curX,curY,1);
    int animal=animalAt(curX,curY);
    int tile=tiles[curY*w+curX], nt=nodeType(tile);
    int gx=curX*100+50, gy=curY*100+50, k=0;
    for(int v=0;v<nv;v++) if(vSel[v]&&!vDead[v]&&vTribe[v]==0){
      int ox=gx+(k%3-1)*60, oy=gy+(k/3)*60; k++;
      if(enemy>=0){
        if(vWeapon[v]<0) armVillager(v);
        order(v,T_ATTACK,vX[enemy],vY[enemy]); vTarget[v]=enemy;
      } else if(b>=0&&bTribe[b]==1){
        if(vWeapon[v]<0) armVillager(v);
        order(v,T_ATTACKB,bcx(b),bcy(b)); vTarget[v]=b;
      } else if(animal>=0){
        if(vWeapon[v]<0) armVillager(v);
        order(v,T_HUNT,aX[animal],aY[animal]); vTarget[v]=animal;
      } else if(b>=0){
        assignToBuilding(v,b);
      } else if(nt==10){ order(v,T_WOOD,gx,gy); }
      else if(nt==11){ order(v,T_STONE,gx,gy); }
      else if(nt>=1&&nt<=5){ order(v,T_FOOD,gx,gy); }
      else if(tile>=6&&tile<=8){ order(v,T_FISH,gx,gy); }
      else order(v,T_MOVE,ox,oy);
    }
    msg("order given");
  }
  void armVillager(int v){
    for(int wi=5;wi>=0;wi--)
      if(stock[0][5+wi]>0){ stock[0][5+wi]--; vWeapon[v]=wi; return; }
  }
  void assignToBuilding(int v,int b){
    int task=T_MOVE;
    if(bProg[b]<100) task=T_BUILD;
    else if(bType[b]==4) task=T_COOK;
    else if(bType[b]==0) task=T_CRAFT;
    else if(bType[b]==1||bType[b]==5||bType[b]==9) task=T_TRAIN;
    else if(bType[b]==7) task=T_DISCO;
    else if(bType[b]==8) task=T_HEAL;
    else if(bType[b]==11) task=T_GUARD;
    else if(bType[b]==2||bType[b]==3) task=T_SLEEP;
    else if(bType[b]==6) task=T_DEPOSIT;
    order(v,task,bcx(b),bcy(b)); vTarget[v]=b;
    msg(vName[v]+" -> "+BNAME[bType[b]]);
  }
  void doPlace(){
    int b=placeBuilding(0,placeType,curX,curY);
    if(b<0){
      msg(canAfford(0,placeType,false)?"cannot place here":"not enough resources");
      return;
    }
    msg(BNAME[placeType]+" building...");
    // send selected / idle villagers to build
    int sent=0;
    for(int v=0;v<nv&&sent<3;v++)
      if(!vDead[v]&&vTribe[v]==0&&vAge[v]>=12&&(vSel[v]||vTask[v]==T_IDLE)){
        order(v,T_BUILD,bcx(b),bcy(b)); vTarget[v]=b; sent++;
      }
    state=GAME;
  }
  void callToArms(){
    int sent=0,target=-1;
    for(int i=0;i<nb;i++)
      if(!bDead[i]&&bTribe[i]==1&&(target<0||bType[i]==3)) target=i;
    for(int v=0;v<nv;v++) vSel[v]=false;
    for(int v=0;v<nv;v++)
      if(!vDead[v]&&vTribe[v]==0&&vAge[v]>=14){
        if(vWeapon[v]<0) armVillager(v);
        vSel[v]=true; sent++;
        if(target>=0){
          order(v,T_ATTACKB,bcx(target),bcy(target)); vTarget[v]=target;
        }
      }
    selCount=sent;
    msg("CALL TO ARMS! "+sent);
  }
  void formUp(){
    int k=0;
    for(int v=0;v<nv;v++)
      if(vSel[v]&&!vDead[v]&&vTribe[v]==0){
        order(v,T_GUARD,(curX+k%4)*100+50,(curY+k/4)*100+50);
        k++;
      }
    msg("FORM UP");
  }
  void upgradeAtCursor(){
    int b=buildingAt(curX,curY);
    if(b<0||bTribe[b]!=0){ msg("no own building"); return; }
    if(upgradeB(b)){
      msg(BNAME[bType[b]]+" upgrading");
      for(int v=0;v<nv;v++)
        if(!vDead[v]&&vTribe[v]==0&&vAge[v]>=12&&vTask[v]==T_IDLE){
          order(v,T_BUILD,bcx(b),bcy(b)); vTarget[v]=b; break;
        }
    } else msg("cannot upgrade");
  }
  void demolishAtCursor(){
    int b=buildingAt(curX,curY);
    if(b<0||bTribe[b]!=0){ msg("no own building"); return; }
    bDead[b]=true; msg(BNAME[bType[b]]+" demolished");
  }
  protected void pointerPressed(int x,int y){
    if(state==MENU){ menuAction(); return; }
    if(state==STORY){ state=GAME; return; }
    if(state==HELP){ state=MENU; return; }
    if(state==LEVELS||state==OPTIONS||state==PAUSE||state==SAVES||state==END){
      keyPressed(KEY_NUM5); return;
    }
    if(state==BUILD){
      int bw=getWidth()/6;
      int idx=buildSel-2+x/bw;
      if(idx>=0&&idx<12) buildSel=idx;
      if(y>getHeight()-70){ placeType=buildSel; state=PLACE; }
      return;
    }
    dragX=dragX2=x; dragY=dragY2=y;
  }
  protected void pointerDragged(int x,int y){ dragX2=x; dragY2=y; }
  protected void pointerReleased(int x,int y){
    if(state!=GAME&&state!=PLACE) return;
    if(dragX<0) return;
    int dx=Math.abs(x-dragX), dy=Math.abs(y-dragY);
    if(dx>18||dy>18){
      // box select own villagers
      int x1=Math.min(dragX,x),x2=Math.max(dragX,x);
      int y1=Math.min(dragY,y),y2=Math.max(dragY,y);
      selCount=0;
      for(int v=0;v<nv;v++){
        vSel[v]=false;
        if(vDead[v]||vTribe[v]!=0) continue;
        int px=(vX[v]*TW/100)-camX*TW, py=20+(vY[v]*TH/100)-camY*TH;
        if(px>=x1&&px<=x2&&py>=y1&&py<=y2){ vSel[v]=true; selCount++; }
      }
      msg(selCount+" selected");
    } else {
      curX=camX+x/TW; curY=camY+(y-20)/TH;
      curX=Math.max(0,Math.min(w-1,curX));
      curY=Math.max(0,Math.min(h-1,curY));
      if(state==PLACE) doPlace(); else doOrder();
      centerCam();
    }
    dragX=-1;
  }

  // ---------- rendering ----------
  Image tileImage(int t){
    if(t<0||t>242) return null;
    if(!tileTried[t]){
      tileTried[t]=true;
      tileIm[t]=img("/t"+pad3(t)+".png");
    }
    return tileIm[t];
  }
  String pad3(int n){
    if(n<10) return "00"+n;
    if(n<100) return "0"+n;
    return ""+n;
  }
  Image bldImage(int type,int level){
    if(bldIm[type][level-1]==null)
      bldIm[type][level-1]=img("/b"+type+"_"+level+".png");
    return bldIm[type][level-1];
  }
  Image villImage(int v){
    int kind= vAge[v]<12?2 : vAge[v]>=60?3 : vSex[v];
    int dir=vDir[v]&7;
    int frame=(vTask[v]==T_IDLE)?0:(tick/3)%4;
    if(villIm[kind][dir][frame]==null){
      String[] pre={"vm","vf","vc","ve"};
      villIm[kind][dir][frame]=img("/"+pre[kind]+dir+"_"+frame+".png");
    }
    return villIm[kind][dir][frame];
  }
  Image aniImage(int a){
    int frame=(tick/3)%4;
    if(aniIm[aSp[a]][aDir[a]][frame]==null){
      int assetSp= aSp[a]==0?1 : aSp[a]==1?2 : 0;
      aniIm[aSp[a]][aDir[a]][frame]=img("/a"+assetSp+"_"+aDir[a]+"_"+frame+".png");
    }
    return aniIm[aSp[a]][aDir[a]][frame];
  }
  void parchment(Graphics g,int x,int y,int ww,int hh){
    g.setColor(0xD9B77C); g.fillRect(x,y,ww,hh);
    g.setColor(0xB8935A); g.drawRect(x,y,ww-1,hh-1);
    g.setColor(0xEAD29A); g.drawRect(x+1,y+1,ww-3,hh-3);
  }
  protected void paint(Graphics g){
    int W=getWidth(), H=getHeight();
    g.setColor(0x1B3A1B); g.fillRect(0,0,W,H);
    if(state==MENU) paintMenu(g,W,H);
    else if(state==LEVELS) paintLevels(g,W,H);
    else if(state==HELP) paintHelp(g,W,H);
    else if(state==OPTIONS) paintOptions(g,W,H);
    else if(state==STORY) paintStory(g,W,H);
    else if(state==PAUSE) { paintGame(g,W,H); paintPause(g,W,H); }
    else if(state==SAVES) { paintGame(g,W,H); paintSaves(g,W,H); }
    else if(state==END) paintEnd(g,W,H);
    else {
      paintGame(g,W,H);
      if(state==BUILD) paintBuild(g,W,H);
      if(state==PLACE) paintPlaceHint(g,W,H);
    }
  }
  Font fBig(){ return Font.getFont(Font.FACE_SYSTEM,Font.STYLE_BOLD,Font.SIZE_LARGE); }
  Font fMed(){ return Font.getFont(Font.FACE_SYSTEM,Font.STYLE_BOLD,Font.SIZE_MEDIUM); }
  Font fSmall(){ return Font.getFont(Font.FACE_SYSTEM,Font.STYLE_PLAIN,Font.SIZE_SMALL); }
  void paintMenu(Graphics g,int W,int H){
    if(titleIm!=null) g.drawImage(titleIm,W/2,4,Graphics.HCENTER|Graphics.TOP);
    parchment(g,10,138,W-20,H-148);
    g.setFont(fBig()); g.setColor(0x5A3A00);
    g.drawString("PREHISTORIC TRIBES",W/2,142,Graphics.HCENTER|Graphics.TOP);
    String[] items=menuItems();
    g.setFont(fMed());
    for(int i=0;i<items.length;i++){
      int y=168+i*20;
      if(y>H-16) break;
      if(i==menuSel){
        g.setColor(0x8D6E63); g.fillRect(W/2-80,y-2,160,20);
        g.setColor(0xFFFFFF);
      } else g.setColor(0x3A2A10);
      g.drawString(items[i],W/2,y,Graphics.HCENTER|Graphics.TOP);
    }
  }
  void paintLevels(Graphics g,int W,int H){
    parchment(g,8,8,W-16,H-16);
    g.setFont(fBig()); g.setColor(0x5A3A00);
    g.drawString("SELECT LEVEL",W/2,14,Graphics.HCENTER|Graphics.TOP);
    g.setFont(fMed());
    for(int i=0;i<12;i++){
      int y=44+i*21;
      if(y>H-20) break;
      if(i==levelSel){
        g.setColor(0x8D6E63); g.fillRect(20,y-2,W-40,19);
        g.setColor(0xFFFFFF);
      } else g.setColor(0x3A2A10);
      g.drawString((i+1)+". "+LNAME[i],W/2,y,Graphics.HCENTER|Graphics.TOP);
    }
  }
  void paintHelp(Graphics g,int W,int H){
    parchment(g,8,8,W-16,H-16);
    g.setFont(fBig()); g.setColor(0x5A3A00);
    g.drawString("HELP",W/2,14,Graphics.HCENTER|Graphics.TOP);
    g.setFont(fSmall()); g.setColor(0x2A1E08);
    String[] lines={
      "2/4/6/8 arrows: move cursor",
      "5 FIRE villager: select",
      "5 FIRE ground/tree/stone:",
      "  move / gather / hunt / attack",
      "5 FIRE building: assign work",
      "Drag: box select villagers",
      "* BUILD menu, # pause",
      "1 CALL TO ARMS, 3 FORM UP",
      "7 upgrade, 9 demolish, 0 map",
      "Tap: cursor + order",
      "Cook food, sleep in hut,",
      "disco for mood, sanctuary",
      "heals sick. Destroy enemy",
      "buildings to win.",
      "","Press any key"};
    for(int i=0;i<lines.length;i++)
      g.drawString(lines[i],18,44+i*16,Graphics.LEFT|Graphics.TOP);
  }
  void paintOptions(Graphics g,int W,int H){
    parchment(g,8,8,W-16,H-16);
    g.setFont(fBig()); g.setColor(0x5A3A00);
    g.drawString("OPTIONS",W/2,14,Graphics.HCENTER|Graphics.TOP);
    String[] items={
      "DIFFICULTY: "+(difficulty==0?"EASY":"HARD"),
      "SPEED: x"+speed,
      "HINTS: "+(hints==1?"ON":"OFF"),
      "MUSIC: "+(music==1?"ON":"OFF"),
      "BACK"};
    g.setFont(fMed());
    for(int i=0;i<items.length;i++){
      int y=60+i*30;
      if(i==optSel){
        g.setColor(0x8D6E63); g.fillRect(W/2-90,y-3,180,24);
        g.setColor(0xFFFFFF);
      } else g.setColor(0x3A2A10);
      g.drawString(items[i],W/2,y,Graphics.HCENTER|Graphics.TOP);
    }
  }
  void paintStory(Graphics g,int W,int H){
    g.setColor(0x000000); g.fillRect(0,0,W,H);
    if(storyIm!=null) g.drawImage(storyIm,W/2,10,Graphics.HCENTER|Graphics.TOP);
    parchment(g,10,H-110,W-20,100);
    g.setFont(fBig()); g.setColor(0x5A3A00);
    g.drawString(LNAME[q].toUpperCase(),W/2,H-102,Graphics.HCENTER|Graphics.TOP);
    g.setFont(fMed()); g.setColor(0x2A1E08);
    g.drawString(objective(),W/2,H-72,Graphics.HCENTER|Graphics.TOP);
    g.setFont(fSmall());
    g.drawString("pop "+pop(0)+"  enemy "+pop(1),W/2,H-48,Graphics.HCENTER|Graphics.TOP);
    g.drawString("press 5 to play",W/2,H-28,Graphics.HCENTER|Graphics.TOP);
  }
  void paintPause(Graphics g,int W,int H){
    parchment(g,W/2-90,H/2-90,180,180);
    g.setFont(fBig()); g.setColor(0x5A3A00);
    g.drawString("PAUSE",W/2,H/2-82,Graphics.HCENTER|Graphics.TOP);
    String[] items={"RESUME","SAVE","LOAD","OPTIONS","HELP","QUIT"};
    g.setFont(fMed());
    for(int i=0;i<items.length;i++){
      int y=H/2-48+i*24;
      if(i==pauseSel){
        g.setColor(0x8D6E63); g.fillRect(W/2-70,y-2,140,21);
        g.setColor(0xFFFFFF);
      } else g.setColor(0x3A2A10);
      g.drawString(items[i],W/2,y,Graphics.HCENTER|Graphics.TOP);
    }
  }
  void paintSaves(Graphics g,int W,int H){
    parchment(g,W/2-90,H/2-80,180,160);
    g.setFont(fBig()); g.setColor(0x5A3A00);
    g.drawString(saveMode==0?"SAVE":"LOAD",W/2,H/2-72,Graphics.HCENTER|Graphics.TOP);
    g.setFont(fMed());
    for(int i=0;i<3;i++){
      int y=H/2-36+i*30;
      if(i==saveSel){
        g.setColor(0x8D6E63); g.fillRect(W/2-70,y-3,140,24);
        g.setColor(0xFFFFFF);
      } else g.setColor(0x3A2A10);
      g.drawString("SLOT "+(i+1),W/2,y,Graphics.HCENTER|Graphics.TOP);
    }
  }
  void paintEnd(Graphics g,int W,int H){
    parchment(g,10,30,W-20,H-60);
    g.setFont(fBig()); g.setColor(won?0x2E7D32:0xB71C1C);
    g.drawString(won?"VICTORY!":"DEFEAT",W/2,50,Graphics.HCENTER|Graphics.TOP);
    g.setFont(fMed()); g.setColor(0x2A1E08);
    String[] lines={
      LNAME[q],"SCORE "+score,"kills "+kills,"born "+born,
      "deaths "+deaths,"built "+built,"pop "+pop(0),
      "","press 5"};
    for(int i=0;i<lines.length;i++)
      g.drawString(lines[i],W/2,90+i*24,Graphics.HCENTER|Graphics.TOP);
  }
  void paintBuild(Graphics g,int W,int H){
    int bh=96, y0=H-bh;
    parchment(g,0,y0,W,bh);
    g.setFont(fBig()); g.setColor(0xFFD54F);
    g.drawString("BUILD",W/2,y0+2,Graphics.HCENTER|Graphics.TOP);
    int bw=W/5;
    for(int k=-2;k<=2;k++){
      int type=buildSel+k;
      if(type<0||type>11) continue;
      int x=W/2+k*bw-bw/2+3;
      if(k==0){ g.setColor(0x8D6E63); g.fillRect(x,y0+24,bw-6,40); }
      Image im=bldImage(type,1);
      if(im!=null){
        int iw=im.getWidth(), ih=im.getHeight();
        g.setClip(x,y0+22,bw-6,42);
        g.drawImage(im,x+(bw-6-iw)/2,y0+64-ih,Graphics.LEFT|Graphics.TOP);
        g.setClip(0,0,W,H);
      }
    }
    g.setFont(fSmall()); g.setColor(0x2A1E08);
    int t=buildSel;
    g.drawString(BNAME[t]+"  wood "+BD[t][5]+" stone "+BD[t][6]+" bone "+BD[t][7],
      W/2,y0+68,Graphics.HCENTER|Graphics.TOP);
    // green check / red X
    g.setColor(0x2E7D32); g.fillRect(4,H-18,16,14);
    g.setColor(0xFFFFFF); g.drawString("OK",6,H-17,Graphics.LEFT|Graphics.TOP);
    g.setColor(0xB71C1C); g.fillRect(W-20,H-18,16,14);
    g.setColor(0xFFFFFF); g.drawString("X",W-15,H-17,Graphics.LEFT|Graphics.TOP);
  }
  void paintPlaceHint(Graphics g,int W,int H){
    parchment(g,0,H-22,W,22);
    g.setFont(fSmall()); g.setColor(0x2A1E08);
    g.drawString("PLACE "+BNAME[placeType]+" - 5 confirm, * back",
      W/2,H-18,Graphics.HCENTER|Graphics.TOP);
    int px=(curX-camX)*TW, py=20+(curY-camY)*TH;
    g.setColor(canAfford(0,placeType,false)?0x00FF00:0xFF0000);
    g.drawRect(px,py,BD[placeType][0]*TW-1,BD[placeType][1]*TH-1);
  }
  void paintGame(Graphics g,int W,int H){
    int top=20, bot=H-22;
    int vw=W/TW+1, vh=(bot-top)/TH+1;
    // tiles
    for(int y=0;y<vh;y++) for(int x=0;x<vw;x++){
      int mx=camX+x, my=camY+y;
      if(mx<0||my<0||mx>=w||my>=h) continue;
      int px=x*TW, py=top+y*TH;
      if(!explored[my*w+mx]){
        g.setColor(0x000000); g.fillRect(px,py,TW,TH);
        continue;
      }
      int t=tiles[my*w+mx];
      Image im=tileImage(t);
      if(im!=null){
        // tile image bottom-aligned to tile cell
        g.drawImage(im,px,py+TH-im.getHeight(),Graphics.LEFT|Graphics.TOP);
      } else {
        g.setColor(tileColor(t)); g.fillRect(px,py,TW,TH);
      }
    }
    // buildings sorted by y (simple insertion by row scan)
    for(int row=0;row<h;row++)
      for(int i=0;i<nb;i++){
        if(bDead[i]||bY[i]+BD[bType[i]][1]!=row) continue;
        int px=(bX[i]-camX)*TW, py=top+(bY[i]-camY)*TH;
        if(px<-120||py<-100||px>W||py>H) continue;
        if(!explored[Math.max(0,Math.min(h-1,bY[i]))*w+Math.max(0,Math.min(w-1,bX[i]))]
           &&bTribe[i]==1) continue;
        Image im=bldImage(bType[i],bLevel[i]);
        int bw2=BD[bType[i]][0]*TW, bh2=BD[bType[i]][1]*TH;
        if(im!=null){
          int[] ox={0,0,3,0,0,0,1,5,5,0,1,10};
          int[] oy={19,21,24,24,11,21,5,29,20,19,19,48};
          g.drawImage(im,px-ox[bType[i]],py-oy[bType[i]],
            Graphics.LEFT|Graphics.TOP);
        }
        else {
          g.setColor(bTribe[i]==0?0x8D6E63:0x6A1B1B);
          g.fillRect(px,py,bw2,bh2);
        }
        if(bProg[i]<100){
          g.setColor(0x000000); g.fillRect(px,py-6,bw2,4);
          g.setColor(0xFFD54F); g.fillRect(px,py-6,bw2*bProg[i]/100,4);
        } else if(bHp[i]<bMax[i]){
          g.setColor(0x000000); g.fillRect(px,py-6,bw2,4);
          g.setColor(0x00C853); g.fillRect(px,py-6,bw2*Math.max(0,bHp[i])/bMax[i],4);
        }
        if(bTribe[i]==1){
          g.setColor(0xFF0000); g.drawRect(px,py,bw2-1,bh2-1);
        }
      }
    // animals
    for(int i=0;i<na;i++){
      if(aDead[i]) continue;
      int px=aX[i]*TW/100-camX*TW, py=top+aY[i]*TH/100-camY*TH;
      if(px<-40||py<0||px>W||py>H) continue;
      Image im=aniImage(i);
      if(im!=null) g.drawImage(im,px-im.getWidth()/2,py-im.getHeight(),
        Graphics.LEFT|Graphics.TOP);
      else { g.setColor(0x795548); g.fillArc(px-6,py-8,12,8,0,360); }
    }
    // villagers
    for(int i=0;i<nv;i++){
      if(vDead[i]||vInside[i]) continue;
      int px=vX[i]*TW/100-camX*TW, py=top+vY[i]*TH/100-camY*TH;
      if(px<-30||py<0||px>W||py>H) continue;
      if(vSel[i]){
        g.setColor(0x00FF00); g.drawArc(px-9,py-5,18,8,0,360);
      }
      Image im=villImage(i);
      if(im!=null) g.drawImage(im,px-im.getWidth()/2,py-im.getHeight(),
        Graphics.LEFT|Graphics.TOP);
      else {
        g.setColor(vTribe[i]==0?0xFFCC99:0xFF8A65);
        g.fillArc(px-4,py-14,8,8,0,360);
        g.fillRect(px-3,py-6,6,6);
      }
      // hp bar
      g.setColor(0x000000); g.fillRect(px-7,py-26,14,3);
      g.setColor(vTribe[i]==0?0x00C853:0xFF1744);
      g.fillRect(px-7,py-26,14*Math.max(0,vHp[i])/Math.max(1,vMax[i]),3);
      if(vSick[i]){
        g.setColor(0x76FF03); g.drawString("+",px+6,py-30,Graphics.LEFT|Graphics.TOP);
      }
      if(vChief[i]){
        g.setColor(0xFFD54F); g.drawString("*",px-3,py-38,Graphics.LEFT|Graphics.TOP);
      }
    }
    // projectiles (spinning disc / spear)
    for(int i=0;i<np;i++){
      if(pDead[i]) continue;
      int cx=pX[i]+(pTx[i]-pX[i])*pT[i]/Math.max(1,pDur[i]);
      int cy=pY[i]+(pTy[i]-pY[i])*pT[i]/Math.max(1,pDur[i]);
      int px=cx*TW/100-camX*TW, py=top+cy*TH/100-camY*TH-14;
      g.setColor(0xFFFFFF); g.fillArc(px-3,py-3,6,6,0,360);
      g.setColor(0x5D4037); g.drawLine(px-5,py+4,px+5,py-4);
    }
    // cursor blue corners
    int cpx=(curX-camX)*TW, cpy=top+(curY-camY)*TH;
    g.setColor(0x2962FF);
    g.drawLine(cpx,cpy,cpx+6,cpy); g.drawLine(cpx,cpy,cpx,cpy+6);
    g.drawLine(cpx+TW-1,cpy,cpx+TW-7,cpy); g.drawLine(cpx+TW-1,cpy,cpx+TW-1,cpy+6);
    g.drawLine(cpx,cpy+TH-1,cpx+6,cpy+TH-1); g.drawLine(cpx,cpy+TH-1,cpx,cpy+TH-7);
    g.drawLine(cpx+TW-1,cpy+TH-1,cpx+TW-7,cpy+TH-1);
    g.drawLine(cpx+TW-1,cpy+TH-1,cpx+TW-1,cpy+TH-7);
    // drag box
    if(dragX>=0&&(Math.abs(dragX2-dragX)>18||Math.abs(dragY2-dragY)>18)){
      g.setColor(0x00FF00);
      g.drawRect(Math.min(dragX,dragX2),Math.min(dragY,dragY2),
        Math.abs(dragX2-dragX),Math.abs(dragY2-dragY));
    }
    if(showMap) paintMinimap(g,W,H);
    // HUD top parchment
    parchment(g,0,0,W,20);
    g.setFont(fSmall()); g.setColor(0x2A1E08);
    String hud="Pop "+pop(0)+"/"+housing(0)+" Food "+(stock[0][0]+stock[0][1])
      +" Wood "+stock[0][2]+" Stone "+stock[0][3]+" Bone "+stock[0][4];
    g.drawString(hud,4,4,Graphics.LEFT|Graphics.TOP);
    // bottom bar: message / selected info
    parchment(g,0,H-22,W,22);
    String line=msg;
    if(infoV>=0&&infoV<nv&&vSel[infoV]&&!vDead[infoV])
      line=vName[infoV]+" "+vAge[infoV]+" hp"+vHp[infoV]
        +" food"+(vHunger[infoV]/100)+" sleep"+(vSleep[infoV]/100)
        +" mood"+vMood[infoV]+(vWeapon[infoV]>=0?" "+WNAME[vWeapon[infoV]]:"");
    else if(selCount>1) line=selCount+" villagers selected";
    g.drawString(line,4,H-18,Graphics.LEFT|Graphics.TOP);
    if(hints==1&&tick-msgTick>80&&state==GAME){
      g.setColor(0x5A3A00);
      g.drawString("*BUILD #pause",W-4,H-18,Graphics.RIGHT|Graphics.TOP);
    }
  }
  void paintMinimap(Graphics g,int W,int H){
    int mw=Math.min(W-20,w*2), mh=Math.min(H-80,h*2);
    int x0=(W-mw)/2, y0=30;
    parchment(g,x0-4,y0-4,mw+8,mh+8);
    for(int y=0;y<h;y++) for(int x=0;x<w;x++){
      if(!explored[y*w+x]) continue;
      int t=tiles[y*w+x];
      g.setColor(tileColor(t));
      g.fillRect(x0+x*mw/w,y0+y*mh/h,Math.max(1,mw/w),Math.max(1,mh/h));
    }
    for(int i=0;i<nb;i++) if(!bDead[i]){
      g.setColor(bTribe[i]==0?0x00FF00:0xFF0000);
      g.fillRect(x0+bX[i]*mw/w,y0+bY[i]*mh/h,3,3);
    }
    g.setColor(0xFFFFFF);
    g.drawRect(x0+camX*mw/w,y0+camY*mh/h,
      Math.max(4,(W/TW)*mw/w),Math.max(4,(H/TH)*mh/h));
  }
  int tileColor(int t){
    if(t>=6&&t<=8) return 0x2255AA;
    if(t>=180&&t<=231) return 0x2E7D32;
    if((t>=63&&t<=75)||(t>=115&&t<=127)) return 0x8D8D8D;
    if(t>=175&&t<=179) return 0xC0CA33;
    if(t==0||t==43) return 0xC89B5A;
    return 0x66BB44;
  }
}
