/**
 * 规则集A: 严格几何
 * 晶体矩阵 - 基于数学函数的精确几何构造
 */

int gridSize = 12; // 网格精度
float moduleSize;
float time = 0;
boolean animate = true;

// 颜色方案 - 有限的、精确的颜色
color[] palette = {
  #2C3E50, // 深蓝灰
  #E74C3C, // 精确红
  #3498DB, // 科技蓝
  #F1C40F  // 亮黄
};

void setup() {
  size(800, 800);
  noFill();
  strokeWeight(1.5);
  moduleSize = width / (float)gridSize;
}

void draw() {
  background(255);
  
  // 严格的网格系统
  drawStrictGrid();
  
  // 精确的模块设计
  drawGeometricModules();
  
  if (animate) {
    time += 0.02; // 可控的、平滑的时间增量
  }
}

void drawStrictGrid() {
  stroke(240);
  strokeWeight(0.5);
  
  // 绘制基础网格线
  for (int i = 0; i <= gridSize; i++) {
    float pos = i * moduleSize;
    line(pos, 0, pos, height); // 垂直线
    line(0, pos, width, pos);  // 水平线
  }
}

void drawGeometricModules() {
  strokeWeight(1.5);
  
  for (int y = 0; y < gridSize; y++) {
    for (int x = 0; x < gridSize; x++) {
      
      // 基于坐标的精确计算（无随机性）
      float centerX = x * moduleSize + moduleSize/2;
      float centerY = y * moduleSize + moduleSize/2;
      
      // 规则1: 颜色基于网格位置数学确定
      int colorIndex = (x + y * 2) % palette.length;
      stroke(palette[colorIndex]);
      
      // 规则2: 尺寸基于三角函数规律变化
      float scale = map(sin((x + y) * 0.5 + time), -1, 1, 0.3, 0.9);
      float currentSize = moduleSize * scale;
      
      // 规则3: 旋转角度基于坐标和时间的数学函数
      float angle = radians((x - y) * 15 + time * 30);
      
      pushMatrix();
      translate(centerX, centerY);
      rotate(angle);
      
      // 选择几何形状：基于位置的确定性模式
      int shapeType = (x * y) % 4;
      
      switch(shapeType) {
        case 0:
          drawConcentricSquares(currentSize);
          break;
        case 1:
          drawPreciseCircles(currentSize);
          break;
        case 2:
          drawRotatingLines(currentSize);
          break;
        case 3:
          drawTrianglePattern(currentSize);
          break;
      }
      
      popMatrix();
    }
  }
}

void drawConcentricSquares(float size) {
  int layers = 3;
  for (int i = layers; i > 0; i--) {
    float layerSize = size * (i / (float)layers);
    rectMode(CENTER);
    square(0, 0, layerSize);
  }
}

void drawPreciseCircles(float size) {
  int circles = 4;
  for (int i = 0; i < circles; i++) {
    float radius = size * 0.2 * (i + 1);
    int segments = 8; // 八边形，近似圆形但保持几何感
    drawPolygon(0, 0, radius, segments);
  }
}

void drawRotatingLines(float size) {
  int lines = 6;
  for (int i = 0; i < lines; i++) {
    float angle = TWO_PI / lines * i + time;
    float x2 = cos(angle) * size/2;
    float y2 = sin(angle) * size/2;
    line(0, 0, x2, y2);
  }
}

void drawTrianglePattern(float size) {
  for (int i = 0; i < 3; i++) {
    pushMatrix();
    rotate(TWO_PI / 3 * i);
    triangle(
      0, -size/3,
      -size/4, size/6,
      size/4, size/6
    );
    popMatrix();
  }
}

void drawPolygon(float x, float y, float radius, int sides) {
  beginShape();
  for (int i = 0; i < sides; i++) {
    float angle = TWO_PI / sides * i;
    float px = x + cos(angle) * radius;
    float py = y + sin(angle) * radius;
    vertex(px, py);
  }
  endShape(CLOSE);
}

// 交互控制
void keyPressed() {
  if (key == ' ') {
    animate = !animate; // 暂停/继续动画
  }
  if (key == '+' || key == '=') {
    gridSize = constrain(gridSize + 1, 4, 24);
    moduleSize = width / (float)gridSize;
  }
  if (key == '-' || key == '_') {
    gridSize = constrain(gridSize - 1, 4, 24);
    moduleSize = width / (float)gridSize;
  }
  if (key == 'r' || key == 'R') {
    time = 0; // 重置时间
  }
}

void mousePressed() {
  // 点击时产生一个临时的、精确的反馈
  stroke(255, 0, 0, 150);
  strokeWeight(3);
  int gridX = (int)(mouseX / moduleSize);
  int gridY = (int)(mouseY / moduleSize);
  float centerX = gridX * moduleSize + moduleSize/2;
  float centerY = gridY * moduleSize + moduleSize/2;
  circle(centerX, centerY, moduleSize * 0.8);
}
