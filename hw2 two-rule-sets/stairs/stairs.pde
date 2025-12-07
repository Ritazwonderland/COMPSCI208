int gridCount = 10;
float[] initialOffsets;
float speed = 50;
int direction = 1;
float mouseYStart = 0;
boolean mouseDragging = false;
float time = 0;

void setup() {
  size(800, 800);
  pixelDensity(1);
  smooth();
  initializeOffsets();
}

void initializeOffsets() {
  initialOffsets = new float[gridCount];
  for (int i = 0; i < gridCount; i++) {
    initialOffsets[i] = random(100);
  }
}

void draw() {
  background(255);
  time += 0.016;
  
  float totalHeight = 0;
  
  for (int row = 0; row < gridCount; row++) {
    float cellHeight = height / gridCount;
    float yBase = row * cellHeight;
    
    float rowRatio = (float)row / (gridCount - 1);
    float m = map(rowRatio, 0, 1, 100, 10);
    
    float a = speed * time * direction + initialOffsets[row];
    
    drawLineWithFormula(yBase, cellHeight, m, a, totalHeight);
    
    totalHeight += cellHeight;
  }
  
  fill(0);
  text("Grid: " + gridCount + "  Drag vertically to change", 20, 30);
  text("Speed: " + speed + "  Press +/- to adjust", 20, 50);
}

void drawLineWithFormula(float yBase, float cellHeight, float m, float a, float totalHeightAbove) {
  stroke(0);
  strokeWeight(2);
  noFill();
  
  beginShape();
  
  for (float x = -50; x < width + 50; x += 1) {
    float currentA = a + x;
    
    float y;
    if (((int)(currentA / m) % 2) == 0) {
      y = yBase + (m - (currentA % m));
    } else {
      y = yBase + (currentA % m);
    }
    
    y += totalHeightAbove;
    
    vertex(x, y);
  }
  
  endShape();
}

void mousePressed() {
  mouseYStart = mouseY;
  mouseDragging = true;
}

void mouseDragged() {
  if (mouseDragging) {
    float dragDistance = mouseY - mouseYStart;
    if (abs(dragDistance) > 20) {
      int change = (dragDistance > 0) ? -1 : 1;
      int newCount = constrain(gridCount + change, 3, 30);
      if (newCount != gridCount) {
        gridCount = newCount;
        initializeOffsets();
        mouseYStart = mouseY;
      }
    }
  }
}

void mouseReleased() {
  mouseDragging = false;
}

void keyPressed() {
  if (key == ' ') direction *= -1;
  if (key == 'r') { gridCount = 10; initializeOffsets(); time = 0; }
  if (key == '+') speed = min(speed + 0.5, 8);
  if (key == '-') speed = max(speed - 0.5, 0.5);
}
