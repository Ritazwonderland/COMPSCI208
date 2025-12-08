ArrayList<Chaser> chasers;
ArrayList<Evader> evaders;
int numChasers = 15;
int numEvaders = 25;

float avgPanicLevel = 0;

void setup() {
  size(800, 600);
  
  chasers = new ArrayList<Chaser>();
  evaders = new ArrayList<Evader>();
  
  for (int i = 0; i < numChasers; i++) {
    chasers.add(new Chaser(random(width), random(height)));
  }
  
  for (int i = 0; i < numEvaders; i++) {
    evaders.add(new Evader(random(width), random(height)));
  }
}

void draw() {
  background(240);
  
  float totalPanic = 0;
  
  for (Evader e : evaders) {
    e.update(chasers);
    e.display();
    totalPanic += e.panicLevel;
  }
  
  avgPanicLevel = evaders.size() > 0 ? totalPanic / evaders.size() : 0;
  
  for (Chaser c : chasers) {
    c.update(evaders);
    c.display();
  }
  
  displayStats();

}

void displayStats() {
  fill(0);
  textAlign(LEFT);
  textSize(14);
  text("chasers (red): " + chasers.size(), 20, 20);
  text("evaders (blue): " + evaders.size(), 20, 40);
  text("average panic level: " + nf(avgPanicLevel, 0, 2), 20, 60);
  text("framerate: " + nf(frameRate, 0, 1), 20, 80);
  
  textSize(12);
  text("Left click: add chaser", 20, height - 80);
  text("Right click: add evader", 20, height - 65);
  text("R: Reset", 20, height - 50);
  text("C: clear all agents", 20, height - 35);
  text("1/2: add chaser/evader at random position", 20, height - 20);
}

class Chaser {
  PVector position;
  PVector velocity;
  float maxSpeed = 3.0;
  float visionRadius = 100;
  float steeringForce = 0.1;
  float size = 8;
  
  Chaser(float x, float y) {
    position = new PVector(x, y);
    velocity = PVector.random2D();
    velocity.mult(maxSpeed * 0.5);
  }
  
  void update(ArrayList<Evader> evaders) {
    Evader nearest = null;
    float nearestDist = visionRadius;
    
    for (Evader e : evaders) {
      float d = PVector.dist(position, e.position);
      if (d < nearestDist) {
        nearestDist = d;
        nearest = e;
      }
    }
    
    if (nearest != null) {
      PVector desired = PVector.sub(nearest.position, position);
      desired.normalize();
      
      if (nearest.isPanicked) {
        desired.mult(maxSpeed * 0.7);
      } else {
        desired.mult(maxSpeed);
      }
      
      PVector steering = PVector.sub(desired, velocity);
      steering.limit(steeringForce);
      velocity.add(steering);
      velocity.limit(maxSpeed);
    } else {
      velocity.add(PVector.random2D().mult(0.05));
      velocity.limit(maxSpeed);
    }
    
    position.add(velocity);
    
    if (position.x > width) position.x = 0;
    if (position.x < 0) position.x = width;
    if (position.y > height) position.y = 0;
    if (position.y < 0) position.y = height;
  }
  
  void display() {
    if (isChasingPanickedTarget()) {
      fill(255, 150, 50, 220);
    } else {
      fill(255, 50, 50, 200);
    }
    
    noStroke();
    ellipse(position.x, position.y, size, size);
    /*
    stroke(255, 100, 100, 150);
    strokeWeight(1);
    line(position.x, position.y, 
         position.x + velocity.x * 5, 
         position.y + velocity.y * 5);
    */
  }
  
  boolean isChasingPanickedTarget() {
    for (Evader e : evaders) {
      float d = PVector.dist(position, e.position);
      if (d < visionRadius && e.isPanicked) {
        return true;
      }
    }
    return false;
  }
}

class Evader {
  PVector position;
  PVector velocity;
  float maxSpeed = 3.5;
  float panicSpeed = 5.0;
  float visionRadius = 120;
  float steeringForce = 0.15;
  float panicSteeringForce = 0.25;
  float size = 7;
  
  boolean isPanicked = false;
  float panicLevel = 0;
  int panicCooldown = 0;
  final int PANIC_DURATION = 90;
  
  boolean showVision = false;
  
  Evader(float x, float y) {
    position = new PVector(x, y);
    velocity = PVector.random2D();
    velocity.mult(maxSpeed * 0.5);
  }
  
