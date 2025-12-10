# Flight Control System Architecture

## Overview

This document describes the architectural design of the Flight Control System Simulation. The system is designed with modularity, real-time performance, and safety in mind.

## System Layers

### 1. Presentation Layer (GUI)

The GUI layer is implemented using GTKAda and Cairo for 2D rendering.

**Components:**
- `gui_main.ads/adb` - Main window management
- `gui_handlers.ads/adb` - Event callback handlers
- `gui_drawing.ads/adb` - Cairo-based instrument rendering
- `gui_types.ads` - Colors, dimensions, constants

**Features:**
- 30 FPS update rate
- Custom instrument rendering (attitude, heading, tapes)
- Real-time PID parameter adjustment
- Alarm display with visual feedback

### 2. Application Layer (Control)

The control layer implements the flight control logic.

**Components:**
- `flight_controller.ads/adb` - Main flight controller
- `pid_controller.ads/adb` - Generic PID algorithm

**Control Modes:**
- Manual
- Stabilize (default)
- Attitude Hold
- Altitude Hold
- Heading Hold

**PID Features:**
- Anti-windup (integral clamping)
- Rate limiting
- Configurable gains

### 3. Service Layer (Tasks)

The tasking layer provides real-time execution with deterministic timing.

**Tasks:**

| Task | Frequency | Purpose |
|------|-----------|---------|
| Sensor_Task | 100 Hz | Update all sensors |
| Control_Task | 50 Hz | PID calculations |
| Command_Task | 10 Hz | Process user commands |
| Logger_Task | 10 Hz | Update telemetry |

**Synchronization:**
- Protected objects for all shared data
- Command queue for GUI-to-task communication
- No busy waiting (Ada delay until)

### 4. Data Layer (Sensors & Telemetry)

**Sensor Modules:**
- `imu_sensor.ads/adb` - 6-DOF inertial measurement
- `barometer_sensor.ads/adb` - Altitude and pressure
- `airspeed_sensor.ads/adb` - Airspeed indicators

**Sensor Features:**
- Configurable noise levels
- Drift simulation
- Health status tracking
- Calibration support

**Telemetry:**
- Centralized data collection
- Alarm monitoring
- Log buffer for debugging

### 5. Core Layer (Types & Configuration)

**Core Modules:**
- `flight_types.ads/adb` - Type definitions and constants
- `flight_config.ads` - System configuration

**Utility Modules:**
- `math_utils.ads/adb` - Mathematical functions
- `random_utils.ads/adb` - Noise generation

## Data Flow

```
┌──────────────────────────────────────────────────────────────┐
│                         User Input                           │
│                    (GUI Button Clicks)                       │
└──────────────────────────────┬───────────────────────────────┘
                               │
                               ▼
┌──────────────────────────────────────────────────────────────┐
│                      Command_Queue                           │
│                   (Protected Object)                         │
└──────────────────────────────┬───────────────────────────────┘
                               │
                               ▼
┌──────────────────────────────────────────────────────────────┐
│                      Command_Task                            │
│                        (10 Hz)                               │
│    - Process start/stop/reset commands                       │
│    - Update simulation state                                 │
└──────────────────────────────┬───────────────────────────────┘
                               │
                               ▼
┌──────────────────────────────────────────────────────────────┐
│                     Sensor_Task (100 Hz)                     │
│    ┌─────────┐  ┌────────────┐  ┌───────────────┐           │
│    │   IMU   │  │ Barometer  │  │   Airspeed    │           │
│    └────┬────┘  └─────┬──────┘  └───────┬───────┘           │
└─────────┼─────────────┼─────────────────┼────────────────────┘
          │             │                 │
          └─────────────┼─────────────────┘
                        ▼
┌──────────────────────────────────────────────────────────────┐
│                      Sensor_Data                             │
│                   (Protected Object)                         │
└──────────────────────────────┬───────────────────────────────┘
                               │
                               ▼
┌──────────────────────────────────────────────────────────────┐
│                    Control_Task (50 Hz)                      │
│    ┌───────────────────────────────────────────────────┐    │
│    │               Flight_Controller                    │    │
│    │  ┌──────────┐ ┌──────────┐ ┌──────────┐          │    │
│    │  │Pitch PID │ │ Roll PID │ │ Yaw PID  │          │    │
│    │  └──────────┘ └──────────┘ └──────────┘          │    │
│    └───────────────────────────────────────────────────┘    │
└──────────────────────────────┬───────────────────────────────┘
                               │
                               ▼
┌──────────────────────────────────────────────────────────────┐
│                     Control_Data                             │
│                   (Protected Object)                         │
│           (Elevator, Aileron, Rudder outputs)                │
└──────────────────────────────┬───────────────────────────────┘
                               │
                               ▼
┌──────────────────────────────────────────────────────────────┐
│                    Logger_Task (10 Hz)                       │
│                 Update Telemetry Data                        │
└──────────────────────────────┬───────────────────────────────┘
                               │
                               ▼
┌──────────────────────────────────────────────────────────────┐
│                    Telemetry_Data                            │
│                   (Protected Object)                         │
└──────────────────────────────┬───────────────────────────────┘
                               │
                               ▼
┌──────────────────────────────────────────────────────────────┐
│                        GUI (30 FPS)                          │
│    Display instruments, telemetry log, alarms                │
└──────────────────────────────────────────────────────────────┘
```

