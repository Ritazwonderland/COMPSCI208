Table[] yearlyData;
int[] years;
int currentYearIndex = 0;
int currentYear;
int targetYearIndex = 0;
int transitionFrames = 36;
int transitionCounter = 0;
boolean isTransitioning = false;

color[] genreColors; // 自动生成
String[] genreNames;

PVector[] hoverPoints; // hover 检测
boolean showHoverInfo = false;
String hoverGenre = "";
String hoverTrack = "";
float hoverPopularity = 0;

void setup() {
  size(900, 900);
  smooth(8);
  textFont(createFont("Arial", 14));
  loadDataFromCSV("U.S. Share of Total Volume by Format and Genre_2021_2024.csv");
  hoverPoints = new PVector[genreNames.length];
  frameRate(60);
}

void draw() {
  background(25);
  translate(width/2, height/2);

  if (isTransitioning) {
    drawTransition();
    transitionCounter++;
    if (transitionCounter >= transitionFrames) {
      isTransitioning = false;
      currentYearIndex = targetYearIndex;
      currentYear = years[currentYearIndex];
    }
  } else {
    drawCurrentYear();
  }

  drawYearStrip();
  drawHoverInfo();
}

/* ------------------ Draw current + neighbor years ------------------ */
void drawCurrentYear() {
  for (int offset = -2; offset <= 2; offset++) {
    int yi = currentYearIndex + offset;
    if (yi >= 0 && yi < years.length) {
      int y = years[yi];
      if (yi == currentYearIndex) continue;
      float a = map(abs(offset), 0, 2, 160, 40);
      drawYearData(y, a);
    }
  }
  drawYearData(currentYear, 255);
}

void drawTransition() {
  float p = transitionCounter / float(transitionFrames);
  int fromYear = years[currentYearIndex];
  int toYear = years[targetYearIndex];
  drawYearData(fromYear, 255 * (1 - p));
  drawYearData(toYear, 255 * p);
}

/* ------------------ Core: draw one year's radial shape ------------------ */
void drawYearData(int year, float alpha) {
  int idx = indexOfYear(year);
  if (idx < 0) return;

  Table t = yearlyData[idx];
  int totalGenres = genreNames.length;
  int ptsPerGenre = 28;
  int N = totalGenres * ptsPerGenre;
  float radiusBase = 140;

  float[] peaks = new float[totalGenres];
  for (int i = 0; i < totalGenres; i++) {
    TableRow r = t.getRow(i);
    peaks[i] = map(r.getFloat("value"), 0, 100, 0, 500);
  }

  PVector[] outer = new PVector[N];
  for (int i=0; i<N; i++) {
    float tt = i / float(N);
    float ang = tt * TWO_PI;
    int g = floor(tt * totalGenres) % totalGenres;
    int gNext = (g + 1) % totalGenres;
    float inGenre = (tt * totalGenres) - g;

    float prevPeak = peaks[(g - 1 + totalGenres) % totalGenres];
    float curPeak = peaks[g];
    float nextPeak = peaks[gNext];

    float h;
    if (inGenre < 0.5) {
      float k = inGenre * 2;
      h = lerp((prevPeak + curPeak)/4.0, curPeak, smoothStep(k));
    } else {
      float k = (inGenre - 0.5) * 2;
      h = lerp(curPeak, (curPeak + nextPeak)/4.0, smoothStep(k));
    }

    float R = radiusBase + h;
    outer[i] = new PVector(R*cos(ang), R*sin(ang));
  }

  for (int g=0; g<totalGenres; g++) {
    float peakAng = (g+0.5)*TWO_PI/totalGenres;
    float R = radiusBase + peaks[g];
    hoverPoints[g] = new PVector(R*cos(peakAng), R*sin(peakAng));
  }

  float inset = 0.0;
  for (int g=0; g<totalGenres; g++) {
    int s = g*ptsPerGenre;
    int e = (g+1)*ptsPerGenre-1;

    noStroke();
    fill(genreColors[g], alpha);
    beginShape();
    for (int i=s; i<=e; i++) vertex(outer[i%N].x, outer[i%N].y);
    for (int i=e; i>=s; i--) {
      float ang = (i / float(N)) * TWO_PI;
      vertex((radiusBase - inset)*cos(ang), (radiusBase - inset)*sin(ang));
    }
    endShape(CLOSE);
  }

  int gradSteps = max(6, ptsPerGenre/6);
  for (int g=0; g<totalGenres; g++) {
    int seam = (g+1)%totalGenres;
    int e = (g+1)*ptsPerGenre - 1;
    for (int k=0; k<=gradSteps; k++) {
      float tt = k / float(gradSteps);
      int idxA = (e - (gradSteps - k) + N)%N;
      int idxB = (e + 1 + k)%N;

      PVector A1 = outer[idxA];
      PVector B1 = outer[idxB];

      float angA = (idxA / float(N))*TWO_PI;
      float angB = (idxB / float(N))*TWO_PI;
      PVector A2 = new PVector(radiusBase*cos(angA), radiusBase*sin(angA));
      PVector B2 = new PVector(radiusBase*cos(angB), radiusBase*sin(angB));

      int c = lerpColor(genreColors[g], genreColors[seam], tt);
      noStroke();
      fill(red(c), green(c), blue(c), alpha);

      beginShape();
      vertex(A1.x, A1.y);
      vertex(B1.x, B1.y);
      vertex(B2.x, B2.y);
      vertex(A2.x, A2.y);
      endShape(CLOSE);
    }
  }

  stroke(255, alpha);
  strokeWeight(2.5);
  noFill();
  beginShape();
  for (int i=0; i<N; i++) vertex(outer[i].x, outer[i].y);
  vertex(outer[0].x, outer[0].y);
  endShape();

  stroke(255, alpha*0.45);
  strokeWeight(1.6);
  noFill();
  ellipse(0, 0, radiusBase*2, radiusBase*2);

  textAlign(CENTER, CENTER);
  fill(255, alpha);
  textSize(12);
  for (int i=0; i<totalGenres; i++) {
    float ang = (i+0.5)*TWO_PI/totalGenres;
    float r = radiusBase-40;
    pushMatrix();
    translate(r*cos(ang), r*sin(ang));
    rotate(ang + HALF_PI);
    text(genreNames[i], 0, 0);
    popMatrix();
  }

  fill(255, alpha);
  textSize(28);
  text(str(year), 0, 0);
}

