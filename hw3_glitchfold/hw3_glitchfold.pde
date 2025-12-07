PImage originalImg;
PImage glitchImg;

void setup() {
  size(907, 1190);
  
  originalImg = loadImage("../data/aisle.jpg");
  originalImg.resize(width, height);
  
  glitchImg = originalImg.get();
}

void draw() {
  image(glitchImg, 0, 0);
}

void mousePressed() {
  createRGBShiftEffect(mouseX, mouseY);
}

void createRGBShiftEffect(int centerX, int centerY) {
  int repetitions = 8;
  
  for (int i = 0; i < repetitions; i++) {
    int squareSize = (int) random(10, 300);
    
    int x = centerX - squareSize/2;
    int y = centerY - squareSize/2;
    
    // 确保在画面范围内
    x = constrain(x, 0, width - squareSize);
    y = constrain(y, 0, height - squareSize);
    
    // 提取正方形区域
    PImage square = originalImg.get(x, y, squareSize, squareSize);
    
    // 应用RGB颜色偏移
    PImage rgbShiftSquare = applyRGBShift(square, i * 2); // 偏移量递增
    
    // 每次不同的旋转角度 (0°, 45°, 90°, 135°, 180°)
    float rad = random(0, 359);
    float angle = radians(rad);
    
    // 创建旋转后的图像
    PImage rotatedSquare = rotateImage(rgbShiftSquare, angle);
    
    // 计算旋转后的位置 (保持中心点不变)
    int rotatedX = centerX - rotatedSquare.width/2;
    int rotatedY = centerY - rotatedSquare.height/2;
    
    // 覆盖到画面上
    glitchImg.copy(rotatedSquare, 0, 0, rotatedSquare.width, rotatedSquare.height, 
                   rotatedX, rotatedY, rotatedSquare.width, rotatedSquare.height);
  }
}

PImage applyRGBShift(PImage img, int shiftAmount) {
  PImage result = createImage(img.width, img.height, RGB);
  
  img.loadPixels();
  result.loadPixels();
  
  for (int y = 0; y < img.height; y++) {
    for (int x = 0; x < img.width; x++) {
      // 原始颜色
      color originalColor = img.pixels[y * img.width + x];
      
      // 分别计算RGB通道的偏移位置
      int redX = constrain(x + shiftAmount, 0, img.width - 1);
      int greenX = x; // 绿色通道不偏移
      int blueX = constrain(x - shiftAmount, 0, img.width - 1);
      
      // 获取偏移后的颜色分量
      float r = red(img.pixels[y * img.width + redX]);
      float g = green(img.pixels[y * img.width + greenX]);
      float b = blue(img.pixels[y * img.width + blueX]);
      
      // 组合成新颜色
      result.pixels[y * img.width + x] = color(r, g, b);
    }
  }
  
  result.updatePixels();
  return result;
}

PImage rotateImage(PImage img, float angle) {
  // 计算旋转后图像的尺寸
  float sinVal = abs(sin(angle));
  float cosVal = abs(cos(angle));
  int newWidth = (int)(img.width * cosVal + img.height * sinVal);
  int newHeight = (int)(img.width * sinVal + img.height * cosVal);
  
  PImage result = createImage(newWidth, newHeight, RGB);
  
  // 计算中心点偏移
  float centerX = img.width / 2.0;
  float centerY = img.height / 2.0;
  float newCenterX = newWidth / 2.0;
  float newCenterY = newHeight / 2.0;
  
  result.loadPixels();
  
  for (int y = 0; y < newHeight; y++) {
    for (int x = 0; x < newWidth; x++) {
      // 计算相对于中心点的坐标
      float dx = x - newCenterX;
      float dy = y - newCenterY;
      
      // 逆向旋转计算原图位置
      float origX = centerX + (dx * cos(angle) - dy * sin(angle));
      float origY = centerY + (dx * sin(angle) + dy * cos(angle));
      
      // 如果在原图范围内，进行双线性插值
      if (origX >= 0 && origX < img.width - 1 && origY >= 0 && origY < img.height - 1) {
        result.pixels[y * newWidth + x] = bilinearInterpolation(img, origX, origY);
      } else {
        result.pixels[y * newWidth + x] = color(0, 0, 0, 0); // 透明
      }
    }
  }
  
  result.updatePixels();
  return result;
}

color bilinearInterpolation(PImage img, float x, float y) {
  int x1 = (int)x;
  int y1 = (int)y;
  int x2 = x1 + 1;
  int y2 = y1 + 1;
  
  // 边界检查
  x2 = min(x2, img.width - 1);
  y2 = min(y2, img.height - 1);
  
  // 获取四个相邻像素的颜色
  color c11 = img.pixels[y1 * img.width + x1];
  color c12 = img.pixels[y2 * img.width + x1];
  color c21 = img.pixels[y1 * img.width + x2];
  color c22 = img.pixels[y2 * img.width + x2];
  
  // 计算权重
  float wx = x - x1;
  float wy = y - y1;
  
  // 双线性插值
  float r = 
    red(c11) * (1 - wx) * (1 - wy) +
    red(c21) * wx * (1 - wy) +
    red(c12) * (1 - wx) * wy +
    red(c22) * wx * wy;
    
  float g = 
    green(c11) * (1 - wx) * (1 - wy) +
    green(c21) * wx * (1 - wy) +
    green(c12) * (1 - wx) * wy +
    green(c22) * wx * wy;
    
  float b = 
    blue(c11) * (1 - wx) * (1 - wy) +
    blue(c21) * wx * (1 - wy) +
    blue(c12) * (1 - wx) * wy +
    blue(c22) * wx * wy;
  
  return color(r, g, b);
}

// 按空格键重置图片
void keyPressed() {
  if (key == ' ') {
    glitchImg = originalImg.get();
  }
}
