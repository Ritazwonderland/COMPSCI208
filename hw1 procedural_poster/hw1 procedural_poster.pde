void setup() {
  size(1200, 800);
  smooth();
  
  background(#FE8D01);
  
  drawColorBlobs();
  filter(BLUR, 50);
  
  drawObjectOutlines();
  filter(BLUR, 5);

  addPosterText();
  
}

void drawColorBlobs() {
  color[] palette = {
    #33b7c6,
    #0192b5,
    #f5d712,
    #dae416
  };
  
  noStroke();
  for (int i = 0; i < 300; i++) {
    float x = random(width);
    float y = random(height);
    float blobSize = random(125, 175);
    color blobColor = palette[int(random(palette.length))];
    fill(blobColor, 120);
    ellipse(x, y, blobSize, blobSize);
  }
}

void drawObjectOutlines() {
  int numObjects = (int) random(40, 50);
  stroke(#FFF176);
  strokeWeight(3);
  noFill();
  
  for (int i = 0; i < numObjects; i++) {
    float x = random(width);
    float y = random(height);
    float objSize = random(60,100);
    float rot = random(TWO_PI);
    
    pushMatrix();
    translate(x, y);
    rotate(rot);
    
    int type = int(random(5));
    switch(type) {
      case 0: drawMartiniGlass(objSize); break;
      case 1: drawShaker(objSize); break;
      case 2: drawIceCube(objSize); break;
      case 3: drawCitrusSlice(objSize); break;
      case 4: drawMintLeaf(objSize); break;
    }
    
    popMatrix();
  }
}


void drawMartiniGlass(float s) {
  float h = s * 1.2;
  triangle(-s/2, 0, s/2, 0, 0, -h*0.4);
  line(0, -h*0.4, 0, -h);
  line(-s/4, -h, s/4, -h);
}


void drawShaker(float s) {
  float h = s * 1.6;
  float cupWidth = s * 0.6;
  float topRadius = s * 0.5;
  
  rectMode(CENTER);
  rect(0, h * 0.2, cupWidth, h * 0.5);
  
  arc(0, -h * 0.05, topRadius * 1.45, topRadius * 1.55, PI, TWO_PI, CHORD);
  
  arc(0, -h * 0.3, topRadius * 0.8, topRadius * 0.4, PI, TWO_PI);
}


void drawIceCube(float s) {
  s = s*0.5;
  beginShape();
  vertex(-s/2, -s/2);
  vertex(s/2, -s/2);
  vertex(s/2, s/2);
  vertex(-s/2, s/2);
  endShape(CLOSE);
  
  beginShape();
  vertex(-s/2, -s/2);
  vertex(0, -s);
  vertex(s, -s);
  vertex(s/2, -s/2);
  endShape();
  
  beginShape();
  vertex(s/2, -s/2);
  vertex(s, -s);
  vertex(s, 0);
  vertex(s/2, s/2);
  endShape();
  s = s*2;
}


void drawCitrusSlice(float s) {
  ellipse(0, 0, s, s);
  ellipse(0, 0, s*0.8, s*0.8);
  for (int i = 0; i < 8; i++) {
    float a = TWO_PI * i / 8;
    line(0, 0, cos(a) * s * 0.4, sin(a) * s * 0.4);
  }
}

void drawMintLeaf(float s) {
  
  float r = s * 0.6;
  
  arc(-r/2, 0, r, r, -PI/2, PI/2);
  
  arc(0, r/2, r, r, PI, TWO_PI);
  
  arc(r/2, 0, r, r, PI/2, PI);
}

void addPosterText() {
  PFont livelyFont = createFont("Rockwell", 300, true);
  textFont(livelyFont, 300);
  
  float barWidth = textWidth("BAR");
  
  float leftThirdX = width / 3;
  float textX = leftThirdX - barWidth / 2;
  float centerY = height / 2;
  
  float barX = textX - 10;
  
  drawStrokedText("the", textX, centerY - 180, 100);
  drawStrokedText("BAR", barX, centerY, 350);
  drawStrokedText("Open on Thur-Sun", textX, centerY + 200, 50);
  drawStrokedText("6pm-5am", textX, centerY + 260, 50);
}

void drawStrokedText(String txt, float x, float y, float size) {
  PFont livelyFont = createFont("Rockwell", size, true);
  textFont(livelyFont, size);
  textAlign(LEFT, CENTER);
  
  pushStyle();
  
  fill(#f5d712);
  noStroke();
  
  text(txt, x - 2, y - 2);
  text(txt, x - 2, y);
  text(txt, x - 2, y + 2);
  text(txt, x, y - 2);
  text(txt, x, y + 2);
  text(txt, x + 2, y - 2);
  text(txt, x + 2, y);
  text(txt, x + 2, y + 2);
  
  fill(#FE8D01);
  text(txt, x, y);
  
  popStyle();
}

void draw() {}
