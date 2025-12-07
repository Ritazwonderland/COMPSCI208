PImage originalImage;
int numRectangles = 20;

void setup() {
  size(904, 1260);
  
  originalImage = loadImage("904 1260.png");
  originalImage.resize(width, height);
  
  background(0);
}

void draw() {
  // 每一帧都重新应用效果，产生实时跳动
  applyGlitchEffect();
}

void applyGlitchEffect() {
  PImage processedImage = createImage(width, height, ARGB);
  
  for (int x = 0; x < width; x++) {
    for (int y = 0; y < height; y++) {
      color originalColor = originalImage.get(x, y);
      float r = red(originalColor);
      float g = green(originalColor);
      float b = blue(originalColor);
      float a = alpha(originalColor);
      
      // 使用时间相关的噪声，产生动态效果
      float time = millis() * 0.001; // 时间因子
      
      // 基于时间和位置的噪声
      float noiseR = map(noise(x * 0.02, y * 0.02, time), 0, 1, -40, 40);
      float noiseG = map(noise(x * 0.03, y * 0.03, time + 10), 0, 1, -40, 40);
      float noiseB = map(noise(x * 0.025, y * 0.025, time + 20), 0, 1, -40, 40);
      
      // 再加上一些高频随机噪声
      noiseR += random(-15, 15);
      noiseG += random(-15, 15);
      noiseB += random(-15, 15);
      
      float nr = (r + g) % 255 + noiseR;
      float ng = (g + b) % 255 + noiseG;
      float nb = (b + r) % 255 + noiseB;
      
      nr = constrain(nr, 0, 255);
      ng = constrain(ng, 0, 255);
      nb = constrain(nb, 0, 255);
      
      float na = (r + g + b + a) % 50 + 50;
      
      processedImage.set(x, y, color(nr, ng, nb, na));
    }
  }
  
  background(0);
  image(processedImage, 0, 0);
  
  // 显示帧率信息
  fill(255);
  text("FPS: " + nf(frameRate, 0, 1), 10, 20);
}

// 全局变量用于控制效果
float noiseIntensity = 40;
float noiseSpeed = 1.0;

void keyPressed() {
  if (key == ' ') {
    // 切换不同的噪声模式
    noiseIntensity = random(20, 60);
    noiseSpeed = random(0.5, 10);
  }
}
