OneWoW 설치와 사용에 대한 흔한 질문입니다. 커뮤니티 지원에서 나온 항목이 더 생기면 여기에 추가됩니다.

## 설치와 폴더

### `OneWoW_*` 폴더를 전부 넣어야 하나요?

아니요. 필수인 **OneWoW**와 원하는 선택 기능만 설치하세요. [설치](Install)를 보세요.

### Catalog나 AltTracker가 비어 보여요

이 기능은 부가 데이터 폴더(`OneWoW_CatDB_*` / `OneWoW_AltTracker_*`)가 있고 활성화되어 있어야 합니다. Catalog 데이터는 CatDB 팩(확장팩별 애드온, 기타, 전문 기술)입니다. **기능 관리**에서 부모 기능을 켜면 부가 데이터도 함께 불러옵니다. [Catalog](Catalog)와 [AltTracker](AltTracker)를 보세요.

### 패키지는 어디서 받나요?

CurseForge 또는 Discord 커뮤니티 봇 zip — 구성은 같습니다. 사이트: [https://onewow.net/](https://onewow.net/).

## 기능 관리

### 모듈을 껐는데도 아직 “있는” 느낌이에요

**기능 관리**에서 끄면 애드온이 **언로드**됩니다. 숨기기만 하는 것이 아닙니다. 그래도 보이면, 캐릭터 선택 AddOns 목록에서만 강제 활성화되어 있지 않은지 확인한 뒤 `/reload`하세요.

### AltTracker 없이 Shopping List를 쓸 수 있나요?

됩니다. 기능 관리에서 Shopping List를 켜세요. AltTracker 허브가 꺼져 있어도 Storage는 부캐/은행 스캔용으로 불러올 수 있습니다. [Shopping List](Shopping-List)를 보세요.

## 검색과 키워드

### 다른 애드온의 지역화된 `#` 키워드가 안 먹어요

OneWoW 키워드는 **영어만**입니다(`#epic`, `#armor`, …). 다른 분류 방언은 Bags **가져오기...**로 가져와 변환하세요. [검색 문법](Bags-Search-Syntax)을 보세요.

### 슬래시 명령이 아무 일도 안 해요

기능이 **설치되고 활성화**되어 있어야 합니다. 목록은 [슬래시 명령](Slash-Commands)을 연 뒤, 기능 관리를 확인하세요.

## 충돌과 도움

### Bags와 기본 가방 / 다른 가방 애드온

실제로 쓸 주 가방 UI는 하나만 켜세요. 아니면 단축키와 창이 겹칩니다. OneWoW Bags는 `/1wbags`로 엽니다([Bags](Bags) 참고).

### 도움은 어디서 받나요?

[https://onewow.net/support/](https://onewow.net/support/)에 채널이 모두 있습니다. 이 사이트의 문서, 이메일, Discord, CurseForge 댓글, GitHub 이슈. 하나만 고르세요. GitHub 위키 UI를 직접 고치기보다 이쪽을 쓰세요.

## 관련

* [설치](Install)
* [시작하기](Getting-Started)
* [슬래시 명령](Slash-Commands)
