PImage img;
int blockWidth = 4;
int blockHeight = 5;
float shadowFactor = 0.55;
boolean[][] textureApplied;
int strokeCount = 0;
boolean eraseMode = false;
boolean isDrawing = false;

boolean[][] blockHasTexture;

void setup() {
  pixelDensity(1);
  size(979, 657);
  img = loadImage("../data/string.png");
  img.resize(width, height);
  noStroke();
  
  textureApplied = new boolean[width][height];
  int blocksX = (width + blockWidth - 1) / blockWidth;
  int blocksY = (height + blockHeight - 1) / blockHeight;
  blockHasTexture = new boolean[blocksX][blocksY];
  
  drawBaseImage();
  println("Initial strokes: " + strokeCount);
}

void draw() {
}

void drawBaseImage() {
  image(img, 0, 0);
}

void updateBlockTextureStatus(int startX, int startY, int endX, int endY) {
  int startBlockX = max(0, startX / blockWidth);
  int startBlockY = max(0, startY / blockHeight);
  int endBlockX = min(blockHasTexture.length - 1, endX / blockWidth);
  int endBlockY = min(blockHasTexture[0].length - 1, endY / blockHeight);
  
  for (int by = startBlockY; by <= endBlockY; by++) {
    int blockStartY = by * blockHeight;
    int blockEndY = min(height, blockStartY + blockHeight);
    
    for (int bx = startBlockX; bx <= endBlockX; bx++) {
      int blockStartX = bx * blockWidth;
      int blockEndX = min(width, blockStartX + blockWidth);
      
      boolean hasTexture = false;
      for (int y = blockStartY; y < blockEndY && !hasTexture; y++) {
        for (int x = blockStartX; x < blockEndX && !hasTexture; x++) {
          if (textureApplied[x][y]) {
            hasTexture = true;
          }
        }
      }
      blockHasTexture[bx][by] = hasTexture;
    }
  }
}

void redrawCanvas() {
  drawBaseImage();
  
  int blocksX = blockHasTexture.length;
  int blocksY = blockHasTexture[0].length;
  
  for (int by = 0; by < blocksY; by++) {
    int y = by * blockHeight;
    for (int bx = 0; bx < blocksX; bx++) {
      if (blockHasTexture[bx][by]) {
        int x = bx * blockWidth;
        boolean isOddColumn = (bx % 2 == 0);
        
        if (isOddColumn) {
          drawOddColumnBlock(x, y);
        } else {
          drawEvenColumnBlock(x, y);
        }
      }
    }
  }
  
  filter(BLUR, 1);
  displayStrokeCount();
}

void displayStrokeCount() {
  fill(255, 200);
  rect(10, 10, 150, 40);
  fill(0);
  textSize(16);
  text("Strokes: " + strokeCount, 20, 30);
  if (eraseMode) {
    text("Erase Mode", 20, 50);
  }
}

void mousePressed() {
  isDrawing = true;
}

void mouseDragged() {
  if (isDrawing) {
    int brushSize = 20;
    int startX = max(0, mouseX - brushSize);
    int startY = max(0, mouseY - brushSize);
    int endX = min(width, mouseX + brushSize);
    int endY = min(height, mouseY + brushSize);
    
    boolean changed = false;
    for (int y = startY; y < endY; y++) {
      for (int x = startX; x < endX; x++) {
        if (dist(mouseX, mouseY, x, y) <= brushSize) {
          boolean oldValue = textureApplied[x][y];
          if (eraseMode) {
            textureApplied[x][y] = false;
          } else {
            textureApplied[x][y] = true;
          }
          if (oldValue != textureApplied[x][y]) {
            changed = true;
          }
        }
      }
    }
    
    if (changed) {
      updateBlockTextureStatus(startX, startY, endX, endY);
      redrawCanvas();
    }
  }
}

void mouseReleased() {
  if (isDrawing) {
    isDrawing = false;
    strokeCount++;
    println("Stroke " + strokeCount + " completed");
    redrawCanvas();
  }
}

void drawOddColumnBlock(int x, int y) {
  color originalColor = img.get(x, y);
  color shadowColor = darkenColor(originalColor, shadowFactor);
  
  int endX = min(width, x + blockWidth);
  int endY = min(height, y + blockHeight);
  
  for (int blockY = y; blockY < endY; blockY++) {
    for (int blockX = x; blockX < endX; blockX++) {
      fill(originalColor);
      rect(blockX, blockY + (blockX % blockWidth), 1, 1);
    }
  }
  
  for (int blockX = x; blockX < endX; blockX++) {
    fill(shadowColor);
    rect(blockX, y + (blockX % blockWidth), 1, 2);
  }

  int rightX = x + blockWidth - 1;
  if (rightX < width) {
    for (int blockY = y; blockY <= y + blockHeight && blockY < height; blockY++) {
      fill(shadowColor);
      rect(rightX, blockY, 1, 1);
    }
  }
}

void drawEvenColumnBlock(int x, int y) {
  color originalColor = img.get(x, y);
  color shadowColor = darkenColor(originalColor, shadowFactor);
  
  int endX = min(width, x + blockWidth);
  int endY = min(height, y + blockHeight);
  
  for (int blockY = y; blockY < endY; blockY++) {
    for (int blockX = x; blockX < endX; blockX++) {
      fill(originalColor);
      rect(blockX, blockY - (blockX % blockWidth), 1, 1);
    }
  }
  
  for (int blockX = x; blockX < endX; blockX++) {
    fill(shadowColor);
    rect(blockX, y - (blockX % blockWidth) + 2, 1, 2);
  }

  int rightX = x + blockWidth - 1;
  if (rightX < width) {
    for (int blockY = y; blockY < endY; blockY++) {
      fill(shadowColor);
      rect(rightX, blockY, 1, 1);
    }
  }
}

color darkenColor(color c, float factor) {
  return color(red(c) * factor, green(c) * factor, blue(c) * factor);
}

void keyPressed() {
  if (key == '1') { 
    shadowFactor = max(0.3, shadowFactor - 0.1); 
    println("Shadow factor decreased: " + shadowFactor);
    redrawCanvas(); 
  }
  if (key == '2') { 
    shadowFactor = min(0.9, shadowFactor + 0.1); 
    println("Shadow factor increased: " + shadowFactor);
    redrawCanvas(); 
  }
  if (key == 'c') { 
    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        textureApplied[x][y] = false;
      }
    }
    for (int by = 0; by < blockHasTexture[0].length; by++) {
      for (int bx = 0; bx < blockHasTexture.length; bx++) {
        blockHasTexture[bx][by] = false;
      }
    }
    strokeCount = 0;
    println("Canvas cleared - Strokes: " + strokeCount);
    redrawCanvas();
  }
  if (key == 'r') { 
    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        textureApplied[x][y] = true;
      }
    }
    for (int by = 0; by < blockHasTexture[0].length; by++) {
      for (int bx = 0; bx < blockHasTexture.length; bx++) {
        blockHasTexture[bx][by] = true;
      }
    }
    strokeCount = 1;
    println("Full texture applied - Strokes: " + strokeCount);
    redrawCanvas();
  }
  if (key == 'e') {
    eraseMode = !eraseMode;
    if (eraseMode) {
      println("Erase mode ON");
    } else {
      println("Erase mode OFF");
    }
    redrawCanvas();
  }
  if (key == 's') {
    save("texture_painting_" + year() + month() + day() + hour() + minute() + second() + ".png");
    println("Canvas saved - Total strokes: " + strokeCount);
  }
}
