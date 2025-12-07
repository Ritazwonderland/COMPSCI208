int tileCount = 10;
boolean isPaused = false;

void setup() {
  size(1200, 800);
  frameRate(0.7);
}

void draw() {
  
  if (isPaused) return;
  
  background(0);

  for (int gridY=0; gridY<tileCount; gridY++) {
    for (int gridX=0; gridX<tileCount; gridX++) {
      float posL = width/tileCount*gridX;
      float posU = height/tileCount*gridY;
      float posR = width/tileCount*(gridX+1);
      float posD = height/tileCount*(gridY+1);
      float posA = random(posU, (posU+posD)/2-10);
      float posB = random((posU+posD)/2+10, posD);
      float posC = (posA+posB)/2;
      
      color[] palette = {
        color(26,26,26),
        color(133,126,126),
        color(197,197,197),
        color(71,0,18),
        color(122,0,43),
        color(#06402b)
      };
      
      stroke(palette[(int)random(0,6)]);
      strokeWeight(2);
      
      beginShape();
      curveVertex(posL, (posU+posD)/2);
      curveVertex(posL, (posU+posD)/2);
      curveVertex((posL+posR)/2, posA);
      curveVertex(posR, (posU+posD)/2);
      curveVertex(posR, (posU+posD)/2);
      endShape();
      
      beginShape();
      curveVertex(posL, (posU+posD)/2);
      curveVertex(posL, (posU+posD)/2);
      curveVertex((posL+posR)/2, posB);
      curveVertex(posR, (posU+posD)/2);
      curveVertex(posR, (posU+posD)/2);
      endShape();
      
      fill(palette[(int)random(0,6)]);
      stroke(palette[(int)random(0,6)]);
      strokeWeight(10);
      circle((posL+posR)/2, posC, (posB-posA)/2);
      fill(palette[(int)random(0,6)]);      
    }
  }
}
  
void mousePressed() {
    isPaused = !isPaused;
}
