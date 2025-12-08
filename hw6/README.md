Chaser & Evader Simulation
A minimal Processing sketch demonstrating emergent behavior through simple agent interactions. Red chasers pursue blue evaders in a continuous environment, creating dynamic flocking patterns and panic responses.

Core Functionality: Two agent types with opposing goals. Chasers seek evaders; evaders flee from chasers. Evaders enter panic mode when threatened by multiple chasers, gaining speed and changing appearance. The background color reflects overall system tension.

Adjustable Parameters: Press 'v' to toggle vision radius display. Modify agent speeds (maxSpeed, panicSpeed), vision ranges (visionRadius), and steering forces (steeringForce) directly in the code. Initial agent counts are set in setup().

Interaction: Left-click to add chasers, right-click to add evaders. Press 'r' to reset, 'c' to clear all agents. Use '1' and '2' keys to randomly place additional agents.

Run in Processing and observe how simple rules create complex group dynamics, phase transitions, and emergent patterns.