# Third-Party Notices / 서드파티 고지

`SensorReplay` is distributed under the **GNU General Public License, version 3 (GPL-3.0)** ([LICENSE](LICENSE)) as part of the open-source GestureHub ecosystem.

Its v1 multi-channel timeline specification, atomic `.ready` / `.claim` staging contract, and `MacPilotReplay-` file prefix compatibility originated from MIT-licensed work in `mac-pilot` / `mac-computer-use` and earlier MIT-licensed releases of `SensorReplay`. In compliance with the MIT License and Section 7 of the GNU General Public License v3.0, the original copyright and permission notices are preserved verbatim below.

---

`SensorReplay`는 오픈소스 GestureHub 생태계의 일부로서 **GNU 일반 공중 사용 허가서 버전 3(GPL-3.0)**([LICENSE](LICENSE))에 따라 배포됩니다.

v1 다채널 센서 타임라인 규격, 원자적 `.ready` / `.claim` 스테이징 규칙 및 `MacPilotReplay-` 파일 접두사 호환 설계는 MIT 라이선스 프로젝트인 `mac-pilot` / `mac-computer-use`와 초기 MIT 라이선스 `SensorReplay` 구현에서 비롯되었습니다. MIT 라이선스 조건 및 GPL-3.0 제7조에 따라 원저작권 고지와 MIT 허가 문구를 아래에 원문 그대로 보존합니다.

## Upstream Attribution / 원저작물 출처

| Component / 구성 | Copyright / 저작권 | Original License / 원 라이선스 |
| --- | --- | --- |
| `SensorReplay` initial SDK & GestureHub integration | `Copyright (c) 2026 oozoofrog and GestureHub contributors` | MIT |
| `mac-computer-use` sensor replay timeline & staging spec | `Copyright (c) 2026 BrickleRex` | MIT |

## Preserved MIT License Notice

```text
MIT License

Copyright (c) 2026 oozoofrog and GestureHub contributors
Copyright (c) 2026 BrickleRex

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## Dependencies / 의존성

`SensorReplay` has zero third-party dependencies. It links only standard Apple system frameworks (`Foundation`, `CoreLocation`, `AVFAudio`, and `ImageIO`).
