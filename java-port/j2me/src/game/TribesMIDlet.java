package game;
import java.io.InputStream;
import javax.microedition.lcdui.Canvas;
import javax.microedition.lcdui.Display;
import javax.microedition.lcdui.Font;
import javax.microedition.lcdui.Graphics;
import javax.microedition.lcdui.Image;
import javax.microedition.midlet.MIDlet;

/** J2ME Loader build: menu + level q0 (outside), simplified from java-port logic.
    Original map data (/ma + /a) and original sprites embedded. Private use only. */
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
  private static final int MENU = 0, HELP = 1, GAME = 2;
  private static final int MW = 40, MH = 32, TILE = 12, NV = 9;
  private final TribesMIDlet midlet;
  private int state = MENU, menuSel = 0;
  private volatile boolean running = false;
  private Image title, male, female, chief;
  private int[] tiles;
  private int camX = 8, camY = 6, curX = 20, curY = 16, sel = 0;
  private int[] vx = new int[NV], vy = new int[NV], tx = new int[NV], ty = new int[NV];
  private int wood = 0, stone = 0, food = 0, tick = 0;
  private String msg = "Select villager: 5, order: 5 again";

  GameCanvas(TribesMIDlet m) {
    midlet = m;
    setFullScreenMode(true);
    try { title = Image.createImage("/title.png"); } catch (Exception e) {}
    try { male = Image.createImage("/male.png"); } catch (Exception e) {}
    try { female = Image.createImage("/female.png"); } catch (Exception e) {}
    try { chief = Image.createImage("/chief.png"); } catch (Exception e) {}
    tiles = decodeMap();
    for (int i = 0; i < NV; i++) {
      vx[i] = tx[i] = 17 + (i % 3) * 2;
      vy[i] = ty[i] = 14 + (i / 3) * 2;
    }
    curX = vx[0]; curY = vy[0];
  }

  void start() { if (!running) { running = true; new Thread(this).start(); } }
  void stop() { running = false; }

  public void run() {
    while (running) {
      if (state == GAME) update();
      repaint();
      try { Thread.sleep(120); } catch (InterruptedException e) {}
    }
  }

  private byte[] res(String p) {
    try {
      InputStream in = getClass().getResourceAsStream(p);
      if (in == null) return null;
      byte[] buf = new byte[65536]; int n = 0, r;
      while ((r = in.read(buf, n, buf.length - n)) > 0) n += r;
      in.close();
      byte[] out = new byte[n]; System.arraycopy(buf, 0, out, 0, n);
      return out;
    } catch (Exception e) { return null; }
  }

  /** q0 map from original /ma, piece index from /a record 248 (same as desktop Data). */
  private int[] decodeMap() {
    int[] t = new int[MW * MH];
    try {
      byte[] a = res("/a"), ma = res("/ma");
      int o = 0, piece = 0;
      for (int i = 0; i < 312; i++) {
        int l = (a[o] & 255) | ((a[o + 1] & 255) << 8); o += 2;
        if (i == 248) piece = a[o]; // q0 piece
        o += l;
      }
      int[] off = {0,2545,6965,10649,15487,22633,27261,31708,35466,39214};
      int[] runLen = {4,4,2,2,2,2}, runTile = {3,0,43,6,3,0};
      int p = off[piece], idx = 0;
      while (idx < t.length) {
        int b = ma[p++] & 255;
        if (b < 250) t[idx++] = b;
        else { int k = b - 250; for (int i = 0; i < runLen[k] && idx < t.length; i++) t[idx++] = runTile[k]; }
      }
    } catch (Exception e) {
      for (int i = 0; i < t.length; i++) t[i] = 3;
    }
    return t;
  }

  private boolean blocked(int x, int y) {
    if (x < 0 || y < 0 || x >= MW || y >= MH) return true;
    int t = tiles[y * MW + x];
    return (t >= 6 && t <= 8); // water
  }
  private int nodeType(int x, int y) {
    int t = tiles[y * MW + x];
    if (t >= 180 && t <= 231) return 1; // wood
    if ((t >= 63 && t <= 75) || (t >= 115 && t <= 127)) return 2; // stone
    if (t >= 175 && t <= 179) return 3; // food
    return 0;
  }

  private void update() {
    tick++;
    for (int i = 0; i < NV; i++) {
      if (vx[i] != tx[i] || vy[i] != ty[i]) {
        int nx = vx[i] + (tx[i] > vx[i] ? 1 : tx[i] < vx[i] ? -1 : 0);
        int ny = vy[i] + (ty[i] > vy[i] ? 1 : ty[i] < vy[i] ? -1 : 0);
        if (!blocked(nx, vy[i])) vx[i] = nx;
        if (!blocked(vx[i], ny)) vy[i] = ny;
        if (blocked(nx, vy[i]) && blocked(vx[i], ny)) { tx[i] = vx[i]; ty[i] = vy[i]; }
      } else if (tick % 8 == 0) {
        int nt = nodeType(vx[i], vy[i]);
        if (nt == 1) { wood++; msg = "Wood ".concat(Integer.toString(wood)); }
        else if (nt == 2) { stone++; msg = "Stone ".concat(Integer.toString(stone)); }
        else if (nt == 3) { food++; msg = "Food ".concat(Integer.toString(food)); }
      }
    }
    int vw = getWidth() / TILE, vh = (getHeight() - 34) / TILE;
    camX = curX - vw / 2; camY = curY - vh / 2;
    if (camX < 0) camX = 0; if (camY < 0) camY = 0;
    if (camX > MW - vw) camX = MW - vw; if (camY > MH - vh) camY = MH - vh;
    if (camX < 0) camX = 0; if (camY < 0) camY = 0;
  }

  protected void keyPressed(int key) {
    int act = getGameAction(key);
    if (state == MENU) {
      if (act == UP || key == KEY_NUM2) menuSel = (menuSel + 2) % 3;
      else if (act == DOWN || key == KEY_NUM8) menuSel = (menuSel + 1) % 3;
      else if (act == FIRE || key == KEY_NUM5) {
        if (menuSel == 0) state = GAME;
        else if (menuSel == 1) state = HELP;
        else midlet.exit();
      }
    } else if (state == HELP) {
      state = MENU;
    } else {
      if (act == UP || key == KEY_NUM2) { if (curY > 0) curY--; }
      else if (act == DOWN || key == KEY_NUM8) { if (curY < MH - 1) curY++; }
      else if (act == LEFT || key == KEY_NUM4) { if (curX > 0) curX--; }
      else if (act == RIGHT || key == KEY_NUM6) { if (curX < MW - 1) curX++; }
      else if (act == FIRE || key == KEY_NUM5) order();
      else if (key == KEY_STAR) state = MENU;
    }
    repaint();
  }

  private void order() {
    for (int i = 0; i < NV; i++) {
      if (vx[i] == curX && vy[i] == curY) { sel = i; msg = "Villager ".concat(Integer.toString(i + 1)).concat(" selected"); return; }
    }
    tx[sel] = curX; ty[sel] = curY;
    msg = "Villager ".concat(Integer.toString(sel + 1)).concat(" moving");
  }

  protected void pointerPressed(int x, int y) {
    if (state == MENU) { state = GAME; return; }
    if (state == HELP) { state = MENU; return; }
    curX = camX + x / TILE; curY = camY + (y - 18) / TILE;
    if (curX < 0) curX = 0; if (curY < 0) curY = 0;
    if (curX >= MW) curX = MW - 1; if (curY >= MH) curY = MH - 1;
    order();
  }

  private int tileColor(int t) {
    if (t >= 6 && t <= 8) return 0x2255AA;        // water
    if (t >= 180 && t <= 231) return 0x2E7D32;    // trees
    if ((t >= 63 && t <= 75) || (t >= 115 && t <= 127)) return 0x8D8D8D; // stone
    if (t >= 175 && t <= 179) return 0xC0CA33;    // food bush
    if (t == 0 || t == 43) return 0xC89B5A;       // dirt
    return 0x66BB44;                              // grass
  }

  protected void paint(Graphics g) {
    int w = getWidth(), h = getHeight();
    g.setColor(0x1B3A1B); g.fillRect(0, 0, w, h);
    Font big = Font.getFont(Font.FACE_SYSTEM, Font.STYLE_BOLD, Font.SIZE_LARGE);
    Font med = Font.getFont(Font.FACE_SYSTEM, Font.STYLE_BOLD, Font.SIZE_MEDIUM);
    Font small = Font.getFont(Font.FACE_SYSTEM, Font.STYLE_PLAIN, Font.SIZE_SMALL);
    if (state == MENU) {
      if (title != null) g.drawImage(title, w / 2, 6, Graphics.HCENTER | Graphics.TOP);
      g.setFont(big); g.setColor(0xFFD54F);
      g.drawString("PREHISTORIC TRIBES", w / 2, 142, Graphics.HCENTER | Graphics.TOP);
      String[] items = {"PLAY  (level: outside)", "HELP", "EXIT"};
      g.setFont(med);
      for (int i = 0; i < 3; i++) {
        int y = 176 + i * 30;
        if (i == menuSel) { g.setColor(0x8D6E63); g.fillRect(w / 2 - 90, y - 3, 180, 24); }
        g.setColor(0xFFFFFF);
        g.drawString(items[i], w / 2, y, Graphics.HCENTER | Graphics.TOP);
      }
      g.setFont(small); g.setColor(0xCCCCCC);
      g.drawString("2/8 move, 5 select - J2ME build", w / 2, h - 18, Graphics.HCENTER | Graphics.TOP);
    } else if (state == HELP) {
      g.setFont(med); g.setColor(0xFFD54F);
      g.drawString("HELP", w / 2, 16, Graphics.HCENTER | Graphics.TOP);
      g.setFont(small); g.setColor(0xFFFFFF);
      String[] lines = {"2/4/6/8 or arrows: move cursor",
        "5 / FIRE on villager: select",
        "5 / FIRE on ground: order move",
        "Order onto tree/stone/bush to gather",
        "Tap screen: cursor + order",
        "* : back to menu", "", "Press any key"};
      for (int i = 0; i < lines.length; i++)
        g.drawString(lines[i], 14, 52 + i * 22, Graphics.LEFT | Graphics.TOP);
    } else {
      int vh = (h - 34) / TILE;
      for (int y = 0; y < vh; y++) for (int x = 0; x < w / TILE + 1; x++) {
        int mx = camX + x, my = camY + y;
        if (mx >= MW || my >= MH) continue;
        g.setColor(tileColor(tiles[my * MW + mx]));
        g.fillRect(x * TILE, 18 + y * TILE, TILE, TILE);
      }
      if (chief != null) {
        int cx = (18 - camX) * TILE, cy = 18 + (11 - camY) * TILE;
        g.drawImage(chief, cx, cy, Graphics.LEFT | Graphics.TOP);
      }
      for (int i = 0; i < NV; i++) {
        int px = (vx[i] - camX) * TILE, py = 18 + (vy[i] - camY) * TILE;
        Image im = (i % 2 == 0) ? male : female;
        if (im != null) g.drawImage(im, px, py, Graphics.LEFT | Graphics.TOP);
        else { g.setColor(0xFFCC99); g.fillArc(px + 2, py + 2, 8, 8, 0, 360); }
        if (i == sel) { g.setColor(0x00FF00); g.drawRect(px, py, TILE - 1, TILE - 1); }
      }
      g.setColor(0x0000FF);
      g.drawRect((curX - camX) * TILE, 18 + (curY - camY) * TILE, TILE - 1, TILE - 1);
      g.setColor(0xD7B98A); g.fillRect(0, 0, w, 18); g.fillRect(0, h - 16, w, 16);
      g.setFont(small); g.setColor(0x000000);
      g.drawString("Pop 9  Wood ".concat(Integer.toString(wood)).concat("  Stone ").concat(Integer.toString(stone)).concat("  Food ").concat(Integer.toString(food)), 4, 3, Graphics.LEFT | Graphics.TOP);
      g.drawString(msg, 4, h - 14, Graphics.LEFT | Graphics.TOP);
    }
  }
}