/* ------------------ Utilities ------------------ */
float smoothStep(float t) { return t*t*(3-2*t); }
int indexOfYear(int y) { for (int i=0;i<years.length;i++) if(years[i]==y) return i; return -1; }

/* ------------------ Interaction ------------------ */
void mouseMoved() {
  showHoverInfo = false;
  hoverGenre = "";
  hoverTrack = "";
  hoverPopularity = 0;

  for (int i=0; i<hoverPoints.length; i++) {
    PVector p = hoverPoints[i];
    if (p==null) continue;
    float d = dist(mouseX-width/2, mouseY-height/2, p.x, p.y);
    if (d < 30) {
      showHoverInfo = true;
      hoverGenre = genreNames[i];
      Table t = yearlyData[currentYearIndex];
      hoverPopularity = t.getFloat(i,"value");
      hoverTrack = "N/A";
      break;
    }
  }
}

void mousePressed() {
  if (showHoverInfo) println("Clicked: " + hoverGenre + " (" + years[currentYearIndex] + ") - " + hoverTrack);
}

void keyPressed() {
  if (isTransitioning) return;
  if (keyCode==RIGHT || key=='d' || key=='D') {
    if (currentYearIndex < years.length-1) { targetYearIndex = currentYearIndex+1; startTransition(); }
  } else if (keyCode==LEFT || key=='a' || key=='A') {
    if (currentYearIndex > 0) { targetYearIndex = currentYearIndex-1; startTransition(); }
  }
}
void startTransition() { isTransitioning = true; transitionCounter=0; }

void drawYearStrip() {
  pushMatrix();
  translate(-width/2+80, height/2-60);
  fill(255,180);
  textSize(14);
  textAlign(LEFT, CENTER);
  text("Use ← →  (or A/D) to switch years. Click a peak to log the track.",0,-22);

  for (int i=0;i<years.length;i++) {
    float x = map(i,0,years.length-1,-200,200);
    float a = (i==currentYearIndex)?255:120;
    fill(255,a);
    textSize(16);
    textAlign(CENTER);
    text(str(years[i]), x, 28);
  }
  popMatrix();
}

void drawHoverInfo() {
  if (!showHoverInfo) return;
  float X = mouseX-width/2;
  float Y = mouseY-height/2-85;
  float w = 300; float h = 110;

  pushMatrix();
  rectMode(CENTER);
  fill(255,245);
  stroke(80); strokeWeight(1);
  rect(X,Y,w,h,10);

  fill(20);
  textAlign(CENTER);
  textSize(15);
  text("Genre: " + hoverGenre, X, Y-30);
  textSize(14);
  text("Popularity: " + nf(hoverPopularity,0,1) + "%", X, Y-6);
  textSize(13);
  text("Hot Track: " + hoverTrack, X, Y+22);
  popMatrix();
}

/* ------------------ CSV loader ------------------ */
void loadDataFromCSV(String path) {
  Table csv = loadTable(path,"header");
  ArrayList<Integer> yearList = new ArrayList<Integer>();
  ArrayList<String> genreList = new ArrayList<String>();

  for (TableRow row : csv.rows()) {
    int y = row.getInt("year");
    String g = row.getString("genre");
    if (!yearList.contains(y)) yearList.add(y);
    if (!genreList.contains(g)) genreList.add(g);
  }

  years = new int[yearList.size()];
  for (int i=0;i<yearList.size();i++) years[i]=yearList.get(i);
  java.util.Arrays.sort(years);

  genreNames = new String[genreList.size()];
  for (int i=0;i<genreList.size();i++) genreNames[i]=genreList.get(i);
  java.util.Arrays.sort(genreNames);

  genreColors = new color[genreNames.length];
  for (int i=0;i<genreNames.length;i++) genreColors[i] = color(random(80,255), random(80,255), random(80,255));

  yearlyData = new Table[years.length];
  for (int yi=0; yi<years.length; yi++) {
    Table t = new Table();
    t.addColumn("genre"); t.addColumn("value"); t.addColumn("track");
    for (int gi=0; gi<genreNames.length; gi++) {
      TableRow r = t.addRow();
      r.setString("genre", genreNames[gi]);
      r.setFloat("value", 0);
      r.setString("track", "N/A");
    }
    yearlyData[yi] = t;
  }

  for (TableRow row : csv.rows()) {
    int y = row.getInt("year");
    String g = row.getString("genre");
    String valStr = row.getString("total_volume").replace("%","");
    float val = float(valStr);

    int yi = indexOfYear(y);
    int gi = -1;
    for (int i=0;i<genreNames.length;i++) if (genreNames[i].equals(g)) { gi=i; break; }
    if (yi>=0 && gi>=0) yearlyData[yi].getRow(gi).setFloat("value", val);
  }

  currentYearIndex = 0;
  currentYear = years[currentYearIndex];
  targetYearIndex = currentYearIndex;
}
