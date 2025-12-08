float time1 = 0;
float time2 = 0;
float time3 = 0;
float speed1 = 0.003;
float speed2 = 0.002;
float speed3 = 0.001;

void setup() {
  size(800, 600);
  smooth();
  noStroke();
}

void draw() {
  background(0);
  
  translate(width/2, height/2);
  

  drawCircleWithFill(250, time1, color(255, 80));
  drawCircleWithFill(170, time2, color(255, 120));
  drawCircleWithFill(90, time3, color(255, 255));
  

  time1 += speed1;
  time2 += speed2;
  time3 += speed3;
}

void drawCircleWithFill(float baseRadius, float time, color fillColor) {
  int detail = 40;
  

  ArrayList<PVector> points = new ArrayList<PVector>();
  for (int i = 0; i < detail; i++) {
    float angle = map(i, 0, detail, 0, TWO_PI);
    
    float noiseVal = noise(
      cos(angle) * 0.8 + time,
      sin(angle) * 0.8 + time
    );
    
    float radius = baseRadius + map(noiseVal, 0, 1, -200, 200);
    float x = cos(angle) * radius;
    float y = sin(angle) * radius;
    points.add(new PVector(x, y));
  }
  

  fill(fillColor);
  beginShape();
  for (int i = 0; i < points.size(); i++) {
    PVector p = points.get(i);
    if (i == 0) {
      vertex(p.x, p.y);
    } else {
      curveVertex(p.x, p.y);
    }
  }

  PVector first = points.get(0);
  PVector second = points.get(1);
  curveVertex(first.x, first.y);
  curveVertex(second.x, second.y);
  endShape(CLOSE);
  

  noFill();
  stroke(255, 50);
  strokeWeight(1);
  beginShape();
  for (int i = 0; i < points.size(); i++) {
    PVector p = points.get(i);
    if (i == 0) {
      vertex(p.x, p.y);
    } else {
      curveVertex(p.x, p.y);
    }
  }
  curveVertex(first.x, first.y);
  curveVertex(second.x, second.y);
  endShape(CLOSE);
  noStroke();
}
