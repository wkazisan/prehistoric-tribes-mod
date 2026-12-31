package javax.microedition.lcdui;
public abstract class Canvas extends Displayable {
 public static final int UP=1, DOWN=6, LEFT=2, RIGHT=5, FIRE=8;
 public static final int KEY_NUM0=48, KEY_NUM2=50, KEY_NUM4=52, KEY_NUM5=53;
 public static final int KEY_NUM6=54, KEY_NUM8=56, KEY_STAR=42, KEY_POUND=35;
 protected abstract void paint(Graphics g);
 protected void keyPressed(int keyCode) {}
 protected void pointerPressed(int x,int y) {}
 public int getGameAction(int keyCode) { return 0; }
 public void repaint() {}
 public void serviceRepaints() {}
 public void setFullScreenMode(boolean m) {}
}
