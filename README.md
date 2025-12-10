# Flight Control System Simulation

A complete Ada-based flight control system simulation with real-time sensor simulation, PID stabilization, multi-tasking, and a GTKAda graphical user interface.

## Features

- **Sensor Simulation**
  - IMU (Inertial Measurement Unit): pitch, roll, yaw, accelerometer, gyroscope
  - Barometer: altitude, pressure, temperature, vertical speed
  - Airspeed: IAS, TAS, Mach number

- **PID Control System**
  - Independent controllers for pitch, roll, and yaw
  - Real-time parameter adjustment via GUI
  - Anti-windup and rate limiting

- **Real-time Tasking**
  - Sensor Task (100 Hz)
  - Control Task (50 Hz)
  - Command Task (10 Hz)
  - Logger Task (10 Hz)

- **GTKAda GUI**
  - Attitude Indicator (Artificial Horizon)
  - Heading Indicator (Compass)
  - Airspeed and Altitude Tapes
  - Vertical Speed Indicator
  - Telemetry Log
  - PID Parameter Tuning
  - Alarm System

## Requirements

- **Operating System**: macOS (Apple Silicon M4 Pro recommended)
- **Compiler**: GNAT Community Edition 2021+ or GNAT Pro
- **GUI Toolkit**: GTK3 + GTKAda

## Installation

### 1. Install GNAT (Ada Compiler)

Using Homebrew:
```bash
brew install gnat gprbuild
```

Or download GNAT Community Edition from [AdaCore](https://www.adacore.com/download).

### 2. Install GTK3

```bash
brew install gtk+3
```

### 3. Install GTKAda

Option A: Using Alire (recommended)
```bash
alr get gtkada
cd gtkada_*
alr build
```

Option B: From source
```bash
git clone https://github.com/AdaCore/gtkada.git
cd gtkada
./configure --prefix=/usr/local
make
sudo make install
```

## Building the Project

### Using Make

```bash
# Debug build
make debug

# Release build
make release

# Clean
make clean
```

### Using GPRbuild directly

```bash
# Debug build
gprbuild -P flight_control.gpr -XBUILD=debug

# Release build
gprbuild -P flight_control.gpr -XBUILD=release
```

## Running the Simulation

```bash
# After building
./bin/flight_control

# Or using make
make run
```

## Project Structure

```
Flight-Control-System/
├── flight_control.gpr      # GNAT project file
├── Makefile               # Build automation
├── README.md              # This file
├── .gitignore            # Git ignore rules
│
├── bin/                   # Compiled executables
├── obj/                   # Object files
│   ├── debug/
│   └── release/
│
├── docs/                  # Documentation
│   ├── ARCHITECTURE.md    # System architecture
│   └── INSTALLATION.md    # Installation guide
│
└── src/
    ├── flight_control_main.adb    # Main program
    │
    ├── core/                      # Core modules
    │   ├── flight_types.ads/adb   # Type definitions
    │   ├── flight_config.ads      # Configuration
    │   └── telemetry.ads/adb      # Telemetry system
    │
    ├── sensors/                   # Sensor simulation
    │   ├── sensor_base.ads/adb    # Base sensor class
    │   ├── imu_sensor.ads/adb     # IMU (6-DOF)
    │   ├── barometer_sensor.ads/adb  # Barometer
    │   └── airspeed_sensor.ads/adb   # Airspeed
    │
    ├── control/                   # PID control
    │   ├── pid_controller.ads/adb # Generic PID
    │   └── flight_controller.ads/adb # Flight controller
    │
    ├── tasks/                     # Real-time tasks
    │   ├── shared_data.ads/adb    # Protected objects
    │   └── flight_tasks.ads/adb   # Task definitions
    │
    ├── gui/                       # GTKAda interface
    │   ├── gui_types.ads          # Colors/dimensions
    │   ├── gui_drawing.ads/adb    # Cairo drawing
    │   ├── gui_handlers.ads/adb   # Event handlers
    │   └── gui_main.ads/adb       # Main window
    │
    └── utils/                     # Utilities
        ├── random_utils.ads/adb   # Random/noise
        └── math_utils.ads/adb     # Math functions
```

## Usage

1. **Start Simulation**: Click the "START" button
2. **Stop Simulation**: Click the "STOP" button
3. **Reset**: Click the "RESET" button to reset all sensors
4. **Calibrate**: Click the "CALIBRATE" button to calibrate sensors
5. **PID Tuning**: Adjust Kp, Ki, Kd values in real-time

### GUI Components

- **Attitude Indicator**: Shows pitch and roll (artificial horizon)
- **Heading Indicator**: Shows current heading (compass)
- **Airspeed Tape**: Shows indicated airspeed in knots
- **Altitude Tape**: Shows altitude in feet
- **VSI**: Shows vertical speed in feet per minute
- **Status Lights**: IMU, BARO, AS (airspeed), SIM status
- **Telemetry Log**: Real-time flight data display

### Alarm System

The system monitors for:
- Low altitude (< 500 ft)
- High speed (> 350 kts)
- Stall warning (< 60 kts)
- Sensor failures

## Architecture

The system uses Ada's tasking model with protected objects for thread-safe data sharing:

```
┌─────────────────────────────────────────────────────────────┐
│                      GUI_Main                               │
│  ┌─────────────┐  ┌────────────┐  ┌─────────────────────┐  │
│  │ Instruments │  │ Telemetry  │  │   PID Controls      │  │
│  └─────────────┘  └────────────┘  └─────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
                          ▲
                          │ Protected Objects
                          ▼
┌─────────────────────────────────────────────────────────────┐
│                    Shared_Data                              │
│  ┌────────────┐  ┌────────────┐  ┌────────────────────┐    │
│  │ Sensor_Data│  │Control_Data│  │ Simulation_Control │    │
│  └────────────┘  └────────────┘  └────────────────────┘    │
└─────────────────────────────────────────────────────────────┘
        ▲                  ▲                  ▲
        │                  │                  │
┌───────┴────────┐ ┌───────┴───────┐ ┌───────┴───────┐
│  Sensor_Task   │ │ Control_Task  │ │ Command_Task  │
│    (100 Hz)    │ │    (50 Hz)    │ │    (10 Hz)    │
└───────┬────────┘ └───────────────┘ └───────────────┘
        │
┌───────┴────────┐
│    Sensors     │
│ IMU|Baro|Speed │
└────────────────┘
```

## License

MIT License

## Author

Flight Control System Team

## Version

1.0.0 (2024)