## Protected Objects

### Simulation_Control
- `Set_State` / `Get_State`
- `Start` / `Stop` / `Pause` / `Resume`
- `Request_Shutdown` / `Shutdown_Requested`

### Sensor_Data
- `Set_IMU` / `Get_IMU`
- `Set_Barometer` / `Get_Barometer`
- `Set_Airspeed` / `Get_Airspeed`
- Convenience functions: `Get_Orientation`, `Get_Altitude`, `Get_IAS`

### Control_Data
- `Set_Setpoint` / `Get_Setpoint`
- `Set_Outputs` / `Get_Outputs`
- `Set_Mode` / `Get_Mode`
- PID gain setters/getters

### Telemetry_Data
- `Update` / `Get`
- `Set_Alarm` / `Get_Alarm` / `Clear_Alarm`

### Command_Queue
- `Push` - Add command (non-blocking)
- `Pop` - Get command (blocking entry)
- `Is_Empty` / `Clear`

## Sensor Simulation Details

### IMU Sensor

The IMU simulates a 6-DOF (Degrees of Freedom) inertial measurement unit:

**Outputs:**
- Accelerometer (X, Y, Z) in g
- Gyroscope (X, Y, Z) in °/s
- Orientation (Pitch, Roll, Yaw) in degrees
- Temperature

**Simulation Features:**
- Gaussian noise injection
- Drift accumulation
- Turbulence effects
- Smooth angle transitions

### Barometer Sensor

Simulates a barometric altimeter:

**Outputs:**
- Pressure (hPa)
- Altitude (feet)
- Vertical Speed (feet/minute)
- Temperature (°C)

**Simulation Features:**
- ISA atmospheric model
- Pressure-to-altitude conversion
- Noise and drift

### Airspeed Sensor

Simulates a pitot-static system:

**Outputs:**
- Indicated Airspeed (IAS) in knots
- True Airspeed (TAS) in knots
- Mach number
- Dynamic pressure

**Simulation Features:**
- Altitude/temperature corrections
- IAS to TAS conversion
- Speed of sound calculation

## Safety Features

1. **Type Safety**
   - Strong typing for all physical quantities
   - Range constraints on types
   - Subtypes with appropriate ranges

2. **Task Safety**
   - Protected objects for all shared state
   - No raw pointers or unsafe access
   - Exception handlers in all tasks

3. **Alarm System**
   - Low altitude warning
   - Stall warning
   - Overspeed warning
   - Sensor failure detection

4. **Graceful Degradation**
   - Sensor health monitoring
   - Degraded mode operation
   - Safe shutdown procedure

## Performance Considerations

1. **Real-time Execution**
   - Fixed-period task scheduling
   - Deterministic timing with `delay until`
   - Overrun detection

2. **GUI Efficiency**
   - 30 FPS rendering limit
   - Cairo hardware acceleration
   - Minimal redraws

3. **Memory Management**
   - No dynamic allocation in real-time tasks
   - Fixed-size buffers
   - Stack-based objects where possible
