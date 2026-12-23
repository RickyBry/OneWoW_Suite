필수인 **OneWoW**와 원하는 선택 `OneWoW_*` 폴더만 설치하세요. 패키지에 있는 모든 애드온을 복사할 필요는 없습니다.

## 패키지 받기

| 출처 | 설명 |
|--------|--------|
| **CurseForge** | 다른 애드온과 같이 설치하고 업데이트합니다 |
| **Discord** | 커뮤니티 봇 명령으로 CurseForge와 같은 구성의 zip을 받습니다 |
| **GitHub** | 이미 저장소를 클론하는 경우에만. 이 페이지는 git을 가르치지 않습니다 |

사이트와 커뮤니티: [https://onewow.net/](https://onewow.net/)

## AddOns에 폴더 넣기

1. zip을 풀면 `OneWoW`, `OneWoW_Bags`, `OneWoW_QoL`처럼 이름이 붙은 폴더가 보여야 합니다. 전체를 한 번 더 감싼 바깥 폴더는 없어야 합니다.
2. 그 폴더들을 다음 위치로 복사합니다:

 ```text
 World of Warcraft\_retail_\Interface\AddOns\
 ```

3. **캐릭터 선택** 화면에서 **AddOns**를 열고 `OneWoW`와 설치한 선택 모듈을 활성화합니다.
4. 접속합니다(이미 월드에 있다면 `/reload`).
5. `/1w`를 입력해 허브를 엽니다.
6. **기능 관리**에서 선택 모듈을 켜거나 끕니다. 기능을 끄면 **언로드**됩니다. 숨기기만 하는 것이 아닙니다.

## 폴더가 의미하는 것

| 종류 | 예 | 설명 |
|------|----------|--------|
| **필수** | `OneWoW` | 코어 허브와 공유 UI |
| **기능 모듈** | `OneWoW_Bags`, `OneWoW_QoL`, `OneWoW_AltTracker`, `OneWoW_Catalog`, `OneWoW_Trackers`, `OneWoW_Notes`, `OneWoW_ShoppingList`, `OneWoW_Mail`, `OneWoW_DirectDeposit` | 기능 관리에서 활성화 |
| **Catalog 데이터** | `OneWoW_CatDB_*` | CatDB 팩 (확장팩별 애드온, 기타, 전문 기술) — Catalog와 함께 활성화 |
| **AltTracker 데이터** | `OneWoW_AltTracker_*` | AltTracker용 부가 데이터 — AltTracker와 함께 활성화 |
| **도구** | `OneWoW_Utility_DevTool` | 선택적 인게임 개발자 검사기 |

기능을 켰는데 비어 보이면, `AddOns` 아래에 부가 데이터 폴더도 있고 활성화되어 있는지 확인하세요.

## 관련

* [시작하기](Getting-Started)
* [FAQ](FAQ)