  void update(ArrayList<Chaser> chasers) {
    int nearbyChasers = 0;
    float closestDistance = visionRadius;
    
    for (Chaser c : chasers) {
      float d = PVector.dist(position, c.position);
      if (d < visionRadius) {
        nearbyChasers++;
        if (d < closestDistance) {
          closestDistance = d;
        }
      }
    }
    
    updatePanicState(nearbyChasers, closestDistance);
    
    Chaser nearest = null;
    float nearestDist = visionRadius;
    
    for (Chaser c : chasers) {
      float d = PVector.dist(position, c.position);
      if (d < nearestDist) {
        nearestDist = d;
        nearest = c;
      }
    }
    
    float currentSpeed = isPanicked ? panicSpeed : maxSpeed;
    float currentSteering = isPanicked ? panicSteeringForce : steeringForce;
    
    if (nearest != null) {
      PVector desired = PVector.sub(position, nearest.position);
      desired.normalize();
      
      if (isPanicked) {
        desired.mult(currentSpeed * 1.2);
      } else {
        desired.mult(currentSpeed);
      }
      
      PVector steering = PVector.sub(desired, velocity);
      steering.limit(currentSteering);
      velocity.add(steering);
      velocity.limit(currentSpeed);
    } else {
      if (isPanicked) {
        velocity.add(PVector.random2D().mult(0.1));
      } else {
        velocity.add(PVector.random2D().mult(0.03));
      }
      velocity.limit(currentSpeed);
    }
    
    if (panicCooldown > 0) {
      panicCooldown--;
      if (panicCooldown == 0) {
        isPanicked = false;
      }
    }
    
    position.add(velocity);
    
    if (position.x > width) position.x = 0;
    if (position.x < 0) position.x = width;
    if (position.y > height) position.y = 0;
    if (position.y < 0) position.y = height;
    
    if (panicLevel > 0) {
      panicLevel *= 0.98;
    }
  }
  
  void updatePanicState(int nearbyChasers, float closestDistance) {
    boolean shouldPanic = false;
    
    if (nearbyChasers >= 3) {
      shouldPanic = true;
      panicLevel = min(1.0, panicLevel + 0.3);
    } else if (nearbyChasers >= 2 && closestDistance < 50) {
      shouldPanic = true;
      panicLevel = min(1.0, panicLevel + 0.2);
    } else if (closestDistance < 20) {
      shouldPanic = true;
      panicLevel = min(1.0, panicLevel + 0.15);
    }
    
    if (shouldPanic) {
      isPanicked = true;
      panicCooldown = PANIC_DURATION;
    }
  }
  
  void display() {
    if (isPanicked) {
      float blink = sin(frameCount * 0.2) * 0.3 + 0.7;
      fill(100, 150, 255, 220 * blink);
      stroke(255, 100);
      strokeWeight(1.5);
    } else if (panicLevel > 0.3) {
      fill(50, 100, 255, 180);
      noStroke();
    } else {
      fill(50, 100, 255, 150);
      noStroke();
    }
    
    ellipse(position.x, position.y, size, size);
    
    if (isPanicked && showVision) {
      noFill();
      stroke(100, 150, 255, 50);
      strokeWeight(1);
      ellipse(position.x, position.y, visionRadius * 2, visionRadius * 2);
    }
    /*
    stroke(isPanicked ? color(200, 200, 255) : color(100, 150, 255));
    strokeWeight(1);
    line(position.x, position.y, 
         position.x + velocity.x * 5, 
         position.y + velocity.y * 5);
    */
  }
}

void mousePressed() {
  if (mouseButton == LEFT) {
    chasers.add(new Chaser(mouseX, mouseY));
  } else if (mouseButton == RIGHT) {
    evaders.add(new Evader(mouseX, mouseY));
  }
}

void keyPressed() {
  if (key == 'r' || key == 'R') {
    setup();
  } else if (key == 'c' || key == 'C') {
    chasers.clear();
    evaders.clear();
  } else if (key == '1') {
    chasers.add(new Chaser(random(width), random(height)));
  } else if (key == '2') {
    evaders.add(new Evader(random(width), random(height)));
  } else if (key == 'v' || key == 'V') {
    for (Evader e : evaders) {
      e.showVision = !e.showVision;
    }
  }
}
