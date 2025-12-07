PImage originalImage;
int numRectangles = 20;

void setup() {
  size(904, 1260);
  
  originalImage = loadImage("904 1260.png");
  originalImage.resize(width, height);
  
  background(0);
  image(originalImage, 0, 0);
  
  applyGlitchEffect();
}

void draw() {
}

void applyGlitchEffect() {
  PImage glitchedImage = originalImage.copy();
  
  for (int i = 0; i < numRectangles; i++) {
    int srcX = (int) random(originalImage.width - 50);
    int srcY = (int) random(originalImage.height - 50);
    int rectWidth = (int) random(1, width/4);
    int rectHeight = (int) random(1, height/4);
    
    PImage rect = originalImage.get(srcX, srcY, rectWidth, rectHeight);
    
    rect = applyColorShift(rect);
    
    int destX = (int) random(-20, width + 20);
    int destY = (int) random(-20, height + 20);
    
    glitchedImage.copy(rect, 0, 0, rectWidth, rectHeight, destX, destY, rectWidth, rectHeight);
  }
  
  image(glitchedImage, 0, 0);
}

PImage applyColorShift(PImage img) {
  PImage result = createImage(img.width, img.height, ARGB);
  
  int colorMode = (int) random(4);
  
  img.loadPixels();
  result.loadPixels();
  
  for (int i = 0; i < img.pixels.length; i++) {
    color c = img.pixels[i];
    float r = red(c);
    float g = green(c);
    float b = blue(c);
    float a = alpha(c);
    
    switch(colorMode) {
      case 0:
        // 通道偏移
        result.pixels[i] = color(g, b, r, a);
        break;
      case 1:
        // 提高对比度
        result.pixels[i] = color(
          constrain(r * random(1.2, 1.8), 0, 255),
          constrain(g * random(0.7, 1.3), 0, 255),
          constrain(b * random(1.0, 1.5), 0, 255),
          a
        );
        break;
      case 2:
        // 反相或阈值化
        if (random(1) > 0.5) {
          result.pixels[i] = color(255 - r, 255 - g, 255 - b, a);
        } else {
          float brightness = (r + g + b) / 3;
          result.pixels[i] = brightness > 128 ? color(255) : color(0);
        }
        break;
      case 3:

        float nr = (r + g)%255;
        float ng = (g + b)%255;
        float nb = (b + r)%255;
        color newColor = color(nr, ng, nb, a);
        
        result.pixels[i] = newColor;
        break;
    }
  }
  
  result.updatePixels();
  return result;
}

void keyPressed() {
  if (key == ' ') {
    background(0);
    image(originalImage, 0, 0);
    applyGlitchEffect();
  }
  
}
