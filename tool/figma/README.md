# SPRIT iOS 디자인과 색상

[SPRIT의 UI Design 페이지에서 iOS 보드 열기](https://www.figma.com/design/PDFyHgMFTspSERElLHEoNU/SPRIT?node-id=2643-3702)

[1차 적용 화면](https://www.figma.com/design/PDFyHgMFTspSERElLHEoNU/SPRIT?node-id=2645-5358)에서 프로필 조회와 재시도, 기록 추가, 도서 상세의 하단 버튼을 확인할 수 있다.

[2차 공통 버튼과 적용 화면](https://www.figma.com/design/PDFyHgMFTspSERElLHEoNU/SPRIT?node-id=2645-5572)에서 저장·시작, 선택, 보조, 삭제 버튼을 비교할 수 있다. 저장·시작에는 `action/filled`와 `text/onFilled`를 사용한다. 브랜드와 중앙 타이머는 기존 색상을 유지한다. 입력 예시에는 `text/placeholder`를 사용한다.

[기록 추가 개선 시안](https://www.figma.com/design/PDFyHgMFTspSERElLHEoNU/SPRIT?node-id=2645-5770)에는 날짜·시간 선택 전후와 독서 시간 초기화를 담았다. 넓은 주요 버튼은 `action/prominent`에 18pt Medium 흰 글씨를 쓴다. 작은 버튼과 대비 증가 모드에서는 `action/filled`를 유지한다. 독서 시간 초기화 버튼의 배경은 72×30pt이고 터치 영역은 72×44pt다.

[스크롤 헤더](https://www.figma.com/design/PDFyHgMFTspSERElLHEoNU/SPRIT?node-id=2645-5914)에서 상세 화면과 검색 결과의 스크롤 상태를 비교할 수 있다. iOS는 스크롤 영역을 상태 표시줄까지 확장하고 헤더 뒤에서만 흐리게 처리한다.

[홈 헤더와 버튼 서체](https://www.figma.com/design/PDFyHgMFTspSERElLHEoNU/SPRIT?node-id=2645-6049)에서 홈 스크롤 전후를 비교할 수 있다. 로고와 메뉴 뒤는 단색으로 유지하고 헤더 하단을 기준으로 위아래 10pt씩만 흐리게 처리한다. iOS 공통 버튼은 Flutter에 포함된 IBM Plex Sans KR Medium을 사용한다.

[하단 탭 바와 스크롤](https://www.figma.com/design/PDFyHgMFTspSERElLHEoNU/SPRIT?node-id=2645-6197)에서 스크롤 중과 목록 끝을 비교할 수 있다. 캡슐에만 유리 효과를 적용하고 화면 아래까지 콘텐츠를 표시한다. 목록 끝에는 탭 바 높이와 하단 안전 영역만큼 여백을 둔다.

[2차 마무리](https://www.figma.com/design/PDFyHgMFTspSERElLHEoNU/SPRIT?node-id=2645-6369)에 독서 시간 목표, 페이지 목표와 하루 기록을 정리했다. 목표 카드의 라벨과 입력란은 최대 268pt 너비로 함께 가운데에 놓는다. 라벨 시작점에서 94pt 떨어진 곳에 시간 메뉴와 페이지 입력란을 맞추고, 단위는 이 너비 안에 포함한다. 목표를 바꿔도 시작 버튼은 같은 위치에 유지한다. 기록 그래프는 선택한 요일을 강조하고 일별 기록이 없는 날도 선택할 수 있다.

[3차 내 서재와 편집](https://www.figma.com/design/PDFyHgMFTspSERElLHEoNU/SPRIT?node-id=2645-6612)에서 내 서재, 책 상태 메뉴, 표시할 책, 서재 순서 변경, 독후감 수정 화면을 비교할 수 있다. 책 한 권의 상태는 메뉴에서 바로 바뀐다. 필터와 순서, 독후감은 완료를 눌러 저장한다.

[4차 검색과 소셜](https://www.figma.com/design/PDFyHgMFTspSERElLHEoNU/SPRIT?node-id=2645-7010)에는 검색 전과 결과 없음, 도서 상세, 사용자 검색, 팔로잉 관리, 마감된 퀘스트가 있다. 팔로잉 버튼은 관리 메뉴를 열고 퀘스트는 모집 상태에 따라 하단 동작을 구분한다.

[5차 설정과 계정](https://www.figma.com/design/PDFyHgMFTspSERElLHEoNU/SPRIT?node-id=2645-7234)에서 알림 설정, 독서 시간, 문구 선택, 회원정보, 닉네임 변경, 로그아웃 확인 화면을 비교할 수 있다. 스위치는 즉시 저장하고 시간과 문구는 적용 버튼으로 저장한다. 전체 선택과 개별 선택 모두 100자 이내의 문구에 적용한다.

UI를 바꿀 때는 보드의 해당 시안을 먼저 수정한다. 01은 현재 화면, 02~05는 개선 시안, 06은 공통 컨트롤과 색상이다. 실제 앱에서 구현을 확인한 뒤 현재 화면에도 반영한다. 원본 프레임은 비교용으로 유지한다.

## 색상 반영

1. Figma의 로컬 변수 컬렉션 `SPRIT · iOS 27`에서 `Light` 값을 수정한다. 색상표의 색상 견본은 변수에 연결되어 있다. 옆에 적힌 HEX와 대비 수치는 설명 텍스트라서 변경 시 함께 갱신한다.
2. Figma 데스크톱의 개발 플러그인 `SPRIT · iOS Colors`에서 **JSON 내보내기**를 선택한다. 이 플러그인은 네트워크를 사용하지 않는다.
3. 프로젝트 루트에서 내보낸 파일 경로로 아래 명령을 실행한다.

```sh
node tool/figma/sync.mjs --import ~/Downloads/sprit-colors.json
node tool/figma/sync.mjs --check
```

가져오기는 `tool/figma/colors.json`과 `lib/common/ui/color_set.dart`의 생성 영역을 갱신한다. 예를 들어 `text/secondary`는 `ColorSet.textSecondary`가 된다. 기존 공용 상수와 `GrassColor`는 유지한다. iOS 전용 색상은 플랫폼을 구분하는 위치에서 적용한다. 네이티브 뷰 생성 시 전달하는 색은 앱을 다시 실행해 확인한다.

`--check`는 저장소의 JSON과 Dart 값이 일치하는지, 지정한 텍스트와 배경 조합의 대비가 4.5 이상인지 검사한다. 넓은 버튼의 `action/prominent`는 별도로 3.0 이상을 검사한다. 흰 글씨와의 대비는 3.09로 일반 텍스트의 4.5에 미치지 않는다. Figma를 실시간으로 조회하지 않는다. 내보내기는 등록된 이름의 불투명 단색만 지원한다. 새 역할이 필요하면 Figma와 JSON에 이름을 추가하고 플러그인을 다시 빌드한다.

## 로컬 플러그인 준비

처음 설치하거나 Flutter의 build 디렉터리를 정리했다면 프로젝트 루트에서 `node tool/figma/sync.mjs`를 실행한다. 처음에는 Figma 데스크톱에서 **Plugins → Development → Import plugin from manifest**로 `build/sprit-design/manifest.json`을 선택한다.

일반 빌드는 내보내기 전용이다. `design.js`와 `--design`은 보드 최초 생성에 사용한 코드다. 이후 편집한 보드와 레이어는 Figma에서 관리하며 일반적인 색상 변경에는 이 옵션을 사용하지 않는다.

## 실시간 독서와 위젯

[07 · 실시간 독서와 위젯](https://www.figma.com/design/PDFyHgMFTspSERElLHEoNU/SPRIT?node-id=2651-7471)은 Dynamic Island, 잠금 화면, 소형·중형 홈 화면 위젯 시안이다. 최초 생성에는 `node tool/figma/sync.mjs --widgets`로 빌드하고 SPRIT의 UI Design 페이지에서 플러그인을 실행한다. 같은 이름의 보드가 있으면 선택만 한다. 실행 후 `node tool/figma/sync.mjs`로 색상 내보내기 모드로 복구한다.

## 모달과 작성 버튼

[08 · 모달과 작성 버튼](https://www.figma.com/design/PDFyHgMFTspSERElLHEoNU/SPRIT?node-id=2651-7616)에서 독서 종료 기본 상태와 대비 증가 상태, 문구·독후감 작성 버튼을 비교할 수 있다. 기존 보드는 그대로 두고 이 시안부터 다음 규칙을 적용한다.

- iOS 모달은 반경 22pt, 좌우와 하단 여백 12pt, 버튼 반경 10pt를 사용한다. 두 버튼은 간격 10pt를 제외한 폭을 나눠 쓴다. 화면 하단에 붙는 시트는 위쪽만 둥글게 처리한다.
- 모달의 주요 버튼과 슬라이더, 스위치에는 `action/prominent`를 사용한다. 대비 증가 설정에서는 함께 `action/filled`로 바뀐다. 주요 버튼은 18pt Medium 흰 글씨를 유지한다. 취소와 삭제는 기존 보조·삭제 색상을 유지한다.
- 문구와 독후감 작성 버튼은 흰 바탕에 글자와 아이콘 모두 `text/action`을 사용한다. 높이는 40pt, 터치 영역은 44pt다.

최초 생성은 `node tool/figma/sync.mjs --modals`로 빌드하고 UI Design 페이지에서 실행한다. 같은 이름의 보드가 있으면 선택만 한다. 실행 후 `node tool/figma/sync.mjs`로 색상 내보내기 모드로 복구한다.

## 입력창과 목록

[09 · 입력창과 목록](https://www.figma.com/design/PDFyHgMFTspSERElLHEoNU/SPRIT?node-id=2655-4710)에 기본·포커스 입력창과 서재 정렬, 기록과 소셜 상태를 정리했다. 일반 입력창과 여러 줄 편집기의 반경은 12pt, 가운데 정렬한 페이지 입력은 10pt다. 배경은 `surface/canvas`, 기본 테두리는 `border/subtle`, 입력 중에는 `action/primary`를 사용한다. 시스템 검색창과 알림은 기존 모양을 유지한다.

최초 생성 시 `node tool/figma/sync.mjs --inputs`로 빌드하고 UI Design 페이지에서 실행한다. 작업 후 `node tool/figma/sync.mjs`로 색상 내보내기 모드로 복구한다.

## 모달 버튼

[10 · 모달 버튼](https://www.figma.com/design/PDFyHgMFTspSERElLHEoNU/SPRIT?node-id=2655-4802)에서 세 유형을 비교할 수 있다. 08의 모서리와 여백은 유지한다.

- 작업 선택에는 연한 배경을 사용한다. 도서 삭제는 `surface/remove`와 `text/remove`, 독서 시작은 `surface/choice`와 `text/choice`를 쓴다. 대비 증가 시 글자만 각각 `action/destructive`, `text/action`으로 바꾼다.
- 일반 확인에는 회색 취소와 `action/prominent`를 쓴다. 대비 증가 시 `action/filled`로 전환한다.
- 도서 삭제, 문구 삭제, 기록을 저장하지 않고 중지하는 최종 단계에는 회색 취소와 `action/destructive`를 쓴다. 단일 안내와 시스템 입력창은 UIKit 기본 스타일을 유지한다.

최초 생성 시 `node tool/figma/sync.mjs --choices`로 빌드하고 UI Design 페이지에서 실행한다. 선택 버튼용 변수 4개만 추가하며 기존 변수는 덮어쓰지 않는다. 실행 후 `node tool/figma/sync.mjs`로 내보내기 모드로 복구한다.
