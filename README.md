# SPYN - Self Navigating Car

MATLAB control code for **SPYN**, a self-navigating LEGO EV3 car that drives
autonomously using color, touch and ultrasonic sensors, with an optional
keyboard-controlled manual mode.

## Features

- **Autonomous driving** - cruises forward, reacts to obstacles and visual cues.
- **Obstacle avoidance** - two touch bumpers trigger a back-up-and-turn maneuver.
- **Gap detection** - ultrasonic sensor spots open space and curves into it.
- **Color-coded behavior** - colored tiles on the floor change the car's mode.
- **Manual override** - switch to a keyboard-driven mode at any time.

## Hardware

The robot is built on the LEGO MINDSTORMS EV3 platform.

| Port           | Device                                  |
|----------------|-----------------------------------------|
| Sensor 1       | Color sensor                            |
| Sensor 2       | Touch sensor (secondary bumper)         |
| Sensor 3       | Touch sensor (primary bumper)           |
| Sensor 4       | Ultrasonic distance sensor              |
| Motor A        | Left drive motor                        |
| Motor D        | Right drive motor                       |
| Motor C        | Auxiliary / arm motor (manual mode)     |

## Requirements

- MATLAB (tested with R2020b+)
- [MATLAB Support Package for LEGO MINDSTORMS EV3 Hardware](https://www.mathworks.com/hardware-support/lego-mindstorms-ev3-matlab.html)

## Usage

1. Power on the EV3 brick and connect to it from MATLAB:
   ```matlab
   brick = ConnectBrick('SPYN');
   ```
2. Run the control script:
   ```matlab
   spyn_car
   ```
3. Place the car on the course and watch it drive itself.

## Color codes

| Color        | Behavior                              |
|--------------|---------------------------------------|
| Red          | Brake, then nudge forward             |
| Blue / Green | Switch to manual keyboard mode        |
| Yellow       | Stay in autonomous mode               |

## Manual keyboard controls

Activated automatically when the car rolls over a blue or green tile.

| Key            | Action                           |
|----------------|----------------------------------|
| Up arrow       | Drive forward                    |
| Down arrow     | Drive backward                   |
| Left arrow     | Steer left                       |
| Right arrow    | Steer right                      |
| `w`            | Raise auxiliary motor            |
| `s`            | Lower auxiliary motor            |
| `q`            | Return to autonomous mode        |

## Files

- [`spyn_car.m`](spyn_car.m) - main control loop and helper functions.

## License

MIT
