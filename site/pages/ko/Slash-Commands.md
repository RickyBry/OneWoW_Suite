OneWoW 스위트의 플레이어용 대화 명령입니다. 해당 애드온이 **설치되고 활성화**되어 있어야 동작합니다([기능 관리](Getting-Started) 참고).

홈 **애드온 카드**에 각 기능의 기본 `/1w…` 명령이 있습니다. 홈의 **명령 옵션**에는 Direct Deposit과 Shopping List 하위 명령이 나옵니다.

디버그와 개발자 전용 명령은 여기 넣지 않았습니다.

## 허브 (OneWoW)

| 명령 | 하는 일 |
|---------|----------------|
| `/1w` | OneWoW 허브 열기/닫기 |

기능 선택기는 언제든 **설정 → 기능 관리**(홈 탭의 링크)에서 다시 엽니다.

## 기능 모듈

| 기능 | 명령 | 하는 일 |
|---------|---------|----------------|
| [Bags](Bags) | `/1wbags` | Bags UI 열기/닫기 |
| [Notes](Notes) | `/1wn` | 허브에서 Notes 열기 |
| [AltTracker](AltTracker) | `/1wat` | 허브에서 AltTracker 열기 |
| [AltTracker](AltTracker) | `/1wat status` | 현재 시즌과 진행도가 추적하는 목록 표시 |
| [Catalog](Catalog) | `/1wcat` | 허브에서 Catalog 열기 |
| [Trackers](Trackers) | `/1wt` | 허브에서 Trackers 열기 |
| [QoL](QoL) | `/1wqol` | 허브에서 QoL 열기 |
| [Shopping List](Shopping-List) | `/1wsl` | 쇼핑 목록 창 열기/닫기 |
| [Mail](Mail) | `/1wmail` | Mail UI 열기/닫기 |
| [Direct Deposit](Direct-Deposit) | `/1wdd` | Direct Deposit 창 열기/닫기 |
| Direct Deposit | `/1wdd deposit` | 수동 입금 시작 |
| Direct Deposit | `/1wdd pause` 또는 `stop` | 진행 중인 입금 중지 |

## 유틸리티

| 기능 | 명령 | 하는 일 |
|---------|---------|----------------|
| [DevTools](DevTool) | `/1wdt` | DevTools 창 열기/닫기 |
| [DevTools](DevTool) | `/1wdt devmode` | 떠 있는 오류 목록 켜기/끄기 |

### Shopping List 추가 인자

| 인자 | 효과 |
|------|--------|
| *(없음)* | 창 열기/닫기 |
| `show` / `hide` | 표시 또는 숨기기 |
| `help` | 도움말 출력 |
| `add <itemID>` | 활성 목록에 그 아이템 추가(수량 1) |

## QoL 모듈 바로가기

**QoL**이 불러와져 있어야 합니다. 일부는 해당 모듈이 켜져 있을 때만 있습니다.

| 명령 | 모듈 | 하는 일 |
|---------|--------|----------------|
| `/bagbar` `/owbb` | Bag Bar | Bag Bar 모듈 켜기/끄기 |
| `/copytext` `/ct` | Copy Text | 커서 아래 UI 텍스트를 복사 대화상자로 가져옴(Copy Text가 켜져 있을 때만) |

## 관련

* [시작하기](Getting-Started)
* [설치](Install)
* [릴리스 노트](Release-Notes)
* [가방 검색 문법](Bags-Search-Syntax) — Bags 검색(및 관련 스위트 검색 UI)에서 쓰는 식이며, 슬래시 명령이 아닙니다
