
Table data;

ArrayList<DrawingSession> sessions =
  new ArrayList<DrawingSession>();

int maxStrokes = 1;
float maxDuration = 1;

void setup() {
  size(800, 650);

  // Load your CSV file
 data = loadTable("mydata.csv", "header");

  if (data == null) {
    println("CSV file not found!");
    exit();
    return;
  }

  // Read each drawing session
  for (TableRow row : data.rows()) {

    String strokeText = row.getString("Strokes");
    String durationText = row.getString("How long");
    String medium = row.getString("Medium");

    // Skip empty rows
    if (strokeText == null ||
        durationText == null ||
        medium == null ||
        strokeText.trim().equals("") ||
        durationText.trim().equals("") ||
        medium.trim().equals("")) {
      continue;
    }

    int strokes = int(strokeText.trim());

    // Convert duration into minutes
    float duration = parseDuration(durationText);

    if (duration <= 0 || strokes <= 0) {
      continue;
    }

    // Assign colour
    color col = getMediumColour(medium);

    sessions.add(
      new DrawingSession(strokes, duration, col)
    );

    maxStrokes = max(maxStrokes, strokes);
    maxDuration = max(maxDuration, duration);
  }

  println("Sessions loaded: " + sessions.size());
}

void draw() {
  background(255);

  for (int i = 0; i < sessions.size(); i++) {

    DrawingSession s = sessions.get(i);

    // More strokes = faster jitter
    int interval = int(map(
      s.strokeCount, 0, maxStrokes, 12, 1
    ));

    interval = max(1, interval);

    // Update random movement
    if (frameCount - s.lastUpdate >= interval) {

      s.offsetX = random(-12, 12);
      s.offsetY = random(-12, 12);

      s.lastUpdate = frameCount;
    }

    // Longer sessions = longer lines
    float lineLength = map(
      s.duration, 0, maxDuration, 30, 350
    );

    // Position each session
    float x = 100;
    float y = 35 + i * 10.5;

    // Draw jittering line
    stroke(s.mediumColour);
    strokeWeight(2);

    line(
      x + s.offsetX,
      y + s.offsetY,
      x + lineLength + s.offsetX,
      y + s.offsetY
    );
  }

  // Display information
  fill(0);
  noStroke();
  textSize(14);
  text("DRAWING SESSIONS: " + sessions.size(), 20, 20);
}

// Convert duration text into minutes
float parseDuration(String value) {

  value = value.toLowerCase().trim();

  java.util.regex.Matcher m =
    java.util.regex.Pattern.compile(
      "(\\d+)\\s*(hours?|hrs?|h|minutes?|mins?|m)"
    ).matcher(value);

  float totalMinutes = 0;

  while (m.find()) {

    float number = float(m.group(1));
    String unit = m.group(2);

    if (unit.startsWith("h")) {
      totalMinutes += number * 60;
    } else {
      totalMinutes += number;
    }
  }

  return totalMinutes;
}

// Medium determines colour
color getMediumColour(String medium) {

  if (medium.equalsIgnoreCase("Digital")) {
    return color(0, 100, 255);
  }

  if (medium.toLowerCase().startsWith("trad")) {
    return color(255, 120, 30);
  }

  return color(120);
}

// Store session data
class DrawingSession {

  int strokeCount;
  float duration;
  color mediumColour;

  float offsetX = 0;
  float offsetY = 0;

  int lastUpdate = 0;

  DrawingSession(int strokes, float time, color col) {

    strokeCount = strokes;
    duration = time;
    mediumColour = col;
  }
}
