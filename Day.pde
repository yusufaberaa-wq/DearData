// One Day = one observation from the data set.
// It stores the data (date, steps) and encodes it visually:
//   size   = number of steps
//   colour = day of the week
//   ring   = hit the 10,000-step goal
// It also animates itself towards its place in the current view.

class Day {
  String date;
  float steps;
  int year, month, dayOfMonth;
  int dayNum;      // days since 1 Jan 1970, so days can be counted and compared
  int weekday;     // 0 = Monday ... 6 = Sunday
  float x, y;      // where it is now
  float tx, ty;    // where it is moving to

  Day(String date, float steps) {
    this.date = date;
    this.steps = steps;
    String[] p = split(trim(date), '-');      // "2026-10-05" -> 2026, 10, 5
    year = int(p[0]);
    month = int(p[1]);
    dayOfMonth = int(p[2]);
    dayNum = daysSince1970(year, month, dayOfMonth);
    weekday = (dayNum + 3) % 7;               // 1 Jan 1970 was a Thursday
  }

  void setTarget(float newX, float newY) {
    tx = newX;
    ty = newY;
  }

  void update() {
    x = lerp(x, tx, 0.08);
    y = lerp(y, ty, 0.08);
  }

  // size of the dot: sqrt so the dot's AREA matches the step count
  float diameter() {
    if (maxSteps <= 0) return 4;
    return map(sqrt(steps), 0, sqrt(maxSteps), 4, maxD);
  }

  color colour() {
    return color(HUES[weekday], 70, 95, 90);
  }

  boolean metGoal() {
    return steps >= goal;
  }

  boolean isHovered() {
    return dist(mouseX, mouseY, x, y) < max(diameter() / 2, 6);
  }

  String label() {
    return DAY_NAMES[weekday].substring(0, 3) + " " + dayOfMonth + " " + MONTHS[month - 1] + " " + year;
  }

  void display(float grow) {
    if (grow <= 0) return;
    float d = diameter() * grow;
    if (metGoal()) {
      noFill();
      stroke(0, 0, 100, 60);
      strokeWeight(1.5);
      ellipse(x, y, d + 8, d + 8);
    }
    noStroke();
    fill(colour());
    ellipse(x, y, d, d);
  }
}

// converts a calendar date to a day count (1 Jan 1970 = 0)
int daysSince1970(int y, int m, int d) {
  if (m <= 2) y -= 1;
  int era = y / 400;
  int yoe = y - era * 400;
  int doy = (153 * (m + (m > 2 ? -3 : 9)) + 2) / 5 + d - 1;
  int doe = yoe * 365 + yoe / 4 - yoe / 100 + doy;
  return era * 146097 + doe - 719468;
}
