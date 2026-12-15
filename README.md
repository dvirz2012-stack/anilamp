# AniLamp: the street lamp that sees animals

**AniLamp** (Animal Lamp) is a smart street light built for the FIRST LEGO League **BIOGLOW** season. A camera watches the path. When a person walks by, the lamp gives them bright white light. When a wild animal is there, the lamp switches to dim red or amber light that disturbs nocturnal wildlife much less. When nobody is there, it stays low and saves energy.

> Status: in development (December 2026). Live camera and object detection work today. Tracking, distance, lighting modes and the lamp hardware are being built now. See [Project status](#project-status) for exactly what works.

---

## The problem

Artificial light at night is a growing problem for wildlife:

- Many animals are active at night: hedgehogs, bats, foxes, owls, insects and more. Bright white light confuses them, changes how they hunt, migrate and rest, and can make roads and paths more dangerous for them.
- But people still need light at night to walk safely.
- Most street lamps today are either fully on all night, or on a simple motion sensor that cannot tell a person from a fox.

**Our question:** can a street lamp know *who* is in front of it, and give each one the light that is right for them?

## Our solution

AniLamp uses a camera and an on-device AI model to recognise three kinds of things: **people**, **animals** and **vehicles**. It then picks a lighting mode:

| Mode | When | Light color | Brightness |
|---|---|---|---|
| `IDLE` | Nothing detected | White | about 15% |
| `GREEN` | People only | White | 100% within 3 m, 70% at 3 to 8 m, 45% past 8 m |
| `RED_ECO` | Any animal | Red or amber | 5 to 12%, set per species |
| `AMBER` | Vehicles | Amber | about 60% |

Each animal species gets its own **profile**. The first time AniLamp sees a new species it saves a profile with a safe default brightness, and the team can tune it (always between 5% and 12%).

**Privacy by design:** AniLamp does not record or save video. It only works with what it sees right now: the kind of object, where it is, and how far away. People are only *counted*, never identified.

---

## How it works

```mermaid
flowchart LR
    CAM[Camera<br/>1280x720, 30 fps] --> DET[Detection<br/>CoreML YOLOv3 + Vision]
    DET --> FIL[Filter<br/>person / animal / vehicle<br/>per-group confidence]
    FIL --> TRK[Tracking<br/>stable IDs + trails]
    TRK --> DIST[Distance<br/>in meters]
    DIST --> GRID[3x3 zone grid<br/>people counts]
    DIST --> LIGHT[Lighting engine<br/>mode + brightness]
    PROF[(Animal profiles<br/>per species)] --> LIGHT
    LIGHT --> UI[App screen<br/>preview, boxes, status]
    LIGHT -->|Wi-Fi, JSON| HUB[Raspberry Pi 4 hub<br/>relay, night log, dashboard]
    HUB --> ESP[ESP32 controller]
    ESP --> LED[LED lamp]
```

1. **Camera.** The app reads live video (1280x720) from the Mac's camera or an iPhone, on a background queue so the screen never freezes.
2. **Detection.** Each frame goes to a CoreML object detection model (Apple's **YOLOv3**, 8-bit quantized, 416x416 input) through Apple's Vision framework. If the model is still busy with the last frame, the new frame is skipped. This keeps the preview smooth.
3. **Filtering.** We keep only three groups: person, animal (bird, cat, dog, horse, sheep, cow, bear, elephant, zebra, giraffe) and vehicle (car, truck, bus, motorbike, bicycle). Animals are accepted from **20%** confidence, people and vehicles from **45%**. Animals are often small, far away and in the dark, so we would rather catch a doubtful animal than miss a real one.
4. **Tracking** *(in progress)*. Each object keeps the same ID number as it moves, by matching boxes between frames (how much they overlap, plus how close their centers are).
5. **Distance** *(planned)*. Using the camera's field of view and a typical real height (person 1.70 m, small animal 0.48 m, vehicle 1.5 m), we estimate distance with the pinhole camera formula, then smooth it so it does not jump.
6. **3x3 grid** *(planned)*. People are counted in 9 zones: left/center/right by near (under 3 m), mid (3 to 8 m) and far (over 8 m).
7. **Lighting engine** *(planned)*. Picks one mode and a target brightness from all tracked objects, fades smoothly, and holds a mode for about 2 seconds so the lamp does not flicker.
8. **Hardware** *(planned)*. The app sends the state over local Wi-Fi to a **Raspberry Pi 4** hub, which forwards it to one or more **ESP32** boards that drive the LEDs. The hub also keeps a night log, shows a dashboard, and switches the lamps to a safe default if the app stops. The hardware code will be written in Rust or C++ (to be decided by the team).

---

## Built with

- **Swift** and **SwiftUI**, one app for **macOS 14+** and **iOS 17+**
- **AVFoundation** for the camera
- **CoreML** and **Vision** for on-device detection (no internet needed, nothing is uploaded)
- Model: Apple's **YOLOv3 Int8 LUT** Core ML model (`AniLamp/Resources/ML/AniLampDetection.mlmodel`)
- No third-party Swift packages
- Planned hardware: **ESP32** (LED control) and **Raspberry Pi 4** (hub), in Rust or C++

## Project structure

```
AniLamp/
  App/          app entry point and shared app state
  Camera/       camera session and frame delivery
  Detection/    CoreML model, Vision request, label groups and thresholds
  Models/       Detection and TrackedObject types
  Tracking/     object tracker, distance estimator, 3x3 zone grid
  Lighting/     lighting modes and lighting engine
  Profiles/     per-species animal profiles
  Network/      messages to the controller
  Views/        SwiftUI screens: preview, overlay, status, grid, profiles, log
  Resources/ML/ the detection model
AniLampTests/   unit tests (one file per part)
AniLampUITests/ UI launch test
Docs/           model notes, controller API, test log
```

Each folder has one job, so each part can be explained and tested on its own. Some files are still empty placeholders for the phases that come next.

---

## Build and run

You need a Mac with Xcode and an Apple ID (a free one works).

1. Clone the repo:
   ```bash
   git clone https://github.com/dvirz2012-stack/anilamp.git
   ```
2. Open `AniLamp.xcodeproj` in Xcode.
3. Under **Signing & Capabilities**, choose your own Team, and change the bundle ID if Xcode asks.
4. Choose **My Mac** (or a connected iPhone) as the run destination and press **Run**.
5. Allow camera access when asked. You should see the live camera with colored boxes:
   green for people, red for animals, orange for vehicles.

Tip: to test animals without a real one, hold up a photo of a dog or cat on a phone screen.

---

## Project status

We build AniLamp in small phases, and finish and test each one before starting the next.

| Phase | What | Status |
|---|---|---|
| 0 | Xcode project, permissions, folder layout | Done |
| 1 | Live camera preview (not mirrored), frames arriving at about 30 fps | Done |
| 2 | CoreML detection, groups, thresholds, boxes on screen | Almost done (vehicle test left) |
| 3 | Tracking with stable IDs and trails | In progress |
| 4 | Distance in meters | Planned |
| 5 | 3x3 zone grid | Planned |
| 6 | Lighting modes | Planned |
| 7 | Animal profiles | Planned |
| 8 | App talks to the controller over Wi-Fi | Planned |
| 8b | Raspberry Pi 4 hub (relay, night log, dashboard, safe fallback) | Planned |
| 9 | Full UI and outdoor night testing | Planned |

## Test results so far

| Date | Test | Result |
|---|---|---|
| 2026-12-15 | Detection speed on a Mac, camera at 30 fps | About **15 detections per second**, preview stays smooth |
| 2026-12-15 | Person in front of the camera | Detected, box drawn in the right place |
| 2026-12-15 | A dog and a person in the same frame | Dog and person detected as **two separate boxes** with the right groups |
| 2026-12-15 | Animal confidence | Lowered the model's built-in threshold to 0.2, so weaker animal detections are not thrown away |
| Next | Toy car or car photo | Not tested yet |

More tests are planned for each phase: tape-measured distance tests (1, 3, 5 and 8 m), ID stability when walking, and a full night test outdoors.

---

## Roadmap

- **Next:** finish tracking, then distance, the 3x3 grid and the lighting modes.
- **Then:** animal profiles, and connecting the app to the ESP32 LEDs through the Raspberry Pi 4 hub.
- **Before the competition:** an outdoor night test with real measurements, and a chart from one night's log.
- **Ideas for later:** a smaller, faster model (such as YOLOv8n), and a model trained on local wildlife (hedgehogs, jackals, porcupines) that the current model does not know.

**Open team decisions:** what the lamp should do when a person and an animal are there at the same time (protect wildlife or give the person more light), and whether vehicles or people come first.

---

## Team

*Team name, members and roles: to be added by the team.*

| Name | Role |
|---   |---   |
|      |      |

Built for the FIRST LEGO League **BIOGLOW** season (2026 to 2027).
