// Dear Data 100 - my daily steps
// Data: data/data.csv, one row per day (date,value), oldest first.
// Every row becomes a Day object (see the Day tab), which stores the
// observation and knows how to draw itself.
//
// Keys:  SPACE = switch between spiral and calendar view
//        R     = replay the days growing in, in date order

Table table;
ArrayList<Day> days = new ArrayList<Day>();

String[] DAY_NAMES = {"Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"};
String[] MONTHS = {"Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"};
float[] HUES = {205, 175, 0, 265, 130, 45, 300};   // one colour per weekday, Mon..Sun

float goal = 10000;    // daily step goal: a ring is drawn round days that hit it
float maxSteps;        // biggest day, used to scale dot sizes
float maxD;            // largest dot diameter in the current view
boolean calendar = false;
int startFrame = 0;
int firstMonday, weeks;

void setup() {
  size(800, 800);
  colorMode(HSB, 360, 100, 100, 100);
  textFont(createFont("SansSerif", 14));

  table = loadTable("data.csv", "header");
  for (TableRow row : table.rows()) {
    days.add(new Day(row.getString("date"), row.getFloat("value")));
  }

  maxSteps = maxSteps();
  if (days.size() > 0) {
    Day first = days.get(0);
    firstMonday = first.dayNum - first.weekday;
    weeks = (days.get(days.size() - 1).dayNum - firstMonday) / 7 + 1;
  }
  layout();
  resetPositions();
}

void draw() {
  background(230, 25, 8);

  if (days.size() == 0) {
    fill(0, 0, 100);
    textAlign(CENTER, CENTER);
    text("No data yet - add rows to data/data.csv", width / 2, height / 2);
    return;
  }

  Day hovered = null;
  for (int i = 0; i < days.size(); i++) {
    Day d = days.get(i);
    float g = growth(i);
    d.update();
    d.display(g);
    if (g > 0.99 && d.isHovered()) hovered = d;
  }

  drawHeader();
  drawLegend();
  if (calendar) drawWeekdayLabels();
  if (hovered != null) drawTooltip(hovered);
}

void keyPressed() {
  if (key == ' ') {
    calendar = !calendar;
    layout();
  }
  if (key == 'r' || key == 'R') {
    startFrame = frameCount;
    resetPositions();
  }
}

// ---------- layout: works out where each Day should move to ----------

void layout() {
  int n = days.size();
  if (calendar) {
    // one column per weekday, one row per week
    float cell = min((width - 120) / 7.0, (height - 240) / (float) max(weeks, 1));
    maxD = cell * 0.85;
    float left = (width - cell * 7) / 2 + cell / 2;
    float top = 175 + cell / 2;
    for (Day d : days) {
      int week = (d.dayNum - firstMonday) / 7;
      d.setTarget(left + d.weekday * cell, top + week * cell);
    }
  } else {
    // sunflower spiral: first day in the centre, later days further out
    float spacing = 285 / sqrt(max(n, 1));
    maxD = constrain(spacing * 1.4, 8, 44);
    for (int i = 0; i < n; i++) {
      float angle = i * 2.39996;     // golden angle in radians
      float r = spacing * sqrt(i);
      days.get(i).setTarget(width / 2 + r * cos(angle), height / 2 + 35 + r * sin(angle));
    }
  }
}

void resetPositions() {
  for (Day d : days) {
    d.x = width / 2;
    d.y = height / 2 + 35;
  }
}

// ---------- methods that return a value ----------

// how far grown day i is (0 = not yet, 1 = fully grown), so days appear in order
float growth(int i) {
  return constrain((frameCount - startFrame - i * 2) / 20.0, 0, 1);
}

float maxSteps() {
  float m = 0;
  for (Day d : days) m = max(m, d.steps);
  return m;
}

float averageSteps() {
  float sum = 0;
  for (Day d : days) sum += d.steps;
  return sum / days.size();
}

float goalRate() {
  int hit = 0;
  for (Day d : days) if (d.metGoal()) hit++;
  return hit / (float) days.size();
}

// ---------- text and labels ----------

void drawHeader() {
  fill(0, 0, 100);
  textAlign(LEFT, TOP);
  textSize(24);
  text(days.size() + " Days of Steps", 30, 24);
  textSize(13);
  fill(0, 0, 80);
  text(days.get(0).label() + "  to  " + days.get(days.size() - 1).label()
    + "     average " + nfc(int(averageSteps())) + " steps"
    + "     10k goal hit on " + int(goalRate() * 100) + "% of days", 30, 60);
  fill(0, 0, 55);
  text(calendar ? "Calendar view: each row is a week.   SPACE = spiral   R = replay"
                : "Spiral view: first day in the centre.   SPACE = calendar   R = replay", 30, 82);
}

void drawLegend() {
  float y = height - 28;
  float x = 30;
  textSize(12);
  textAlign(LEFT, CENTER);
  for (int i = 0; i < 7; i++) {
    noStroke();
    fill(HUES[i], 70, 95, 90);
    ellipse(x + 6, y, 12, 12);
    fill(0, 0, 85);
    text(DAY_NAMES[i].substring(0, 3), x + 16, y);
    x += 62;
  }
  noFill();
  stroke(0, 0, 100, 60);
  strokeWeight(1.5);
  ellipse(x + 12, y, 16, 16);
  noStroke();
  fill(0, 0, 85);
  text("= hit 10k goal     size = steps", x + 26, y);
}

void drawWeekdayLabels() {
  float cell = min((width - 120) / 7.0, (height - 240) / (float) max(weeks, 1));
  float left = (width - cell * 7) / 2 + cell / 2;
  fill(0, 0, 70);
  textSize(12);
  textAlign(CENTER, BOTTOM);
  for (int i = 0; i < 7; i++) {
    text(DAY_NAMES[i].substring(0, 3), left + i * cell, 170);
  }
}

void drawTooltip(Day d) {
  String s = d.label() + "\n" + nfc(int(d.steps)) + " steps"
           + "\n" + (d.steps >= averageSteps() ? "+" : "") + nfc(int(d.steps - averageSteps())) + " vs average";
  textSize(13);
  float w = 190, h = 66;
  float tx = min(mouseX + 14, width - w - 6);
  float ty = min(mouseY + 14, height - h - 6);
  noStroke();
  fill(0, 0, 100, 94);
  rect(tx, ty, w, h, 6);
  fill(0, 0, 10);
  textAlign(LEFT, TOP);
  text(s, tx + 10, ty + 8);
}
