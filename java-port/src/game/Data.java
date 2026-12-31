package game;
import java.io.*; import java.nio.file.*; import java.util.*;
import java.awt.image.BufferedImage; import javax.imageio.ImageIO;
/** Original v0.0.20 data: /a records, /ma maps, text, pi packs, extracted real sprites. */
public class Data {
 public byte[][] rec; public String[] sText,tText;
 public BufferedImage[] pi0,pi8,pi9;
 public Map<String,BufferedImage> img=new HashMap<>();
 public static final String[] BNAME={"armoury","gym","hut","chief_hut","kitchen","range","store","disco","sanctuary","pia","nursery","tower"};
 public static final String[] BLABEL={"Armoury","Gym","Hut","Chief's Hut","Kitchen","Range","Store","Disco","Sanctuary","PIA Centre","Nursery","Tower"};
 // w,h, hp1..3, cost wood/stone/bones, upgrade, workerCap  (buildings-data.md, verified rec138)
 public static final int[][] B={
  {3,2,40,55,70,10,5,0,20,10,0,3},{5,4,70,100,90,15,15,0,40,30,0,7},
  {2,2,25,40,90,5,10,0,15,5,0,3},{4,4,120,70,90,50,50,0,30,20,0,5},
  {4,3,60,80,90,10,20,0,30,20,0,5},{6,4,70,100,90,15,15,0,40,30,0,7},
  {3,3,50,70,90,18,18,0,25,20,0,5},{5,4,90,110,90,10,25,0,35,25,0,6},
  {3,3,50,60,90,10,0,10,0,20,10,3},{4,4,60,80,90,10,15,0,30,15,0,5},
  {4,4,40,50,90,10,5,0,20,10,0,3},{1,1,50,70,90,10,10,0,10,10,0,2}};
 public static final String[] WNAME={"club","stone","spear","stone axe","bone mace","tomahawk"};
 public static final int[] WBONUS={1,1,2,3,5,3};
 public static final boolean[] WRANGED={false,true,true,false,false,true};
 public static final int[][] WCOST={{5,0,0},{0,5,0},{5,2,0},{4,4,0},{5,0,3},{4,0,4}};
 public static final String[] LNAME={"outside","outside","revenge","escape","wastelands","a new home","a new home","the end","desert pass","forest belt","slaughter","plot of land"};
 public static final int[][] LSIZE={{40,32},{64,48},{64,80},{64,64},{64,96},{64,96},{96,96},{96,64},{80,80},{96,48},{48,96},{64,64}};
 static final int[] MAOFF={0,2545,6965,10649,15487,22633,27261,31708,35466,39214};
 public byte[] rawSA;
 public static byte[] res(String p){
  try(InputStream in=Data.class.getResourceAsStream(p)){ if(in!=null) return in.readAllBytes(); }catch(Exception ignored){}
  for(String base:new String[]{".","data",".."}){ try{Path f=Paths.get(base,p); if(Files.exists(f)) return Files.readAllBytes(f);}catch(Exception ignored){} }
  return null;
 }
 public BufferedImage image(String key){ // assets/... bundled, cached
  if(img.containsKey(key)) return img.get(key);
  BufferedImage im=null; byte[] d=res("/assets/"+key);
  if(d==null) d=res("/"+key);
  if(d!=null) try{im=ImageIO.read(new ByteArrayInputStream(d));}catch(Exception ignored){}
  img.put(key,im); return im;
 }
 BufferedImage[] pngPack(String name){
  byte[] d=res("/data/"+name); List<BufferedImage> out=new ArrayList<>();
  if(d==null) return new BufferedImage[0];
  int o=0; while(o+2<=d.length){int l=((d[o]&255)<<8)|(d[o+1]&255); o+=2; if(l==0||o+l>d.length) break;
   try{out.add(ImageIO.read(new ByteArrayInputStream(d,o,l)));}catch(Exception e){out.add(null);} o+=l;}
  return out.toArray(new BufferedImage[0]);
 }
 public void load(){
  byte[] a=res("/data/a"); rec=new byte[312][]; int o=0;
  for(int i=0;i<312;i++){int l=(a[o]&255)|((a[o+1]&255)<<8); o+=2; rec[i]=Arrays.copyOfRange(a,o,o+l); o+=l;}
  sText=new String(res("/data/0/s")).split("\\|",-1);
  tText=new String(res("/data/0/t")).split("\\|",-1);
  pi0=pngPack("pi0"); pi8=pngPack("pi8"); pi9=pngPack("pi9"); rawSA=res("/data/sa");
  System.out.println("data: rec312 s="+sText.length+" t="+tText.length+" pi0="+pi0.length+" pi8="+pi8.length+" pi9="+pi9.length);
 }
 public int r(int recNo,int i){ return rec[recNo][i]; } // signed byte as original
 public int[] decodeMap(int q){
  int piece=r(248,q), w=LSIZE[q][0], h=LSIZE[q][1];
  byte[] ma=res("/data/ma"); int o=MAOFF[piece];
  int[] runLen={4,4,2,2,2,2}, runTile={3,0,43,6,3,0};
  int[] tiles=new int[w*h]; int idx=0;
  while(idx<tiles.length){int b=ma[o++]&255;
   if(b<250) tiles[idx++]=b;
   else {int k=b-250; for(int i=0;i<runLen[k]&&idx<tiles.length;i++) tiles[idx++]=runTile[k];}}
  return tiles;
 }
 public static boolean blockedTile(int t){
  return (t>=6&&t<=8)||(t>=29&&t<=75)||(t>=115&&t<=127)||(t>=135&&t<=176)||(t>=183&&t<=215)||t==243;
 }
 public static int nodeType(int t){ // 175-179 resource, 180-231 wood, stone class
  if(t>=175&&t<=179) return t-174;
  if(t>=180&&t<=231) return 10; // wood
  if((t>=63&&t<=75)||(t>=115&&t<=127)) return 11; // stone
  return 0;
 }
}
