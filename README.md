<div align="center">

# SensorReplay

### Deterministic 5-channel sensor timeline SDK for iOS, watchOS & macOS test apps.
### iOS · watchOS · macOS 시험용 앱을 위한 무의존성 5채널 센서 타임라인 리플레이 SDK

**English** · [한국어](#-한국어-안내)

[![Platforms](https://img.shields.io/badge/Platforms-iOS%2017%2B%20%7C%20watchOS%2010%2B%20%7C%20macOS%2014%2B-6e6e73?style=flat-square&logo=apple)](Package.swift)
[![Swift](https://img.shields.io/badge/Swift-5.9%2B-F05138?style=flat-square&logo=swift&logoColor=white)](Package.swift)
[![License: GPL-3.0](https://img.shields.io/badge/License-GPL--3.0-4f8cff?style=flat-square)](LICENSE)
[![Dependencies](https://img.shields.io/badge/Dependencies-Zero-3ee0d0?style=flat-square)](Package.swift)

Part of the **[Froloth / GestureHub](https://github.com/Froloth/GestureHub)** open-source ecosystem · Host staging powered by **[GestureKit](https://github.com/Froloth/GestureKit)** (`gesturectl` & MCP v2)

</div>

---

## Overview

`SensorReplay` is a standalone, zero-dependency Swift package embedded inside iOS, watchOS, or macOS debug/test builds to deterministically consume staged multi-channel sensor timelines (`motion`, `workout`, `location`, `microphone`, `camera`) on Simulator and physical devices.

- **Zero host coupling**: Does **not** depend on macOS-only `GestureKit` or `GestureHub`. Uses only Apple system frameworks (`Foundation`, `CoreLocation`, `AVFAudio`, `ImageIO`).
- **Atomic FIFO staging**: Host tools (`gesturectl sensor-replay`, MCP `app` / `physical` `sensor_replay`, or `mac-pilot`) write `<prefix><UUID>.json` into the app's `Documents` directory, verify read-back, and publish an empty `.ready` marker. `SensorReplay.receiveNext()` atomically renames `.ready` → `.claim`, validates the entire document in memory, and cleans up `.json`, `.ready`, and `.claim` on both success and failure.
- **Prefix compatibility**: Accepts both `GestureHubReplay-` (default) and `MacPilotReplay-`.
- **Fail-closed validation**: Rejects any malformed timeline upfront (`version == 1`, ≤ 16 MiB, `1...100_000` events, monotonic `0...86_400_000` ms offsets, strict per-channel bounds).

## SwiftPM Integration

### `Package.swift`

```swift
dependencies: [
    .package(url: "https://github.com/Froloth/SensorReplay.git", from: "2.3.0"),
],
targets: [
    .target(
        name: "MyApp",
        dependencies: [
            .product(name: "SensorReplay", package: "SensorReplay"),
        ]
    ),
]
```

> **Xcode projects**: Add `https://github.com/Froloth/SensorReplay.git` in **File ▸ Add Package Dependencies…** and embed `SensorReplay` (**Embed & Sign**) in your Debug/Test target.

### Consuming Staged Timelines in Your App

```swift
#if DEBUG
import SensorReplay

@MainActor
func startSensorReplayLoop() {
    Task {
        while !Task.isCancelled {
            let (id, replay) = try await SensorReplay.receiveNext()
            print("Replaying fixture \(id) (\(replay.events.count) events)")

            try await replay.play { event in
                switch event.input {
                case .motion(let motion):
                    // motion.accelerationG (x, y, z), motion.rotationRate (x, y, z), motion.steps
                    feedMotionSample(motion)

                case .workout(let workout):
                    // workout.heartRateBPM, distanceMeters, activeEnergyKcal, cadenceSPM, phase
                    feedWorkoutMetrics(workout)

                case .location(let loc):
                    let clLocation: CLLocation = loc.location(at: Date())
                    feedLocation(clLocation)

                case .microphone(let mic):
                    let pcmBuffer: AVAudioPCMBuffer = try mic.buffer()
                    feedAudioBuffer(pcmBuffer)

                case .camera(let cam):
                    let cgImage: CGImage = try cam.image()
                    feedCameraFrame(cgImage)
                }
            }
        }
    }
}
#endif
```

## Timeline v1 Format & Channels

A timeline is a UTF-8 JSON object (`version: 1`) up to **16 MiB** containing **1 to 100,000** events ordered by non-decreasing `offsetMs` (`0...86_400_000`, up to 24 hours). Each event specifies `offsetMs` and **exactly one** sensor payload key:

| Channel | Payload Fields | Helper & Validation Rules |
| --- | --- | --- |
| `motion` | `accelerationG?: {x,y,z}`, `rotationRate?: {x,y,z}`, `steps?: Int` | At least one field present; `steps >= 0` |
| `workout` | `heartRateBPM?`, `distanceMeters?`, `activeEnergyKcal?`, `cadenceSPM?`, `phase?` | Finite metrics `>= 0`; `phase` in `"running"`, `"paused"`, `"ended"` |
| `location` | `latitude`, `longitude`, `altitudeMeters?`, `horizontalAccuracyMeters?`, `verticalAccuracyMeters?`, `speedMPS?`, `courseDegrees?` | `location(at: Date) -> CLLocation`; lat `-90...90`, lon `-180...180`, course `0..<360`, speed/accuracy `>= 0` |
| `microphone` | `sampleRate: Int`, `pcmS16LE: Data` (Base64) | `buffer() throws -> AVAudioPCMBuffer`; mono 16-bit little-endian PCM, `8000...192000` Hz, non-empty even byte count |
| `camera` | `imageData: Data` (Base64 PNG or JPEG) | `image() throws -> CGImage`; PNG or JPEG, `1...8192` px per side, `<= 16` MP (`16,777,216` px) |

### Example Timeline (`fixture.json`)

```json
{
  "version": 1,
  "events": [
    { "offsetMs": 0, "motion": { "steps": 12, "accelerationG": { "x": 0.02, "y": -0.98, "z": 0.11 } } },
    { "offsetMs": 250, "workout": { "heartRateBPM": 142.0, "cadenceSPM": 172.0, "phase": "running" } },
    { "offsetMs": 500, "location": { "latitude": 37.5665, "longitude": 126.9780, "speedMPS": 3.4 } },
    { "offsetMs": 1000, "workout": { "phase": "ended" } }
  ]
}
```

### Staging from Host (`gesturectl` / MCP v2)

```bash
# Stage onto a booted Simulator app
gesturectl sensor-replay --app com.example.MyApp --file fixture.json

# Stage onto an allowed physical iPhone / iPad / Apple Watch
gesturectl physical sensor-replay --device <DEVICE-UUID> --app com.example.MyApp --file fixture.json
```

---

## 🇰🇷 한국어 안내

`SensorReplay`는 iOS 17+, watchOS 10+, macOS 14+ 디버그·테스트 빌드에 내장(**Embed & Sign**)하여 시뮬레이터와 실기기에서 5채널 센서 타임라인(`motion`, `workout`, `location`, `microphone`, `camera`)을 결정론적으로 재생하는 **무의존성 독립 Swift 패키지**입니다.

### 핵심 특징

- **완전한 독립 패키지**: macOS 전용 `GestureKit`이나 `GestureHub`에 전혀 의존하지 않으며 Apple 기본 프레임워크(`Foundation`, `CoreLocation`, `AVFAudio`, `ImageIO`)만 링크합니다.
- **원자적 스테이징 및 자동 정리**: 호스트 도구(`gesturectl sensor-replay`, MCP v2 `app`·`physical`의 `sensor_replay`, `mac-pilot`)가 앱 `Documents` 폴더에 `<접두사><UUID>.json`을 기록·대조 검증한 뒤 `.ready` 마커를 생성하면, `SensorReplay.receiveNext()`가 `.ready` → `.claim` 원자적 이름 변경으로 선점하여 디코딩하고 성공·실패 여부와 관계없이 스테이징 파일과 마커를 즉시 삭제합니다.
- **접두사 호환**: `GestureHubReplay-`(기본값)와 `MacPilotReplay-`를 모두 자동 인식합니다.
- **`ContinuousClock` 기반 정밀 재생**: `@MainActor replay.play { event in ... }`가 단조 증가 `offsetMs`(`0...86_400_000`ms, 최대 24시간, 최대 100,000개 이벤트, 최대 16MiB)에 맞춰 이벤트를 순서대로 전달합니다.

### 테스트 실행

```bash
swift test
```

---

## License / 라이선스

`SensorReplay` is open-source software licensed under the **[GNU General Public License v3.0 (GPL-3.0)](LICENSE)**, consistent with the entire GestureHub multi-repository suite (`GestureHub`, `GestureKit`, `GestureStageKit`, `SensorReplay`).

- Upstream MIT copyright and permission notices (`oozoofrog and GestureHub contributors`, `BrickleRex`) are preserved verbatim in **[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)** in accordance with MIT and GPL-3.0 §7.
- If you embed `SensorReplay` only during internal testing or development of a non-GPL application, isolate the dependency to a dedicated Debug configuration or test target so `SensorReplay` is not linked or conveyed in proprietary distribution builds.
