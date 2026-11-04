// Dear Data - Creative Coding
// Each observation is a dot on a sunflower spiral: the first observation sits
// at the centre and later ones spiral outwards, so time reads from inside out.
// Dot size = value, dot colour = category (or value, if there is no category).
// Hover a dot to see that observation.
//
// Data lives in data/data.csv with columns: date,value,category (category optional)

Table table;
String[] dates;
float[] values;
String[] cats;
int n;
boolean hasCategory;

void setup() {
  size(900, 900);
  colorMode(HSB, 360, 100, 100, 100);
  textFont(createFont("SansSerif", 14));

  table = loadTable("data.csv", "header");
  n = table.getRowCount();
  hasCategory = hasColumn("category");

  dates = new String[n];
  values = new float[n];
  cats = new String[n];
  for (int i = 0; i < n; i++) {
    TableRow row = table.getRow(i);
    dates[i] = row.getString("date");
    values[i] = abs(row.getFloat("value"));
    cats[i] = hasCategory ? row.getString("category") : "";
  }
}

void draw() {
  background(0, 0, 6);

  if (n == 0) {
    fill(0, 0, 100);
    textAlign(CENTER, CENTER);
    text("No data yet - add rows to data/data.csv", width / 2, height / 2);
    return;
  }

  float maxV = maxOf(values);
  float spacing = 360 / sqrt(n);
  int hovered = -1;

  noStroke();
  for (int i = 0; i < n; i++) {
    float angle = i * 2.39996;          // golden angle in radians
    float r = spacing * sqrt(i);
    float x = width / 2 + r * cos(angle);
    float y = height / 2 + r * sin(angle);
    float d = dotSize(values[i], maxV);

    fill(colourFor(i, maxV));
    ellipse(x, y, d, d);

    if (dist(mouseX, mouseY, x, y) < max(d / 2, 6)) hovered = i;
  }

  drawHeader(maxV);
  if (hovered >= 0) drawTooltip(hovered);
}

// ---------- methods that return a value ----------

// mean of all observations
float average(float[] vals) {
  float sum = 0;
  for (float v : vals) sum += v;
  return sum / vals.length;
}

// largest observation
float maxOf(float[] vals) {
  float m = vals[0];
  for (float v : vals) if (v > m) m = v;
  return m;
}

// diameter of a dot, scaled to the largest value
float dotSize(float v, float maxV) {
  if (maxV == 0) return 4;
  return map(sqrt(v), 0, sqrt(maxV), 4, 40);   // sqrt so area tracks value
}

// colour by category if we have one, otherwise by value (blue = low, red = high)
color colourFor(int i, float maxV) {
  if (hasCategory && cats[i] != null && cats[i].length() > 0) {
    float hue = abs(cats[i].hashCode()) % 360;
    return color(hue, 65, 95, 85);
  }
  float hue = map(values[i], 0, maxV, 220, 0);
  return color(hue, 70, 95, 85);
}

// true if the CSV has a column with this name
boolean hasColumn(String name) {
  for (String t : table.getColumnTitles()) {
    if (t != null && t.trim().equalsIgnoreCase(name)) return true;
  }
  return false;
}

// ---------- drawing helpers ----------

void drawHeader(float maxV) {
  fill(0, 0, 100);
  textAlign(LEFT, TOP);
  textSize(20);
  text("Dear Data", 24, 20);
  textSize(14);
  text(n + " observations   |   average " + nf(average(values), 0, 1)
       + "   |   max " + nf(maxV, 0, 1), 24, 48);
  text("first observation at the centre, spiralling outwards", 24, 68);
}

void drawTooltip(int i) {
  String label = dates[i] + "\n" + nf(values[i], 0, 1)
               + (hasCategory ? "\n" + cats[i] : "");
  textSize(14);
  float w = 170;
  float h = hasCategory ? 64 : 46;
  float tx = min(mouseX + 14, width - w - 6);
  float ty = min(mouseY + 14, height - h - 6);
  fill(0, 0, 100, 92);
  rect(tx, ty, w, h, 6);
  fill(0, 0, 10);
  textAlign(LEFT, TOP);
  text(label, tx + 10, ty + 8);
}
