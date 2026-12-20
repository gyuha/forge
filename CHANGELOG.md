# Changelog

## [0.9.16] - 2026-12-20

### Added
- **후속 후보를 주제별 후속 묶음으로 관리하고, 묶음 하나를 계획 하나로 진행한다.** 후보 마커 끝에 선택 필드 `| bundle: <이름>`을 붙인다. 묶음이 없는 후보는 예전 6필드 그대로 써서 기존 원장은 바뀌지 않는다. 후보를 기록하는 단계가 원장에 이미 있는 open 묶음 이름을 먼저 재사용해 붙이고, 1건짜리 묶음은 만들지 않는다. `fg-ask`를 묶음 이름으로 시작하면 그 묶음의 open 후보를 계획 하나로 그릴링하고, 계획에 적힌 후보만 한꺼번에 `taken`이 된다(그릴링에서 뺀 후보는 open으로 남음). ADR `261220-152351`.
- `forge-followups`에 `group --bundle <이름|-> --id …` 명령과 `add --bundle`을 더했다. `take`·`dismiss`는 `--id`를 여러 번 받아 전부 되거나 하나도 안 되게 처리한다.
- `fg-status` 요약 끝에 `followups: open N — <묶음> <수> · … · unbundled <수>` 줄을 더했고, `--json` 후보 객체에 `bundle`(없으면 `null`)을 더했다(`schemaVersion`은 1 유지).

### Changed
- `fg-merge`가 브랜치 통합에서 task 번호를 다시 매겨도 묶음을 유지하고, 잘못된 묶음 이름은 아무것도 바꾸지 않고 거부한다.
- 계획의 `followup-id` 마커를 반복할 수 있게 했다(묶음은 후보마다 한 줄).

### 호환성
- 묶음이 붙은 원장 줄은 **0.9.15 이하 플러그인이 `malformed followup marker`로 거부한다.** 원장은 git으로 공유되므로, 묶음을 쓰기 전에 함께 쓰는 사람 모두 0.9.16으로 갱신해야 한다.

## [0.9.15] - 2026-12-15

### Removed
- **`fg-map` 스킬을 은퇴시켰다 (스킬 25 → 24개).** 0.9.14에서 자동 연결을 끊은 데 이어 스킬 자체를 없앴다. 근거: 두 리포 측정에서 지도가 계획 품질을 높이지 못했고(ADR `261212-154635`), 이 리포에서도 사람이 지도를 직접 연 적이 없으며 `fg-agents`·`fg-rules` 쪽 실사용도 없었다. 지도의 `CONVENTIONS`·`CONCERNS`가 주는 규약·함정 효과는 **재지 않았다** — 은퇴 근거는 "효과 없음"의 측정이 아니라 쓰이지 않는 스킬의 유지 비용이다(같은 ADR의 2026-12-14 개정).
- **기존 사용자 안내:** 이전 버전이 만든 `.forge/codebase/`는 더 이상 어떤 스킬도 읽거나 갱신하지 않는다. forge는 이 폴더와 `.gitignore`를 건드리지 않으므로, 필요 없으면 폴더와 `.gitignore`의 `!.forge/codebase/` 줄을 직접 지우면 된다. 구조 개요가 필요하면 에이전트에게 코드베이스를 직접 읽게 하면 된다.
- 전역 예외(브랜치와 무관하게 항상 최상위 `.forge/`에 두는 경로)에서 `.forge/codebase/`를 뺐다. 남은 전역 예외는 `config.json`·`rules/`·`showme/`·`monitor/`·`verify/` 다섯이다.

### Changed
- **`fg-agents`·`fg-rules`가 지도를 연료로 읽지 않고 코드베이스를 직접 탐색한다.** `fg-ask`의 "지도는 요청할 때만 읽는다" 불릿은 삭제했고, 대신 `skills/fg-run/FORGE-ROOT.md`가 "남은 `.forge/codebase/`는 연료가 아니다 — 사용자가 직접 가리키지 않는 한 읽지 않는다"를 한 곳에서 정한다.
- 핸드오프 표 적용 지점이 16곳에서 15곳이 됐다. 매니페스트 설명·README(ko/en)·문서 사이트(ko/en)·랜딩 페이지의 스킬 수와 카탈로그를 맞췄고, README와 `docs/skills`·`docs/state-contract`에 은퇴 고지를 넣었다.
- fg-map 내부 동작만 다루던 ADR 둘(`260801-020258` 증분 Update · `260831-133358` 완결성 표기)을 `.forge/adr/retired/`로 옮겼다. `0001`·`0011`·`0013`·`0014`·`0024`·`260801-223500`에는 날짜 단 메모를 달았다(결정 자체는 유지 — graphify 나란히 쓰기는 그대로 유효).

## [0.9.14] - 2026-12-14

### Changed
- **`fg-ask`가 그릴링 전에 코드베이스 지도(`.forge/codebase/`)를 기본으로 읽지 않는다.** 사용자가 요청하거나 지도를 가리킬 때만 읽고, 그때 지도가 몇 커밋 뒤처졌는지 한 줄로 알린다. `fg-done`도 봉인 뒤 `fg-map` 재실행을 권하지 않는다. `fg-map`은 요청할 때 읽는 구조 개요로 남는다. 근거는 측정이다(ADR `261212-154635`): 두 리포에서 과거 커밋 8건씩을 지도 유/무로 다시 풀게 했을 때 파일 재현율 차이가 +2.2pp·+6.0pp, 토큰은 1.03배·1.09배로 사전에 정한 기준(+10pp 또는 토큰 −20%)에 못 미쳤고, 지도를 받은 쪽도 리포를 다시 탐색했다. 한계: 파일 재현율만 쟀고(그릴링 품질·규약 준수는 미측정) 리포당 8건이다.
- README(ko/en)·`docs/skills.md`(ko/en)·랜딩 페이지·매니페스트 설명에서 "지도가 코드 재탐색을 줄인다"는 주장을 뺐다. ADR 0013·0014·`260801-223500`에는 전제가 약해졌다는 날짜 표기를 덧붙였다(결정 자체는 유지).

## [0.9.13] - 2026-12-11

### Added
- **`tdd` 설정이 `"auto"`를 받는다.** `fg-config tdd auto`(또는 "TDD 자동")로 두면 `fg-ask`가 작업마다 "TDD로?"를 묻지 않고, 물었다면 추천했을 답을 골라 진행 중 그릴링 질문 안에 이유와 함께 한 줄로 알린다(사용자가 뒤집을 수 있음). plan 마커는 여전히 `on|off`만 담아 statusline·plan-lint 등 스크립트는 불변이다. `true`/`false`는 종전대로 묻고 키가 없으면 `false`. `fg-loop`도 `auto`면 작업마다 같은 판정으로 기록한다. ADR-0008 개정.

## [0.9.12] - 2026-11-04

### Fixed
- **ADR가 기록은 잘 되는데 상기가 약하던 문제를 고쳤다.** `fg-ask`는 ADR을 회고 항목 안에서만 읽어 관련 회고가 없으면 ADR도 읽지 않았고, 계획이 기존 결정과 모순돼도 맞서지 않았으며, `fg-quick`과 생성된 fix-forward plan은 ADR을 아예 읽지 않았다. 이제 `fg-ask`는 모든 경로에서 읽기 오버레이의 활성 ADR을 제목+Status만으로 한 번 훑고(회고 유무와 무관), 계획이나 답이 현재 결정과 모순되면 즉시 근거를 대고 대체·수정·계획 조정 중 하나를 고르게 한다. `fg-quick`도 같은 훑기를 하고 모순이면 `fg-ask`로 bail한다. 생성된 fix-forward plan은 Related ADRs를 채우고, 대화형 생산자는 묻고, `fg-loop`는 `fork (ADR conflict — <id>)` 벽에서 멈추며(제자리 수리 포함), `fg-run`은 Related ADRs를 서브에이전트에 넘긴다.
- **ADR 대체 관계가 양방향으로 기록된다.** Status는 제목 바로 아래 `## Status` 절이고(절이 없으면 accepted), 새 ADR이 기존 ADR을 전부 또는 일부 대체하면 같은 쓰기에서 옛 ADR의 Status도 `superseded by ADR <id>` / `accepted (partly superseded by ADR <id>: <부분>)`로 갱신한다. "ADR와 모순"의 정의와 Status 읽는 법을 `ADR-FORMAT.md` 한 곳에 두고 `fg-ask`·`fg-agenda`·`fg-done`·`fg-learn`·`fg-cleanup`이 참조한다. 소급 대체 참조를 ADR 0002·0008·0014·0026·261010-230950에 채웠다.
- **ADR 조회가 ID 형식에 중립이 됐다.** `fg-run`·`fg-done`·`fg-cleanup`·`RETRO-FORMAT.md`가 `NNNN`을 가정하지 않는다. `forge-merge`는 ADR `<id>` 백틱 인용을 함께 재작성하고 `ADR-<id>` 경계 버그(`<id>a` → `<id>aa` 이중 증가)를 고쳤으며, `forge-doctor` B14는 읽기 오버레이를 정규 경로 중복 제거와 함께 훑는다. 동작·패리티 테스트를 추가했다.

### Changed
- **ADR-0026(fg-next 회고→봉인 자동 연쇄)을 은퇴시켰다.** 회고가 봉인에 흡수돼(ADR `261024-191024`) 연쇄 자체가 사라졌으므로 `.forge/adr/retired/`로 옮겼고, CHANGELOG의 경로 링크도 그 위치를 가리킨다. `fg-cleanup` 문서의 ADR 파일명을 `<id>-slug.md`로, 마킹 문구를 `## Status` 기준으로 맞췄다.

## [0.9.11] - 2026-11-02

### Fixed
- **fg-loop가 `## Tasks` 멤버 plan이 미실행으로 남아 있는데 goal 충족을 선언하던 문제를 고쳤다.** goal 충족 판정이 "백로그에 태스크가 남았나" 확인보다 먼저 일어나, 루프가 멤버를 남긴 채 닫히고 `loop.md`가 삭제된 뒤 멤버를 `fg-run`에 넘겼다 — 정지 체크의 감독 없이 실행되는 경로였다. 이제 §2 정지 조건이 명시적 선착순으로 평가된다: blocked-health → (체크 전부 통과 시) 낡은 `generated-by: fg-loop` 멤버를 폐기하고 누적 `discarded:` 원장 줄에 기록 → 미실행 멤버가 있으면 계속 주행 → goal 충족. goal 충족 핸드오프는 다시 단일 케이스이며, `loop.md`를 삭제하기 전에 봉인된 멤버의 `done/` 경로를 forge-slug 정확 일치로 찾고(일치가 없으면 경로를 지어내지 않는다) 자동 회고 건수를 봉인된 `STATUS.md`의 `retro:` 경로로 센다(fg-learn과 동일, 접미 글롭 대신). 순서도·`/goal` 정지 목록·Document impact·INQUIRY 원장 템플릿·`HANDOFF.md`·`docs/skills.md`(ko/en) fg-loop 행도 함께 맞췄다.

## [0.9.10] - 2026-10-30

### Fixed
- **fg-loop goal 충족 핸드오프가 0.9.9의 "모든 태스크는 이미 봉인돼 있다"는 전제를 바로잡았다.** goal이 충족돼도 루프 멤버 plan이 `backlog/`에 미실행으로 남아 있을 수 있어 그 주장은 거짓이었다. 이제 미실행 멤버가 있으면 다음 단계는 `fg-run`(대안 `fg-drop`)이고, 없으면 프로젝트의 `verify-<app>` 스킬이나 봉인된 plan의 DoD로 결과를 직접 확인하는 것이며 대안은 `fg-ask` 수정 작업이다. fg-learn 안내는 핸드오프 표 아래로 옮겨졌고 멤버 태스크에 자동 회고 로그(첫 줄 `<!-- auto-retro: … -->` 표식)가 있을 때만 붙으며, 건수는 `loop.md`를 삭제하기 전에 센다.

## [0.9.9] - 2026-10-28

### Changed
- **fg-loop goal 충족 핸드오프가 fg-learn 대신 "결과 직접 확인"을 다음 단계로 안내한다.** 모든 태스크는 이미 봉인돼 있으므로 다음 단계는 사용자가 실제 사용 경로로 결과를 확인하는 일이고, 대안은 문제 시 `/forge:fg-ask` 수정 작업이다. fg-learn 일괄 승급은 이 루프가 자동 회고 로그를 남겼을 때만 건수와 함께 선택 대안으로 붙는다 — 미뤄 둔 승급을 다음 단계로 내면 루프가 남긴 오류처럼 읽혔다.

## [0.9.8] - 2026-10-26

### Added
- **`fg-verify` — 앱을 사용자처럼 띄우고 조작해 동작을 증명하는 프로젝트 전용 검증 스킬(`verify-<app>`)을 만들고 갱신하는 명령.** 리포를 먼저 조사해 기동·건강 점검·기능 구동·증거·정리 절과 기능 지도를 생성하고, 기능 하나를 실제로 끝까지 구동해 증명한다. 이미 있으면 소스와 실구동으로 재점검해 clean·changed·blocked로 판정하거나 다른 표면용으로 새로 만든다. 스킬은 `.claude/skills/verify-<app>/`(커밋), 증거는 자체-ignore 전역 예외 `.forge/verify/<run>/<시각>/`에 남는다. pstack(MIT) 개념 각색(ADR `261025-090138`). 스킬이 25개가 됐다.
- **UAT가 검증 스킬을 구동한다.** fg-ask가 계획 DoD에 증명할 기능 지도 항목(`verify-<app>: features/<기능>.md`)을 지목하고, fg-run UAT가 그 항목을 스킬 파일대로 구동해 증거 경로를 `verified:`에 남긴다. 기동·Doctor를 통과하지 못하면 `failed`가 아니라 `pending`(무인 주행에선 검증 불가 벽)이다.
- **항상-on `Evidence and candor` 규율.** 25개 스킬 전부가 코드·상태·결과에 대한 주장에 근거나 측정/추론/추측 라벨을 달고, 동의를 기본값으로 두지 않는다. 대화뿐 아니라 스킬이 쓰는 문서에도 적용된다. fg-doctor B17이 `scripts/*.rule.txt` 전부를 대조한다(ADR `261025-005131`).
- **버그 수정·리팩터 플레이북.** `<!-- playbook: bug-fix|refactor -->` 계획은 영속 회귀 체크(`eval`) 또는 동작 고정 슬라이스(`pin`)를 지목하거나 사유와 함께 생략해야 하고, 계획 린트가 이를 강제한다(ADR `261025-005132`).

### Changed
- 핸드오프 표 적용 지점이 16곳(fg-verify 포함)이 됐다.

## [0.9.7] - 2026-10-24

### Added
- **`fg-monitor` — 현재 Claude 세션의 작업·에이전트를 보는 읽기 전용 웹 대시보드.** Node 22+ 서버와 관측 훅으로 동작하고, 기본은 localhost이며 `on --host 0.0.0.0`일 때만 외부에 연다. 첫 실행에서 관측 기록의 보관 여부(`monitorRetention`)를 묻는다. macOS·Linux·Windows CI(`monitor-check.yml`)로 검증한다(#24).
- **`fg-rules` — 근거 있는 규칙 후보를 검토해 채택한 것만 `.forge/rules/`에 저장하는 스킬.** 기존 프로젝트 지침에서 읽도록 연결한다(#23).
- **후속 후보 원장 `.forge/followups.md`와 `forge-status --json`.** 모든 봉인 경로가 후속 후보를 고정 ID로 남기고, fg-ask가 채택하면 taken으로 바꾼다(#22).
- **계획 린트 `forge-plan-lint.sh`/`.js`.** fg-ask가 저장 직후, fg-run이 실행 직전에 계획 구조(slug·슬라이스·depends·마커·fix-forward `eval` 마커)를 검사하며, 오류가 있으면 실행하지 않는다.

### Changed
- **루프가 3단계(질의·계획 → 실행 → 완료)가 됐다.** 별도 회고 단계를 없애고 fg-done이 봉인할 때 회고 필요 여부를 판정한다. 기계 신호(계획과 달라진 슬라이스 `⚠`·`## Failed attempts`/`fix-rounds`·`review.md`의 `disposition: accepted`·`## Rulings`)가 있으면 회고 로그를 반드시 쓰고, 없으면 기본은 건너뛰기다. 승급은 대화형 봉인에서만 한 번 묻고, 무인 봉인은 첫 줄 `<!-- auto-retro -->` 로그를 남겨 fg-learn으로 미룬다(ADR `261024-191024`).
- **fg-learn은 루프 밖 일괄 승급 유틸리티가 됐다.** 후보는 날짜가 아니라 표식으로 고른다(`judged:` 없는 건너뛰기, `auto-retro`·`promotion-pending` 표식, `retro: pending`).
- statusline 파이프라인은 `ask → run → done`이고, 상태 표는 검증을 마치고 fg-done만 남은 작업을 `done`, 끝난 작업을 `done ✔`로 표시한다. 대기 묶음 표기는 "완료 대기"(`awaiting done`)다.
- 계획을 실행하는 동안 무인 주행이 대신 내린 결정은 run.md `## Rulings`에, UAT 실패 이력은 `## Failed attempts`와 STATUS `fix-rounds`에 남긴다. 실패가 2회를 넘으면 핸드오프가 fg-debug·fg-ask를 권한다.

### Fixed
- 봉인 스크립트가 회고 신호가 있는데도 `--skip-retro`를 받아들이던 문제 — 이제 exit 4로 거부하고, 건너뛰기는 `retro: skipped (judged: <사유>)`로 기록한다.
- 계획 린트가 슬라이스 설명용 소제목(`### S3 …`)을 중복 슬라이스(E3)로 오탐하던 문제.
- 봉인 스크립트가 exit 6(파일 작업 실패)로 멈췄을 때 회고 로그를 지우던 안내, 승급을 반영하기 전에 기록하던 순서를 바로잡았다.
- fg-doctor가 Node 전용 모니터 스크립트를 짝 없는 트윈(B15)으로 잡던 문제.

## [0.9.6] - 2026-10-10

### Added
- **`fg-loop all <목표>`로 회고까지 남기는 루프를 돌린다** — 기본 fg-loop는 검증을 통과한 작업마다 회고를 건너뛰고 봉인한다. `all`로 시작하면 작업마다 봉인 직전에 그 작업의 plan·run·수리 기록만으로 회고 로그를 자동으로 써서(첫 줄 `<!-- auto-retro: fg-loop all -->`) 봉인한다. 모드는 `loop.md`의 `retro: auto`에 기록돼, 벽에서 멈췄다가 `/fg-loop`만 쳐서 재개해도 유지된다. 자동 회고는 CONTEXT·ADR 승급을 하지도 제안하지도 않고, 봉인 STATUS에 "자동, 승급 미검토"를 남겨 fg-learn 일괄 승급의 후보가 된다(ADR `261010-230950`).
- 글로서리에 **자동 회고 (auto retro)** 용어를 추가했다.

### Changed
- fg-learn 일괄 승급이 `auto-retro` 표시가 붙은 작업도 후보로 잡고, 사람이 검토하면 표시를 지운다. `RETRO-FORMAT.md`에 자동 회고 규칙을 추가했다.
- fg-status의 goal 루프 한 줄 보고에 `auto retro` 모드를 표시한다.
- "fg-loop는 회고를 항상 건너뛴다"고 적던 문서(CLAUDE.md·README 한/영·docs의 skills·state-contract 한/영·매니페스트 설명)를 `all` 예외에 맞게 고쳤다.

## [0.9.5] - 2026-10-06

### Added
- **`fg-merge to [<대상>]` 모드를 추가한다** — 작업을 끝낸 **feature 브랜치에서** 실행하면 작업 커밋 → 기본 브랜치 checkout → `git merge` → forge 기록 통합 → 통합 커밋을 한 번에 잇는다. 기존 두 모드는 기본 브랜치에 서서 다른 브랜치를 끌어오는 방향이라 feature 브랜치에서 부르면 멈췄다. 확인은 첫 커밋 직전 1회만 받고(커밋될 파일·untracked 구분·메시지 초안·머지 방향·로컬 main 뒤처짐 경고), push와 브랜치 삭제는 하지 않는다. 실패하면 그 자리에서 멈추고 같은 명령으로 재개된다. 세 모드 중 유일하게 커밋하는 모드이며, 나머지 두 모드는 여전히 통합을 커밋하지 않는다(ADR `261006-102435`).
- **`forge-merge.sh`/`.js`에 `--gate-only` 플래그를 추가한다** — 브랜치 루트를 해석하고 진행 중 작업 게이트(exit 3)만 판정한 뒤 아무것도 옮기지 않는다(`GATE_OK`/exit 0). `to` 모드가 첫 커밋 전에 이를 불러, 미완 forge 작업이 있을 때 main에 merge 커밋이 생기기 전에 멈춘다. 충돌 게이트(exit 4)는 최신 main과 비교해야 해서 건너뛴다. behavior 테스트 9건과 parity 3케이스를 추가했다.

### Changed
- "fg-merge는 커밋하지 않는다 / git을 돌리는 건 `fg-merge <branch>`뿐"이라고 단정하던 문서(CLAUDE.md·README 한/영·docs의 skills·git-workflow 한/영·매니페스트 설명)를 모드별로 범위를 좁혀 고쳤다. git-workflow에 "갈래 C"로 `to` 모드 흐름을 추가했다.

## [0.9.4] - 2026-09-30

### Added
- **`fg-ask` 그릴링 질문 앞에 위치 한 줄(`orientation line`)을 띄운다** — `▸ fg-ask: {작업 제목} · 결정 {N} · 지금: {이 질문의 주제}`. 긴 그릴링에서 무엇이 정해졌고 지금 무엇을 묻는지 놓치는 문제를 고친다. 결정 수나 주제가 바뀔 때만 띄우고(같은 질문의 되묻기엔 생략), 남은 질문 수는 알 수 없으므로 분모를 쓰지 않는다. `eco`와 무관하게 항상 켜지며, 변경은 `Forge integration` 절에만 있어 grilling 원문은 그대로다. i-have-adhd(MIT) 규칙 5의 개념 각색이며, #158 회고대로 실제 불편이 확인된 fg-ask 한 곳에만 적용했다.

## [0.9.3] - 2026-09-18

### Added
- **Pi 기본 호스트 지원을 추가한다** — 기존 22개 `fg-*` 스킬과 `.forge/` 상태 계약을 그대로 로드하며, 별도 확장 없이 대화형 계획·순차 실행·검증·봉인을 지원한다. `hosts/pi/` 어댑터, 영·한 사용 가이드, VitePress 내비게이션, 실제 Pi 0.85.1 로더 기반 검증을 함께 추가했다.
- Codex가 프로젝트 로컬 `issue-triage` 스킬을 탐색할 수 있도록 링크를 추가했다.

### Changed
- 스킬 작성자가 사용자 대면 출력 형식을 선택적으로 문서화할 수 있도록 작성 가이드에 출력 예시 규약을 추가했다.
- 릴리스 게이트가 새 호스트 어댑터와 양언어 지원 문서를 함께 검증하도록 확장했다.

## [0.9.2] - 2026-09-11

### Added
- **`fg-doctor`에 자기참조 검사(B21)를 신설한다** — `skills/*/SKILL.md`에서 `§N` 참조가 §N 절 **안에** 있는 경우를 잡는다. 조건부 분할이 내용을 옮긴 뒤 남긴 빈 포인터의 전형이며, 대상 절은 여전히 **존재**하므로 크기·총량·링크·frontmatter 검사를 전부 통과한다. `.sh`/`.js` 트윈 양쪽에 구현하고 behavior 테스트 3케이스(양성 1 + **음성 2**)로 보증한다. **부분 가드임을 코드 주석과 문서에 명시** — 절을 건너뛰는 오참조는 의미 판단이라 잡지 못하며 그쪽은 `CLAUDE.md`의 2단계 체크리스트가 맡는다.
  - `.sh` 구현이 `awk`를 쓰지 않는 이유도 주석에 남겼다: BSD awk(macOS 기본)에 3인자 `match()`가 없어 awk판이 **모든 입력에서 조용히 0건**을 반환했고, 리포가 실제로 깨끗했기에 정상과 구별되지 않았다. fixture 음성 케이스가 그것을 드러냈다.

### Changed
- **`fg-loop`의 조건부 분할 경계를 "언제 쓰이나" 기준으로 재절단한다.** `## 1. Initial inquiry`가 *신규 goal 전용* 내용과 *주행 시점 규칙*을 함께 담고 있었던 탓에, 분할 시 후자(원장 `×N` 의미론·`waiting` 회계·Reflexion 기록 규칙·`/goal` 드라이브 진입)가 재개 경로에서 도달 불가가 됐다. 네 블록을 `SKILL.md` §2/§3/§4의 의미상 제자리로 되돌려 **재개 경로가 `SKILL.md` 단독으로 완결**되고, `INQUIRY.md`는 처음으로 전부 신규 goal 전용이 된다.
- **`§N` 상호참조 정합을 복구한다** — 이동을 따라가지 않은 참조 15곳을 재지정했다(자기참조 4→1→0 포함). `§1`이 스텁이 된 이상 내용이 사는 곳을 가리켜야 하므로, 질의 시점 선언 항목은 "`INQUIRY.md`에서 선언됨"이라는 출처 표기로 바꿨다.
- **`CLAUDE.md`의 조건부 분할 규율을 재설계한다** — 단위를 "헤딩이 아니라 문단"으로 **정의**하고(빈 줄 구분 최상위 블록 · 코드펜스 1단위 · 목록 최상위 항목별 · blockquote 머리말 1단위), "판단 대신 기계적 테스트"라는 거짓 주장을 **두 단계 체크리스트**(①양방향 참조 열거 ②내용 실재 확인, ②는 판단)로 교체했다.
- 문서 사이트: `SITE_URL` 기반 sitemap 호스트명과 소셜 메타(`transformHead`)를 구성하고 `og-image.png`를 추가한다.

### Fixed
- **무인 주행의 안전 구멍** — 주행이 실패 체크에 `evidence: external`을 **스스로 붙이는 것을 금지**하는 규칙이 `SKILL.md`에 없었다. 그 표식이 붙으면 체크는 실패가 아니고 `replan-round`를 쓰지 않으며 fix-forward 대상도 벽도 아니므로, cap 압박을 받는 주행이 **실패를 무기한 대기로 바꾸는 최소 저항 경로**가 열려 있었다. 금지 문장을 추가했다.
- **`regressed:` 카운터의 규칙이 둘이었다** — 한정(fix-forward일 때만)과 무한정 술어가 연속 문단에 공존해, 무한정 쪽을 따르면 평범한 다중 태스크 간섭에서 tension 벽이 오발한다. 한정 술어로 단일화했다.
- 스텁의 거짓 주장 둘(`INQUIRY.md`가 check-health probe를 소유한다 · "resume preflight는 §2가 소유한다"), 자기 절을 건너뛰라는 자기모순 문장, `INQUIRY.md` 머리말의 "바로 주행으로", dangling 단일-정의 포인터, 콜론↔blockquote 분리, `CLAUDE.md`의 해결 불가 `[[ ]]` 링크.

## [0.9.1] - 2026-09-11

### Changed
- **가장 무거운 스킬 셋의 드문 분기를 조건부 로드 동반 파일로 분리한다.** 기존 `RUN-ALL.md` 패턴을 그대로 적용해, 각 분기의 **진입 조건은 `SKILL.md`에 남기고** 상세는 그 조건이 실제로 성립할 때만 읽는 형제 파일로 옮겼다. **동작은 불변** — 문장을 옮긴 것이지 계약을 바꾼 것이 아니다.
  - `fg-next` 26,253 → 14,576자 (−44%) — `ALL-MODE.md`, `all` 인자를 줄 때만 로드
  - `fg-run` 45,614 → 40,985자 (−10%) — `RECOVERY.md`, 실행중 재진입·파킹 실패 회수·조기 종료일 때만 로드
  - `fg-loop` 62,654 → 45,568자 (−27%) — `INQUIRY.md`, `loop.md`가 없을 때(새 goal 최초 1회)만 로드
  - 공통 경로 합계 **134,521 → 101,129자 (−24.8%)**
- 분할이 끊는 **산문 절 참조**(`§2`, "Autonomy contract above")는 Markdown 링크 검사로 잡히지 않는다. 계약 문구를 고쳐 쓰는 대신, 각 동반 파일 머리말에 `§N`·`step N`·"above"가 `SKILL.md`의 절 번호를 가리키며 그 번호는 분할로 바뀌지 않았음을 명시했다.

## [0.9.0] - 2026-09-10

### Added
- **opencode를 세 번째 호스트로 지원한다.** `hosts/opencode/{interaction,execution,capabilities}.md|json` 어댑터를 신설하고, `core/HOST.md`의 어댑터 선택 규칙이 opencode를 명시적 호스트 메타데이터로만 식별하도록 확장한다(환경변수 부재로 추론하지 않는다 — 미상 호스트가 조용히 명명 호스트로 승격되는 것을 막는다).
- opencode 사용 가이드 `docs/opencode.md`(한글)·`docs/en/opencode.md`(영문)를 추가하고, 9개 capability의 지원 범위 표를 `capabilities.json`과 짝지어 선언한다.
- `npm run release:check`가 호스트 목록을 하드코딩하지 않고 `hosts/` 아래 실재하는 모든 어댑터의 완비 여부를 검사한다 — `hosts/opencode/`도 자동으로 검사 대상이다.

### Changed
- opencode 어댑터의 9개 capability는 전부 `false`다. opencode가 그 일들을 못 한다는 주장이 아니라 계약의 "관측된 것만 `true`" 규칙을 문자 그대로 적용한 결과이며, 모든 `false`에는 정의된 fallback이 있다 — 병렬 위임은 직렬 실행, 선택 메뉴는 번호 텍스트 목록, `fg-next all`·`fg-loop`는 turn-bounded로 동작한다.

### Fixed
- **opencode 설치 안내의 오도 문장을 6곳에서 바로잡는다.** 기존 문서는 "이미 `.claude/skills/`에 설치된 forge는 그대로 로드된다"고 적었으나, `/plugin install`로 설치한 forge는 `~/.claude/plugins/cache/<마켓플레이스>/<플러그인>/<버전>/skills/`라는 플러그인 캐시에 들어가고 opencode는 그 경로를 스캔하지 않는다 — 다른 스킬은 보이는데 forge만 보이지 않는 원인이었다. 참이지만 거의 성립하지 않는 조건이었다.
- 정확한 절반(전용 매니페스트 불필요)은 유지하고, 나머지를 플러그인 캐시 현실 + 링크 절차(`git clone` + `ln -s ~/.config/opencode/skills/`)로 교체한다. 버전 고정된 캐시 경로를 링크하면 업그레이드 후에도 링크가 끊기지 않고 **조용히 옛 버전을 가리킨다**는 경고를 함께 적는다.

## [0.8.10] - 2026-09-09

### Added
- `fg-run` 실행 위임 직전에 `running.md` 마커를 기록하고 호스트별 회수 가능한 실행 핸들·세션·시각을 보존해, 세션 재진입이 같은 계획을 중복 실행하지 않도록 한다.
- 봉인·SessionStart·doctor의 마커 소유권, 세션 구분, JSON 경계, epoch 파싱, 파일 교체 경쟁을 검증하는 셸/Node 회귀 픽스처를 추가한다.

### Changed
- Claude와 Codex의 실행 수집·취소 의미를 호스트 어댑터로 분리하고, `fg-run`은 실행 중·완료·회수 불가 결과를 순서대로 판정한다.
- `fg-ask`·`fg-learn`·`fg-done`·`fg-drop`·`fg-next`·`fg-loop`와 한·영 상태 계약이 실행 중 마커의 전체 생명주기를 일관되게 처리한다.

### Fixed
- 봉인 뒤 고아 `running.md`가 남거나, 중단 시 마커만 지워져 다음 진입이 작업을 처음부터 다시 실행할 수 있던 경로를 닫는다.
- 무인 주행이 회수 불가능한 실행을 새 작업으로 재개하지 않고 사람 확인이 필요한 벽에서 멈추도록 한다.
- SessionStart 훅의 세션 판정·JSON 파싱과 doctor의 선행 0·큰 epoch 처리를 셸/Node 트윈에서 일치시킨다.

## [0.8.9] - 2026-09-09

### Added
- 외부 이벤트가 사용자 턴 없이 대화를 재개할 수 있는지를 나타내는 아홉 번째 호스트 capability `event_wake`를 추가한다.
- `forge-doctor` B19로 fg-showme 확정 버튼 정본의 중복·누락·불완전을 검사하고, B20으로 capability 키와 `Host contract` 문단의 양방향 정합을 검사한다.

### Changed
- fg-showme가 `event_wake`를 실행 전에 확인하고, 지원하지 않는 호스트에서는 확정 후 터미널 입력이 필요하다고 세션 시작 시 한 번 안내한다.
- 확정 버튼 예제를 정본 한 곳으로 모으고 README·스킬 문서·Codex 지원표를 호스트별 동작과 맞춘다.

### Fixed
- B20이 capability 키가 `Host contract` 문단 밖에만 있어도 통과하던 범위 검사를 바로잡는다.

## [0.8.8] - 2026-09-08

### Fixed
- 미해결 `fg-loop` 벽을 재호출만으로 초기화해 동일 검사와 `fork` 안내를 반복하던 흐름을 막는다.
- 기존 승인·관련 증거·명시적 재검사를 구분하고, 실패 관측과 실제 수정 시도를 별도로 누적한다.
- `fg-status`와 `fg-next`가 미해결 goal loop에서 단순 재개 대신 필요한 결정이나 증거를 안내한다.

### Added
- 재개·범위 승인·재검사·예산 소진·대기 상태를 다루는 행동 회귀 시나리오를 추가한다.

### Changed
- `/goal` 안내를 실행 가능한 주행에서만 사용하는 호스트별 폴백으로 정리한다.

## [0.8.7] - 2026-09-08

### Fixed
- 봉인 아카이브 준비 실패 시 원본 기록을 보존하고 파일 작업 오류를 exit 6으로 반환한다. 반봉인 복구에도 검증·회고 게이트를 적용한다.
- 여러 단계의 브랜치 경로를 자동 통합 대상으로 재귀 탐색한다.
- fg-map의 Claude 전용·직렬 실행 금지 잔여 지시를 호스트 어댑터 계약과 일치시킨다.
- Windows 훅 래퍼가 하위 훅의 종료 코드를 보존해 Stop의 exit 2를 전달한다.

### Added
- 봉인 실패·복구 게이트 및 깊은 브랜치 탐색 회귀 테스트와 shell/Node parity 사례.
- 실제 cmd.exe의 종료 코드 전달을 검증하는 Windows CI 작업.

### Changed
- 코드베이스 지도와 README·상태 계약 문서를 갱신한다.

## [0.8.6] - 2026-09-07

**스킬이 22개가 된 릴리스다** — 어려운 버그의 대화형 진단 `fg-debug`를 vendoring으로 들였다(ADR `260907-140655`). 그리고 그 카탈로그 변경을 검증하는 과정에서 **정합 결함 둘**을 잡았는데, 하나는 두 스크립트 트윈의 **exit code가 갈리는 패리티 위반**이었고 둘 다 기존 게이트가 구조적으로 못 잡는 형태였다.

### Added
- **`fg-debug` — 어려운 버그·성능 회귀의 대화형 진단(루프 밖, 22번째 스킬)** — 방법론은 [mattpocock/skills](https://github.com/mattpocock/skills)의 `diagnosing-bugs`를 MIT 귀속과 함께 **바이트 보존 vendoring**한다(`DIAGNOSE.md` · `LICENSE` · `scripts/hitl-loop.template.sh`, 진입 파일만 개명 — `fg-security`의 `AUDIT.md` 선례로 forge 자동 탐색 충돌을 피한다). 네 결정: ① **진단 전용**으로 Phase 1–4(red를 낼 수 있는 피드백 루프 구축 · 재현 · 최소화 · 가설 순위화와 계측)만 소유하고 Phase 5–6 수정·정리는 루프의 것이며, **상태를 크기보다 먼저 판정**한다 — 활성 `verified: failed`는 trivial이어도 기존 fg-run fix-and-re-run으로 복귀하고, 독립 진단만 trivial→`fg-quick` / non-trivial→사람 승인 `<!-- generated-by: fg-debug -->` fix-forward plan으로 갈린다 ② Phase 1의 red 명령은 그 자체가 영속 체크일 때만 eval이고 일회성이면 plan이 영속 회귀 체크 슬라이스 또는 기계적 영속화 불가 사유를 요구한다 ③ **새 `.forge/` 상태를 만들지 않는다** — 비밀 제거된 fixture와 영속 테스트만 워킹 트리에 남고 원본 캡처는 리포 밖 임시 위치에서 다루며, 성공·불확정·`fg-quick` 이관을 포함한 **모든 종료 경로**에서 임시 산출물을 정리한다 ④ 대화형이라 `fg-next all`·`fg-loop` 무인 주행에선 항상 skip한다. 봉인 게이트가 아니다.
- **`forge-doctor` 검사 B18 — fg-debug 계약 정합** — 두 HANDOFF 절(`Applies` · `Does NOT apply`)의 선언 개수와 실제 열거가 일치하는지, CONTEXT의 핸드오프 개수가 `Applies`와 맞는지, 그리고 fg-debug 계약 신호 넷(활성 실패 복귀 · 활성/독립 분리 · 영속 eval · 전 경로 정리)이 서 있는지 본다. B17이 canonical 본문을 verbatim 대조하는 것과 달리 **의미 신호 기반**이라, 개수만 맞추고 내용을 비운 경우도 걸린다.
- **루트 `AGENTS.md`** — `CLAUDE.md`를 정답소스로 읽는 다른 에이전트 하네스를 위한 5줄 포인터. 내용을 복제하지 않아 두 파일이 어긋날 여지가 없고, 충돌 시 `CLAUDE.md`를 따르도록 명시했다.

### Fixed
- **[critical] `forge-doctor` 두 트윈의 A9 격차 — 같은 상태에서 exit code가 갈렸다** — `drive.md`(무인 주행 마커) 검사가 `forge-doctor.sh`에만 있고 `.js`에는 아예 없어(`drive.md` 언급 7회 vs 0회), 30분 상한을 넘긴 마커가 있는 리포에서 bash는 `warning 1건 · exit 1`, node는 `0건 · exit 0`을 냈다. bash 없는 Windows에서 node 트윈으로 게이트를 걸면 **조용히 통과한다.** 더 나쁜 것은 **세 겹 가드가 맹점을 공유했다**는 점 — B15는 트윈 파일의 *존재*만 보고, 패리티 22케이스와 behavior 78건은 어느 fixture도 `drive.md`를 심지 않아 그 경로를 한 번도 실행하지 않았다. `.js`에 이식하고 fixture 3종(stale · unparseable · **live 음성 케이스**)을 behavior·parity 양쪽에 고정했으며, `.js`에서 A9를 다시 제거하는 **뮤테이션으로 가드가 실제로 잡는 것을 확인**했다(parity FAILED 2 · behavior FAILED 4). `skills/fg-doctor/SKILL.md`의 열거도 A8에서 끊겨 있었다 — 검사가 한쪽 트윈에만 있고 문서에도 없고 fixture도 없었으니 세 인터벌간 보이지 않은 것이 당연했다. 이제 문서·`.sh`·`.js` 세 표면이 A1–A9로 일치한다.
- **랜딩 페이지가 스킬 수 21에 남고 `fg-debug` 카드가 없었다** — `docs/index.html`이 히어로 문단 · 섹션 헤딩 · `<title>`/meta description 여섯 곳(KO 3 + EN 3)에서 21을 말하는 동안 나머지 전 표면은 22였고, 유틸리티 카드 그리드는 **전수 열거**(17카드 = 유틸리티 17개)인데 `fg-debug` 카드만 빠져 있었다. **KO와 EN span이 함께 어긋나** 이중언어 span 쌍 대조(119=119)로는 구조적으로 걸리지 않는 형태다 — 랜딩은 가장 눈에 잘 띄는 표면인데 하필 어떤 게이트도 보고 있지 않다. 개수 여섯 곳과 카드를 갱신했다(span 120/120).

### Changed
- **핸드오프 표 적용 지점 14 → 15곳** — `fg-debug`가 편입됐다(루프 4단계 + 다음 단계가 실재하는 유틸리티 11개). `skills/fg-next/HANDOFF.md` 단일 정의와 `.forge/CONTEXT.md`의 개수를 함께 갱신하고, 다음 단계를 내지 않는 7곳의 사유 표에 `fg-help`를 명시했다.
- **`PLAN-FORMAT.md`의 fix-forward 범위에 `generated-by: fg-debug` 편입** — 새로 작성되는 fix-forward plan이 지키는 eval 규칙(원래 실패가 기계 확인 가능하면 영속 회귀 체크 슬라이스 + red→green DoD, 불가면 사유 한 줄)의 적용 대상에 fg-debug가 생성하는 plan을 더했다.
- **`.forge/codebase/` 지도 증분 갱신** — 스탬프 `524c6a3` 이후 커밋 18개 + 미커밋 변경을 반영해 7문서를 제자리 수정했다(811 → 1007줄). 갱신 중 두 매퍼가 독립적으로 `CLAUDE.md`의 낡은 진술 하나를 잡아냈다 — "fg-doctor는 B16 warning 1건으로 exit 1"은 0.8.5에서 해소돼 사실이 아니다(현재 0/0/0 · exit 0). 문장 정정과 CI 배선 여부는 별개 판단으로 남긴다.

## [0.8.5] - 2026-09-07

**`fg-doctor`가 처음으로 완전 청결(0 errors · 0 warnings)해진 패치다.** 남아 있던 B16 warning 하나를 걷어냈다.

### Fixed
- **`fg-help`의 frontmatter `description` 길이** — 768 → 555 코드포인트(상한 600). `description`은 이중 용도라 — `/fg` 메뉴 표시와 자동 호출 트리거가 **같은 문자 상한**을 공유한다 — 길어지면 메뉴 가독성과 트리거 정확도가 함께 나빠진다(ADR `260716-22a`). 뺀 것은 "스크립트 트윈이 없는 이유는 번역 때문"이라는 메타 설명 하나뿐이며, 같은 근거가 본문 「Why no script twin」 절과 `docs/skills.md` 쌍에 그대로 남아 있어 유실이 없다. 두 호출 형태·단일 소스 원칙·사용자 언어 렌더·트리거 7종은 전부 보존했다.

## [0.8.4] - 2026-09-06

**루프의 학습이 봉인 뒤에도 살아남는 자리를 얻은 릴리스다.** AI-native SDLC playbook의 "모든 인시던트가 영속 eval이 된다"를 forge 어휘로 옮겼다(ADR `260906-171420`, 같은 날 개정). 그리고 그 규칙을 자기 자신에게 처음 적용해, 리포팅·봉인 표면의 결함 여섯을 red→green 회귀 체크와 함께 고쳤다 — 그중 하나는 **회고 없이 봉인되던 fail-open**이다.

### Added
- **eval 승급 (fg-learn의 네 번째 목적지)** — 용어→CONTEXT.md · 결정→ADR · 산문→retro에 이어, **기계 확인 가능한 학습→프로젝트 자신의 테스트 스위트**(스위트가 없는 리포는 fg-doctor 검사 같은 상응하는 실행 착지점). 승급 바는 세 조건 — 기계 확인 가능 · 재발이 그럴듯(구조적 함정이지 일회성 실수가 아님) · 실행이 저렴. 작으면 회고 자리에서 인라인, 크면 백로그 plan으로.
- **fix-forward eval 규칙 (`skills/fg-run/PLAN-FORMAT.md` 단일 정의)** — 새로 작성되는 fix-forward plan(`generated-by` 계열: fg-adversarial-review · fg-security · fg-loop 자동 생성)은 원래 실패가 기계 확인 가능하면 **영속 회귀 체크 슬라이스 + red→green DoD**를 담고, 불가능하면 **DoD 절 안에 사유 한 줄**을 남긴다(면제는 침묵이 아니라 감지 가능한 산출물). 이미 실행된 plan을 고치는 두 경로(fg-run fix-and-re-run · fg-loop 제자리 수리)는 권고에 그친다. **새 게이트는 없다** — 다만 슬라이스 누락 자체를 잡는 기계도 없다는 공백을 문서에 명시했다.
- **글로서리 `eval`** — DoD 명령(봉인과 함께 죽음) · stop-check(드라이브 수명) · 회귀 가드(plan 한 건의 DoD 항목)와의 구분 포함.
- **`docs/config-modes.md` 쌍** — `simple` 자동 봉인 모드의 흐름 비교표·다이어그램·켜고 끄는 기준을 전용 가이드로 분리(문서 쌍 7 → 8).

### Fixed
- **[critical] 회고 없이 봉인되던 fail-open** — 회고 파일 조회가 `*-<slug>.md` 접미사 글로브라, slug가 다른 작업 slug의 접미사이면 매칭됐다(`promotion` ← `…-eval-promotion.md`). 회고 게이트가 **남의 회고로 통과**해 봉인이 되돌리기 어려운 상태로 진행됐다. 접두를 회고 ID(`YYMMDD-HHMMSS[a-z]` 또는 grandfather `YYYY-MM-DD`)로 못 박은 정확 매칭으로 교체(forge-done · forge-status 각 트윈).
- **봉인이 STATUS에 절대 머신 경로를 기록** — 해석된 forge 루트가 git 리포 안에서 절대이기 때문인데, 비-기본 브랜치의 루트는 통째로 git 추적(ADR-0011)이라 그 경로가 커밋된다. `retro:`·`reviewed:` 모두 리포 상대경로로 정규화.
- **fg-status 단계 열이 다음 단계 안내와 모순** — `run.md`만 보고 무조건 `learn`으로 찍어, `verified: pending`인 작업이 "learn 단계"인데 안내는 `/forge:fg-run`이었다. statusline이 이미 적용하던 검증 게이팅(ADR-0017 3차 개정)을 표에도 적용한다.
- **statusline이 `verified: failed` park을 "회고 대기"로 계수** — 회고도 봉인도 막힌 상태라 fg-run 회수가 필요하다. 세션 시작 훅과 같은 분리로 `✗ K failed`를 따로 낸다.
- **STATUS 값 표기에 표가 뒤집힘** — `Yes`·`N/A`·`yes(ok)`가 미검증으로 읽혔고, `retro: Skipped`는 표에 "회고 완료"로 뜨면서 봉인은 거부되는 모순을 냈다. 판정 전 토큰을 정규화한다.
- **done 디렉터리 이름 폴백이 구형식 기준** — `${name:0:10}`/`${name:11}`이 옛 `YYYY-MM-DD-` 너비를 전제해 `260615-143022-new-task`가 Date `260615-143` / Task `22-new-task`로 깨졌다. 고정 오프셋 대신 ID 형태로 분리.
- **문서 드리프트** — CLAUDE.md의 문서 쌍 개수(7 → 8), 매니페스트의 fg-learn 문언(eval 승급 반영), 외부 https 링크가 VitePress dead-link 검사 대상이 아니라는 교훈을 문서 검증 항목에 추가.

### Changed
- **회귀 체크 14건 신설** — `forge-done.test.sh` 5건(접미사 충돌 차단 · 자기 회고 통과 · 비-타임스탬프 접두 거부 · grandfather ID · 경로 상대성) + `forge-status.parity.test.sh` 9건(단계 게이팅 · 회고 정확 매칭 · STATUS 값 표기 4종 · done 디렉터리 3형식). 전부 수정 전 RED를 실증한 뒤 GREEN을 확인했다 — fix-forward eval 규칙의 첫 실사용이다.

## [0.8.3] - 2026-09-05

**0.8.2의 카탈로그 동기가 놓친 문서 드리프트를 걷어낸 문서 전용 패치다.** 플러그인 산출물(스킬·매니페스트·스크립트)은 바뀌지 않았다. 원인은 0.8.2 작업의 완료 기준이 갱신 사이트를 `docs/skills.md`로만 열거한 것 — CLAUDE.md가 이미 경고하는 "카탈로그를 종류로 적으면 나머지가 조용히 옛 상태로 남는다"를 한 번 더 밟았다.

### Fixed
- **폐지된 스킬을 가리키던 문서 쌍 셋** — `state-contract`(`config.json` 설명이 세 키만 나열 → 여섯 키 + `fg-config` 진입점, 다이어그램 캡션의 "설정 토글(fg-tdd·fg-eco)" → "설정 스킬(fg-config)") · `forge-vs-loop-engineering`(토큰 비용 항목의 `fg-eco` → `fg-config`의 `eco` 설정) · `codex`(지원 기능 표의 `fg-tdd` → `fg-config`). 한/영 양쪽 동시.
- **상태 계약의 회고 서술 보강** — divergence를 보지 않는 무조건 skip 경로(무인 주행 · `simple` 설정)가 ADR-0002의 저-divergence 게이트와 별개임을 명시했다. `done/` 이력의 `retro: skipped (simple mode)`가 규칙 위반으로 오독되던 여지를 없앤다.

## [0.8.2] - 2026-09-05

**설정 표면을 하나로 모은 릴리스다 — 스킬 22 → 21.** 키별 토글 스킬(fg-eco·fg-tdd)은 키가 늘수록 스킬이 늘어나는 구조라, 여섯 키의 단일 진입점 `fg-config`로 교체하고 새 설정 `simple`을 들였다 (GitHub #18, ADR `260905-212045`).

### Added
- **`fg-config`** — `.forge/config.json` 여섯 키(`simple`·`eco`·`tdd`·`driveCommit`·`driveCommitMessage`·`defaultBranch`)의 통합 설정 스킬. 무인자 호출은 현재 설정 표를 보여준 뒤 메뉴로 변경까지 받고(값 키는 자유 입력), `fg-config <key> <value>` 직접 지정도 된다. 옛 트리거("eco on"·"TDD 켜")를 흡수한다.
- **`simple` 모드 (자동 봉인)** — 켜면 fg-run이 UAT(검증) 후 회고를 무조건 skip(`retro: skipped (simple mode)`)하고 같은 턴에 결정론 봉인까지 잇는다. 체감은 ask → run 두 단계, 내부적으로 verify·seal은 전부 돈다. **검증 게이트(ADR-0009)는 불가침** — `verified: pending|failed`는 자동 봉인하지 않는다. 배선: fg-run 핸드오프·Run all·fg-status 표시·DRIVE(무인 주행에는 no-op 명시).

### Changed
- **fg-eco·fg-tdd 제거** — 설정 의미론(ADR-0008·0014)은 불변, 진입 표면만 fg-config가 승계. `ECO.md`는 `skills/fg-config/ECO.md`로 이관하고 참조 19곳을 갱신했다.
- **CLAUDE.md 설정 서술 정정** — "키는 넷" → 여섯 키 + fg-config 단일 진입점("의도된 비대칭" 서술 폐기). 카탈로그 표면(매니페스트·README 쌍·docs 쌍·랜딩·codebase 지도) 22 → 21 동기.

**0.8.0이 Codex 지원을 들여오면서 Claude Code 쪽에 남긴 것들을 걷어낸 패치 릴리스다.** 여섯 커밋이 하나의 주제를 공유한다 — **fail-open**. 검사가 위반 상태에서 초록을 냈고, 게이트가 잡으라고 만든 드리프트에 발동하지 못했고, 완료 기준이 산출물이 깨진 채로 통과했다. 조용히 통과하는 검사는 없는 검사보다 나쁘다.

### Fixed
- **경로 해석 회귀 — 훅과 스킬 본문은 치환 메커니즘이 다르다.** `hooks/hooks.json`의 두 훅을 `${CLAUDE_PLUGIN_ROOT:-${PLUGIN_ROOT}}`로 역전했다. 셸 형식 훅 명령(`args` 없음)은 **치환되지 않고** 호스트가 변수를 훅 자식 프로세스 env에 넣으므로 안전하며, `PLUGIN_ROOT`(다른 도구도 export하는 일반적 이름)가 경로를 가로채는 것을 막는다. 텍스트 치환은 **스킬 본문** 메커니즘이라 그쪽 중첩 표기 64곳은 그대로 두는 것이 맞다 — 뒤집으면 에이전트가 미해석 셸 표현식을 읽는다. 이 비대칭을 `core/HOST.md`에 「두 메커니즘」 문단으로 못 박았다(*"한쪽을 다른 쪽에 맞춰 고치지 말 것"*).
- **`fg-help`가 스킬을 하나도 못 찾고 있었다.** Glob 인자가 `${...}` 패턴이면 리터럴로 매치되고 `../` 패턴이면 사용자의 작업 디렉터리 기준으로 해석된다 — **둘 다 조용히 0건**이다. Glob의 `path` 인자를 이 스킬의 상위 디렉터리로 고정하는 방식으로 바꿨다(패턴 `**/SKILL.md`). `docs/skills.md`·`docs/en/skills.md`의 표기도 함께 고쳤다.
- **훅 테스트의 동어반복 assertion을 교체했다.** `hooks.json`의 경로 표현을 grep하는 검사는 *"작성자가 방금 쓴 문자열이 파일에 있다"* 만 확인하므로, 누가 고칠 때는 실패하고 **틀렸을 때는 실패하지 않는다.** 적대적 `PLUGIN_ROOT` 하에서 명령 문자열을 실제로 실행해 확장 결과를 검증하는 4건으로 대체했다(25/0, 역전을 되돌리면 23/2로 정확히 실패).
- **`fg-doctor`의 두 fail-open을 닫았다.** ① 활성 슬롯에 `plan.md`+`run.md`는 있고 `STATUS.md`가 없는 상태를 아무 검사도 안 봤다(`A1`은 `plan.md` *부재*에만 발동, `executed/`에는 3파일을 요구하는 `A5`가 있는데 활성 슬롯에는 짝이 없었다) — `A1(b)` warning 신설. ② `B16` description 길이 검사가 YAML **접힘 블록 스칼라**에서 지시자 두 글자만 읽어 어떤 길이도 통과시켰다(상한 600에 가장 가까운 5개가 하필 사각지대였다).
- **`release-check`가 `capabilities.json`의 8키 계약을 실제로 검증한다.** 파일을 키 1개로 줄이거나 `not json`으로 파괴해도 `release:check`는 rc=0, `fg-doctor`는 error 0이었다(삭제할 때만 잡혔다). 정답 어휘는 하드코딩하지 않고 `core/HOST.md`의 표에서 **파싱**한다 — 두 번째 사본을 두면 그 사본이 곧 이 검사가 막으려는 드리프트가 된다.
- **`docs/codex.md` ↔ `capabilities.json` 동기 게이트를 추가하고, 그 게이트 자신의 fail-open 둘을 닫았다.** ① 지원표에 **행 자체가 없던** `spawn_role`·`plugin_root` 2개를 채웠다 — 문서가 스스로 주장한 *"같은 선언의 두 형태"* 가 문자 그대로 거짓이었다. ② 지원표 문서가 없으면 게이트가 조용히 통과하던 분기를 error로 바꿨다. ③ `release-check.yml`의 트리거에 `docs/codex.md` 경로를 추가했다 — 게이트가 **잡으라고 만든 드리프트에 정작 발동하지 못했다.**
- **호스트 어댑터가 `.forge/` 의미론을 갖고 있었다.** `hosts/claude/execution.md`·`hosts/codex/execution.md`에서 `.forge/run.md`·UAT 소유권 서술을 걷어내고 `core/EXECUTION.md`를 가리키게 했다 — ADR `260903-080713`이 *"어댑터가 `.forge/` 의미론을 조금이라도 갖기 시작하면 이 ADR이 무효"* 라고 못박은 자리다. 아울러 `hosts/<host>/…`를 지시하는 8곳에 상대경로 fallback을 줬다(`core/`가 이미 받던 대우).

### Changed
- **`PLAN-FORMAT.md`에 DoD 규칙 (e) — DoD는 산출물의 *동작*을 재고, 그 대리 지표를 재지 않는다.** 형제 (a)~(d)와 달리 **유일하게 통과하면서 결함을 숨기는** 형태라 별도 규칙으로 뽑았다. 실제 사례: 이번 릴리스의 한 완료 기준이 `../`라는 *문자열*이 타이핑됐는지만 세어 초록이었는데, 그 패턴은 Glob 도구로 **0개**를 매치했다 — 슬라이스의 목적 자체가 미달인데 모든 DoD가 통과했다.
- **ADR-0018 개정** — 적대적 리뷰가 생성한 fix-forward plan을 승인할 때 각 완료 기준을 위 (a)~(e)에 대고 한 번 훑는다. finding은 *무엇이 잘못됐나*를 말하지만 *고쳤음을 어떻게 증명하나*는 말하지 않고, 사람 그릴링(fg-ask)이라면 되묻는 그 질문이 리뷰→plan 경로에는 없다. 표본 2건이 모두 이 경로에서 나왔고, 두 번째에서 양상이 나빠졌다(못 충족해서 시끄럽게 → **통과하면서 숨음**).
- **`fg-loop`의 `budget-tokens` 계량기가 호스트에 결합돼 있다는 사실을 명시했다.** `forge-loop-spend`는 Claude Code의 트랜스크립트 파일을 읽는다. 동작 자체는 이미 fail-closed였으므로(루트가 없으면 exit 5 → `blocked-health` 벽) 스크립트는 고치지 않고, 무엇을 읽는지·다른 호스트에서 왜 정지하는지·나가는 길 둘(`budget-tokens: none` 또는 `--transcripts DIR`)을 적었다. Codex 트랜스크립트 위치는 아무도 관측하지 않았으므로 내장 경로를 만드는 것은 `core/HOST.md`의 *"관측한 것만 `true`"* 규율을 정면으로 어기는 발명이 된다.
- **릴리스 게이트가 CI에 배선됐다.** `release:check`는 사람이 배포 절차 중 손으로 돌리는 것이 유일한 발동 경로였다. `docs.yml`에 스텝으로 넣지 않고 **별도 워크플로우**(`release-check.yml`)로 뺀 이유는 그쪽 트리거가 `docs/**`·`package.json`뿐이라 정작 지켜야 할 `.codex-plugin/`·`core/`·`hosts/` 변경에 발동하지 않기 때문이다. 두 트윈과 패리티 테스트를 함께 돌린다.
- `.forge/codebase/` 지도 7문서를 증분 갱신했다(Codex 어댑터 경계·`.codex-plugin` 매니페스트·`release-check` 트윈·`fg-showme` 세션 격리 반영). 매퍼 보고 8건을 재측정해 3건을 정정했다.

## [0.8.0] - 2026-09-03

**forge가 Claude Code 전용을 그만뒀다 — 그리고 그 전용을 못 박아 뒀던 ADR을 정식으로 승계했다.** ADR-0025는 "forge는 Claude Code 전용, Codex 포팅 보류"를 결정하면서 **재검토 바**를 함께 명문화했다("실사용자가 Codex에서 forge 루프를 반복적으로 요구할 때"). 그 바가 충족돼 ADR-0025가 지시한 두 길 중 **(a) 전면 도구 추상화**를 밟았다. 실제로 들어간 비용은 ADR-0025의 추정("superpowers식 재작성")보다 작았다 — 계약 3파일 + 어댑터 6파일이면 됐다. 정직한 대가는 **기능 비대칭**이고, 그것을 산문이 아니라 선언으로 남겼다.

### Added
- **Codex 호스트 지원 — 워크플로 한 벌, `.forge/` 상태 계약 한 벌, `skills/` 한 벌.** 호스트별로 갈리는 것은 *질문 방식·위임 방식·프로젝트 에이전트 로드·주행 계속·상태 UI* 다섯 가지뿐이다. 경계는 `core/`(호스트 중립 계약 3파일 — `HOST.md` 어댑터 선택+능력표 · `EXECUTION.md` · `INTERACTION.md`)와 `hosts/<claude|codex>/`(어댑터 3파일씩)에 있고, **어댑터에 상태 모델을 복제하거나 스킬의 Codex 전용 사본을 만드는 것은 금지**다(그 순간 ADR-0025가 옳았던 것이 된다). ADR `260903-080713`.
- **`.codex-plugin/plugin.json`** — Codex 매니페스트. `skills`가 `./skills/`를 가리켜 두 호스트가 **같은 스킬 트리**를 로드한다(스킬 사본 0). 호출은 Claude Code `/forge:fg-*` · Codex `$fg-*`이고 자연어 트리거는 양쪽 동일.
- **배포 전 게이트 `npm run release:check`** (`scripts/release-check.sh`/`.js` 트윈) — **버전 4곳** 동기·공통 `skills/` 경로·기본 훅 파일·양쪽 어댑터 완비를 검사한다. `fg-doctor` B8도 4곳 동기를 검사한다. bash·node 양쪽이 stdout·stderr·exit code·에러 순서까지 동일함을 패리티 테스트 7케이스로 못 박았다.
- **이중언어 Codex 가이드** `docs/codex.md` / `docs/en/codex.md` — 설치·호출·지원 범위 표·호스트 전환.
- **`fg-showme` 세션의 git 진입 경로를 구조적으로 없앴다.** `start-server.sh`가 `.forge/showme/.gitignore`(`*` 한 줄) **자체-ignore**를 써 주고, 정상 종료 시 세션 폴더를 삭제하며 마지막 세션이면 `.forge/showme/`를 통째 제거하고, 크래시·유휴 타임아웃이 남긴 죽은 세션은 다음 시작 때 **sweep**한다(정지 마커·pid 파일 부재·죽은 PID 3종). 살아있는 동시 세션과 `.last-port`/`.last-token`은 불변이라 크래시 후 열린 탭 재연결이 보존된다. **사용자 루트 `.gitignore`는 불가침** — forge가 자기 상태 디렉터리 안에 쓰는 자체-ignore만 유일 예외다. ADR `260719-224442`·`260820-215004` 개정.

### Changed
- **능력 선언에 보수적 기본값 규율을 도입했다 — 관측한 것만 `true`.** 미확인은 `false`이고, 모든 능력에 정의된 fallback(직렬 실행·번호 목록·명시적 정지)이 있으므로 도는 fallback이 없는 도구를 부르는 것보다 항상 싸다. `false`→`true`는 가정이 아니라 관측이며 `docs/codex.md`의 지원 표를 같은 변경에서 함께 고친다. 초기 어댑터가 `prevent_stop`·`spawn_role`을 관측 없이 `true`로 주장해 자기 문서와 모순됐던 것이 이 규율의 출처다 — 없는 안전장치를 있다고 믿는 무인 주행이 가장 위험했다.
- **능력 이름의 유일 어휘는 `core/HOST.md` 표다.** `hosts/<host>/capabilities.json`은 그 여덟 키만 쓰고, 스킬은 이름으로 능력을 지목해(`spawn_parallel`·`prevent_stop`) 기계적으로 조회한다.
- **위임이 무거운 스킬에도 호스트 계약을 붙였다** — `fg-map`·`fg-adversarial-review`·`fg-security`(`spawn_parallel`), `fg-loop`·`fg-next`(`prevent_stop`·`structured_choice`), 그리고 `DRIVE.md` Part 2에 **"Stop 훅은 호스트 능력이지 전제가 아니다"**. `prevent_stop`이 `false`면 마커를 쓰지 않고 턴 경계형임을 정직하게 알린다. 벽·게이트·상한은 전부 호스트 중립이라 불변.
- **기둥 1이 근거를 되찾았다.** "그릴링은 실행 워크플로우 안에 넣지 않는다"의 이유 — **위임 실행은 실행 중 사용자 입력을 못 받는다** — 는 호스트가 늘어도 사라지지 않는다. CLAUDE.md·README 양쪽·docs/index 양쪽에 같은 문구로 복원했다.
- **배포 규칙이 4곳 체제가 됐다.** CLAUDE.md의 "버전 3곳"이 그대로였다면 문서화된 절차를 따르는 것만으로 `fg-doctor` B8이 실패했다. 패키징 구조 절에도 `.codex-plugin/`·`core/`·`hosts/`를 넣었다.
- ADR-0025를 `.forge/adr/retired/`로 은퇴시키고 supersede를 마킹했다 — 활성 결정 집합이 코드와 모순되면 fg-ask 그릴링이 거짓 연료를 읽는다.

### Fixed
- **`fg-doctor` B16(description 길이 린트)이 조용히 눈을 감았던 것을 되돌렸다.** 스킬 5개의 `description`이 YAML 접힘 스칼라(`>-`)로 바뀌어 doctor가 값을 `>-`(2자)로 읽었고, 상한 600자에 가장 가까웠던 5개(478~591자)가 통째로 검사 사각지대에 들어갔다. 내용 변경은 0인 순수 형식 churn이었으므로 단일 라인으로 복원했다.
- **`release-check.sh`가 `exec node` 셸이라 bash 전용 환경에서 무용했다**(ADR-0022 트윈 취지 위배) — 실제 bash 구현으로 교체했다.
- 구형 플러그인 루트 관례를 지시·기술하던 `.claude/agents/skill-author.md`와 `.forge/codebase/INTEGRATIONS.md`를 갱신했다.

### Known
- `${PLUGIN_ROOT:-${CLAUDE_PLUGIN_ROOT}}` 치환이 정말 필요한지는 **Codex가 `CLAUDE_PLUGIN_ROOT`를 제공하는가**라는 미관측 사실 하나에 달려 있다(`core/HOST.md` 스스로 그 가능성을 적어 두었다). 제공한다면 22파일 치환과 `hooks/hooks.json`의 중첩 확장을 되돌리는 쪽이 단순하고, `run-hook.cmd`가 상정하는 cmd.exe 경로 리스크도 사라진다. 추측으로 고치지 않고 ADR `260903-080713`의 Consequences에 남겼다.

## [0.7.1] - 2026-09-01

**무인 주행이 롤백 지점을 남길 수 있게 됐다 — 옵트인.** 8/31 `fg-next all` 주행이 task를 봉인했는데 커밋이 하나도 없어 23파일이 미커밋으로 쌓였고, 중간에 틀어졌다면 되돌릴 지점이 없었다. GitHub 이슈 `#16`(블로그 포스팅의 자율 루프 기법 검토)의 7축 중 실제로 빈 것이 이것 하나였다 — 나머지 5축(정지 조건·비용·정체 대응·단일 태스크 원칙·자동 재시작)은 fg-loop이 이미 앞서 있고, 2축(초기 수동 검증·주행 중 개입 통로)은 fg-loop의 형태와 부딪혀 기각했다.

### Added
- **`fg-next all`·`fg-loop`의 태스크당 커밋 (옵트인, 기본 off).** `.forge/config.json`의 `driveCommit`(**엄격 불리언**)을 켜면 태스크를 봉인할 때마다 그 태스크의 변경을 **로컬 커밋**해 태스크 단위 롤백 지점을 남긴다. `driveCommitMessage`로 메시지 형식을 바꿀 수 있고 치환자는 `{title}`·`{slug}`·`{task}` 셋뿐이다(미지 치환자는 기본 형식으로 폴백 + 경고). 단일 정의는 `skills/fg-next/DRIVE.md` Part 3, 근거와 기각 대안 전부는 ADR `260901-213128`.
- **경계 여섯 개를 함께 못 박았다.** ① **커밋만, push는 안 함** — 롤백은 로컬 커밋에서 완결되고 push는 되돌림 가능성만 뺀다(플러그인에 `git push` 지시는 여전히 0건). ② **스테이징을 추론하지 않음** — 주행 진입 시 트리가 깨끗해야 커밋하고(그때 `git add -A`가 곧 "이 태스크가 바꾼 것 전부"), 더러우면 그 주행은 커밋 없이 진행하며 한 줄로 알린다. ③ **커밋할 것 없음 = 상태**(조용히 계속) / **거부 = 벽**. ④ **열 번째 벽을 만들지 않음** — 거부는 기존 `fork (commit rejected — <사유>)`에 접어 파급 4곳(`wall:` enum·"all nine walls" 문구·fg-status 진단·fg-next 정지 집합)을 0으로 줄였다. ⑤ **무인 경로만** — 명시적 `/fg-done`은 사람이 있고, `fg-done all`은 스테이징 정의가 성립하지 않으며, `fg-run` Run-all은 봉인하지 않는다. ⑥ **조작은 스킬 계층에만** — `forge-done.sh`/`.js`는 계속 git-free다.
- **지시문 규율 2건 승급** (회고 `260901-223116`에서 사람 승인). `CLAUDE.md` 「스킬 편집 규약」에 **"분기를 쓸 땐 판정을 쓴다"** — 계약에 둘 이상의 결과를 적으면 무엇으로 구분하는지 같은 문단에 적는다. `PLAN-FORMAT.md`의 runnable-DoD 규칙에 **(d)** — DoD는 산출물을 검사하지 산출물이 *기대는 원시 동작*은 검사하지 않으므로, 계약이 외부 도구에 의존하면 그 동작을 한 번 재현한다.

### Fixed
- **작성한 계약 자체의 판별 결함을 실행 중에 잡았다.** 주행 커밋 규율이 "커밋할 것 없음 / 훅 거부" 두 결과를 서술했는데, 실측해 보니 **둘 다 `git commit` exit code가 `1`**이었다 — exit code로 구분이 불가능하고 메시지 파싱은 취약하다. 거부를 "없음"으로 오분류하면 거부된 커밋을 지나쳐 봉인하는데, 봉인은 활성 슬롯을 비우므로 롤백 지점도 forge 상태도 사라진다. **순서로 결정론화**했다: `git add -A` 후 스테이징이 없으면 `commit`을 아예 실행하지 않고, 스테이징이 있을 때만 커밋해 그때의 실패는 전부 거부다. 이 발견이 위 `PLAN-FORMAT (d)`를 낳았다.
- **`scripts/forge-done.sh`의 주석 드리프트.** JUDGMENT 목록이 *"issue-linked commit … stays in fg-done's prose"*라고 적었으나 그 산문은 존재한 적이 없다(`skills/fg-done/SKILL.md`에 `issue` 0건). 각 항목의 실제 거처를 가리키게 고치고 **과거 주석이 거짓이었다는 사실을 명기**했다 — 조용히 고치면 다음 독자가 같은 오해를 반복한다.

### Docs
- `README.md`·`README.ko.md`(L3 무인 절 + `fg-loop` 행)와 `docs/skills.md`·`docs/en/skills.md`(fg-loop 절)에 옵트인 주행 커밋을 이중언어로 반영. `CLAUDE.md`는 카탈로그 2곳과 함께 **`config.json` 키 목록 4개**(`tdd`·`eco`·`driveCommit`·`driveCommitMessage`)를 명시하고, 앞의 둘만 전용 토글 스킬이 있는 **의도된 비대칭**을 적었다.

## [0.7.0] - 2026-08-31

**⚠ BREAKING — `fg-visual`이 `fg-showme`로 개명됐다.** 스킬을 매체(`visual`)가 아니라 사용자 쪽 행위(`show me`)로 이름 지었다. 근거와 기각한 대안: ADR `260831-140943`. GitHub 이슈 `#15`.

### Changed (breaking)
- **`/forge:fg-visual`이 더는 없다 → `/forge:fg-showme`를 쓴다.** 스킬 frontmatter의 `name`은 하나뿐이라 하위호환 별칭이 **구조적으로 불가능**하다. 자연어 트리거(`'visual companion'` · `'시각적으로 보여줘'` · `'목업 보여줘'`)는 `description`에 그대로 남아 있으므로 기존 습관대로 부르는 것은 계속 동작한다.
- **세션 상태 경로가 `.forge/visual/` → `.forge/showme/`로 바뀐다** (그리고 `--project-dir` 없이 띄울 때의 `/tmp/forge-visual` → `/tmp/forge-showme`). vendored 스크립트 세 개(`start-server.sh` · `stop-server.sh` · `server.cjs`)의 **경로 문자열만** 바뀌고 로직은 불변이다. 기존 `.forge/visual/` 세션은 이전하지 않고 삭제했다 — 전부 종료된 세션이고 휘발 상태다.
- `skills/fg-visual/` → `skills/fg-showme/`. `VISUAL.md`·`LICENSE`·`scripts/`의 파일명은 그대로다(`ECO.md`·`AUDIT.md`처럼 개념을 따르는 이름이라 스킬명에 매이지 않는다).

### Added
- **`fg-showme` 제안이 "질문"뿐 아니라 "설명"에서도 발동한다.** 지금까지 fg-ask의 just-in-time 제안은 *질문*(입력을 받는 행위)에만 걸려 있었다. 이제 분기 있는 흐름·상태 전이·다축 비교처럼 **구조를 설명하게 될 때**도 제안한다. 경계는 텍스트 흐름도다 — `A → B → C`로 감당되면 터미널에 쓰고, 그것이 못 담는 것만 브라우저로 보낸다. 규칙을 **긍정 예시**로 쓴 것이 요점이다: 이 제안이 과거에 한 번도 발동하지 않았던 원인이 금지문 위주 서술이었기 때문이다(ADR `260730-224259`). 예시가 4개 → 6개가 됐고 그중 2개가 설명형이다. GitHub 이슈 `#15`.

### Fixed
- **제안 게이트가 도입문과 어긋나 무력했다.** 확대된 규칙의 도입문과 예시는 "질문 또는 설명"으로 넓혔는데, 정작 게이트 문장 둘(`"first visual question actually arrives"` · `"if no visual question ever arises, never offer"`)이 그대로여서 **설명만이 트리거인 작업에서는 제안이 영구히 안 떴다.** 이는 ADR `260730-224259`가 진단한 "금지문 모양이라 침묵으로 수렴"의 재발이고, 그 ADR을 근거로 설계한 작업이 같은 함정에 빠진 것이다. 교훈은 일반적이다 — **규칙의 범위를 넓힐 때 도입문만 고치면 게이트 문장이 조용히 이전 범위를 강제한다**(같은 세션에 세 번 났고 두 번은 실행 중 잡았다).
- **`fg-showme` 단독 세션이 상반된 지시를 받고 있었다.** `SKILL.md`의 "Per-question judgment … 내용 자체가 시각적일 때만"이 같은 커밋에 들어간 `VISUAL.md`의 양방향 per-screen 테스트와 정면으로 모순됐다. 양방향 + 텍스트 흐름도 경계로 통일했다.
- **vendored MIT 코드가 트윈 규약에 빨려 들어갈 수 있었다.** `.claude/agents/script-twin-engineer.md`의 범위 밖 제외 경로가 사라진 `skills/fg-visual/scripts/`를 가리켜, `skills/fg-showme/scripts/`를 만지는 슬라이스가 어떤 제외에도 걸리지 않았다.
- **코드베이스 지도 6파일의 죽은 경로 18곳.** fg-ask가 그릴링 전에 연료로 읽는 문서라 ENOENT가 나면 지도를 버리고 재탐색한다. `ARCHITECTURE.md`는 `.forge/visual/`을 전역 예외로 계속 적어 `CLAUDE.md`와 모순됐다.
- **`.forge/CONTEXT.md`의 차트 용어 주석**이 개명에서 빠졌다(같은 문장의 `fg-agenda` 쪽 쌍둥이만 고쳐져 있었다). 추적되는 정답 소스라 방치하면 그릴링이 틀린 기준을 읽는다.
- **canonical 이름이 자동 호출 트리거에 없었다.** `description`에 `'forge showme'`를 추가하고 기존 습관 트리거는 유지했다(589/600자, `fg-doctor` B16 통과).
- **vendoring 표기 정정.** `SKILL.md`·`VISUAL.md`가 업스트림 v6.1.1만 가리키고 있었다. 실제로 대조해 보니 엔진 다섯 파일이 **v6.3.0과도 forge 자체 수정분을 빼면 동일**하고 업스트림 v6.2.0·v6.3.0에 visual companion 변경이 하나도 없다 — 이식할 것이 없다는 사실을 표기에 적었다.

### Docs
- **README(이중언어)·`docs/skills.md`(이중언어)에 확대된 발동 조건과 v6.3.0 대조 결과를 반영했다.** 이름 치환은 끝났는데 사용자 문서의 *내용*이 뒤처져 컴패니언을 여전히 "답을 받는 채널"로만 서술하고 있었다. 개명 근거 ADR 링크와 "매체가 아니라 사용자 쪽 행위를 따른다"는 이름의 의미도 넣었다.
- **검증 근거**: 살아있는 표면의 구 이름 잔존 0, 이중언어 대칭 유지(README 스킬 행 27/27 · `docs/` 7쌍 전부 `##` 헤딩 수 일치), `npm run docs:build` rc=0, `forge-doctor` 0 errors. 서버는 **두 경로 분기 모두 실측** — `--project-dir` 경로와 `/tmp` 분기(정지 시 휘발 세션 삭제까지) 각각 기동·종료를 확인했다.

## [0.6.17] - 2026-08-29

**비주얼 컴패니언이 forge처럼 보이지 않았다.** vendoring해 온 superpowers 원본의 Apple/iOS 팔레트(`#0071e3` 블루 · `#f5f5f7` 회색 · `system-ui`)를 그대로 쓰고 있었다. 리포 루트에 새로 들어온 `DESIGN.md`(claude.com에서 추출한 Anthropic 디자인 시스템)를 정답 소스로 삼아 리테마했다.

### Added
- **`DESIGN.md` (리포 루트, 신규 추적).** Anthropic/Claude 디자인 시스템 스펙 — YAML frontmatter의 토큰(colors · rounded · spacing)과 산문 문서. 프레임 주석이 이 파일을 토큰의 출처로 가리키므로 함께 커밋했다.
- **비주얼 컴패니언 프레임의 Claude 테마.** 크림 캔버스 `#faf9f5` + 코랄 `#cc785c` + editorial serif 디스플레이. 디자인이 `scripts/frame-template.html`의 **CSS 변수에만** 살기 때문에(`:root` 밖 하드코딩 hex 0개, 45곳이 `var()`를 거친다) 리테마는 재작성이 아니라 **라이트 14 + 다크 11 변수 값 교체**였다. 화면 콘텐츠는 프레임이 제공하는 클래스를 쓰므로(`VISUAL.md`: "내용만 쓰면 서버가 감싼다") **에이전트가 미는 모든 화면이 테마를 상속한다** — 화면별 수정이 없다.

### Changed
- **디스플레이 폰트만 시스템 serif 스택**(`ui-serif, Georgia`, weight 400, tracking −0.02em)으로 교체하고 본문 sans는 유지했다. `DESIGN.md`의 Copernicus/StyreneB는 상용이고 제시된 오픈소스 대체(Cormorant · EB Garamond · Inter)도 다운로드가 필요한데, 이 서버는 **원격 자산이 없는 것이 vendoring 결정**이라(ADR `260719-224442`) 웹폰트를 부를 수 없다. Georgia는 slab이 아니라 transitional serif이므로 근사이지 일치가 아니며, 그 사실을 파일 주석에 적었다.
- **`helper.js`의 자가스타일 오버레이 2개**(전체화면 "Companion paused" 툼스톤 · 클릭 토스트)도 리터럴을 Claude 리터럴로 교체했다. `var()`로 바꾸지 **않은** 이유는 주석이 밝힌다 — 전체 문서 화면에는 프레임 CSS가 없어 변수가 무색이 된다.
- **`border-radius`는 건드리지 않았다** — 프레임의 `6px`·`8px`·`12px`가 `DESIGN.md`의 `rounded.sm/md/lg`와 이미 정확히 일치했다.
- README 이중언어와 `docs/skills.md` 쌍에 프레임 테마의 출처·상속 구조·접근성 트레이드오프를 반영했다.

### Fixed
- **`skills/fg-visual/SKILL.md`의 "byte-identical" 주장이 거짓이었다.** ADR `260719-224442` §1이 vendoring 시점에 브랜딩·텔레메트리(원격 로고·버전 전송)를 제거했고 각 파일 헤더가 그 수정을 스스로 기록하고 있었으므로, 그 문장은 이미 사실이 아니었다. 업스트림 **형태**(node 서버 · bash 런처 · 트윈 없음)를 유지하되 바이트 동일은 아니며 각 파일이 자기 수정을 기록한다는 정확한 서술로 바꿨다.

### Notes — 알고 받는 접근성 대가
라이트 테마는 claude.com 실물 값을 **충실히** 옮긴 결과이고, 그래서 여섯 쌍이 WCAG AA 아래다 — 흰 글자 on 코랄 **3.28:1**(기본 CTA), 코랄 on 캔버스 3.11, muted-soft on 캔버스 3.23, muted on 카드 4.48, success 점 2.33, warning 점 2.25. 비주얼 컴패니언 A/B 화면에서 사람이 **충실(faithful)** 을 택한 기록된 결정이며 `DESIGN.md`의 결함도 구현 버그도 아니다. `:root` 위 주석이 여섯 쌍을 표로 담고, 작업의 DoD가 **그 집합 자체를 고정**해 팔레트가 조용히 표류하면 개수나 이름이 달라져 잡힌다. 다크 테마는 전부 통과한다(최저 5.47:1).

`DESIGN.md`에는 **다크 경계선·다크 3차 텍스트·다크용 hover 토큰이 없다**(자신의 Known Gaps에도 미기재). 새 hue를 만들지 않고 팔레트에서 α·명도로 파생했으며 파생식을 주석에 남겼다. 특히 `primary-active`는 *어두워지는* 값이라 다크 표면의 hover로는 방향이 반대여서, 라이트의 "누르면 어두워진다"를 거울로 뒤집은 `#d98a6e`를 썼다.

### Internal
- 무인 주행이 자동 skip했던 회고 3건을 일괄 승급했다(`#125`·`#126`·`#127`). 별개 발견 하나가 그 회고에 기록됐다 — **아카이브된 `done/*/run.md`를 어떤 단계도 연료로 읽지 않는다**(`fg-ask`·`fg-run` 모두 `.forge/retro/`만 읽는다). waiver의 "학습은 run.md에 남는다"는 약속은 저장은 참이지만 환류는 거짓이다.
- 코드베이스 지도를 증분 갱신했다(`.forge/codebase/`, 511 → 657줄). 그 과정에서 **출하된 결함 2건**을 재현 확인했다 — `fg-doctor`의 `A9`(stale `drive.md`) 검사가 **bash 트윈에만 존재**해 같은 상태에서 `sh`=exit 1 / `js`=exit 0으로 갈리는 ADR-0022 위반(테스트 54 assertion·parity 11 케이스가 전부 초록인데도 안 잡힌다 — 어느 하네스에도 `drive.md` 픽스처가 없다), 그리고 `fg-help`의 `description`이 768자로 600자 상한을 넘긴 것. 둘 다 아직 미수정이다.

## [0.6.16] - 2026-08-24

**직전 릴리스가 README에 귀속만 남겼다.** 0.6.15는 항상-on `**Explaining forge**` 규율을 출하했지만 README에는 **Credits 절에만** 실렸다 — Credits는 "어디서 왔나"를 말하고 "forge가 무엇을 다르게 하나"는 말하지 않는다. 그런데 이 규율의 형제 규약 둘(핸드오프 표·eco 요약 표)은 `## Overall flow` 문단에서 **본문 대접**을 받고 있었다. 셋 중 하나만 본문에 없던 비대칭을 없앤다. 기능 변경은 없다.

### Added
- **README 이중언어 본문에 규율의 *행동* 서술.** `README.md`의 `## Overall flow`와 `README.ko.md`의 `## 전체 흐름`에서, 4단계 흐름도 뒤·`docs/state-contract.md` 안내줄 앞에 문단 하나씩(각 4문장, 두 언어 문장 구조 1:1). 담은 것은 넷 — 규칙 3개(전문용어 첫 등장 즉시 주석 · 목적을 메커니즘보다 먼저 · 결론 먼저), **`eco` 게이트와 무관한 이유**(주석을 가장 필요로 하는 설치자가 바로 eco를 켜 봤을 리 없는 사람이다), **어휘 vs 형태 분업**(간결함이 주석을 지우지 않는다), 그리고 `fg-doctor`가 각 스킬의 사본을 단일 canonical 정의에 대고 비교한다는 사실. ADR `260824-134246`을 인라인 링크한다.

### Changed
- 없음. 변경은 두 README의 순수 삽입(`+2/-0` 각각)뿐이고 기존 문단·`docs/`·랜딩·매니페스트 설명·스킬 수는 전부 불변이다.

### Notes — 의도적으로 하지 않은 것
이번 작업이 손대지 않기로 **명시적으로 결정한** 것들이며, 각각 근거가 있다:
- **`README.md:131`의 기존 핸드오프 문단 무수정** — EN 1,533자 · KO 938자에 주제 7개가 든 선행 부채다. 8번째를 덧붙이는 것은 회고 `2026-06-17-readme-slim-docs-split`이 이미 기록한 실패("거대 산문 문단을 소제목으로 분해하면 가독성이 크게 오른다")의 반복이라, 형제 문단을 신설하고 기존 문단은 한 글자도 건드리지 않았다.
- **`docs/` 무수정** — `docs/skills.md`·`docs/en/skills.md`는 0.6.15에서 이미 전용 `## Explaining forge` 절을 갖췄다. 다시 쓰면 중복이다.
- **`docs/index.html`(랜딩) 무수정** — 형제 규약은 ① 루프 서술 문단 ② `fg-eco` **스킬 카드** 두 자리에 실려 있는데, 이 규율은 스킬이 아니라 카드가 없고 ①은 "다음에 무엇을"의 자리라 주제가 다르다. 자연스러운 슬롯이 없어 억지로 넣으면 큐레이션된 디자인 리듬이 깨진다.
- **`B17` 미기재** — README는 `fg-doctor` 검사 ID를 **한 번도** 이름으로 부르지 않는다(실측: `A8`·`B8`·`B12`·`B16`·`B17` 전부 0회; `A8`은 `docs/team-workflow.md`에만 있다). ID는 `docs/skills.md`가 담는다.
- **eli5 귀속을 새 문단에 중복하지 않음** — Credits 절이 그 사실의 단일 소유자다.

## [0.6.15] - 2026-08-24

**forge가 자기 어휘를 독자가 안다고 가정해 왔다.** `verified: failed`·`unsealed tail`·"기둥 1"·`wall: stalled-waiting`은 문서를 안 읽은 설치자에게 암호이고, `fg-help`가 존재하는 이유가 그것이다. 이번 릴리스는 그 가정을 끊는 항상-on 출력 규율을 도입하고, 그 규율이 22곳에 복제된 대가를 `fg-doctor` 검사로 지킨다. 두 차례의 적대적 리뷰(forge 6렌즈 · Codex)가 초판의 결정 두 개를 뒤집었고, 그 반박이 옳았다.

### Added
- **항상-on `**Explaining forge**` 규율 (22개 `SKILL.md`).** 각 스킬의 `**Language**` 블록 옆에 세 규칙을 인라인한다 — forge 전문용어는 한 메시지 안 첫 등장에서 즉시 주석(몇 단어, 문단 아님) · 목적을 메커니즘보다 먼저 · 결론 먼저 + 사용자에게 갖는 의미로 닫기. **`eco` 게이트와 무관하다.** [dreambigou/eli5](https://github.com/dreambigou/eli5)(MIT)에서 **개념만** 각색했으며 코드 vendoring이 아니다(파일 복사 0). 청중 표 24행(나이·학년·관계·직무)은 버렸다 — forge 출력을 5살이나 배우자나 디자이너가 읽지 않으므로 남길 청중 축이 없고, 변화는 사람 사이가 아니라 **숙련도 사이**에 있다. ADR `260824-134246`.
- **`fg-doctor` 검사 B17 — canonical 본문 드리프트 가드** (`forge-doctor.sh`/`.js` 두 트윈). canonical 본문의 **단일 정의**(신규 `scripts/explaining-forge.rule.txt`)를 22곳 전부에서 **verbatim 포함**으로 요구하므로, 헤딩을 남긴 채 본문을 삭제·축약·약화·**반대로** 쓴 경우까지 잡는다. **포함**(동일성 아님)이라 `skills/fg-ask/SKILL.md`의 의도된 상위집합(문장 하나 추가)이 **예외 목록 없이** 통과한다. severity는 **warning** — 형제 산문 드리프트 검사(B12·B13·B15·B16)와 같은 rubric이고, 스타일 문단 누락은 릴리스 파손이 아니다. 적용은 **forge 리포 한정**이며 스코프는 **최상위** 매니페스트 `name`으로 판정한다(사용자 프로젝트의 자기 스킬이 오탐되면 AI-free CI 게이트가 깨지고, 중첩 `"author": {"name": "forge"}`는 발동시키지 못한다). `skills/fg-doctor/SKILL.md`의 Group B 카탈로그에 등재했다.
- **`ECO.md`에 형태↔어휘 분업 명시.** 간결 규칙(caveman 차용)은 **형태**(길이·군더더기), 새 규율은 **어휘**를 지배한다 — **주석은 군더더기가 아니므로** 간결함이 주석을 지우지 않는다. `eco` off = 장문+주석, on = 간결+주석이며 주석은 두 상태에서 불변이다.
- **테스트.** behavior `42 → 54` assertions(9 B17 케이스 — 부재·canonical·**상위집합**·heading-only·truncated·altered·mention-only·스코프·중첩 name), parity `8 → 11` cases(멀티라인 `name`·중첩 `name`·canonical 변조 — 실제로 갈렸던 세 형태).

### Changed
- **`eco`는 손대지 않았다.** 새 규율을 `eco`에 번들하지 **않은** 것이 이 릴리스의 핵심 결정이다: `eco` 기본값이 `false`이고, 주석을 가장 필요로 하는 사람 — forge를 방금 설치한 사용자 — 이 바로 eco를 켜 봤을 리 없는 사람이므로 번들하면 규율이 거꾸로 배달된다. ADR-0014가 caveman을 eco에 번들한 것과 **의도적으로 다른** 결정이며, 차이의 근거는 caveman이 토큰 절약(축=비용)이고 이것은 정확한 전달(축=품질)이라는 것이다. `eco` 동작 5종(모델 캡·ECO 주입·YAGNI 렌즈·prose 압축·요약 표)은 전부 현행 유지.
- **문서 4곳 정합** — ADR `260824-134246`(개정 이력 포함), `docs/skills.md`·`docs/en/skills.md`(신규 `## Explaining forge` 절, 이중언어 절 구조 1:1), `CLAUDE.md`「스킬 편집 규약」, README 이중언어 크레딧.

### Fixed
- **B17 스코프 가드의 트윈 불일치와 오탐** (적대적 리뷰 후속). 초판은 `plugin.json`을 raw 텍스트로 grep해 두 결함을 냈다 — ① `{"name":\n  "forge"}`처럼 값이 다음 줄에 있으면 `sh`는 exit 0, `js`는 exit 2(JS `\s`는 개행을 넘고 `grep`은 줄 단위)로 **ADR-0022 트윈 계약을 위반**했고, ② `{"name":"my-plugin","author":{"name":"forge"}}`면 두 트윈 모두 error를 내 **남의 리포에 forge 내부 문단을 붙이라고 명령**했다. `jname`(최상위 첫 `name`, `jver` 관례와 동일한 줄 경계)으로 교체해 둘 다 해소했고 parity 픽스처로 고정했다.
- **B17이 마커 존재만 보던 결함** (Codex 적대적 리뷰, verdict `needs-attention`). 헤딩을 남긴 채 세 지시를 삭제·약화·반대로 써도 통과했고, 마커를 *설명하는* 텍스트만으로도 통과해 **B17을 문서화하는 파일이 영구 맹점**이 될 수 있었다(`skills/fg-doctor/SKILL.md`가 그 파일이다). 이 지적이 초판의 Non-goal("본문 비교 검사로 승격하지 않는다")을 뒤집었고 옳았다 — 그 근거가 *정확히 일치*를 전제했는데 **포함** 검사면 예외가 0건이다(canonical 529 코드포인트가 22곳 전부에 연속 부분문자열, `fg-ask` 변종은 접두를 갖는 상위집합).
- **B17 severity가 `fg-doctor` 자기 rubric과 모순되던 것.** `skills/fg-doctor/SKILL.md`가 "error = state/release actually broken · warning = drift that misleads but doesn't block"을 정의하고 `forge-doctor.sh`의 B16 주석이 같은 규칙("drift, not breakage → warning")을 적어 뒀는데, 초판 B17만 `error`였다. `warning`으로 내렸다.

## [0.6.14] - 2026-08-22

**직전 릴리스가 문서를 반만 고쳤다.** 0.6.13은 Stop 훅을 출하했지만 사용자 문서는 **문장 하나씩만** 갱신돼 있었고, 그중 README의 L3 불릿은 자기모순이었다 — 머리 문장은 *"사용자 조작이 필요하지 않다"* 인데 본문은 옛 메커니즘(`/goal` 붙여넣기, 없으면 한 사이클 후 멈춤)을 그대로 서술했다. 원인은 그 작업이 사용자 문서를 **문장이 아니라 파일 단위로 열거**한 것이고, 그 교훈은 같은 작업의 회고에 이미 적혀 있었다. 기능 변경은 없다.

### Fixed
- **README(이중언어) L3 불릿 전면 재작성.** 자기모순을 없애고 인과를 순서대로 적었다 — 턴은 모델이 도구 호출을 멈추면 끝나고 그것을 막는 메커니즘은 Stop 훅뿐이라 예전에는 `/goal`이 필요했다 → 이제 주행이 `drive.md` 마커를 쓰고 훅이 그 마커가 사는 동안 `exit 2`를 낸다 → **마커를 지우는 것이 "멈춰도 된다"** 이며 모든 벽·종료 상태·사람만 끝낼 수 있는 대기(워크플로 스크립트 승인) 직전에 지워진다 → 상한 30분·차단 50회가 죽거나 도는 주행이 세션을 가두는 것을 막는다 → `/goal`은 **폴백**(훅은 세션 시작 시 로드되므로 forge를 설치·갱신하기 전에 시작된 세션에는 훅이 없고, 거기서는 종전 동작이 그대로다).
- **README(이중언어): "forge는 훅 하나를 배포한다" → 둘.** 첫째는 `SessionStart`(미봉인 잔여를 세션 컨텍스트에 주입), 둘째는 `Stop`(무인 주행 연속성 — 주행의 `drive.md` 마커가 살아 있고 상한 안일 때만 막으므로 **주행하지 않는 세션은 무영향**).
- **`docs/state-contract`(이중언어)에 `drive.md`를 추가.** 디렉터리 레이아웃과 생산자·소비자 표 양쪽에 넣고(생산자 `fg-next all`·`fg-loop` / 소비자 forge의 `Stop` 훅 + `fg-doctor` A9), 훅 절을 "훅은 **둘**"로 갈라 `Stop`은 `drive.md` 항목이, 이 절은 `SessionStart`를 다룬다고 명시했다. **새 휘발 상태 파일이 상태 계약 문서에 없던 것**은 0.6.13의 실제 누락이었다.

## [0.6.13] - 2026-08-22

**`/goal`을 치지 않아도 주행이 끝까지 간다.** `/fg-next all`이 한 사이클 후 멈춘다는 보고의 원인은 버그가 아니라 구조였다 — 턴이 끝나는 것을 막는 하네스 메커니즘은 **Stop 훅 하나뿐**인데 `/goal`은 사용자만 칠 수 있어, 스킬이 아무리 "계속하라"고 적어도 보장이 없었다(0.6.x 내내 `DRIVE.md`가 이 한계를 정직하게 적어 왔다). 이번 릴리스는 **forge가 자기 Stop 훅을 배포**해 그 보장을 가져온다. 그리고 이것은 **ADR-0028이 이미 기각해 둔 대안을 뒤집는 것**이라, 기각 사유 셋에 조항별로 답한 개정을 함께 남겼다 — 기각 목록은 읽어야 하는 자료이고, 뒤집을 때는 새 ADR이 아니라 개정이다.

### Added
- **forge가 배포하는 `Stop` 훅 — `/goal` 없는 무인 주행.** `hooks/hooks.json`에 `Stop` 항목이 생겼고(검증된 `SessionStart` 항목과 구조 동일, 같은 `run-hook.cmd` polyglot 디스패처), 본체는 결정론 트윈 `scripts/forge-hook-stop.{sh,js}`다(ADR-0022 — behavior 테스트 10케이스 ×2트윈, parity 16케이스). 주행이 진입 시 `<forge-root>/drive.md`(`started` epoch · `blocked` · `session`)를 쓰고, 훅은 그 마커가 살아 있고 상한 안이며 이 세션의 것일 때 **`exit 2`로 턴 종료를 막는다**. **훅은 벽을 판정하지 않는다** — 주행이 종료 상태·벽에서 마커를 지우는 것이 "멈춰도 된다"의 표현이고, 리포에서 가장 위험한 물건일수록 `.forge/` 상태 머신을 복제하지 않는 단순함 자체가 안전 장치다. **동의는 `all`/`fg-loop` 호출 자체** — 새 config 키도 새 토글 스킬도 없다(`all`은 이미 「벽까지 주행」으로 정의돼 있었고, 한 사이클 정지는 의도가 아니라 못 지킨 약속이었으므로 의도 복원에 통행료를 받지 않는다).
- **안전 불변식과 두 상한.** 모든 실패·모호 경로가 정지를 **허용**한다 — 마커 없음·상한 초과·다른 세션·파싱 불가·카운터 쓰기 실패·시계 없음·forge 프로젝트 아님 → 전부 `exit 0`. 하네스 자신도 `exit 0`은 진행, **`exit 1`은 비차단 오류로 역시 진행**이므로 스크립트가 죽어도 세션이 갇히지 않는다. 상한은 **30분**과 **50회 차단**이고 둘은 *다른* 실패를 막는다 — 주행 중 죽은 세션이 남긴 마커는 시간 상한만, 같은 단계를 재도출하는 주행은 반복 상한만 끊는다. 이것이 belt-and-braces가 아닌 이유: 공식 문서 확인 결과 **하네스는 Stop 훅에 루프 보호를 전혀 제공하지 않는다**(`stop_hook_active` 류 입력 필드 없음). 폭주 방지는 전부 forge가 진다.
- **`fg-doctor` A9 — 낡은 주행 마커 경고.** 30분 상한을 넘긴 마커(또는 `started:`가 파싱 불가한 마커)는 아무것도 막지 않지만 "어떤 주행이 정리하지 않고 나갔다"는 뜻이므로 보고한다. 읽기 전용 — 자동 삭제하지 않는다.

### Changed
- **`DRIVE.md` Part 2 재작성 — 주경로가 `/goal`에서 훅으로.** 단일 정의이므로 여기가 정본이고, 두 차선은 마커 형태·삭제 지점만 자기 `SKILL.md`에 담는다. `/goal`은 **폐기되지 않고 폴백**으로 남는다 — 훅은 세션 시작 시 로드되고(설치·갱신 직후 세션에는 없다) 플러그인이 비활성일 수도 있으며 **그 부재는 설계상 조용하다**. 그래서 붙여넣기 라인은 "훅이 살아 있지 않다고 볼 이유가 있을 때"만 제시한다(훅이 일하는데 매번 출력하면 소음이다). 사용자 문서 이중언어 3쌍(`README`·`docs/skills`·`docs/forge-vs-loop-engineering`)에서 *"`/goal`이 필요하다"*·*"진짜 턴 경계를 넘는 유일한 수단"* 같은 이제 거짓인 문면을 정정했다.
- **두 차선의 마커 생명주기.** `fg-next all`은 네 벽 + 종료 상태 + **사람이 물리적으로 필요한 지점**(워크플로 스크립트 승인)에서, `fg-loop`은 아홉 벽 + goal-met + **`waiting` 턴 종료**에서 마커를 지운다. `waiting`이 특히 놓치기 쉽다 — 벽이 아니지만(ADR-0016) 외부 증거가 오기 전엔 진행할 수 없으므로 마커가 살아 있으면 아무 지역 행동으로도 바뀌지 않는 것에 대고 턴이 헛돈다. **`loop.md`에는 아무 필드도 추가하지 않았다** — 마커를 별 파일로 둔 덕에 fg-loop의 "필드 발명 회피" 결의가 유지된다.
- **ADR-0028 개정 2건.** (1) 원 ADR이 기각한 *"스킬이 settings.json에 지속 Stop hook 자동 설치"* 의 세 사유가 이 설계에서 각각 왜 성립하지 않는지 — **settings.json을 안 건드리고 플러그인이 자기 `hooks.json`으로 배포**(공식 문서가 명시하는 위치, forge가 이미 `SessionStart`로 쓰던 검증된 경로), **효과가 마커 조건부**라 주행하지 않는 세션은 무영향, 그리고 "죽으면 멈춤 불가"는 두 상한이 정확히 막는다. (2) 결정 2 「`/goal`을 operating premise·주경로로」가 **주경로는 훅, `/goal`은 폴백**으로 이동.
- **`CLAUDE.md`에 「이 환경의 셸 함정」 6항목 승급.** 두 세션에 걸쳐 8번 밟았고 전부 "명령이 조용히 틀린 답을 낸다"는 같은 부류다 — 인용하지 않은 글롭이 zsh에서 명령 전체를 실패시킴, `grep -c`가 미매치 시 exit 1이라 `|| echo 0`이 이중 출력을 냄, `cmd > f 2>/dev/null`이 **셸** 리다이렉션 오류를 못 잡음, 미인용 변수의 단어분할 없음, `grep`(실은 ugrep)의 멀티바이트 컨텍스트 패턴 실패, 경로를 기억으로 짚어 "테스트가 깨졌다" 오판. 특히 셋째 항목은 이번에 **테스트가 잡았다** — 훅에서 stderr는 `exit 2`의 차단 메시지가 되므로 "exit 0이면 무출력"이 위생이 아니라 계약이고, `>` 리다이렉션의 stderr가 누구 것인지는 코드를 봐도 안 보여 리뷰로는 못 잡는다.

### 정직한 한계
- **훅은 세션 시작 시 로드되므로 배포한 세션에서는 발동하지 않는다** — `.claude/agents/` 카드와 동형의 제약(ADR-0024). 그래서 작업을 두 part로 쪼갰고(part 1은 **동작 무변화**로 출하), **하네스가 플러그인 Stop 훅을 실제로 등록하는지는 다음 세션의 첫 주행이 확인한다.** 배선 자체는 실제 리포에서 실제 디스패처(`hooks/run-hook.cmd stop`)로 검증했다 — 유효 마커에 `exit 2` + 지시문·카운터 증가, 상한 3종 전부 `exit 0`, 마커 삭제 후 `exit 0`, node 트윈 일치. **미지원이면 훅이 아예 안 걸려 종전 동작으로 안전히 퇴화한다**(피해 0).
- 상한 숫자(30분·50회)는 원리에서 도출한 값이 아니라 고른 값이다. 관측이 쌓이면 조정한다.

## [0.6.12] - 2026-08-22

**정해지지 않은 것은 기본값 하나였다.** `fg-agenda`가 제자리걸음처럼 느껴진다는 보고를 받고 코드를 뒤졌더니, `SKILL.md`는 이미 *"next question in this same conversation, **or stop**"* 으로 **둘 다 허용**하고 있었다 — 결함이 아니라 **모호한 기본값**이었고, 실행자는 세 번 다 보수적으로 `stop`을 골랐다. 한 세션에서 세 번 돌리는 동안 결정은 4건 났는데 열린 질문은 5 → 8로 늘었고, 그것이 **건강한 초기 발산**이라는 사실을 화면의 무엇도 말해주지 않았다. 그래서 이번 릴리스가 고친 것은 문장이 아니라 **기본값 하나와 화면에 없던 오리엔테이션**이다. 덤으로 지난 세 릴리스가 반복한 실패가 이번엔 재발하지 않았다 — 「순차로 하나씩」과 「호출당 하나」를 구별해 편집 대상을 6지점으로 좁혔고, **회귀 가드가 반대 방향의 실수(과잉 삭제)를 기계로 막았다.**

### Changed
- **`fg-agenda` working 모드의 종료 기본값이 `stop` → `continue`.** 이제 질문 하나를 해소하면 **같은 대화에서 바로 다음 질문**으로 잇고, 세션은 사용자가 멈추라고 할 때나 `## 열린 질문`이 0이 될 때 끝난다. `"one at a time"`은 **삭제하지 않고 *순차*의 뜻으로 보존**했다 — 지우면 질문을 뭉쳐 묻는 것으로 오독된다. 멈추는 방법은 세션 첫 블록에서 **한 번만** 안내한다: 매 질문에 붙이면 ADR-0015가 폐기한 *"계속할까요?"* 가 되어 반복감을 **늘린다**(토글 한 번이 매 질문 확인으로 바뀔 뿐). 핸드오프 표는 이제 세션이 끝날 때만 뜨므로 *"다시 fg-agenda"* 시그널 자체가 사라지고, `질문 해소` 케이스의 `방금 한 것`은 **이번 세션에 해소한 개수**를 담는다.
- **`orientation block` — 매 질문 앞에 뜨는 대화 중간 출력.** 목적지 한 줄 · `결정 N · 열린 N · 안개 N` · 지금 푸는 질문. 세션이 더 이상 질문마다 끝나지 않으므로 이것이 유일한 오리엔테이션이다. 네 값이 **전부 `agenda.md`에서 파생**되어 새 절·필드가 **0**이고 소비자 3곳(`fg-status`·`fg-ask`·`fg-drop`)이 안 바뀐다 — fg-loop이 `waiting`을 최상위 필드 대신 기존 원장에 흡수한 선례와 같은 결의다. **핸드오프 표가 아니므로** `HANDOFF.md`는 불변(표는 종료 시 1회, 블록은 매 질문 앞). **의도적 공백을 문서에 명시했다**: 블록은 개수를 보여주지 *궤적*을 보여주지 않는다 — `open 8`이 줄고 있는지 늘고 있는지는 파생 불가이고(이력을 안 남긴다) 영속하려면 이 스킬이 스스로 금지한 필드 발명이 필요하다. 누가 실수로 "고치지" 않도록 알려진 맹점으로 적어 뒀다.
- **open → work 경계는 유지하되 *왜* 멈추는지를 보여준다.** 의제를 만든 세션은 여전히 아무것도 해소하지 않고 멈춘다(지형을 다 보기 전에 답하면 답이 편향된다 — 질문 1에 답하느라 범위를 좁히는 동안 그것을 뒤집을 질문 5는 아직 안 쓰였다). 다만 기존 문면은 `"resolves nothing"`이라는 **사실만 있고 이유가 없어서** "일을 덜 하고 다시 오라"로 읽혔다. 강제 재트리거 1회는 그 대가로 감수하되 이제 값이 보인다.
- **「호출당 하나」를 주장하던 문서 4지점 정정 (이중언어 2쌍).** `docs/agenda.md`+영문 짝의 *"다시 트리거할 때마다 … 한 번에 하나씩"*, `docs/skills.md`+영문 짝 카탈로그 표의 `다음` 열 *"`fg-agenda` 재트리거로 다음 질문"*. `CLAUDE.md`의 fg-agenda 항목에도 종료 기본값을 한 구절 넣었다. **`README`(이중언어)·랜딩 `docs/index.html`·매니페스트 2개는 불변** — 거기 적힌 "하나씩"은 *순차*를 뜻해 여전히 참이고, DoD의 회귀 가드 2건이 그 보존을 잠갔다(`README.ko.md` 2건·랜딩 1건 불변).

### Fixed
- **`#118`~`#120`이 세 번 반복한 "사이트를 놓친다"가 재발하지 않았다** — 그리고 이번엔 **반대 방향 실수까지 막혔다.** 그릴링에서 `fg-agenda` 언급 28파일을 전수 열거한 뒤 「순차」와 「호출당 하나」라는 **다른 두 주장**을 구별해 편집 대상을 6지점으로 좁혔다. 구별이 없었다면 README·랜딩·매니페스트까지 손대 참인 서술을 지웠을 것이고, DoD의 값-불변 회귀 가드가 정확히 그 과잉을 기계로 잠갔다. 0.6.11이 넣은 runnable-DoD 규칙의 첫 적용 사례이며, 그 DoD 11개는 **부정 체크(`→ 0`)를 하나도 쓰지 않고** 전부 긍정(`≥1`) 또는 값-불변으로 인코딩됐다 — 준비 중 `grep -c`의 미매치 exit 1이 출력을 어긋나게 한 일이 또 한 번 있었기 때문이다(같은 세션에서 네 번째, 전부 "부정 체크는 fail-open" 계열).

## [0.6.11] - 2026-08-21

**지난 릴리스가 넣은 규칙이 이번 릴리스의 결함을 만들었다.** 0.6.10의 `Changed`는 *"다중 사이트에 걸친 DoD는 사이트를 열거하거나 전수 탐색 명령(`grep -c … → 0`)을 적는다"* 를 지시문으로 승급했다. 그 처방을 따른 다음 작업에서 DoD 인코딩 결함이 **2건** 났다 — 하나는 카탈로그 행이 예산을 먼저 먹어 **작업을 시작하기도 전에 통과 상태**였고, 하나는 같은 plan의 「하지 않을 것」이 *보존하라*고 적은 문자열을 금지했다. 규칙은 존재했고 실행 시점에 적용되지 않았다. 그래서 이번 릴리스는 산문을 더 넣지 않고 **기계적 습관**을 넣는다: DoD의 각 명령을 작성 시점과 승격 시점에 한 번씩 돌려 사전 상태를 확인한다. 덤으로 드러난 성질 하나가 규칙의 중심이 됐다 — **부정 체크는 fail-open이다.** 깨진 명령도 `0`을 내므로 긍정 체크는 명령이 죽으면 실패로 보이지만 부정 체크는 **통과로 보인다**(이 작업을 준비하는 동안 `--include=*.md`가 셸 글롭으로 세 번 깨져 그중 두 번이 `0건`을 냈다).

### Changed
- **DoD 명령은 작성된 그대로 실행 가능해야 하고, 사전 상태를 기록해야 한다 (`PLAN-FORMAT.md` + `fg-ask` + `fg-run`).** 0.6.10의 사이트 열거 규칙 **뒤에** 새 규칙을 붙였다(그 규칙 자체는 유효했으므로 다시 쓰지 않았다 — 실제로 다음 작업은 plan이 지목한 사이트 밖에서 stale이 추가로 나오지 않은 첫 사례였다). 세 가드다 — **(a)** `→ N`(정확한 개수)은 슬라이스가 그 표면을 **소유할 때만**; 아니면 범위를 좁히거나(`sed -n '/^## X/,$p' | grep -c`) `≥1`로 쓴다. **(b)** `→ 0`(금지)은 그 문자열이 그 파일에서 **결코 정당하지 않을 때만**; plan 자신의 「하지 않을 것」과 교차 검토한다. **(c)** **부정 체크는 fail-open** — `0`은 명령이 실제로 돈다는 근거와 함께만 증거가 된다. 실행 주체는 둘이다: `fg-ask`가 DoD 확정 직후 각 명령을 1회 돌려 사전 상태를 기록하고(이미 통과하는 항목은 그 줄에 이유를 붙인다 — 해명할 수 없으면 오인코딩이니 다시 쓴다), `fg-run`이 승격 시 **기준선**을 잡아 불일치에 1회 경고하되 **막지 않고**(ADR 존재 확인과 동일한 비차단 규율 — 다른 세션이 작업을 먼저 했을 수 있다), `run.md`에 항목별 `baseline → after`를 남긴다. 마지막 것이 UAT의 증거가 된다 — `2 → 1`이 `1`보다 강하고 ADR-0009의 봉인 게이트가 그 증거에 걸려 있다.
- **`CONTEXT.md`에 「전진 체크」·「회귀 가드」 승급.** 위 규칙이 세 스킬 문서에 걸쳐 이 구분을 하중 요소로 만들었다 — "이미 통과하는 DoD 항목"을 결함으로 볼지 정상으로 볼지가 완전히 갈리기 때문이다(전진 체크가 이미 통과하면 오인코딩, 회귀 가드가 이미 통과하면 정상). 세 곳이 같은 단어를 다르게 읽으면 규칙이 깨진다.

### Fixed
- **`fg-security` 문서 모순 5건과 노출 누락 (README 이중언어 · `docs/` 이중언어 · `CLAUDE.md`).** 0.6.10이 스킬을 6곳에 문서화했지만 서로 어긋난 채였다. **거짓 주장 삭제** — README 비교표의 *"전용 보안 감사 스킬(OWASP/STRIDE)은 GStack의 `/cso`가 한다"* 불릿은 이제 forge가 그것을 갖고 있으므로 거짓이다. **열 밀림 수리** — `docs/skills.md` 카탈로그 표의 `fg-security` 행은 파이프 개수는 맞는데 `입력` 칸에 출력이, `출력` 칸에 비고가, `다음` 칸에 트리거가 들어 있었다(열 개수로는 검출되지 않는 종류다). **stale 서술 정정** — `CLAUDE.md`가 아직 산출물을 리포 안 `.forge/security/`에 두고 *"네 번째 전역 예외"* 라 적고 있었다(0.6.10이 뒤집은 설계다). **누락 보강** — 비교표 축 행·사용 사례 표의 「보안 점검」 행·크레딧 절의 cloudflare vendoring 귀속. 함께 `전역 예외 두 개` → `세 개`(`.forge/visual/` 누락).
- **스킬 개수 표기 4곳 (`docs/index.md`·`docs/en/index.md`·`docs/forge-vs-loop-engineering.md`+영문 짝).** 0.6.10이 22개로 올렸으나 이 넷이 `21개`/`Twenty-one`/`20개 … 16개`로 남아 있었다. 0.6.10의 `Fixed`에 적힌 "문서 드리프트 2건"이 **불완전했다**는 뜻이다 — 같은 릴리스의 카탈로그 사이트 열거가 여전히 다섯 곳을 놓쳤고, 그것이 위 `Changed`의 동기다.

## [0.6.10] - 2026-08-20

**스킬이 22개가 됐고, 새 기능 둘이 각각 두 번 만들어졌다.** 이번 릴리스의 실질은 `fg-security`(코드베이스 보안 감사)와 `fg-loop`의 토큰 지출 상한이지만, 성격을 정하는 것은 **두 기능 모두 봉인 전 적대적 리뷰(`fg-adversarial-review`)가 핵심 결함을 잡아 같은 릴리스 안에서 다시 만들어졌다**는 점이다. 하나는 실제 지출의 1.928배를 세고 있었고(두 트윈이 같은 실수를 해 parity 테스트가 전부 green이었다), 다른 하나는 *"취약점 목록은 절대 git 추적되지 않는다"*는 보증이 **forge 자기 리포에서만** 참이었다. 둘 다 사용자에게 도달하기 전에 고쳐졌고, 그 교훈은 ADR 개정과 지시문 한 줄로 남았다.

### Added
- **`fg-security` — 코드베이스 보안 감사 스킬(22번째, 루프 밖).** 방법론은 [cloudflare/security-audit-skill](https://github.com/cloudflare/security-audit-skill)을 MIT 귀속과 함께 **vendoring**했다 — `AUDIT.md`(업스트림 `SKILL.md`) + 공격 유형별 플레이북 9종 + `report-schema.json`·`validate-findings.cjs`를 **업스트림과 바이트 동일**하게 두고 진입 파일만 개명했다(forge는 `skills/<name>/SKILL.md`로 자동 탐색하므로 이름 충돌과 중첩 오탐을 피한다). **forge가 더한 것은 셋뿐** — ① findings가 리포트에서 끝나지 않고 심각도 게이트(CRITICAL·HIGH 제안 / MEDIUM 제안+묶기 권고 / **LOW·INFO는 plan 없음**)를 통과한 것만 사람 승인 후 `generated-by: fg-security` fix-forward 백로그 plan이 된다 ② 산출물은 **리포 밖**(업스트림 기본값 `~/security-audit-skill/`)에 남아 커밋 경로가 존재하지 않는다 ③ 무인 주행(`fg-next all`·`fg-loop`)에서 항상 skip. 봉인 게이트가 아니다(게이트는 `verified:`와 회고뿐). 생성 plan은 finding을 `run/index`로만 참조하고 **재현 경로를 인용하지 않는다** — 리포트가 리포 밖으로 나가면 plan이 리포 안에 남는 유일한 취약점 정보이고 비-기본 브랜치의 `backlog/`는 통째로 git 추적된다. ADR `260820-215004`(+ 같은 날 개정).
- **`fg-loop`에 토큰 지출 상한과 `budget-exhausted` 벽.** `replan-cap`은 *라운드*만 묶고 지출은 아무도 보지 않았다 — 한 라운드가 `grep` 한 번일 수도, 컨텍스트를 매 iteration 재전송하는 워크플로우일 수도 있으므로 라운드 수는 비용의 나쁜 대리지표다. `loop.md`에 최상위 필드 2개(`budget-tokens` · `budget-spent · since:`)를 두고, 결정론 트윈 `scripts/forge-loop-spend.{sh,js}`가 세션 + `subagents/` 트랜스크립트의 `message.usage` 4필드를 `since` 이후 델타로 합산해 **경계당 1회 호출**로 판정한다(exit 3 초과 · 4 사전예측 · 5 측정불가→`blocked-health` · 0 통과). 벽은 `replan-round`를 소비하지 않고 fix-forward도 만들지 않으며, 해제는 사람이 `budget-tokens`를 올리는 것뿐이다(`budget-spent`는 리셋하지 않는다 — `cap-exhausted`와 동형). §1 lean 계약을 깨지 않도록 기존 cap 질문에 흡수해 묻고 **기본값은 발명하지 않았다**(`none`이면 전부 우회). ADR-0016 개정 2건.

### Changed
- **프로젝트 자기 규정을 "에이전트 엔지니어링"으로 (8표면).** GitHub About · 매니페스트 3곳 · README 이중언어 쌍 · VitePress config ko/en · 랜딩 `<meta>`와 hero `data-l` 쌍. 기능 서술(한 작업 = 한 사이클 루프)을 **버리지 않고 범주를 얹는** 형태다 — 범주만 남기면 "무엇을 하는 도구인가"가 사라진다. `harness engineering(walkinglabs/learn-harness-engineering)` **출처 표기는 그대로 뒀다** — 실재하는 외부 프로젝트 이름이라 바꾸면 오기가 된다(정지 체크 하나가 그 표기의 생존을 기계로 지켰다). `fg-loop` 주행으로 처리(정지 체크 8/8, 태스크 2건 봉인).
- **반복 확인된 규율 2건을 지시문에 승급.** `CLAUDE.md` 이슈 연동 규칙 — 쪼갠 작업의 `이슈 추적:` 마커는 **마지막 태스크에만**(첫 태스크에 남으면 나머지가 미완인 채로 이슈가 "해결됨"으로 닫힌다; 네 번 반복해 매번 손으로 이관했다). `skills/fg-run/PLAN-FORMAT.md` — 다중 사이트에 걸친 DoD는 **검증의 종류가 아니라 사이트를 열거**하거나 전수 탐색 명령을 적는다(세 번 관측).
- **`fg-next/HANDOFF.md`의 핸드오프 표 적용 지점이 13곳 → 14곳** (`fg-security`가 실재하는 다음 단계를 갖는다).
- **ADR-0022 개정 — parity 테스트는 *일치*를 보장하지 *정확성*을 보장하지 않는다.** 두 트윈이 같은 파싱 전략을 쓰면 같은 실수를 하고 parity는 green이 된다(이 릴리스에서 실증됐다). 그래서 **외부가 소유한 스키마를 파싱하는 스크립트는 진실 대조(ground-truth cross-check)를 갖춘다** — 기대값을 손으로 적지 않고 `JSON.parse`로 계산해 대조하고, 픽스처에 함정 형태를 필수로 포함한다. 정직한 한계도 적었다: 대조가 머신 로컬 데이터를 요구하면 **CI로 강제할 수 없다.** 그리고 트윈을 **의도적으로 다른 방식**으로 구현하는 것을 권장한다(`forge-loop-spend`가 첫 사례 — `.sh`는 awk strip, `.js`는 구조 파싱).

### Fixed
- **`fg-loop` 지출 미터가 실제의 1.928배를 세던 것** — `usage.iterations[]`가 같은 4필드를 되풀이하는데 줄 전체 스캔이 또 셌고, `toolUseResult.usage`(서브에이전트 지출의 부모 되보고)까지 세어 이중 계상이 2종이었다. 실제 코퍼스에서 진실값과 정확히 일치(오차 0)하도록 정정. 함께 고친 것: 트랜스크립트 경로 도출(cwd 기준 + 모든 비영숫자 치환 — 이전에는 경로에 `.`·공백·비ASCII가 있는 리포에서 존재하지 않는 디렉터리를 봤다) · 측정 불가를 `spent=0`이 아닌 `BLOCKED`로 · 경계당 2회 호출이던 계약을 1회로(첫 호출이 `since`를 전진시켜 두 번째가 같은 구간을 다시 셌다) · `xargs` 분할 시 awk 부분합이 문자열로 이어붙던 것 · CRLF `loop.md`에서 bash만 죽던 것 · JS 정규식에서 `\r`이 line terminator라 원장에 `\r`이 남던 것.
- **`fg-security`의 노출 보증이 forge 자기 리포에서만 참이던 것** — 산출물을 리포 안 `.forge/security/`에 두고 *"`.gitignore`의 `.forge/*`가 덮는다"*고 단정했으나 그 규칙은 forge 리포에만 있고 forge는 대상 리포에 `.gitignore`를 쓰지 않는다. 빈 리포에서 `git add -A` 하면 취약점 리포트가 스테이징된다. 산출물을 리포 밖으로 되돌려 **커밋 경로 자체를 없앴다.** 곁들여 개념 융합 둘을 ADR에 명명했다 — ADR-0011의 "전역 예외"는 **브랜치 네임스페이싱**이고 git 추적과 무관하며(기존 예외 둘은 전역이면서 **추적된다**), `!.forge/branch/`는 비-기본 브랜치 루트를 **통째로 추적**한다.
- **문서 드리프트 2건** — `marketplace.json`의 `Seventeen more sit outside`가 숫자만 갱신돼 남아 있던 것, `.forge/codebase/ARCHITECTURE.md`가 스킬을 "20개"로 적던 것(실제 21이었다).

## [0.6.9] - 2026-08-15

**문서가 읽히는 곳이 생겼다.** `docs/`의 한글 문서 6개는 GitHub에서 열어야만 읽을 수 있었고, 배포된 사이트는 랜딩 한 장뿐이었다. 이번 릴리스는 그 Markdown을 VitePress로 빌드해 사이드바·검색·다크모드를 갖춘 문서 사이트로 서빙하고, 영문판까지 얹는다. **플러그인 본체는 그대로다** — 스킬 21개도, 매니페스트도 바뀌지 않았고, 새로 생긴 `package.json`은 문서 도구일 뿐이다.

### Added
- **문서 사이트 — `gyuha.com/forge/docs/`.** `docs/`의 Markdown을 VitePress로 빌드해 사이드바 네비(시작하기·개념·가이드·레퍼런스)·로컬 검색(한국어 동작)·다크모드와 함께 서빙한다. 기존 랜딩은 `gyuha.com/forge/`에 내용·URL 그대로 유지되며, `.github/workflows/docs.yml`이 **두 산출물을 하나의 Pages 아티팩트로 조립**한다(루트=랜딩, `/docs`=VitePress). GitHub Pages 소스를 legacy(`main`의 `/docs` 폴더)에서 Actions로 전환. **Markdown은 옮기지 않았다** — 사이드바 그룹은 설정일 뿐이라 README의 `./docs/*.md` 링크 10개가 그대로 산다. 신규 진입 페이지 `docs/index.md`(시작하기) 추가.
- **영문 문서 — `gyuha.com/forge/docs/en/`.** VitePress i18n으로 **한국어를 root locale**에 두어 기존 한국어 URL이 하나도 바뀌지 않고, 영문 7개 문서가 `/en/`에 얹혔다. 언어 스위처는 같은 페이지의 짝으로 이동한다(`/docs/agenda.html` ↔ `/docs/en/agenda.html`). locale별 nav·사이드바·검색 UI 분리. 번역은 창작이 아니라 **이미 있는 영문 어휘로 되돌린 것** — `skills/*/SKILL.md`·`PLAN-FORMAT.md`·`HANDOFF.md`·`ECO.md`·`README.md`가 영문 원본이라 `grilling`·`active slot`·`work slice`·`seal`·`fix-forward`·`Just did`/`Next step`이 이미 확정돼 있고 그것을 그대로 썼다. 그래서 문서 사이트와 스킬 본문이 서로 다른 말을 하지 않는다.
- **ADR `260815-094725` — 문서 사이트는 왜 VitePress이고 왜 Pages 소스를 옮겼나.** 참고한 docs.opengsd.net의 실체는 Mintlify(외부 SaaS)지만, 그것을 쓰면 문서가 GitHub Pages 밖에서 서빙돼 랜딩과 도메인이 갈라진다 — "docs 폴더로 만들고 랜딩은 유지"라는 요구와 정면 충돌. Jekyll(디자인 자유도)·Docsify(SEO·해시 URL)도 기각. 대가는 이 리포에 **빌드 시스템이 처음 생긴다**는 것이며, 그 예외 범위를 문서 사이트 하나로 못 박았다.

### Fixed
- **`package.json`의 `"type": "module"`이 forge 스크립트 트윈 8개를 죽였다.** `scripts/*.js`(`forge-done`·`forge-doctor`·`forge-status`·`forge-merge`·`forge-statusline`×2·세션 시작 훅·`resolve-forge-root`)가 전부 CommonJS인데, 문서 도구로 넣은 이 필드가 **리포 전체 `.js`의 해석을 ESM으로 바꿔** `require is not defined`로 죽였다. bash가 있는 환경은 polyglot 래퍼가 가려 주지만 **`.js` 트윈이 존재하는 이유가 바로 bash 없는 Windows**다. 필드 제거로 복구(`.mts`는 확장자만으로 ESM이라 애초에 불필요했다). ADR이 "이 `package.json`은 문서 도구이지 플러그인 빌드가 아니다"라고 못 박은 바로 그 경계를 침범한 사례라, 같은 재발을 막는 문구를 CLAUDE.md에 남겼다.
- **다크모드에서 Mermaid 노드 21개가 읽히지 않았다.** 손으로 지정한 밝은 파스텔 `fill` 위에 다크 테마가 라벨을 `#ccc`로 칠해 명암비가 **1.33:1**까지 떨어졌다(WCAG AA는 4.5:1). `style` 지시자에 `color:#1a1a1a`를 박아 두 테마 모두에서 안전하게 고정 — 색 구분은 그대로 유지된다(측정 후 **10.17:1**, 3개 문서 48노드 전부 통과).
- **문서 사이트 전 페이지의 nav 로고가 404였다.** `themeConfig.logo`는 `head`와 달리 `base`가 접두되므로(VitePress `VPImage`가 `withBase` 적용) 절대경로를 쓰면 `/forge/docs/forge/icon.png`로 이중 접두된다. base 상대 경로 + `docs/public/icon.png`로 수정 — 문서 사이트 자산이 랜딩 자산 배치에 암묵 의존하던 것도 함께 끊겼다.
- **아티팩트 조립의 `examples` 복사가 조용히 중첩될 수 있었다.** `cp -R docs/examples _site/docs/examples`는 목적지가 이미 디렉터리면 소스를 그 안으로 넣는다 — `docs/examples/`에 `.md`가 하나만 생겨도 경로가 한 단계 깊어져 **CI는 초록인 채 문서 링크만 죽는다**. 목적지 명시형으로 바꾸고 `test -f` 가드 2개 추가.

### Changed
- **CLAUDE.md — 빌드 시스템 서술의 범위를 좁혔다.** "빌드·테스트·린트 시스템이 없다"는 무조건 서술이 거짓이 되어, 주어를 **플러그인 본체**로 한정하고 문서 사이트 예외를 명시했다. 검증 명령에 `npm run docs:build` 추가.
- **CLAUDE.md — 문서 사이트 UAT 필수 항목 2개 명문화.** 라이트모드 200 확인만으로는 부족하다는 것이 이번에 실증됐다 — (1) **다크모드 토글 후** Mermaid 명암비 확인, (2) 페이지의 **모든 자산 요청 200** 확인(`<img>` 404는 콘솔 에러를 내지 않아 "콘솔 에러 0건"을 근거로 삼으면 놓친다).
- **CLAUDE.md — 이중언어 동기화 대상이 README 1쌍에서 문서 7쌍 + README 1쌍으로 늘었다.** `docs/<name>.md` ↔ `docs/en/<name>.md`도 같은 규율이며, **절 구조를 1:1로 유지**(`##` 개수·순서, 표 행/열 수 일치)해 동기화 여부를 눈이 아니라 diff로 확인하게 했다. 쌍 누락 검사 명령 한 줄 포함.
- **README.md·README.ko.md** — 문서 사이트 링크를 양쪽에 추가하고, 영문 README는 영문 사이트를, 한글 README는 한국어 사이트를 주 링크로 두되 서로를 병기.
- **랜딩(`docs/index.html`)** — nav에 문서 링크 추가. 언어별로 목적지가 달라야 해서(`./docs/` vs `./docs/en/`) `data-l`을 `<a>` 자체에 단 언어별 앵커 두 개로 넣었다(ADR-0027 이중언어 규율).
- **`docs/*.md`의 소스 루트 밖 상대 링크 34개를 절대 GitHub URL로 정규화.** VitePress가 dead link로 빌드를 실패시키는데 `ignoreDeadLinks`로 덮으면 진짜 오타까지 숨는다.

## [0.6.8] - 2026-08-14

### Fixed
- **랜딩 페이지(`docs/index.html`) fg-help 드리프트.** v0.6.7의 fg-help 추가가 README·`docs/skills.md`에는 반영됐지만 `docs/index.html`에는 빠져, 스킬 수가 4곳(meta 설명 2곳·hero·JS meta)에서 "20/twenty"로 남고 스킬 카탈로그에 fg-help가 없었다. 스킬 수를 21/twenty-one으로 고치고, 카탈로그에 fg-doctor 다음 fg-help 항목을 KO/EN span 쌍으로 추가(ADR-0027 이중언어 규율). 직전 릴리스 `eb334d1`가 같은 index.html 드리프트를 고쳤던 재발 지점이다.

## [0.6.7] - 2026-08-14

**forge에 도움말이 생겼다.** 스킬이 21개까지 늘면서 "무슨 명령이 있고 어떻게 쓰나"가 실제 진입 장벽이 됐다. `fg-help`가 그 답이다 — 다른 곳에 사용법을 또 복사하지 않고, 각 스킬이 이미 가진 `description`을 단일 소스로 읽어 사용자 언어로 렌더한다.

### Added
- **`fg-help` — 사용법 도움말 리포터(읽기 전용·루프 밖).** `/forge:fg-help`(무인자)는 forge `fg-*` 스킬 전체를 루프 4단계 + 루프 밖 유틸리티로 그룹핑한 개요를, `/forge:fg-help <명령>`은 개별 스킬의 4줄 상세(무엇·언제·트리거·다음단계)를 낸다. 사용법 소스는 각 `skills/*/SKILL.md`의 frontmatter `description` **단일 정의**(사본 0) — `${CLAUDE_PLUGIN_ROOT}/skills/*/SKILL.md` glob으로 forge 스킬만 대상. 그룹 판별은 각 description의 "outside the loop" 문구로 자동(하드코딩 분류표 없음 — 스킬이 늘어도 자동 배치). 관대한 매칭(`name`·접두사 생략·한/영 트리거)에 없는 명령은 유사 이름 제안 후 개요 폴백. `fg-status`가 길 잃은 사용자에게 fg-help를 교차 참조. GitHub 이슈 #11 해결.
- **ADR 260814-104534 — fg-help는 왜 결정론 스크립트 트윈이 없는가.** 다른 읽기 전용 리포터(fg-status·fg-doctor·fg-done 봉인)는 전부 `.sh`/`.js` 트윈이지만, fg-help의 핵심 일은 영문 description을 **사용자 언어로 렌더**하는 것이고 스크립트는 번역을 못 한다. 스크립트로 하려면 한/영 사본을 저장해야 하는데 그것이 곧 단일 정의 규율이 금지하는 5번째 동기화 표면이다 → LLM 실행으로 결정. 대가로 출력이 byte-identical이 아니라 정확성을 **구조**로 검증(모든 스킬이 개요에 나오는가·`fg-help <명령>`이 지목 스킬을 찾는가).

### Changed
- **스킬 21개** (루프 4 + 루프 밖 유틸리티 17)로 카탈로그·매니페스트·이중언어 문서 동기. 핸드오프 표 제외 목록에 fg-help 추가(7→8곳 — 다음 단계가 고정적이지 않은 문서 유틸).

## [0.6.6] - 2026-08-10

**기다림은 실패가 아니다.** `/fg-loop`의 정지 체크가 CI처럼 남의 시계에 달린 증거에 의존하면, 지금까지는 "아직 안 끝남"이 "실패"로 읽혀 존재하지 않을 수도 있는 문제에 replan-round를 태우고, 끝내 사람이 해결할 수 없는 벽을 사람에게 넘겼다. 도구·인증이 없어 체크가 실행조차 못 되는 경우도 코드 결함과 구분되지 않았다. 이번 릴리스는 이 두 오분류를 각각 1급 상태로 분리한다 — [LoopX](https://huangruiteng.github.io/loopx/docs/)의 개념 각색(코드 vendoring 아님)이며, quota·tick 스케줄링은 forge에 다중 goal 경쟁이 없어 도입하지 않는다(ADR-0016 개정 2026-08-09).

### Added
- **`waiting` — 외부 증거 대기 (fg-loop).** 기초 질의에서 체크에 `evidence: external`을 선언하면(기본 off), 그 체크는 통과 전까지 **무조건 `waiting`** — 실패 아님·벽 아님. `replan-round`를 안 쓰고 fix-forward를 안 만들며, 사람에게 아무것도 요구하지 않은 채 턴만 끝낸다(증거 도착 후 재트리거로 재개). 판정은 선언만으로(런타임 추론 0 — 자기선언 알리바이 차단). 대가로 "빨간 CI"와 "미완 CI"를 구분할 수 없어 선언된 외부 체크는 자동 수리에서 제외된다 — 의도적 보수 선택. `waiting ×N`은 **신규 필드 없이** 기존 `## Check progress` 원장에 분리 계상(소비자 ripple 회피 규율).
- **`stalled-waiting` 벽 (fg-loop).** 연속 `waiting ×2` + 증거 불변이면 벽으로 승격 — 술어를 버린 설계에서 영구 대기를 막는 유일한 안전장치. 임계값은 기존 no-progress `×2`와 통일.
- **`blocked-health` 벽 + 능력 사전점검 (fg-loop).** 주행 첫 체크 실행 전에 각 체크 명령의 실행 파일을 도출해(`command -v`) 존재를 확인하고, 부재 시 소진 전에 정지. 사전 도출이 못 잡는 것(파이프 뒤 도구·미인증·권한)은 명령이 대상에 도달조차 못 한 명백한 경우만 보수적으로 사후 승격 — 애매하면 평범한 실패(실패를 환경 문제로 오분류하면 진짜 버그를 숨긴다). 사람에게 능력 목록을 묻지 않는다(lean 계약).
- **`wall: none` 전이 규칙 (fg-loop).** 재개 시 리셋 + waiting 턴 종료 직전 확인 + 회귀 시나리오 예시 고정 — 해결된 벽 원인이 남아 "해결할 벽"과 "할 일 없는 대기"로 동시 보고되던 결함(Codex 적대 리뷰 high 1건) 수정.

### Changed
- **fg-status** — 신규 벽 2종을 열거에 반영하고, 원장의 `waiting ×N`은 **비-벽으로 분리 보고**("사람이 할 일 없음, 재트리거로 재개" — 벽 문구에 섞으면 이 상태가 없애려던 오분류를 보고 층에서 재생산).
- **ADR-0016 개정(2026-08-09)** — quota 기각 이유를 "작업 규모"에서 "다중 상시 goal의 자동 시간 경쟁 부재"로 정확화(규모가 커져도 결론이 안 바뀌는 더 강한 기각). 채택 근거·핵심 트레이드오프(술어 없는 선언 판정 ↔ 자동 수리 제외 ↔ 상한 필수) 명문화.
- 소비자 문서 동기 — `CLAUDE.md` · `docs/skills.md` · `README.md`+`README.ko.md`(이중언어 쌍) 벽 열거 갱신.

## [0.6.5] - 2026-08-07

**다음 단계가 어디 있는지 더는 찾지 않아도 된다.** 스킬이 끝에서 내던 다음-단계 안내는 산문이었고, 주변 문장 사이에 묻혔다. 통증은 **길이가 아니라 찾기 어려움(위치)** 이었다 — 길이 축은 `eco` 게이트 뒤의 요약 표(ADR `260730-230321`)가 이미 다뤘다. 표는 *형태*라서 다음 단계가 사는 자리가 절대 움직이지 않는다. 그래서 이번 릴리스는 그 안내를 **고정 4행 핸드오프 표**로 바꾸고, 정의를 한 곳에만 둔다.

### Added
- **핸드오프 표 (`skills/fg-next/HANDOFF.md` 신설) — 형태의 유일한 정의.** 4행(`방금 한 것` · `다음 단계` · `시작하는 법` · `대안`)에 **헤더 필수**(GFM 렌더 조건이지 장식이 아니다 — 빼면 사용자에게 파이프가 보인다), 다음 단계가 실재하는 **13곳**에 적용되고 `eco`와 무관하게 **항상** 뜬다. 적용 13곳은 루프 4단계 + 유틸 9개(`fg-status`·`fg-next`·`fg-loop`·`fg-quick`·`fg-map`·`fg-doctor`·`fg-agenda`·`fg-adversarial-review`·`fg-agents`), 제외 7곳은 가리킬 다음이 없는 토글·설정(`fg-tdd`·`fg-eco`·`fg-statusline`)과 애초에 안내를 내지 않는 넷(`fg-cleanup`·`fg-drop`·`fg-visual`·`fg-merge`). 13개 스킬은 이 파일을 **참조만** 하고 형태를 복붙하지 않는다 — `FORGE-ROOT.md`·`DRIVE.md`와 같은 규율 ([ADR 260805-231104](./.forge/adr/260805-231104-handoff-table.md)).
- **조건부 다음 단계는 우선순위 규칙으로 채운다.** 이 형태가 자초하는 실패 모드이고 실제로 6곳에서 나왔다 — 산문은 *"봉인하되 편차가 크면 먼저 재그릴"* 처럼 조건을 달 수 있지만 **고정 셀은 못 한다.** 한 분기를 `다음 단계`에 못 박고 나머지를 생략 가능한 `대안`으로 밀면 표가 **스킬이 방금 하지 말라고 한 것을 지시**하고 `시작하는 법`이 그 트리거까지 준다. 하위 3규칙도 함께 못 박았다 — 때때로만 참인 것을 셀에 단정 금지 · 행 순서가 고정이므로 "먼저 놓아라"는 지시가 아님(no-op) · 한 사실에 소유자 둘 금지.
- **목록형은 표 아래 불릿** — 경로는 verbatim이라 줄일 수 없고 셀에 밀어 넣으면 열이 깨진다. 9곳이 여기 해당한다(`fg-doctor`의 fix hint와 `fg-loop`의 체크 증거가 이 규칙의 존재 이유 — 한 줄로 압축하면 그 스킬이 만든 유일한 실행 가능 정보가 사라진다).

### Changed
- **`eco`와의 역할 분담 — 우선순위가 아니라 역할이다.** eco 요약 표는 *무엇을 **했나***(축은 슬라이스, `eco: true`의 작업 종료 지점만), 핸드오프 표는 *다음에 **무엇을***(항상, 13곳). 둘이 함께 뜨는 지점에서는 각자 상대가 소유한 행을 뺀다 — 핸드오프 표는 `방금 한 것`을 빼고(eco의 `▸ 수행`이 더 자세히 담는다), eco 표는 `▸ 다음`을 뺀다. **핸드오프 표가 두 모드 모두에서 다음 단계의 유일한 소유자**이며, 그 덕에 다음-단계 부분은 eco on/off와 무관하게 똑같이 보인다(찾기 쉬움이 모드에 따라 달라지면 통증이 절반만 고쳐진다).
- **무인 주행에서는 위임 스킬이 표를 렌더하지 않는다** — `fg-next all`·`fg-loop`이 억제하고 주행자가 자기 단계(벽·완료)에만 낸다. 위임된 `다음 단계: fg-learn` 행이 새어 나가는 것이 곧 *"자꾸 fg-learn 하라고만 하고 봉인은 안 한다"* 는 정지 버그이며, **표는 산문보다 지시처럼 읽히므로 릴레이하면 더 나쁘다**(`DRIVE.md`).
- **표는 메뉴가 아니다 — 진술형은 불변**([ADR-0015](./.forge/adr/0015-fg-run-handoff-menu-others-stated.md)). `AskUserQuestion`으로 내지 않고, `대안` 행은 고르라는 질문이 아니라 다른 경로가 있다는 *진술*이며, 알리고 멈춘다. 체이닝은 여전히 `fg-next` 몫이다. 13곳 전부가 이 규율을 지키는 것 자체가 멱등성 보장이다 — 예외를 하나 두면 ADR-0015가 폐지한 반복 메뉴 버그가 되살아난다.
- ADR `260730-230321` 개정 — *"고정 양식 출력을 eco 게이트 뒤에 둔다"* 는 판단 **하나만** 대체됐다(나머지 11개 근거는 유효). CLAUDE.md의 핸드오프 규약에서 *"자연스러운 대화체로 전한다"* 는 지시는 폐지됐다 — 드리프트가 아니라 결정이다.
- 소비자 문서 동기 — `README.md`+`README.ko.md`(이중언어 쌍) · `docs/skills.md` · `docs/index.html`(KO/EN span 쌍) · `.forge/CONTEXT.md`에 **핸드오프 표** 승급(`_Avoid_`: eco 요약 표 · 봉인 요약).

### Fixed
- **영문 문서에 한글 표 형태가 박혀 있었다 — 적대적 리뷰 3렌즈가 전원 통과시킨 결함.** `HANDOFF.md`는 forge 규약대로 영문으로 쓰였고 *"every skill renders the table in the user's language — translate the row labels"* 라는 **올바른 지시까지 담고 있었는데**, 정작 `## The shape` 블록과 예시는 한글 라벨이었다. 지시와 예시가 모순이면 **모델은 예시를 따른다.** 자매 형식 문서 셋(`PLAN-FORMAT.md`·`RETRO-FORMAT.md`·`ECO.md`)은 전부 영문 canonical을 쓰는데 이 파일만 어긋났고, 그 한글 라벨이 13개 스킬 본문 **40여 지점**으로 퍼져 셀을 지칭하는 이름이 됐다. 영어 세션에서 한글 표가 그대로 나갈 위험이었다.
- **라벨 canonical을 영문으로 통일** — `Item` · `Detail` · `Just did` · `Next step` · `How to start` · `Alternative`. 스킬 본문은 이 이름으로 셀을 지칭하고, **화면 출력은 사용자 언어로 렌더**한다(한국어 세션의 출력은 종전과 동일하다). `HANDOFF.md`에 무엇이 번역되고 무엇이 verbatim인지 3분류하는 **"Language" 절**을 신설했다.
- **자연어 트리거는 verbatim이 아니다 (16곳 하드코딩 정리).** `HANDOFF.md`가 *"keep triggers verbatim"* 으로 트리거를 통째로 묶은 것이 틀렸다 — 슬래시 커맨드는 verbatim이 맞지만, 각 스킬 `description`에는 한/영 트리거가 **모두** 등록돼 있으므로 사용자 언어에 맞는 것을 골라 채워야 한다. 영어 사용자에게 `"계획 실행"` 셀을 건네면 실행할 수 없는 안내가 된다. verbatim으로 남는 것은 경로·`.forge/` 필드·`/명령`뿐이다.
- 같은 부류의 한글 하드코딩 정리 — `fg-next`의 진행 알림 3곳 · `fg-done`의 fg-map 제안 문구 · `fg-cleanup` 개시 문구 · STATUS에 기록되는 `retro: skipped (...)` 문자열 4곳(`fg-done`이 이미 쓰던 "in the user's language" 패턴으로 통일) · `fg-loop`의 `loop.md` 예시와 safety action class 정의(후자는 같은 파일 §4에 이미 있던 영문 목록과 **중복·불일치**였다).
- 랜딩 페이지 드리프트 2건(KO/EN 쌍) — 루프 절이 핸드오프 표를 언급하지 않았고, `fg-eco` 카드가 *"산문 핸드오프를 요약 표로 교체"* 라고 설명해 **핸드오프가 이제 항상 표라는 사실과 어긋났다**(eco가 교체하는 것은 종료 *요약*이다).
- 모바일 랜딩 페이지 가로 넘침 — grid item의 기본 `min-width:auto` 탓에 끊을 수 없는 토큰 하나(`"(backlog/active/executed/halted"`, 168px)가 1fr 트랙 둘을 208px로 밀어 올렸다. `min-width:0`+`overflow-wrap:break-word`로 고치고, 480px 이하에서는 유틸 그리드를 1열로 내린다(360px에서 2열은 섹션 높이를 4%밖에 못 줄이면서 EN 카피를 줄당 2–3단어로 쪼갠다).

## [0.6.4] - 2026-08-05

**"일을 어디에 담는가"에 답이 생긴다.** `fg-agenda`가 20번째 스킬로 들어오면서 한 단계보다 오래 사는 일을 담는 스킬이 셋이 됐는데(`fg-ask`·`fg-loop`·`fg-agenda`), **셋 다 대화로 시작하기 때문에** 문서만 읽고는 구분이 안 됐다. 다른 것은 *그 대화가 무엇을 못 박느냐*다 — 이번 릴리스는 그 축을 명시하고, 랜딩 페이지를 실제 상태(스킬 20개)로 맞춘다. 기능 변경은 없다.

### Added
- **3자 비교 파트 신설 (`README.md`·`README.ko.md`·`docs/index.html`)** — 7축으로 갈라 놓는다: 위치 · 첫 대화가 못 박는 것 · 담는 파일 · 답하는 사람 · 끝나는 조건 · 진행할 수 없을 때 · 수명. 한 줄 규칙은 **`fg-agenda`는 계획의 상류에 있고 · `fg-ask`가 계획을 만들고 · `fg-loop`은 계획 하류를 주행한다**. 선택 기준도 "지금 무엇을 댈 수 있나"로 못 박았다 — Work slices를 댈 수 있으면 `fg-ask`(기본), "완료"를 통과/실패 명령으로 표현할 수 있으면 `fg-loop`, 둘 다 못 하고 *"뭘 결정해야 하는지도 모르겠다"* 면 `fg-agenda`. `fg-loop`은 `fg-agenda`의 거울상(기계 검증 정지·무인 vs 판단 정지·HITL)이라는 것이 둘이 하나가 아닌 이유다.
- 랜딩 페이지의 비교는 `#lanes` 섹션으로 **스킬 카탈로그 직후·두 기둥 앞**(전체 8섹션 중 4번째)에 둔다 — 독자가 카드에서 `fg-loop`·`fg-agenda`를 막 본 직후 이 질문이 뜨는 자리. `비교`/`Compare` nav 링크와 모바일 리플로(표는 자체 컨테이너에서만 가로 스크롤)를 함께 배선했다.

### Fixed
- **랜딩 페이지의 낡은 스킬 개수 6곳** — `18개 스킬 / 14 유틸리티`가 실제 `20 / 16`과 어긋나 있었다. 사람이 읽는 5곳(`meta description` · hero 문단 · hero 통계 블록 · 스킬 절 제목 · 유틸 배지)에 더해 **언어 토글이 title·description을 다시 써넣는 JS `LANG_META`**까지 고쳤다 — 이 JS를 놓치면 EN으로 토글하는 순간 "eighteen"이 되살아난다.
- **랜딩 페이지에 카드가 없던 스킬 2개** — `fg-visual`·`fg-agenda`가 **0회** 등장했다. 두 카드를 추가해 페이지의 카드 집합이 디스크의 `skills/` 20개와 정확히 일치한다(파일시스템 교차 검증, 누락 0·잉여 0).
- **이중언어 드리프트 1건** — 루프 절 KO가 *"동의하면 그 자리에서 다음 스킬을 실행합니다"*로 [ADR-0015](./.forge/adr/0015-fg-run-handoff-menu-others-stated.md)가 폐지한 자동 체이닝을 계속 설명하고 있었다(EN은 이미 `fg-next`를 가리킴). 핸드오프는 알리고 멈추며 체이닝은 `fg-next` 몫이라는 현행 계약에 맞췄다. `docs/index.html`의 KO/EN span 쌍 규율([ADR-0027](./.forge/adr/0027-docs-index-single-file-bilingual.md))이 정확히 이런 한쪽-만-갱신을 막으려는 것이었다.
- 상태 트리에 `loop.md`·`agenda.md` 추가(양 언어) — 새 비교 표의 "담는 파일" 주장이 같은 페이지에서 확인된다.

## [0.6.3] - 2026-08-05

**아직 내리지 않은 결정이 사는 자리가 생긴다.** forge의 산출물은 전부 *빌드* 산출물이고(`plan.md`의 Work slices) ADR은 **이미 내려진** 결정을 기록한다. 그래서 안개 속의 큰 작업은 둘 중 하나가 됐다 — fg-ask가 억지로 완결된 계획을 만들거나, 결정이 대화·회고 산문에 흩어져 사라지거나. 후자는 이 리포에서 관측된다(회고 두 개가 후속 후보 8건을 산문에 흩어 놓았고, 작업 `#105`의 (c)안은 어디에도 기록되지 못했다).

### Added
- **fg-agenda 신설 (20번째 스킬, 루프 밖 계획 유틸리티) — 결정 대기열.** `.forge/agenda.md` 한 파일에 5개 절(목적지·결정된 것·열린 질문·아직 또렷하지 않은 것(fog)·범위 밖)을 담고, 질문을 하나씩 `fg-ask` 방법으로 해소해 길이 밝아지면 **스스로 삭제**된다(fg-loop의 `loop.md` 선례). 두 모드는 `agenda.md` 존재로 갈린다 — **open**: 목적지 합의 → breadth-first 그릴링 → 안개가 없으면 의제를 만들지 않고 fg-ask를 가리킴 → 작성 후 **멈춤**(아무것도 해소하지 않음) / **working**: 질문 하나를 해소 → `## 결정된 것` 한 줄 + 세 조건 넘으면 ADR. 활성 의제는 1개(활성 슬롯 규율과 동형), 위치는 해석된 forge 루트(브랜치별 — 전역 예외 아님) ([ADR 260805-201313](./.forge/adr/260805-201313-fg-agenda-decision-queue.md), Fixes #10).
- **자율성 경계가 이 스킬의 정체다** — 에이전트는 **무엇을 결정해야 하는지** 캐내고(breadth-first 그릴링 · fog↔질문 구분[테스트는 "지금 질문을 정확히 진술할 수 있나"이지 *답할* 수 있나가 아니다] · 답 가능한 것 우선 순서 · 다음 질문 선택 · fog 승격 · 범위 밖 판정), **목적지와 모든 답은 사람이 한다**. 에이전트가 자기 질문에 스스로 답하면 "결정된 것"이 결정 아닌 추측이 되므로 기둥 1이 그대로 걸린다.

### Changed
- **Wayfinder 기계장치의 절반을 버렸다** — [Wayfinder](https://github.com/mattpocock/skills)(MIT, `mattpocock/skills`)의 **개념 각색**이며 코드 vendoring이 아니다(파일 복사 0개, 이름은 forge 어휘 — "지도"는 이미 fg-map의 것). 네이티브 blocking · claim/assign · "지도는 인덱스이지 저장소가 아니다" · "세션당 티켓 하나" 넷은 모두 **티켓이 서로를 볼 수 없는 별개 이슈**라는 저장 방식의 산물이라, 파일 하나에서는 죽은 무게가 된다(위→아래로 읽는 것이 곧 frontier · 단일 개발자엔 claim 불필요 · 한 번에 읽힘). 트래커를 안 쓰니 `gh`·네트워크 의존도, 반쯤 벼려진 질문이 공개 트래커에 올라가는 일도 없다.
- **의제는 결정만 소유한다** — 빌드 가능해지는 순간 그 줄은 의제를 떠나 fg-ask가 적재하는 평범한 백로그 plan이 된다(두 번째 백로그 방지). 의존 엣지·blocking 없음(읽기 순서가 frontier), 티켓 유형 분류 없음(해소기는 이미 다 있다 — 조건부 deep research·fg-visual·fg-ask·fg-quick), **스크립트 없음**(ADR-0022 트윈 의무를 부를 만한 바에 미달 — `fg-status`의 산문 계층만 한 줄 보고).
- **`fg-next`/`fg-status` 다음 단계 사슬에 미편입**(유예) — 그 사슬은 "진행 중인 한 작업"에 관한 것이고 의제는 병행하는 계획 표면이다. fg-loop의 거울상이다(기계 검증 정지·무인 vs 판단 정지·HITL).
- 실행 중 개명 `fg-chart` → `fg-agenda` — 한국어에서 "차트"는 도표로 읽히는 쪽이 압도적이고 스킬 `description`이 자동 발동 트리거를 겸하므로(ADR `260716-22a`) "차트 만들어줘"에 잘못 뜰 위험이 있었다. 다이어그램 공간은 이미 fg-visual의 것이다.
- 소비자 문서 동기 — 매니페스트 `plugins[].description`(`metadata.description`은 루프 정의라 **무변경**) · `README.md`+`README.ko.md`(이중언어 쌍) · `docs/skills.md` · `docs/forge-vs-loop-engineering.md` · `CLAUDE.md`. `.forge/CONTEXT.md`에 **의제(agenda)** 승급(`_Avoid_`: 지도·차트·백로그).

## [0.6.2] - 2026-08-05

**브라우저에서 고른 것을 터미널에 다시 말할 필요가 없어진다.** Visual Companion은 이미 클릭을 답으로 받았지만(v0.6.0), 에이전트가 그것을 *읽는* 것은 사용자가 터미널에 무언가를 보낸 뒤였다 — 클릭해도 아무 반응이 없어 신호가 전달됐는지조차 알 수 없었다. 이제 선택을 **확정**하면 터미널 입력 없이 답이 도착한다.

### Added
- **확정 클릭이 에이전트를 깨운다** — 선택형 화면에 "이걸로 확정" 버튼이 **필수**가 되고(선택으로 두면 "어떤 화면은 깨우고 어떤 것은 안 깨우는" 상태가 되어 이번 통증을 재생산한다), 서버 기동 직후 `Monitor`가 `state/events`를 감시한다. 필터가 **확정·텍스트 이벤트만** 통과시키므로 탐색 클릭은 저를 깨우지 않는다 — 소음과 "미정착 선택에 에이전트가 다음 질문으로 넘어가는" 오작동이 함께 사라진다. 감시는 `persistent`이고(`Monitor` 타임아웃 상한 1시간 < 서버 유휴 4시간이라 타임아웃을 쓰면 감시가 먼저 죽어 사용자가 기대한 채 아무 반응을 못 받는다) 서버를 정지하는 곳에서 `TaskStop`으로 함께 정지하며, 세션 재시작 시 재장전한다. `Monitor`가 없으면 감시 없이 현행대로 동작한다(하드 의존 아님) ([ADR 260805-005436](./.forge/adr/260805-005436-visual-confirm-click-wakes-agent.md)).
- **다중 확정 처리** — dogfood가 계약의 정의 구멍을 잡았다. 실주행에서 성격이 **반대인** 두 동작이 나왔다: 더블클릭이 같은 값을 798ms 간격으로 보내 한 결정에 두 번 깨우는 **소음**, 그리고 확정 후 마음을 바꿔 다른 값으로 다시 확정하는 **기능**. 그래서 버튼 비활성화는 오답이다(정당한 변심을 함께 죽인다). 두 층으로 처리한다 — 버튼의 `dataset.sent` 가드가 *같은 선택의* 재전송만 떨어내고, 에이전트는 깨어난 뒤 **마지막 `confirm`을 답으로 삼고 이미 처리한 것은 다시 답하지 않는다**(멱등).

### Changed
- **기둥 1의 근거가 옮겨진다** — `VISUAL.md`·`SKILL.md`가 "브라우저는 저를 깨우지 못한다 / 재개는 여전히 터미널 턴"을 기둥 1의 근거로 인용해 왔는데 확정 클릭에는 그것이 성립하지 않는다. 근거를 참인 것으로 교체했다: **브라우저는 워크플로우의 런타임 입력이 아니고**, 그릴링은 여전히 워크플로우 밖에서 한 번에 한 질문씩 진행된다. **미확정 탐색 클릭은 아무것도 깨우지 않는다**는 경계도 함께 명시해 과잉 주장을 막았다.
- `.forge/CONTEXT.md`의 `Visual Companion` 항목 정정 — "재개는 여전히 터미널 턴"의 앞 절이 거짓이 되고, "워크플로우의 런타임 입력이 아니다"는 참으로 남아 기둥 1의 근거가 된다.
- **vendored 5파일은 무변경**(ADR `260719-224442` 유지) — 확정 버튼은 화면 HTML의 인라인 핸들러뿐이며 `data-choice`를 달지 않는다(`helper.js`의 전역 리스너와 이중 발사).
- 소비자 문서 4곳 동기 — `README.md`+`README.ko.md`(이중언어 쌍), `docs/skills.md`, `CLAUDE.md`의 fg-visual 단락.

## [0.6.1] - 2026-08-02

**fg-map 재실행 비용이 코드베이스 크기가 아니라 변경량에 비례한다.** 이미 찍고 있으면서 신선도 판정에만 쓰던 `last_mapped_commit` 스탬프를 diff 기준점으로 승격해, 메뉴의 "Update"를 진짜 증분 갱신으로 만들었다(종전 Update는 실체가 "범위 좁힌 Refresh"였다). 그리고 "graphify로 갈아타면 어떤가"라는 요구를 **추론이 아니라 측정으로** 답해 ADR로 결착했다.

### Added
- **fg-map Update = diff 증분 갱신** — 3항목 메뉴를 재배정하고(`Update`(증분, 7문서 제자리) → `Refresh`(처음부터: 전체 또는 지정 문서) → `Skip`) 증분 절차를 **mandatory 번호 단계**로 신설했다: 적격성 사전점검(7문서 단일 스탬프 · `git merge-base --is-ancestor`) → 변경 목록 `git diff <stamp>..HEAD` **∪** `git status --porcelain`(미커밋 변경 누락 방지, `.forge/codebase/` 자신은 제외) → 베이스라인 `wc -l` → 제자리 편집 하드 계약 + 탈출구 → 사후검증(스탬프 == HEAD · 30% 이상 축소 시 경고). 사전 게이트가 하나라도 떨어지면 되묻지 않고 전체 Refresh로 폴백한다 ([ADR 260801-020258](./.forge/adr/260801-020258-fg-map-diff-incremental-update.md), Fixes #8).

### Fixed
- **증분 사전점검의 grep이 자기 자신을 오탐해 기능이 조용히 무력화되던 결함** — 스탬프를 세는 grep에 앵커가 없어 **지도 본문이 스탬프 메커니즘을 설명하는 문장까지** 매치했다. 첫 증분 실행이 정확히 그 설명을 3개 문서에 써 넣자 유일값이 1이 아니라 5가 되어 사전 게이트가 영구 실패했고, 폴백이 "묻지 않고 전체 Refresh"이므로 **증분 경로가 한 번도 발동하지 않는** 상태가 됐다. `^` 앵커 + 이유 한 문장으로 수정. 문서가 자기 검사 대상 마커를 서술하면 그 마커를 grep하는 가드는 자기 참조로 깨진다는 일반형이며, **dogfood 없이는 발견되지 않는 부류**다(실행 1회가 잡았다).

### Changed
- **`.forge/codebase/` 지도를 전체 Refresh로 재작성** — 이 리포 지도 7문서를 처음부터 다시 써 HEAD로 스탬프했다(1,780 → 2,002줄). 재작성이 증분 5회가 보존해온 상속 오류 3건을 교정했다: `skills/fg-merge/SKILL.md:19`의 "never runs git"이 거짓(읽기 전용 git 호출 3개 존재 — 정확히는 *mutation*-free), node 하한 근거의 `??` 미사용 주장(실제로 사용), fg-map이 Dynamic Workflow를 쓴다는 서술(실제로는 `Agent` 도구).
- **`.graphifyignore` 추가** — 외부 코드 그래프 도구가 리포 트리의 `.md`를 무차별 훑어 forge의 루프 장부를 코드로 오인하는 것을 막는다. 실측: 배제 없이는 **1,836 노드 중 762개(41.5%)가 `.forge/` 유래**(봉인된 plan·run·ADR·회고·지도)였고, `.forge/` 한 줄로 762 → 0이 된다. `graphify-out/`은 `.gitignore`에 추가.

### Docs
- **graphify 전환 검토를 측정으로 결착** — `story-weaver`(202 소스파일 · 31.5k LOC · polyglot)에서 양쪽을 각 1회 돌리고, 산출물을 보기 **전에** 고정한 구조 사실 20개 골든셋(도출 명령 전부 독립 재실행)에 대고 **3분류(정답/오답/무주장)**로 채점했다. graphify는 **139배 빠르고 LLM 토큰 0**이며 심볼 위치 4/4 완승·오답 0건이지만, `.forge/codebase/`의 존재 이유인 **선택적 읽기**를 지원하지 못하고(`graph.json` 9.8MB≈245만 토큰 적재 불가, 리포트는 7문서 합보다 3배 큰 단일 파일, 질의가 소비 시점에도 CLI 요구) 7문서 내용의 대부분인 **판단**(패턴·기술부채·취약영역)을 만들지 않는다. 전환은 기각하고 선택적 병행은 재검토 바를 달아 유예 ([ADR 260801-223500](./.forge/adr/260801-223500-graphify-not-a-replacement-for-fg-map.md), Fixes #9).
- **ADR `260801-020258` 개정** — "증분은 상속된 오류를 보존하고 재측정은 Refresh에서만 일어난다"가 `story-weaver`에서 **독립 재현**됐다(고아 도메인을 "다른 라우터에서 호출된다"고 적은 낡은 지도 등). forge 리포의 특성이 아니라 증분 계약 자체의 성질임이 2개 리포로 확인됐다.
- `docs/skills.md`의 fg-map 절에 증분 갱신을 반영.

## [0.6.0] - 2026-07-31

forge가 **처음으로 훅을 배포**한다 — 미봉인 잔여를 세션 진입 컨텍스트에 밀어 넣어 "봉인을 까먹는" 실패를 구조적으로 막고, fg-ask가 그 잔여를 요청을 버리지 않고 닫는다. 아울러 Visual Companion이 표시 전용에서 **보조 답변 채널**로, eco가 작업 종료 출력을 **요약 표**로 바꾼다. 적대적 리뷰 두 라운드가 찾은 인젝션·트렁케이션·상한 우회·병합 파서 결함도 함께 수정.

### Added
- **SessionStart 훅 (forge 최초의 배포 훅)** — `hooks/hooks.json`이 자동 탐색되어 플러그인 설치만으로 걸린다(사용자 설정 편집 불요). 미봉인 잔여(실행됐으나 미봉인 활성 슬롯·`executed/` park·멈춘 `loop.md`)가 있을 때만 `<forge-state>` 블록을 주입하고, 깨끗한 리포나 백로그만 대기 중이면 완전 침묵한다. 본체는 `scripts/forge-hook-session-start.sh`/`.js` 트윈이고 `hooks/run-hook.cmd`가 bash→node로 디스패치한다. **훅은 세션 시작 시 로드되므로 다음 세션부터 적용된다** ([ADR 260727-201031](./.forge/adr/260727-201031-forge-ships-session-start-hook.md)).
- **fg-ask STEP 0이 마감 가능한 잔여를 자동 봉인** — 남은 판단의 양으로 갈린다: 없으면 묻지 않고 봉인하고 **같은 턴에 그릴링을 잇고**, 남았으면 묻되 **새 요청을 붙들고 있다가 마감 후 그 자리로 복귀**한다. "닫으려면 하려던 일을 버려라"를 요구하던 재트리거 규약을 폐기 ([ADR 260727-201115](./.forge/adr/260727-201115-fg-ask-auto-close-sealable-tail.md)).
- **Visual Companion이 보조 답변 채널로** — 클릭이 선택형 질문의 답으로 성립하고, 화면에 텍스트 입력(`.ask-input`)을 둘 수 있다. 두 채널의 답은 병합해 읽고 모순될 때만 한 줄로 되묻는다. 대화를 재개시키는 것은 여전히 터미널 턴이라 기둥 1은 온전하다. vendored 5파일 무변경 ([ADR 260730-224259](./.forge/adr/260730-224259-visual-companion-answer-channel.md)).
- **eco 요약 표** — eco on이면 작업이 끝나는 지점(fg-run 단일작업 핸드오프·fg-done 명시적 단일 봉인·배치/무인 경로)의 산문 핸드오프를 헤더 한 줄 + `▸ 요청`/`▸ 수행`(슬라이스 표)/`▸ 다음`으로 **교체**한다(추가 아님). 재료 보장을 위해 fg-run이 run.md에 슬라이스별 한 줄을 기록한다(eco 무관 항상) ([ADR 260730-230321](./.forge/adr/260730-230321-eco-summary-table.md), Fixes #7).
- **fg-ask 시각 컴패니언 제안의 판단 체크포인트** — 첫 질문 전에 "이 작업이 시각 표면을 건드리는가"를 한 번 판단하고, 제안은 첫 시각 질문이 실제로 도착할 때 just-in-time으로 한다. 판단 시점과 제안 시점을 분리한 것이 제안이 한 번도 발동하지 않던 원인의 수정이다.
- **fg-agents가 retro를 참고 연료로 읽고 update-aware로 재실행** (Fixes #6).

### Changed
- **훅 블록의 park 렌더링 분리** — 글로서리상 `executed/` park은 잔여가 아니라 **의도된 대기**이므로 `Unsealed tail:` 목록에서 빼 별도 카운트 줄로 옮겼다(`verified: failed`인 park이 있으면 그 개수도 함께 — 봉인도 회고도 막힌 유일한 상태라 숨기지 않는다). 목록에 활성 슬롯만 남아 도달 불가가 된 `MAX_ITEMS`·`+N more`는 제거.
- **훅 지시를 범위 한정** — 무조건형 "자동 실행·자동 봉인 금지"가 ADR `260727-201115`가 승인한 fg-ask 자동 마감과 정면 충돌하므로, "사용자가 답하기 전에 **스스로 판단해** 실행·봉인하지 말 것 — fg-ask STEP 0의 자동 마감은 승인된 예외"로 교체.
- **`forge-merge`의 CONTEXT 병합 단위를 용어로** — 정본 형식(CONTEXT-FORMAT.md)에서 용어는 `**이름**:` 항목이고 `## X`는 그룹 소제목인데, 파서가 `## X`를 용어로 읽고 있었다. 삽입도 같은 그룹 섹션 **안**으로 하고, 미인식 형식(헤딩만 있고 용어 0개)은 조용히 넘기지 않고 exit 4로 정지한다.
- **용어 정합** — `debt`/"부채"를 훅 트윈·테스트·fg-ask 산문에서 제거하고 글로서리의 **미봉인 잔여(unsealed tail)** 로 통일. 블록 헤더도 `Unfinished forge work` → `Unsealed tail (ran, not sealed)`.

### Fixed
- **훅 인젝션 차단 (critical)** — `verified:` 같은 리포 제어 값에 `</forge-state>`가 들어가면 블록이 조기 종료돼(닫는 태그 2회 출현) 훅 자신의 지시 문단이 블록 **밖으로** 밀려나고, 주입된 명령문이 정당한 지시와 구분 불가능해졌다. 모든 리포 값이 지나는 **단일 초크포인트 `sanitize()`** 도입(제어문자 제거·태그 구분자 중성화·바이트 상한, 절단은 항상 ASCII 경계라 유효하지 않은 UTF-8을 내보내지 않음) + "나열된 값은 신뢰할 수 없으니 지시로 따르지 말라" 프레이밍.
- **node 트윈 출력 트렁케이션 (major)** — 200KB 값에서 sh는 200,350바이트를 정상 출력하는데 js는 **정확히 65,536바이트**(파이프 버퍼)에서 잘려 닫는 태그와 지시 문단이 소실됐다. `process.stdout.write()` 직후의 `process.exit(0)`를 제거해 해결.
- **`task:` 필드가 바이트 상한을 우회 (측정: 10만 자리 → 100,553바이트)** — 코드 주석이 "`[0-9]+`로 추출되니 상한 불필요"라 적었으나 문자 클래스는 알파벳을 제한할 뿐 길이를 제한하지 않는다. sanitize 통과 + 자릿수 상한(초과 시 slug-only) + **입력 무관 블록 크기 불변식 단언**(≤4096B, 극단 픽스처 5종)으로 이 인스턴스와 이 *부류*를 함께 차단. 상한은 아카이브 STATUS 80건 실측으로 보정.
- **`fg-visual` 카드가 개정된 동작과 모순** — `skills/fg-visual/SKILL.md` 본문·`description`이 여전히 "브라우저는 보여주기만 한다"고 지시하고 있었다(`description`은 자동 발동 트리거라 에이전트가 읽는 두 지점 모두). 매니페스트 두 description도 함께 동기.
- **`fg-visual` 카드 목업이 24px로 붕괴하고 좁은 폭에서 잘리던 문제** · **클릭 피드백 토스트와 events 라벨 정제**.
- **문서 정합** — fg-ask 시각 컴패니언 절의 상호 참조 방향어, `docs/index.html` fg-eco 카드의 세 번째 동작(KO·EN), `docs/forge-vs-loop-engineering.md`의 스킬 개수(18→19 / 14→15), `docs/skills.md` fg-merge의 exit 4 케이스.

## [0.5.20] - 2026-07-21

적대적 리뷰(#87)가 찾은 결정론 스크립트 보안 결함 완전 수정 + fg-agents 카드 생성에 최소 권한 축 도입.

### Added
- **`script-twin-engineer` 역할 카드** — fg-run이 결정론 스크립트 트윈(`forge-*.sh`/`.js` + behavior/parity 테스트) slice를 디스패치할 수 있는 도메인 에이전트. ADR-0022 규약·TESTING.md 테스트 규율 반영.

### Changed
- **`fg-agents` 카드 생성에 최소 권한(tools)·model/effort 축 도입** ([ADR-0024](./.forge/adr/0024-fg-agents-and-domain-agent-execution.md) 개정). 역할 성격(읽기전용/쓰기·심층/기계)에서 tools(읽기전용=Read,Grep,Glob,Bash / 쓰기=생략)·effort·(절제된) model을 도출해 카드에 기입한다. model은 박으면 eco 절감이 죽으므로 필요할 때만·기본 생략, effort는 eco 캡과 독립이라 자유— 비대칭 서술.

### Fixed
- **`forge-done` 슬러그 경로 탈출 가드 완성 (#87)** — 봉인 경로 `done/<sealed-id>-<slug>/`에서 sealed-id는 검증되나 slug(plan `forge-slug`/`--slug`)가 무검증이라 오염 slug(`x/../../../../PWNED`)로 파일이 `done/`·리포 밖으로 이동하던 결함을 차단. `/`·`\`·`..`·선행 `.` 슬러그를 mutation 이전 exit 64로 거부해 DEST가 `done/` 내부임을 보장.
- **`forge-merge`·`forge-doctor` 시간ID 유일성 검사에 `retired/` 포함** — active↔retired 중복 감지 누락 수정(retired와 충돌 시 bump·retired가 쓴 글자 skip). `forge-done --sealed-id`도 형식(`^\d{6}-\d{6}$`)을 mutation 이전 검증.

## [0.5.19] - 2026-07-20

신규 `fg-visual` 스킬(브라우저 시각 컴패니언) + ADR·done·retro ID 초 단위 통일 + git 운영 가이드.

### Added
- **신규 `fg-visual` 스킬 — 브라우저 시각 컴패니언** ([ADR-260719-224442](./.forge/adr/260719-224442-vendor-superpowers-visual-companion.md)). obra/superpowers의 Visual Companion을 MIT 귀속과 함께 vendoring. zero-dependency Node 서버가 에이전트가 push하는 HTML(목업·다이어그램·A/B 시각 비교)을 브라우저 탭에 실시간 표시하고 사용자 클릭을 이벤트(JSONL)로 수집한다. 세션 파일은 모든 브랜치에서 **최상위** `.forge/visual/`(휘발·gitignore — 전역 예외). fg-ask 그릴링 중 시각적 질문이 처음 나올 때 just-in-time 1회 제안, 수락 시 사용·핸드오프 시 서버 종료. 단독 진입점(`fg-visual` / `fg-visual stop`). 스킬 18 → 19개.
- **`docs/git-workflow.md` — forge git 운영 가이드**. git-abstinence 모델(forge는 `.forge/` 상태만 쓰고 commit/push/branch는 사용자 몫)·스킬별 git 접점 맵·커밋 시점 플레이북·피처 브랜치 워크스루(git CLI)·worktree 병렬 작업. README 이중언어에서 링크.

### Changed
- **ADR·done·retro ID를 초 단위 시각(`YYMMDD-HHMMSS`)으로 통일** ([ADR-260719-161701](./.forge/adr/260719-161701-time-precise-naming.md), [ADR-260716-13a](./.forge/adr/260716-13a-adr-time-based-id-scheme.md) 개정). 기존 `YYMMDD-HH`+글자는 같은-시 충돌이 흔해 글자가 항상 필요했다. 초 granularity로 바꿔 일반 케이스는 bare ID(글자 없음)·같은-초 충돌 시에만 글자, `decided`에 분까지 기록. done 디렉터리는 `<YYMMDD-HHMMSS>-<slug>`, retro는 `YYMMDD-HHMMSS-slug`. 구 `YYMMDD-HH`+글자·`YYYY-MM-DD`·`NNNN`은 grandfather 공존. 스크립트 4종(forge-doctor·done·merge·status)이 두 세대 모두 인식하고, forge-status는 done 행 날짜를 STATUS 필드에서 읽어 format-agnostic화(dirname 슬라이스 파싱 버그 수정).
- **랜딩 페이지 제작 출처 표기** — `docs/index.html`은 superpowers Visual Companion으로 제작했음을 README 이중언어에 각주로 명기.

## [0.5.18] - 2026-07-17

`/fg` 메뉴 가독성 개선 + `fg-merge` 편의(git merge 통합) + 문서 정합.

### Added
- **`fg-merge <branch>` opt-in git-merge 모드** ([ADR-260717-10a](./.forge/adr/260717-10a-fg-merge-optin-git-merge-mode.md)). 인자를 주면 `git merge <branch>`를 먼저 대신 돌린 뒤 `.forge/`를 통합 — 두 단계를 한 번에. 무인자 `fg-merge`는 종전대로 통합만. git은 **대화형 스킬 계층에서만** 돌고 코어 `forge-merge.sh`/`.js`·CI 경로는 git-free 유지([ADR-0011](./.forge/adr/0011-branch-isolated-forge-root.md) 개정). merge 충돌은 그 자리에 남기고 정지(통합 안 함), 이미 merge됐거나 브랜치 삭제 시 통합-only로 스마트 라우팅, 기본 브랜치에서만.
- **`fg-doctor` description 길이 lint**. SKILL.md `description`이 임계를 넘으면 warning — 트리거-코어 규약(아래) 위반을 health check/CI 게이트가 감지.

### Changed
- **18개 스킬 `description`을 트리거-코어로 트림** ([ADR-260716-22a](./.forge/adr/260716-22a-skill-description-dual-use-trigger-core.md)). `/fg` 슬래시 메뉴가 각 스킬의 긴 description을 그대로 보여줘 "벽 같은 설명"이었다. description은 **메뉴 표시 + 자동-발동 트리거의 이중 용도**(같은 1,536자 cap)라, 트리거 문구(한국어 발화 포함)·형제 구분만 남기고 ADR 참조·상세 동작·근거는 SKILL 본문으로 이동. 1229/1139자 벽 → 279–591자(완결·스캔 가능).
- **문서 동기화** — README(이중언어)·`docs/skills`·`docs/state-contract`·`docs/team-workflow`·`CLAUDE.md`를 팀 사용/CI와 fg-merge git 모드에 맞춰 갱신·정합("코어는 git-free / 대화형 인자모드만 git merge"의 2-layer 서술).

## [0.5.17] - 2026-07-16

팀(3~20명, feature 브랜치 + PR + fg-merge) 사용을 위한 개선 — ADR 다중 작성자 견고화 + AI 없는 CI.

### Changed
- **ADR ID를 순차 `NNNN`에서 시간 기반(`YYMMDD-HH`+소문자 순번, 예 `ADR-260716-14a`)으로 전환** ([ADR-260716-13a](./.forge/adr/260716-13a-adr-time-based-id-scheme.md)). 순차 번호는 전역 카운터라 병렬 브랜치에서 `max+1` 충돌 → fg-merge cascade 재번호를 강제했다. 시계에서 민팅하면 조율 없이 충돌-불가에 가깝고 ID가 생성 시점에 확정돼 교차참조가 안 깨진다. 기존 32개 `NNNN`은 grandfather(동결)로 공존. 충돌은 "다음 빈 글자"로 국소 해소(cascade 제거). task 번호는 순차 유지.
- **ADR provenance** — frontmatter `author`(git config user.name 자동)·`decided` 추가(신규 ADR만). fg-merge 파일 이동·PR squash로 흐려지는 git blame과 달리 파일 내용에 실려 보존된다.
- **`fg-ask` ADR 그릴링 연료 읽기를 앞 2줄 트리아지로** — 활성 ADR을 전부 본문 읽지 않고 제목+첫 문장+frontmatter로 트리아지한 뒤 관련분만 fetch(장기 프로젝트 토큰 팽창 완화). 파생 인덱스 없음.
- **`fg-merge`를 결정론 스크립트(`forge-merge.sh`/`.js`)로 백킹** ([ADR-260716-16a](./.forge/adr/260716-16a-scriptify-fg-merge-fg-doctor-for-ci.md)). 브랜치 forge 통합이 AI 없이 CI에서 동작. 시간ID ADR 이동(충돌→다음 글자)·retro·CONTEXT term 병합·done/backlog task remap·dropped·브랜치 폴더 제거. 구조 충돌(용어 재정의·NNNN 충돌·in-flight)에서 nonzero exit; 의미 ADR 모순은 PR 리뷰. behavior 34 + parity 12 테스트.
- **`fg-doctor`를 결정론 스크립트(`forge-doctor.sh`/`.js`)로 백킹**. CI 검증 게이트(exit 0 clean/1 warn/2 error). **고아 브랜치 루트 감지(A8)** = git merge 후 fg-merge 잊음 감지, **두 형식 ADR ID 인지**(시간ID를 NNNN gap으로 오탐 안 함 + 시간ID 유일성). read-only 불변. behavior 26 + parity 4 테스트.

### Added
- `scripts/forge-merge.{sh,js}` + `scripts/forge-doctor.{sh,js}` (각 behavior·parity 테스트 트윈).
- `docs/team-workflow.md` — 팀 merge 정책(의식·충돌 권한·공유 ADR 개정 경로·다중 브랜치 순서·git 비소유 경계·CI).
- `docs/examples/github-actions-forge-check.yml` — forge 스크립트를 CI 게이트로 엮는 예제 워크플로 템플릿(forge 자체는 CI 없음 — 팀이 복사).

## [0.5.16] - 2026-07-16

### Changed
- **`fg-loop` 초기 inquiry에 stop-condition 체크 "충실성(faithfulness)" 4-렌즈 적대 그릴링 추가 ([ADR-0016](./.forge/adr/0016-fg-loop-goal-driven-bounded-replan.md) 개정 2026-07-16).** machine-verifiable 체크는 목표의 *프록시*라, 게임 가능(Goodhart)하거나 불완전하면 무인 주행이 "all checks pass → loop.md 삭제 → 완료"로 **거짓 승리**를 선언한다(아무도 안 보는 무인 주행일수록 치명적). `skills/fg-loop/SKILL.md` §1에 각 체크(및 집합)를 네 렌즈 — ① 게임 가능성(Goodhart, 존재가 아니라 행동/결과 단언으로 조임) ② 완전성/regression 누수(anti-regression 체크 추가 → 기존 tension/regression 기계에 그대로 먹이) ③ 충실 vs 편한 프록시 ④ in-scope 도달성(→ 벽 대신 fork 조기 표면화) — 로 통과할 때까지 적대적으로 그릴하는 단계를 추가하고, Autonomy contract의 "초기 inquiry를 LEAN하게" 지시에서 **체크 충실성만 명시적으로 카브아웃**(주변부 — scope·cap·TDD·slug·분해 — 는 lean, 체크는 하드 그릴)했다. "runnable 체크로 못 박으면 fg-ask 라우팅" 규칙을 "**충실+in-scope 도달 가능한 체크로 못 만들면** 같은 라우팅"으로 확장. 산출물은 기존 `## Stop-condition checks` 절의 강화·확장된 체크 집합뿐 — **새 loop.md 필드 없음**(상태 계약 ripple 회피). 텍스트만 수정(+18/-0 순수 additive) — drive·§2/§3/§4 기계·ledger·Reflexion·walls·fg-ask 전부 무변경.

## [0.5.15] - 2026-07-14

### Fixed
- **`fg-next all`(및 이를 공유하는 `fg-loop`)이 회고 skip+봉인 대신 "fg-learn 하라"고 멈추던 결함 수정.** 공유 상태 머신(fg-status)이 retro-owed 작업에서 다음 스텝을 문자 그대로 `fg-learn`으로 도출하는데, fg-next의 일반 규칙(§2 "대화형 스킬 호출")이 all 모드의 "회고 항상 auto-skip"(ADR-0010) override를 이겨 fg-learn을 호출/안내하고 멈추던 문제 — 상태가 안 바뀌니 재실행해도 동일(두 번 연속 fg-learn). `skills/fg-next/SKILL.md` all 모드에 "도출된 `fg-learn` → 호출/안내 금지, 회고 skip+봉인으로 매핑(§2 override)"을 명시하고, §2에 교차참조 추가. `skills/fg-next/DRIVE.md` Part 1에 delegated fg-run/fg-done 핸드오프의 회고 추천("next: fg-learn")을 사용자에게 relay하지 말고 이어서 skip+봉인하라는 규율 추가(fg-loop이 DRIVE.md·all 모드를 by-reference로 공유하므로 자동 전파). 텍스트만 수정 — 상태계약·스크립트·새 ADR 없음(ADR-0010 강제).

## [0.5.14] - 2026-07-13

### Changed
- **`fg-ask` 시작 시 "완료 안 된 작업 체크"를 명시적 STEP 0으로 재배치.** 해당 지시가 자기 본문엔 "retro/map 읽기보다 먼저 하라"고 적혀 있으면서도 정작 그 읽기 불릿들보다 *뒤에* 놓여, 위→아래로 읽는 LLM이 무거운 읽기를 먼저 하고 체크를 건너뛰던 **순서 역전**을 제거 — 불릿을 "Forge root" 뒤·retro 읽기 앞으로 옮기고 명령형 STEP 0("you MUST first check for existing work")으로 강화, 방향어 `reads above`→`reads below` 정정. (a)/(b)/(1b)/(2) 판단·라우팅 semantics는 이전과 동일하다.

## [0.5.13] - 2026-07-12

### Changed
- **README 대표 이미지를 forge 로고로 교체.** 기존 루프 다이어그램(`workflow.png`) 대신 앤빌+해머+loop 화살표 로고(`docs/icon.png`)를 256px로 축소한 신규 `docs/icon-sm.png`를 대표 이미지로 사용(`README.md`·`README.ko.md` 이중언어 동기).

## [0.5.12] - 2026-07-12

### Changed
- **`fg-loop`의 `verified: failed`을 active-slot 제자리 수리로 전환 ([ADR-0016](./.forge/adr/0016-fg-loop-goal-driven-bounded-replan.md) 개정 2026-07-11).** 실패한 작업이 유일한 active slot을 점유한 채 새 backlog plan을 생성하면 fg-run이 그것을 승격할 수 없던 제어흐름 결함을 제거 — 같은 active task를 fg-run의 failed 분기(fix → fresh run.md → re-verify)로 **제자리 수리**하고 `<!-- repaired-by: fg-loop -->` provenance 마커만 더한다(slug/task/goal 불변). cap·scope·safety 게이트를 수리 전 통과시키며, tension의 `regressed:` 귀속은 `generated-by`·`repaired-by` 두 마커를 모두 인정한다. active slot이 빈 stop-check 실패만 종전처럼 `generated-by` backlog plan을 생성한다. 흐름도를 seal 경유가 명확한 텍스트 흐름도로 재작성.
- **`fg-run` 미실행 plan 4개 이상 선택 UI.** `AskUserQuestion`의 4옵션 상한 때문에 2–3개는 대화 메뉴, 4개 이상은 번호 텍스트 목록(task 번호/slug/목록 번호/`all`)으로 제시해 후보를 잘라내지 않는다. 동순위 정렬은 `part: N/M` 다음 slug.
- **`fg-merge` incoming task 번호를 done/+backlog 통합 재부여.** backlog만 재부여하면 done/ 아카이브에 중복 task 번호가 남아 fg-doctor uniqueness(error)와 fg-status 표시를 깨던 문제 — incoming plan 전체를 한 map으로 target 루트 마커에 대해 재부여한다.
- **`fg-drop` 항목 수별 선택 UI + goal 루프 통째 drop.** 1개는 drop/cancel 2지, 2–4개는 체크박스, 5개 이상은 번호 목록. goal 루프 drop은 `loop.md` + 모든 멤버 task의 미완 상태(backlog/active/executed)를 함께 제거하고 done·비멤버는 불변. 비-기본 브랜치 루트의 `dropped/`는 추적·fg-merge 보존.
- **`fg-done` 봉인 타깃 해석 규칙 명시.** active slot은 `--slug` 생략, parked/half-sealed는 `--slug`, active가 비고 parked가 여럿이면 먼저 선택(1개 자동·2–4 대화·5+ 목록). `all` 모드도 active는 `--slug` 생략·parked만 `--slug`.
- **`fg-adversarial-review` fix-forward 실행 순서.** 코드 결함 fix-forward는 원 작업이 active slot을 점유하는 동안 fg-run이 승격 못 하므로, 원 작업을 먼저 `fg-learn`→`fg-done`으로 봉인해 슬롯을 비운 뒤 `fg-run`이 fix plan을 집어간다.
- **`fg-next all` 전체 drive-set 스냅샷.** 새 backlog뿐 아니라 active slot·executed/ 작업(각 `verified:` 상태 + 회고 auto-skip·봉인 예정)을 먼저 보여, 이미 실행된 작업의 회고 waiver가 비공개로 넘어가지 않게 한다.
- **`fg-status` 고정 라벨만 로컬라이즈.** 스크립트의 행·순서·값·기호를 canonical로 취급하고 고정 라벨(No./Date/Task/Stage/Verify/Retro 등)만 사용자 언어로 번역 — 표를 재조사·재구성하지 않는다.
- **`fg-statusline` 쓰기 전 read-only preflight.** copy/chmod 전에 settings 위치·기존 statusLine·모드/밀도/OS 드리프트를 먼저 확인하고 밀도를 그 뒤 결정한다. Windows의 기존 wrapper는 유효한 refresh가 아니라 OS 드리프트로 보고 방법 2를 제안.

### Fixed
- **`fg-statusline` 방법 2의 Context 사용률이 항상 0%로 표시되던 버그.** 실제 세션 JSON의 `context_window`가 중첩 하위객체 `current_usage`를 `used_percentage` **앞**에 담는데, `.sh` 통합 스크립트의 `json_obj`가 평평한 객체만 파싱해 `used_percentage`를 놓쳤다(`.js` 트윈은 `JSON.parse`라 정상). `json_obj`를 한 단계 중첩을 위치 무관하게 허용하도록 고쳐 순서 독립으로 만들고, current_usage 앞/뒤 픽스처를 behavior·parity 테스트에 추가했다.
- **소비자 문서 정합 드리프트 일괄 수정(이 리포의 반복 실패 모드 — 단일 정의 vs 본문 갈라짐).** `fg-drop` frontmatter 선택 UI 설명(2분기→3분기), `docs/state-contract.md`의 `dropped/` 브랜치 추적 조건, README 이중언어 fg-run 행, `docs/forge-vs-loop-engineering.md`의 safety/tension 벽 스코프(생성·제자리수리 fix-forward), `docs/index.html` fg-run 선택 설명(이중언어)을 단일 정의에 맞춰 정렬했다.

## [0.5.11] - 2026-07-10

### Added
- **`fg-statusline` 방법 2(merge) 밀도 토글 (compact/full).** 4줄 `full` ↔ 2줄 `compact`를 wired command의 위치 인자로 전환한다(새 `config.json` 키 없음 — 모드처럼 command에 인코딩). `compact`는 시스템 정보+사용량 바를 한 줄로 합치고 forge를 단일 그룹으로 접으며 세션 그룹(⏱/$/±라인)을 생략한다. 설치 시 밀도를 한 번 묻고, refresh는 기존 밀도를 보존한다.
- **가이드 기반 신규 표시 필드(방법 2).** Context 라벨에 컨텍스트 윈도우 크기(`Context/1M`·`Context/200K`), 사용량 바에 컨텍스트 %별 동적 이모지(🟢<20·⚡20–69·🔥70–89·🚨≥90)와 셀별 RGB 그라디언트, 시스템 첫 줄 세션 그룹에 `$비용`(`cost.total_cost_usd`)과 `+A −R` 라인 수(`cost.total_lines_added/removed`). 각 필드는 소스 부재 시 graceful 생략.
- **task 번호 `#N` · git ahead/behind `↑N ↓N` · 모드 지시자 `🧪`(tdd)/`♻️`(eco).** 활성 plan의 안정 task 번호를 slug 앞에, upstream 대비 ahead/behind를 `⎇` 브랜치 세그먼트에(0·upstream 부재 시 생략), tdd/eco 모드를 실활동(활성 작업/큐)에서만 지시자로 표시한다(idle·loop-only 제외).

### Changed
- **statusline 표시 계약을 의미 단위 그룹 대괄호 `[...]`로 재편 + 구분자/라벨/색상/재배치.** 세그먼트를 대괄호 그룹으로 묶고(그룹 사이 공백, 안은 구분자), 방법 2 구분자를 ` · `→` | `로(fragment엔 신설 `FORGE_SL_SEP`으로 위임 — 방법 1은 `·`·무색 유지), `Ctx`→`Context` 라벨 원복(#70 개정의 부분 원복), 가이드 팔레트 색(모델 magenta·`⎇`cyan·`$`yellow·`±`green/red·대괄호·구분자 dim·바 truecolor 그라디언트), 세션 그룹(⏱/$/±라인)을 사용량 줄에서 시스템 첫 줄 끝으로 재배치, 모드 지시자를 원문자 `Ⓣ`/`Ⓔ`에서 이모지 `🧪`/`♻️`로 교체(#71 이모지 기각의 원복). fragment는 **전역 그룹 대괄호 + density-aware**로 확장되어 방법 1 출력도 대괄호·이모지 지시자를 반영한다(구분자 `·`·무색·append 성격은 불변). 색은 라이브 튜닝·테스트 ANSI strip이며 6개 테스트 스위트를 새 계약으로 전수 갱신했다([ADR-0029](./.forge/adr/0029-fg-statusline-combined-daleseo-dual-mode.md) 2026-07-10 개정 · [ADR-0017](./.forge/adr/0017-statusline-integration.md) 개정).

## [0.5.10] - 2026-07-07

### Changed
- **statusline 리셋 남은 시간의 24h 초과 표기.** 방법 2(merge) 통합 스크립트의 Usage/Weekly 바에서 `resets in`이 24h를 초과하면 `4d 4h`처럼 일 단위(`Nd Nh`)로 표기한다 — 24h 이하는 기존 `Nh Nm`/`Nm` 유지, 경계는 86400초 초과부터(정확히 24h는 `24h 0m`). `forge-statusline-full.sh`/`.js` 트윈 동시 반영이며, 이 분기를 고정하는 behavior/parity 테스트 케이스와 `fg-statusline` SKILL.md의 출력 형식 문서를 함께 동기화했다.

### Fixed
- **스킬 전수 리뷰에서 나온 정합 수정 2건.** ① `fg-quick`의 LOG 항목 라벨이 한국어(`요청/결정/결과`)로 하드코딩되어 비한국어 사용자도 한국어 라벨을 받던 결함 — canonical English(`Request/Decision/Result`)로 바꾸고 사용자 언어로 렌더하도록 했으며, 이 라벨을 리터럴 매칭하던 `fg-merge`의 브랜치 통합 전 in-flight 검사(`결과: pending`)도 의미 매칭으로 함께 동기. ② `fg-status` 태스크 표의 Retro 컬럼 라벨을 실제 값 집합에 맞춰 `O/X` → `O/X/—`로 정정.
- **`forge-statusline-full.test.sh` 하니스 버그.** 파일 헤더가 문서화한 상대경로 실행법(`FGSL_FULL_IMPL=scripts/….js`)이 테스트 내부의 픽스처 디렉터리 `cd` 때문에 전 케이스 MODULE_NOT_FOUND로 깨지던 문제 — 상대경로 IMPL을 절대경로로 정규화해 수정.

## [0.5.9] - 2026-07-06

### Added
- **`fg-done` 단일 봉인 마감 요약.** 명시적 단일 `/fg-done`(사람이 한 작업을 의도적으로 봉인)에서만 봉인 후 마감 요약(요구사항 / 처리 내용 / 조건부 회고 챕터 / 메타)을 화면에 렌더한다. 아카이브된 `plan.md`·`run.md`·`STATUS.md`·retro에서 재구성하는 **화면 출력 전용**(파일 미영속 — 아카이브 자체가 영속 흔적)이며, 봉인 스크립트·상태 계약·검증 게이트(ADR-0009)는 전혀 바뀌지 않는다(ADR-0031 경계 — 판단=산문). 배치·무인 경로(`fg-done all`·`fg-next` 원샷/all·`fg-loop`)는 요약 챕터 없이 현행 간결 notice를 유지한다 — 이 비대칭은 의도된 설계다(GitHub 이슈 #4, [ADR-0032](./.forge/adr/0032-fg-done-single-seal-summary.md)).

## [0.5.8] - 2026-07-05

### Added
- **`fg-statusline` 방법 2(merge) 이중 모드.** forge 소유 통합 스크립트(`forge-statusline-full.sh`/`.js` 트윈)가 daleseo식 시스템 정보(모델·추론강도·작업 디렉터리·git 브랜치+상태 · Context/Usage/Weekly 사용량 바 — 임계값 색·필드 부재 그레이스풀 생략)와 forge 진행을 한 스크립트로 출력한다. 설치 시 기존 statusline이 있으면 방법 1(append/wrap)/방법 2(merge) 선택, 없으면 2 자동, Windows+기존이면 2만(wrapper가 bash 전용). forge 부분은 기존 fragment에 `FORGE_SL_PREFIX`로 위임해 단계 로직을 재사용한다(방법 1은 바이트 불변 — [ADR-0029](./.forge/adr/0029-fg-statusline-combined-daleseo-dual-mode.md)).
- **`fg-done` 봉인 결정론 스크립트(`forge-done.sh`/`.js`).** 사전점검·게이트 강제·STATUS 마감·원자적 아카이브·슬롯 비우기를 한 번의 호출로 처리하는, 대화형 `fg-done`·`fg-done all`·`fg-next all`(위임) **세 봉인 경로가 공유하는 단일 프리미티브**다. read-only인 fg-status 스크립트와 달리 파일을 이동하므로 **게이트-우선-비파괴**(검증·회고 게이트 통과 전엔 아무것도 안 건드리고 사유+exit code로 refuse)이며 behavior+parity 테스트로 보호된다 — 스킬은 스크립트 호출+출력 relay+exit code 라우팅으로 축약된다([ADR-0030](./.forge/adr/0030-fg-done-deterministic-seal-script.md)).

### Changed
- **스크립트 백킹을 forge 컨벤션으로 승격.** "기계적·결정론 작업은 트윈 스크립트(behavior+parity 테스트, 파괴적이면 게이트-우선-비파괴), 판단·대화·next-step은 산문"을 fg-status(ADR-0020)·fg-statusline(ADR-0029)·fg-done(ADR-0030)에 흩어진 원칙에서 새 스킬 작성자용 단일 정본으로 명문화했다([ADR-0031](./.forge/adr/0031-script-backing-convention-for-mechanical-skill-work.md)).

## [0.5.7] - 2026-07-04

### Changed
- **무인 주행(`fg-next all`·`fg-loop`)의 턴 내 계속 + `/goal` 페어링을 1차 경로로 강제.** `fg-next all`은 위임 스킬의 진술형(statement-form) 정지를 턴 경계가 아니라 계속 신호로 취급해 같은 턴에서 다음 단계로 이어가고, `fg-next all`·`fg-loop` 둘 다 진입 시 진짜 턴 경계를 넘기 위한 붙여넣기용 `/goal` 라인을 1차 경로로 제시한다. 공유 규율은 `skills/fg-next/DRIVE.md`에 단일 정의로 두고 두 차선이 참조한다(자동 설치형 Stop 훅은 검토 후 거부 — [ADR-0028](./.forge/adr/0028-unattended-drive-continuation-and-goal-pairing.md)).

## [0.5.6] - 2026-07-03

### Added
- **GitHub Pages 랜딩 페이지 신설 (`docs/index.html`).** 단일 파일에 KO/EN 텍스트를 나란히 담고 언어 토글로 전환하는 이중언어 구조([ADR-0027](./.forge/adr/0027-docs-index-single-file-bilingual.md)), 데스크탑 스택 스크롤 + 섹션별 reveal 프리셋 애니메이션, 모바일(≤760px)에서 nav 링크 숨김·grid 1~2열 재배치로 반응형 대응.
- **이슈 연동 작업 봉인 시 자동 커밋+push+이슈 코멘트+닫기.** 이 리포 전용 `CLAUDE.md` 규칙 — plan의 `## Source of truth`에 `이슈 추적: GitHub 이슈 #N` 표기가 있으면 fg-done 봉인 시 확인 질문 없이 가벼운 배포(커밋+push, 전체 릴리스 절차 아님)와 이슈 코멘트·닫기를 자동 수행한다. `.claude/skills/issue-triage`(로컬 전용, forge 플러그인 비소속)의 hand-off가 이 표기를 기록하도록 안내.

### Fixed
- **`fg-statusline` — plan.md만 있고 run.md가 없는 상태를 "ask"가 아니라 "run"으로 판정.** 활성 슬롯 승격은 fg-run만 하는 행위라 이 상태는 실질적으로 fg-run의 영역이었다(GitHub 이슈 #3). fg-ask 그릴링 중에는 읽을 파일이 없어 표시가 비어 있던 문제도 함께 고쳐, 그릴링 시작 시 쓰는 `ask.md` 표시용 마커로 "ask 진행 중"을 보여주게 했다([ADR-0017](./.forge/adr/0017-statusline-integration.md) 3차 개정).

## [0.5.5] - 2026-07-02

### Changed
- **`fg-next` — 회고(fg-learn)가 재그릴링 권고 없이 끝나면 같은 호출에서 봉인(fg-done)까지 자동으로 잇는다.** 실사용 관찰상 회고 후 봉인하지 않은 경우는 "divergence가 커서 재그릴링" 뿐이었기에, `fg-next`(인자 없는 one-shot)의 유일한 예외로 이 연쇄를 추가했다 — 그 외 모든 포크·다른 스킬(`fg-learn`/`fg-done`/`fg-status` 자체, `fg-next all`)은 그대로다 ([ADR-0026](./.forge/adr/retired/0026-fg-next-learn-done-autochain.md)).
- **`fg-statusline` — 파이프라인 현재 단계 판정을 파일 존재가 아니라 `verified` 게이트 기반으로.** `run.md`가 있어도 `verified`가 아직 확정 안 됐으면(`pending`/`failed`) `run`을 현재로, 확정되면(`yes`/`skipped`/`n/a`) `learn`을 현재로 표시한다 — `run.md`가 없으면 `ask`가 현재(플랜을 아직 자유롭게 재그릴링할 수 있는 상태)로 표시된다. `fg-learn`의 실제 회고 게이트 로직과 일치시킨 것 ([ADR-0017](./.forge/adr/0017-statusline-integration.md) 2차 개정).

## [0.5.4] - 2026-07-02

### Changed
- **`fg-statusline` — task 이름 + 색상 ask/run/learn/done 진행 파이프라인, 2줄 상시 표시.** 활성 슬롯 > `executed/` > `backlog` 우선순위로 하나만 가리던 단일 세그먼트 표시를 폐지 — 1번째 줄은 활성 task의 slug와 `✔ ask → ● run → ○ learn → ○ done` 색상 진행 파이프라인(현재 단계만 강조, `done`은 forge 루프 전체 그림을 완성하는 장식용 4번째 단계), 2번째 줄은 backlog 대기·회고 대기 개수 요약을 **해당되면 항상 동시에** 보여준다. bash(`forge-statusline.sh`)·node 폴백(`forge-statusline.js`) 양쪽 동일 반영, 정확한 색상 값은 라이브 튜닝 대상으로 열어두고 테스트는 ANSI를 벗겨 구조만 검증한다 ([ADR-0017](./.forge/adr/0017-statusline-integration.md) 개정).

### Added
- **README GSD Core·GStack·Superpowers 비교표 (이중언어).** forge를 다른 AI 코딩 하네스 세 가지와 비교하는 표와 forge의 강점·솔직한 격차를 `README.md`/`README.ko.md`에 추가.

### Docs
- 코드베이스 지도(`.forge/codebase/`) 전체 리프레시 — v0.5.3 반영(`.claude/agents/` 도메인 카드, ADR-0025, scripts dual-dispatch 등).
- 프로젝트 로컬 `.forge/config.json` 초기화(`eco: false`) — forge의 자체 dogfooding 설정.

## [0.5.3] - 2026-06-27

### Added
- **README 사용 시나리오 섹션 (이중언어).** "상황별 어떤 스킬을 어떤 순서로 쓰나"를 보여주는 7행 표를 `README.md`·`README.ko.md`의 "Choosing a lane / 차선 고르기" 뒤에 추가 — 처음 셋업·일상·사소한 1회 변경·무인 주행·재진입/점검·마무리/배포·유지보수. 특히 Quick start가 건너뛰던 **첫 셋업 흐름**(`fg-map` → `fg-agents`[세션 재시작 필요, ADR-0024] → `fg-ask`)을 명시한다. 일상·무인 행은 기존 Quick start/Choosing a lane을 참조만 해 중복을 피한다.

## [0.5.2] - 2026-06-26

### Fixed
- **스킬 문서 정합 수정 (적대적 감사 후속, #54).** `fg-adversarial-review`로 18개 스킬 묶음을 감사해 adjudicate한 실 결함을 정정 — 전부 SKILL.md 지시문 정합이며 동작은 불변:
  - **ADR-0015 미전파 stale 제거** — `fg-loop`의 폐지된 "four-option menu" 참조를 진술형 핸드오프 표현으로, `fg-done`의 "fg-run이 handoff에서 `retro: skipped`를 쓴다"는 부정확 문구를 "skip 값은 skip-and-seal 경로(cleanup 시점, human 또는 fg-next all/fg-loop 드라이브)에서 기록"으로 정정.
  - **`fg-drop` git 주장 브랜치 케이스 정정** — 비-기본 브랜치는 `.forge/branch/<branch>/`가 git-추적(ADR-0011)이라 hard-delete가 `git status`에 unstaged 삭제로 보임을 3곳에 명시. "nothing lost in git"의 무조건 주장을 기본 브랜치로 한정하되, fg-drop이 git을 직접 안 돌린다는 원칙(ADR-0021)은 유지.
  - **`fg-done` STATUS 정합** — close-out 템플릿에 `reviewed:` 필드(record-only, fg-adversarial-review 실행 시) 추가 + cleanup-time retro-skip이 human 선택뿐 아니라 fg-next all/fg-loop 무인 드라이브가 구동하는 skip도 포함함을 명시(ADR-0010/0016 seam 해소).
  - **다이어그램 완전성** — `fg-done`(cleanup retro-skip 분기)·`fg-merge`(in-flight 노드에 `loop.md`) 텍스트 흐름도를 prose와 정합.

### Decisions
- **ADR-0025 — forge는 Claude Code 전용, Codex/크로스플랫폼 포팅 보류.** 진짜 결합점은 ultracode/Dynamic Workflow(직접실행 fallback 있음)가 아니라 패키징(`.claude-plugin/`·`/plugin`·`CLAUDE_PLUGIN_ROOT`)+도구 계층(AskUserQuestion·Skill 체이닝·Workflow). 도구 추상화의 확정 비용 대비 가설적 이득이라 보류하되, 실사용 수요가 반복되면 (a)전면 추상화 / (b)방법론-only 차선을 그릴하라는 재검토 바를 명문화(ADR-0013/0024와 동형).

## [0.5.1] - 2026-06-26

### Added
- **forge 자체 도메인 에이전트 카드 2개 — fg-agents 도그푸딩.** v0.5.0의 fg-agents로 forge 리포 자체의 도메인 에이전트를 생성: `skill-author`(`skills/*/SKILL.md`·형식문서를 forge 컨벤션에 맞게 작성/편집)와 `manifest-doc-syncer`(18-스킬 카탈로그·버전 3곳·README 이중언어 동기 + JSON/카운트 검증). 활성 ADR·CONVENTIONS를 prose로 가볍게 반영, `description`에 "언제 쓰이나"를 담아 fg-run이 `agentType` 자동 매핑. **주의 — 리포-로컬 자산**: `.claude/agents/`에 있어 클론 시 따라오지만 `/plugin install`로는 배포되지 않는다(매니페스트가 선언한 플러그인 에이전트가 아님). fg-run이 dispatch하려면 세션 재시작 필요(ADR-0024).

## [0.5.0] - 2026-06-26

### Added
- **fg-agents (신규, 18번째 스킬) — 프로젝트 도메인 에이전트 생성.** 대화형 그릴링(기둥 1, 워크플로 밖)으로 프로젝트 도메인을 캐 역할을 도출하고 표준 `.claude/agents/<role>.md` 서브에이전트 카드를 생성한다. `.forge/codebase/` 맵·`CONTEXT.md`·**활성 ADR**을 연료로 읽어 — 번호를 기계 인용하지 않고 prose로 **가볍게** — 카드를 프로젝트에 정합하게 만든다. 카드 `description`의 "언제 쓰이나"로 fg-run이 slice↔role을 자동 매핑한다. **핵심 제약(ADR-0024)**: `.claude/agents/`는 세션 시작 시 1회 로드되므로 생성한 카드는 **세션 재시작 후** fg-run이 활용한다(생성→재시작→활용). 루프 밖 온디맨드 유틸리티·graceful·optional.

### Changed
- **fg-run이 프로젝트 도메인 에이전트를 `agentType`으로 dispatch.** Dynamic Workflow 빌드 시 세션 시작 시 로드된 `.claude/agents/`의 role을 slice에 맞춰 `agentType`으로 호출한다 — 도메인 에이전트가 없으면 **기존과 100% 동일**(graceful degradation). eco ON 시 `agentType` 호출도 sonnet 캡 + ECO.md 주입(단 카드에 `model:` 명시가 있으면 사용자 명시로 존중 — eco는 내리기만). 도메인 에이전트 부재 시 fg-agents로 생성할 수 있음을 1줄로 안내(의존 아닌 포인터).
- **fg-ask가 반복적·분리 가능한 특화 역할이 도움될 때 fg-agents를 안내** — 좁게·offered·1회·자동 호출 안 함·"카드는 세션 재시작 후 활용" 게이트 명시(deep-research 포인터 ADR-0006와 동형).
- **18-스킬로 동기** — `plugin.json`·`marketplace.json`의 `plugins[].description`(루프 밖이라 `metadata.description`은 제외), `README.md`+`README.ko.md`(이중언어), `docs/skills.md`·`docs/forge-vs-loop-engineering.md`, `CLAUDE.md` 스킬 목록, `fg-doctor` 카운트. `.forge/codebase/` 맵 7문서를 현재 상태로 리프레시.

### Decisions
- **ADR-0024** — forge가 사용자 프로젝트의 `.claude/agents/`를 fg-run 실행에 통합한다(생성=fg-agents, 호출=fg-run `agentType`). harness 풀 복제는 거부(harness=프로젝트 1회 셋업 팩토리, forge=매 작업 루프로 레이어가 다름; 한 줄로 공존 설치 가능). **ADR-0013(forge 내부 투기적 서브에이전트 보류)과 비충돌** — forge 플러그인에 에이전트를 더하는 게 아니라 사용자 프로젝트가 소유한 에이전트의 호출 경로를 여는 것. 전제(PoC+공식문서 검증): `.claude/agents/`는 세션 시작 시 1회 로드, 세션 중 생성분은 재시작 후 dispatch 가능.

## [0.4.28] - 2026-06-25

### Fixed
- **fg-loop tension/safety 벽의 제어흐름 허점 2건 보정 (ADR-0016 8차 개정, Codex 적대적 리뷰).** v0.4.27의 두 벽에 대한 Codex 리뷰가 짚은 허점 — 둘 다 SKILL.md *메커니즘*이 자기/소비자 설명보다 넓거나 누락된 경우라 메커니즘을 의도에 정렬했다. **[high]** tension이 일반 멀티태스크 백로그 작업에도 오발동: regression 원장이 *모든* 봉인 작업의 pass→fail 플립을 카운트해, 초기 사람-그릴링 member 작업이 정지 체크를 깨면(정상적 다중작업 간섭) 위양성 `wall: tension`이거나 알려진 regression을 지나칠 수 있었다 → `regressed: ×N`을 **fix-forward 귀인 플립(`generated-by: fg-loop`)만** 세도록 한정, member 작업 플립은 last-evidence에만 기록·비-tension·드레인 안 멈춤. satisfy-both 재시도·×2/핑퐁 정지도 fix-forward 귀인에만 적용. **[medium]** safety 게이트가 `verified: failed` 자동 fix-forward 경로를 우회: `/goal`이 failed에서 안 멈추라 지시하므로 승인 범위 안의 비가역 수정이 무인 자동 실행될 수 있었다 → safety 분류를 **모든 fix-forward 생성의 필수 전제조건**(replan·verified:failed 동일)으로 통합, 다이어그램 verified:failed 화살표도 `safety-class?` 경유. 소비자 문서(CLAUDE.md·docs·README)는 설명이 이미 fix-forward-scoped라 무변경. `skills/fg-loop/SKILL.md`·ADR-0016 동기.

## [0.4.27] - 2026-06-25

### Added
- **fg-loop에 tension 벽 + safety 벽 (ADR-0016 7차 개정).** Forward Future [Loop Library](https://signals.forwardfuture.ai/loop-library/)(69개 루프 레시피)의 공통 가드레일 DNA에 대고 fg-loop를 감사한 결과 — DNA 대부분(기계 검증 정지 조건·"AI가 됐다고 생각함"은 정지 아님·no-progress 2라운드·Reflexion·evidence ledger·stateless 재개·독립 기계 checker)은 이미 보유 — 남은 진짜 빈틈 2건을 보강했다. **tension 벽**: fix-forward가 이미 통과한 다른 정지 체크를 깨뜨리는 oscillation을 `## Check progress` 원장의 `regressed: ×N`(pass→fail 플립)으로 **기계 감지** — lenient + 1회 재시도(다음 fix-forward에 "둘 다 만족" 하드 제약 주입) 후 핑퐁이면 `wall: tension (Cx↔Cy)`으로 cap 소진 전 조기 정지. 기존 no-progress 벽(`×N`)이 놓치던 사각지대를 메운다(LL #034). **safety 벽**: 승인 범위 *안*이라도 비가역 7-class 액션(prod 데이터 변경/삭제·배포/릴리스/publish·외부 발신 통신·비가역 VCS/파일 파괴·금융/결제·시크릿/권한 변경·프라이버시 노출)이면 fix-forward **생성 시점**에 `wall: safety (<class>)`으로 정지(best-effort 자기분류라는 한계는 ADR에 명기). 둘 다 *생성된* fix-forward에서만 발생해 **fg-loop 전용**(fg-next all 비적용). budget 분리·체크 상태 다변화는 YAGNI로 기각. `skills/fg-loop`·`skills/fg-status` SKILL·ADR-0016·`docs/skills.md`·`docs/forge-vs-loop-engineering.md`·`CLAUDE.md`·README(이중언어) 동기.

## [0.4.26] - 2026-06-23

### Added
- **eco 모드에 caveman식 출력 prose 압축 (ADR-0014 2차 개정).** eco를 켜면 ECO.md 규율이 실행·보고 prose를 간결화한다 — 군더더기·헤지·인사치레 제거, 문장 단편 허용, 결론 먼저(언어 중립); 코드·명령·경로·에러는 verbatim. **적용 경계**: chat/실행/보고 prose만; 그릴링 질문·생성 영속문서(plan/run/retro/CONTEXT/ADR)·명시 요청 설명·보안/불가역/다단계 경고는 full 보존(기둥 1·2). 강도 레벨·wenyan 변형·별도 config 키는 미도입(eco 하나에 번들). JuliusBrussee의 [caveman](https://github.com/JuliusBrussee/caveman)에서 차용·각색(크레딧 README). `ECO.md`·`fg-eco`/`fg-run`/`fg-ask` SKILL·README(이중언어)·`docs/skills.md`·`CLAUDE.md`·매니페스트 동기.

### Fixed
- **eco 세션 채택을 상태 기반으로 전환 (적대적 리뷰 발견).** behavior 4(현재 세션 채택)가 `fg-eco on` 토글 행동에만 묶여 있어, eco를 기본값으로 박은 새 세션·`fg-eco` no-arg "그대로 두기"·fg-run 직접 실행 경로에서 메인 세션 prose 압축이 조용히 누락되던 결함을 수정. 이제 메인 세션이 `eco: true`를 **관측할 때마다** ECO.md를 채택한다(토글·no-arg 유지·fg-run 빌드/직접 실행·fg-ask 핸드오프). 불가피한 한계(어떤 forge 스킬도 안 돈 새 세션 첫 시점은 세션 시작 훅이 없어 자가 채택 불가 — 처음 eco-read 스킬이 집어감)는 behavior 4에 명문화. `fg-eco`/`fg-run`/`fg-ask` SKILL·ADR-0014·`docs/skills.md` 동기.

## [0.4.25] - 2026-06-23

### Added
- **Eco laziness-first 규율 (`skills/fg-eco/ECO.md`).** eco 모드에 임베드되는 코드 단순성 규율 — 6단 게으름 사다리(YAGNI → stdlib → 네이티브 → 기존 의존성 → 한 줄 → 최소 코드)와 핵심 제약(불필요 추상화 금지·삭제 우선·`// eco:` 주석·신뢰 경계/보안/데이터 손실은 단순화 금지·비-trivial 로직은 runnable check 하나). 독립 스킬이 아니라 eco의 일부이며(별도 토글 없음), DietrichGebert의 [Ponytail](https://github.com/DietrichGebert/ponytail)에서 차용·각색(크레딧은 README).

### Changed
- **fg-eco eco 모드 확장 — 모델 캡에서 루프 전체 절약 모드로 (ADR-0014 개정).** eco를 켜면 네 가지 효율 동작이 활성화된다: (1) fg-run이 위임 서브에이전트를 `sonnet`으로 캡(기존; 내리기만·세션 모델 불변·명시 지시 우선), (2) fg-run이 각 서브에이전트 프롬프트에 `ECO.md`를 prepend, (3) fg-ask 그릴링에 Eco YAGNI 렌즈를 적용(별도 질문 없음), (4) `fg-eco on` 시 메인 세션이 `ECO.md`를 읽어 그 대화 동안 규율을 채택. 모델 비용 기준 "강력=메인 세션 / 효율=위임 실행"의 2단 티어는 유지(behavior 4는 *행동 렌즈*만 적용, 세션 *모델*은 여전히 불변). `skills/fg-eco`·`skills/fg-run`·`skills/fg-ask` SKILL.md 동기.
- **문서 현행화 (이번 릴리스 작업 반영).** `docs/skills.md` — 누락됐던 `fg-drop` 카탈로그 행+섹션 추가, 루프 밖 유틸리티 카운트 12→13 정정, fg-eco를 두 동작+사다리+Ponytail 크레딧으로 재작성, fg-doctor 트리거 alias 보강. `docs/state-contract.md` — 디렉터리 트리에 `review.md`(ADR-0018)·`loop.md`(ADR-0016) 추가, **생산자·소비자 계약 표 신설**, 흐름 도식에 검증 게이트·적대적 리뷰·executed park·fg-loop·fg-drop 반영. `docs/forge-vs-loop-engineering.md` — 스킬 수 12→17, `/goal·/loop`에 fg-loop·sub-agents에 fg-adversarial-review 명시, eco 두 동작, 날짜 스탬프 재기입. `README.md`·`README.ko.md`(이중언어)·`CLAUDE.md` fg-eco 동기.

## [0.4.24] - 2026-06-21

### Added
- **README 루프 흐름 이미지·프로젝트 아이콘.** forge 4단계 순환 루프(ask → run → learn → done)를 투명 배경 인포그래픽으로 만들어 `README.md`·`README.ko.md` 최상단에 삽입(이중언어 동기). 기존 텍스트 흐름도는 "전체 흐름" 섹션에 그대로 유지(grep·diff 가능). 프로젝트 아이콘 `docs/icon.png`도 추가.

## [0.4.23] - 2026-06-20

### Added
- **fg-done `all` 모드 — 봉인 전용 batch (ADR-0023).** `fg-done all`은 이미 실행된 작업(활성 슬롯 + `.forge/executed/` 전부)의 회고를 무조건 일괄 skip하고 각자 개별 `done/`으로 봉인한다. `fg-next all`의 봉인 전용 사촌으로 **백로그의 미실행 작업은 promote·run하지 않는 것**이 유일한 구분점이다. 검증 게이트(ADR-0009)는 불가침 — `verified:` 봉인 가능값만 봉인하고 `failed`는 fg-run 수리로 라우팅, `pending`은 단일 경로와 같은 봉인 시점 UAT를 작업마다 반복한다. 봉인 직전 대상·제외 목록을 한 번 보여주고 go-ahead 하나를 받은 뒤 일괄 봉인하며, 회고 skip은 `retro: skipped (fg-done all — …)`로 감사 가능하게 남고 학습은 run.md에 보존된다(차선 완화 계열 ADR-0002/0010/0016의 네 번째 멤버). `SKILL.md`·`CLAUDE.md`·README(이중언어)·`docs/skills.md` 동기.
- **fg-loop ↔ loop engineering 비교 안내 (사용법).** README(이중언어)에 "차선 고르기 — L1→L2→L3 신뢰 사다리" 절을 신설: `/fg-status`(L1 관찰) → `/fg-next`(L2 보조) → `/fg-loop`·`/fg-next all`(L3 무인)을 loop engineering의 배포 사다리에 매핑해 *언제 어느 차선을 쓰는지* 안내한다. fg-loop `SKILL.md`에 maker/checker(기계 검증 체크 = 독립 게이트)·배포 레벨 정합 근거 한 단락 추가. 동작 변경 없음 — worktree·스케줄링·중복 verifier는 forge 불변식·범위와 충돌해 의도적으로 비채택.

## [0.4.22] - 2026-06-19

### Added
- **README "빠른 시작(Quick start)" 섹션.** 17개 스킬이 많아 보이는 진입 장벽을 낮추기 위해, 평소 쓰는 핵심 흐름만 카탈로그 앞에 간결히 제시: `/fg-ask → /fg-run → /fg-next` (또는 더 짧게 `/fg-ask → /fg-next all`), 길 잃으면 `/fg-status`·`/fg-next`, 사소한 건 `/fg-quick`, 출하는 `배포`. 나머지는 "선택적 보조"로 명시. 영문 `README.md`·한글 `README.ko.md` 동기.

## [0.4.21] - 2026-06-18

### Changed
- **fg-loop에 Reflexion 도입 (ADR-0016 2026-06-18 2차 개정).** `loop.md`의 `## Check progress` 원장에 체크별 `reflection`(왜 실패했고 다음엔 무엇을 *다르게*)을 추가하고, fix-forward 생성이 그 체크의 `tried`+`reflection`을 먼저 읽어 **반복이 아닌 다른 접근**을 취하도록 강제했다. no-progress 벽 보고에 reflection을 포함하고(임계값 `×2`는 불변, 의미는 "다양한 시도 소진"으로 격상), reflection이 범위 밖 수정을 요구하면 cap 소진 전 fork 벽을 조기 발동한다. `fg-status`는 halted-loop 보고에 reflection을 surface해 "왜 멈췄는지"를 보여준다(맨 "fg-loop 재개" 반복 제거). 참고 글에서 Reflexion만 차용하고 worktree·cron·MCP·역할 분리는 개념 이탈로 배제. `reflection`은 드라이브 내 휘발 작업기억이지 회고가 아니다(영속 승급은 run.md → fg-learn, ADR-0010 불변).
- **배포 규칙 갱신 (CLAUDE.md).** "배포" 절차에 **README(이중언어)·`docs/` 갱신** 단계를 추가 — 릴리스 작업 내용을 사용자 문서에 반영한 뒤 버전을 올린다(feat 커밋 포함, 릴리스 커밋은 CHANGELOG+버전만).

## [0.4.20] - 2026-06-18

### Added
- **크로스플랫폼 dual-dispatch 스크립트 규약 (ADR-0022).** 운영 연산을 결정론적 스크립트로 추출하고 각 스크립트를 `.sh`(bash 1차) + `.js`(node 폴백) 트윈으로 제공해 PowerShell이 차단된 Windows에서도 동작. `.gitattributes`로 `*.sh` LF 강제. 같은 fixture에 두 구현을 돌려 출력 동일성을 단언하는 **패리티 테스트 3종**이 drift 가드, fg-doctor는 `.sh`↔`.js` 트윈 존재를 정적 검사(check 14).
- **`scripts/forge-status.{sh,js}`** — fg-status의 survey + 6열 테이블을 결정론적 스크립트로 (ADR-0020 완결). fg-status SKILL은 스크립트를 실행해 출력을 relay하고 next-step만 산문으로 도출.
- **`scripts/resolve-forge-root.{sh,js}`** — FORGE-ROOT 해석을 추출(git 저장소 루트 앵커 — 하위 디렉터리 실행에서도 동작), forge-status가 DRY로 소비.
- **`scripts/forge-statusline.js`** — statusline의 node 트윈. fg-statusline은 HOST OS로 `STATUSLINE_CMD`를 1회 판정(Windows→node, 그 외→`.sh`)해 모든 wiring에 단일 사용.

### Changed
- **fg-loop: `loop.md`에 `## Check progress` 원장 + `wall:` 필드 추가 (ADR-0016 개정).** no-progress 벽("같은 체크 2연속 무진전")이 stateless 재개에서도 `×N≥2`로 판정되도록 이력을 영속화. fg-status는 `wall:`·`×N`·last-evidence를 읽어 멈춘 *원인*을 보고 → 맨 "fg-loop 재개" 반복 제거.
- **fg-status가 스크립트 출력 외에 loop 진단·active STATUS 상세·quick 최근 항목을 surface**하도록(스크립트는 테이블+카운트만 출력).
- **forge-status backlog 표시 순서**를 fg-run 계약(priority→part→slug)에 맞춤(파일 glob 순서 아님).

### Fixed
- statusline의 Windows cwd 디코드(`JSON.parse`/sed unescape), CRLF 상태파일·한글 slug에서 sh↔js 출력 동일성, 패리티 테스트의 `set -euo pipefail`로 setup-실패 가짜통과 차단 — adversarial review 라운드들에서 발견·수정.

## [0.4.19] - 2026-06-18

### Added
- **fg-drop 신설 (17번째 스킬, 루프 밖 유틸리티) — 미완 작업 폐기 차선.** 봉인 안 된 작업(backlog plan·활성 슬롯·`executed/` 회고 대기·멈춘 goal `loop.md`)을 항목별 위험도와 함께 제시(≤4 체크박스/≥5 번호 텍스트 목록)한 뒤, 별도 후속 질문으로 **하드 삭제(기본·흔적 없음)** 또는 **`.forge/dropped/` 보관**을 고르게 하고, 불가역 삭제 전 확인 게이트에서 "이미 실행된 작업의 바뀐 코드는 되돌리지 않음"을 경고한다. forge 상태만 지우고 git·코드는 안 건드린다. goal 루프는 통째로만 drop하고 멤버 task는 개별 제외. `.forge/dropped/`는 휘발(gitignore)이라 fg-doctor는 관용·fg-status는 무시 (ADR-0021).

### Changed
- **README를 골격만 남기고 상세를 `docs/`로 분리.** `docs/skills.md`(스킬별 상세)·`docs/state-contract.md`(상태 계약) 신설, README.md 148→85·README.ko.md 147→84줄로 슬림화, 이중언어 동기 유지.
- fg-doctor가 `.forge/dropped/` 버킷을 관용(고아·half-sealed 오탐 안 함).
- 매니페스트 스킬 카운트 "Sixteen→Seventeen / Twelve→Thirteen more" 갱신.

## [0.4.18] - 2026-06-16

### Changed
- **`/goal` 페어링을 "선택적 제안"에서 "무인 드라이브 운용 전제 + 정직한 fallback"으로 격상 (fg-loop·fg-next all).** fg-loop·fg-next all 무인 드라이브가 "한 작업 하고 그냥 턴 종료"로 멈추던 실사용 문제를 문서 수준에서 해소. 근본 원인은 두 겹 — (1) 스킬 본문("Do not end the turn")은 모델의 턴 yield를 물리적으로 못 막고, 특히 위임된 fg-run/fg-done이 ADR-0015대로 "다음 단계를 진술하고 멈춤"으로 핸드오프하는 근접 지시가 먼 "멈추지 마라"를 이김; (2) 턴 경계를 넘는 유일한 실효 메커니즘인 `/goal`을 §1이 "offer only"로 제시해 사용자가 매번 까먹음. 고침: `"offer only"` hedge 제거 → 진입 직전 *가장 눈에 띄게* "무인 주행하려면 지금 붙여넣어라"; `/goal` 미사용 시 동작을 **정직하게 약속**(한 사이클 후 멈춤 = 정상, `forge loop`/`fg-next all` 재트리거로 stateless 재개); **재개 때마다 paste 줄을 벽 집합에서 재파생·재출력**해 "까먹음" 구조적 차단(`loop.md` 스키마 불변, 상태 계약 ripple 없음). fg-loop·fg-next all 양쪽 동형 적용 + ADR-0016 개정 노트(2026-06-15). 순수 framing 변경 — 드라이브 로직·게이트(ADR-0009·활성 슬롯 1개·회고 auto-skip·`/goal` 자동발동 불가)는 전부 불변.

## [0.4.17] - 2026-06-15

### Fixed
- **fg-doctor의 legacy STATUS 대시 형식 오탐 수정.** A2/A4 등 STATUS 검사가 평문 `status:`만 가정해, legacy `done/`의 대시 리스트 형식(`- status:`)을 읽지 못하고 done/ 31개를 half-sealed로 오탐했다(첫 실전 dogfooding에서 노출). "How it runs"에 STATUS 필드가 `field:`(평문)·`- field:`(대시) 두 형식으로 존재하며 전 STATUS 검사(A2/A3/A4/A6)가 optional `- ` prefix를 허용해야 함을 명시 — 오탐 제거.

## [0.4.16] - 2026-06-15

### Added
- **fg-doctor에 retro 페어링 정합 검사 추가.** A3(Slug pairing)을 확장해 "retro 파일 존재 ↔ STATUS `retro:` 필드" 정합을 검출한다 — (a) `retro:`가 경로인데 파일 없음 → error, (b) `done/` STATUS가 `retro: pending` → warning(봉인 close-out 누락), (c) active/executed에서 retro 파일 존재 + `retro: pending`은 정상(pre-seal). 상태 판정 규칙이 fg-status·fg-learn·fg-done 3곳에 중복 서술돼 드리프트 시 흐름이 꼬일 위험을, fg-doctor가 능동 검출하도록 예방(ADR-0019 범위 내).

## [0.4.15] - 2026-06-15

### Fixed
- **fg-run 종료 핸드오프 메뉴 반복 버그 제거 — 진술형 전환(ADR-0015 개정).** fg-run 단일작업 종료 핸드오프만 유일하게 `AskUserQuestion` 4지 메뉴를 썼는데, 메뉴를 유발하는 활성 슬롯 상태(`executed`+`verified: sealable`+`retro: pending`+unsealed)가 응답 후에도 영속하고 "이미 띄웠다"는 멱등 가드가 없어 — 응답을 매핑 행동으로 옮기지 않고 핸드오프를 재평가하면 같은 메뉴가 다시 떠 "선택해도 즉시 또" 반복되는 버그가 있었다. 4지 메뉴를 **진술형으로 전환**(다른 핸드오프와 통일) — 다이얼로그가 아니라 텍스트 안내라 재제시 자체가 없어 구조적으로 멱등. 백로그 선택 메뉴(fg-run *시작* 시 2+ 작업 선택)는 별개로 유지(선택→실행, 반복 없음). "회고 후 봉인 한 번에" 인라인 편의는 fg-next로 대체. ADR-0015 개정 + CLAUDE.md 규약 + fg-next·README 양쪽 동기.

### Changed
- `.gitignore`에 `.omx`(muxa 런타임 상태 디렉터리) 추가.

## [0.4.14] - 2026-06-15

### Added
- **fg-doctor — 상태·문서 무결성 health check(루프 밖, ADR-0019).** harness engineering(walkinglabs/learn-harness-engineering)의 `init.sh` health check를 forge에 적용한 루프 밖 읽기 전용 유틸리티. forge의 상태 계약은 손편집 Markdown이라 조용히 깨질 수 있는데(고아 `run.md`·STATUS 필드 손상·slug 페어링 불일치·half-sealed `done/`·매니페스트 버전 drift·README 이중언어 어긋남·CLAUDE.md 스킬 목록 누락) 이를 능동 검증하는 메커니즘이 없었다. fg-doctor가 `.forge/` 상태 계약(6항목)과 문서/매니페스트 정합(7항목)을 검사해 위반을 severity(error/warning/info)·actionable 수정 안내와 함께 보고한다. 검출·보고 전용(자동 수정 안 함)·on-demand(자동 호출 안 함)·읽기 전용. 검사 group별 FORGE-ROOT 처리(group A 휘발=branch root, B13 ADR=top-level+branch 오버레이). fg-status는 "어디까지 했나", fg-doctor는 "상태가 건강한가" — 책임 분리. 스킬 15→16(루프 밖 11→12).

### Fixed
- **CLAUDE.md의 fg-statusline 누락 보완.** 루프 밖 스킬 목록에 fg-statusline(ADR-0017)이 빠져 있던 것을 fg-doctor 추가와 함께 보완 — 이제 16개 스킬 전부 CLAUDE.md에 등재(fg-doctor의 CLAUDE.md 스킬 목록 완전성 검사로 입증).

### Fixed
- **Codex 적대적 리뷰 findings 2건 수정.** (1) **[high]** `fg-adversarial-review`가 parked `executed/<slug>` 작업을 리뷰할 때 findings를 항상 활성 슬롯 `.forge/review.md`·STATUS에 기록해 엉뚱한 작업에 붙거나 아카이브에 안 따라가던 결함 → **활성 슬롯 전용**으로 좁혀 제거(ADR-0018 개정, parked는 fg-run unpark 후 리뷰, per-task `review.md` 경로는 기각). (2) **[medium]** `scripts/forge-statusline-wrapper.sh`가 동반 파일을 런타임 `${CLAUDE_CONFIG_DIR:-$HOME/.claude}`로 찾아 custom config dir(그 변수 미export) 환경에서 statusline 전체가 공백되던 결함 → 래퍼 **자기 스크립트 위치(`BASH_SOURCE`)** 해석으로 제거(ADR-0017 개정, generic wrapper 설계 유지). custom config dir 회귀 테스트 추가(`forge-statusline-wrapper.test.sh` — wrapper 7/0, fragment 19/0).

## [0.4.12] - 2026-06-14

### Added
- **fg-adversarial-review — 회고 전 선택적 적대적 리뷰 스킬(루프 밖, ADR-0018).** fg-run↔fg-learn 사이에서 "결과가 틀렸다고 가정하고 증거를 찾는" 적대적 자세로 6개 렌즈(실패 지점·숨은 가정·요구사항 오해·보안/성능/데이터 손실·예상 못한 오용·약하거나 미검증된 근거)를 dynamic workflow 서브에이전트로 병렬 팬아웃, findings를 `.forge/review.md`에 기록하고 수정 필요 건은 사람 승인 후 fix-forward plan으로 만들어 fg-run 재실행. 검증(UAT)과 별개·비-게이트라 봉인을 막지 않고(STATUS `reviewed:`는 기록용), fg-next all·fg-loop 무인 주행에선 회고처럼 항상 skip. ADR-0007(자동 코드리뷰)과 보완 관계로 cross-ref. 인접 5개 스킬(fg-run 핸드오프 포인터·fg-learn retro 승급·fg-done 아카이브·fg-next/fg-loop skip) 연결, 상태 계약에 `.forge/review.md` 추가. 스킬 14→15, 매니페스트 두 description·CLAUDE.md·README 양쪽 동기.

### Fixed
- **fg-statusline 강건 재설계(ADR-0017 개정).** "fg-statusline 실행 후 statusline 전체(claude-hud 포함)가 공백" 장애 수정 — (1) settings command `~`(tilde)→절대경로(유력 root cause: 호스트가 tilde 미확장 시 래핑된 원본까지 전체 statusline 공백), (2) fragment가 stdin 세션 JSON의 cwd를 파싱(`workspace.current_dir`→`$PWD` 폴백, jq-free)해 호스트가 프로젝트 밖에서 실행해도 정상, (3) 합성 래퍼를 committed generic 스크립트(`scripts/forge-statusline-wrapper.sh`)+원본 보존 파일(`forge-statusline-orig.sh`)로 정리하고 SKILL.md의 "inline 임베드" 서술 정정. 테스트 추가(fragment stdin-cwd 케이스 + 래퍼 동반 테스트, 총 24 green).

## [0.4.11] - 2026-06-14

### Added
- **fg-statusline — forge 진행 상태 statusline 통합(ADR-0017).** `.forge/`를 읽어 한 줄 진행 상태(활성 작업 `slug:stage`+검증 플래그 / `📝 awaiting retro` / `📋 queued` / goal 루프 `🔁 rN/cap` / idle 빈출력)를 출력하는 자기완결 bash 조각 `scripts/forge-statusline.sh`와, 이를 `~/.claude/`로 복사한 뒤 기존 statusLine을 자동 래핑(아래 별도 줄)하도록 settings.json을 와이어링하는 설정 유틸리티 `skills/fg-statusline/SKILL.md`(루프 밖). 브랜치 루트 해석(ADR-0011) 재현, bash+git만 의존. Claude Code는 statusLine이 하나뿐이라 교체가 아닌 합성 — 기존 출력 보존. forge 최초의 실행 코드·테스트 인프라(fixture 기반 bash 하니스 15케이스, TDD)로, 두 기둥의 경계 있는 예외(ADR-0017). 스킬 13→14, 매니페스트 두 description·README 양쪽 동기.

### Changed
- **코드베이스 맵 전체 리프레시.** `.forge/codebase/` 7문서를 fg-statusline 도입(첫 실행 코드·테스트, 새 `scripts/` 디렉터리, 스킬 14개) 반영해 재매핑.

## [0.4.10] - 2026-06-13

### Changed
- **fg-loop 무인 자율 계약(ADR-0016 개정 2026-06-13).** 드라이브 도중 위임 스킬의 결정 지점(fg-run 핸드오프 메뉴·TDD 질문·slug 충돌·"회고/skip")마다 사용자에게 되묻던 격차를 해소 — goal 계약이 못 박힌 뒤 추천/기본값이 있는 모든 소프트 결정은 자동 선택하고 조용히 진행, 사용자에게 선호를 묻지 않는다. 정지점은 네 정합성 벽(검증불가 UAT·진짜 fork·상한·무진전)+워크플로우 스크립트 승인뿐(자동 선택할 추천이 없는 진짜 블록). 기초 질의(§1)는 정지조건·범위·상한만 묻고 나머지는 문서화된 기본값을 취하도록 lean화. ADR-0009·활성 슬롯 1개·회고 auto-skip 게이트 전부 불변. plugin.json·marketplace.json 설명 동기 갱신.

## [0.4.9] - 2026-06-12

### Added
- **fg-learn 일괄 승급 모드(Batch promotion mode).** fg-next all·fg-loop·fg-run의 회고 skip 경로가 약속해 온 "추후 fg-learn 일괄 승급"의 수신 구현. 명시 진입 전용("일괄 승급"/"batch promotion")으로 봉인된 `retro: skipped` 작업을 후보로 재허용하고(기본 경로의 배제 규칙은 예외 교차참조와 함께 유지), 승급 바를 넘는 학습만 개별 retro 파일로 작성하며, 승급 시 봉인 STATUS의 `retro:`를 사후 정정한다.

### Changed
- **fg-loop `## Tasks` 멤버십 목록(ADR-0016 개정).** loop.md에 루프 소속 slug를 등재하고 드라이브·재개가 멤버만 승격 — 벽에 멈춘 사이 fg-ask가 적재한 비소속 plan의 무필터 자동 주행을 차단. 주변 계약 동기화: fg-ask 벽 경고(1b)·fg-merge in-flight halt에 branch loop.md·fg-status `(loop)` 출처 태그(generated-by 마커의 첫 소비자)·fg-next all의 loop.md 주행 양보·CLAUDE.md 상태 계약 표 loop.md 행.
- **fg-loop /goal 페어링 능동 제시 + 턴 연속성.** 기초 질의 종료·재개 시점에 붙여넣기용 `/goal` 한 줄을 능동 제시(멈춤 허용 = goal-met·벽·스크립트 승인뿐, `verified: failed`는 fix-forward 계속), 드라이브에 "봉인 사이에 턴을 끝내지 않는다" 명시 — "한 사이클 후 중단" 증상 대응.

### Fixed
- **marketplace.json 스킬 카탈로그 정합.** plugins description의 루프 4스테이지에 스킬명 병기(`fg-learn`·`fg-done`이 이름으로 누락돼 plugin.json과 어긋나 있던 것 교정).

## [0.4.8] - 2026-06-12

### Added
- **신규 `fg-loop` 스킬 — goal 주도 한정 재계획 루프(루프 밖, 13번째 스킬) ([ADR-0016](./.forge/adr/0016-fg-loop-goal-driven-bounded-replan.md)).** 기초 질의(대화)로 기계 검증 가능한 정지 조건("AI가 만족됐다고 생각함"은 불인정)·승인된 fix-forward 재계획 범위·상한(기본 3라운드)을 `.forge/loop.md`에 못 박고 초기 백로그를 적재한 뒤, 체크 전부 통과까지 run→UAT→회고 자동 skip→봉인을 주행한다. 실패 체크에 직접 추적되는 fix-forward plan만 범위·상한 내 자동 생성(`<!-- generated-by: fg-loop -->` 마커, 단조 task 번호 유지), `verified: failed`는 벽 대신 자동 fix-forward 케이스. 벽(검증불가 UAT·진짜 fork·상한 소진·같은 체크 2연속 무진전)에서 멈춰 사람에게 환원, goal 충족 시 요약 보고 후 loop.md 삭제 — 기둥 1의 의도적·경계 있는 완화(fg-quick의 기둥 2 완화와 동형 선례).

### Changed
- **fg-status에 goal loop 가시성 추가** — survey에 `loop.md`, 리포트에 Loop 섹션 한 줄, 상태머신에 최우선 0번 분기(loop.md 존재 → fg-loop 재개 안내).
- 매니페스트 2벌·README 양판·CLAUDE.md를 13스킬 체제(루프 밖 유틸 9개)로 동기.
- 코드베이스 지도(`.forge/codebase/`) 전체 리프레시 — 13스킬·fg-loop 상태 표면(loop.md)·ADR-0016·TDD 검증-선행 해석 반영.

## [0.4.7] - 2026-06-12

### Changed
- **fg-run 단일작업 핸드오프 메뉴 4지화 ([ADR-0015](./.forge/adr/0015-fg-run-handoff-menu-others-stated.md) 개정).** "회고 후 봉인까지"(회고 대화 정상 수행 → 종료 시 fg-done 인라인 봉인, 회고 중 재그릴 권고 시 자동 봉인 중단)를 선두 기본 옵션으로 추가 — divergence 무관 제시. 기존 3지(회고만 / 바로 종료=skip+봉인[저-divergence 한정] / 프롬프트로 나가기)는 유지.
- **Run-all 배치 핸드오프 진술형 통일.** "어느 것부터?"는 fg-learn 소유 질문이라 중복 제거하고 다음 단계 통지만 남김. RUN-ALL.md 헤더의 "Behavior is unchanged" 선언을 개정 표기로 갱신, fg-next all의 `retro: skipped` 기록 주체를 fg-done cleanup-time 경로로 명시. "3지/three-way" 서술 전수 동기화(CLAUDE.md·README 양판·fg-next).

### Added
- **docs/forge-vs-loop-engineering.md** — Addy Osmani의 Loop Engineering(2026)과 forge의 대응 검토 문서. 6개 프리미티브 중 5개와 경고 전부의 제도화를 대응표로 정리, 유일한 갭(Automations)은 미도입 결정 기록.

## [0.4.6] - 2026-06-11

### Fixed
- **3차 정합 감사 — v0.4.5 변경분 드리프트 8건 수정.** 병렬 5 에이전트 감사(47건 점검)로 발견: CLAUDE.md의 fg-tdd 전체 누락 보충 · README 양판 `.forge/` 트리에 `adr/retired/` 줄 추가 · fg-status 상태머신 case 3(파킹 작업) sealable 분기에 회고 완료→fg-done 라우팅 추가 및 작업 테이블 Retro 열에 "회고 파일 존재+`pending` = 정상 pre-seal `O`" 규칙 추가 · fg-learn에 "STATUS `retro:` 필드는 건드리지 않음(fg-done이 봉인 시 채움)" 계약 명시 · fg-next 핸드오프의 ADR-0015 이전 stale 문구 교체.

### Added
- **fg-done 영속 문서 커밋 상기.** 봉인 완료 통지에서 이 루프가 갱신한 git 추적 영속 문서(retro·ADR·CONTEXT)가 미커밋이면 한 줄로 커밋을 상기(상기만, git 실행 금지 — fg-merge와 동일 절제).

### Changed
- 코드베이스 지도(`.forge/codebase/`) 전체 리프레시 — 12스킬 체제·ADR-0015 핸드오프·감사 open concerns 반영.

## [0.4.5] - 2026-06-11

### Changed
- **루프 핸드오프 전환을 진술형으로 통일 — 체이닝은 fg-next 전담 ([ADR-0015](./.forge/adr/0015-fg-run-handoff-menu-others-stated.md)).** 각 스킬 끝의 "진행할까요?" 전환 허락 질문을 걷어내고 다음 단계·트리거를 알린 뒤 멈추도록 바꿨다(드리프트 교정 — CLAUDE.md 규약은 원래 "전한다"였다). 예외는 분기가 가장 많은 `fg-run` 종료뿐 — 3지 명시 메뉴(회고 / 바로 종료=skip+봉인 / 프롬프트로 나가기, "바로 종료"는 저-divergence에서만)를 유지한다. `fg-ask`·`fg-learn`·`fg-done`·`fg-status` 핸드오프를 진술형으로, `fg-ask`의 실행모드 질문(워크플로우 vs 직접)을 제거(fg-run이 자체 결정), README 양쪽 "Overall flow" 서술을 함께 갱신.
- **전 스킬 `Language` 지시문 강화.** "always converse in the user's language"를, 사용자에게 출력하는 모든 메시지(질문·메뉴·상태/다음단계·핸드오프)를 사용자 언어로 쓰고 이 파일의 영문을 그대로 복창(mirror)하지 말 것으로 13개 스킬 전부 명문화.

## [0.4.4] - 2026-06-11

### Added
- **신규 `fg-eco` 스킬 — 위임 서브에이전트 모델 티어링 토글(루프 밖, 12번째 스킬).** `.forge/config.json`의 `eco` 키를 켜고 끈다(`fg-eco on|off`, 인자 없으면 상태 표시+켜기/끄기 선택). 켜면 `fg-run`이 Dynamic Workflow/실행 서브에이전트 모델을 **sonnet으로 캡** — 내리기만 하고(티어 업그레이드 금지) 사용자의 명시적 모델 지시가 우선하며, 메인 세션 모델은 건드리지 않는다(스킬은 세션 모델을 바꿀 수 없음 — 설계·완료는 사용자가 고른 모델 그대로, 강력=메인 세션·일반=위임 실행의 2단 구조). fg-map은 의도적으로 범위 밖(지도 품질=그릴링 연료) ([ADR-0014](./.forge/adr/0014-fg-eco-subagent-model-tiering.md)).

### Changed
- README 양쪽의 `.forge/` 디렉터리 트리에 누락 항목 보충: `config.json`(영속 — 3키 `tdd`·`eco`·`defaultBranch`, 전역)·`quick/LOG.md`(휘발). fg-tdd·FORGE-ROOT의 config 키 서술도 3키 체제로 갱신.

## [0.4.3] - 2026-06-11

### Changed
- **브랜치 영속 연료 읽기 오버레이 (ADR-0011 개정).** 비-기본 브랜치의 그릴링 연료(CONTEXT.md·adr/·retro/) 읽기가 최상위 `.forge/` 베이스 위에 브랜치 루트를 오버레이한다(브랜치 우선) — 갓 만든 브랜치가 main의 용어·결정을 못 보던 실명 문제 해소. 쓰기·ADR 채번은 브랜치 루트 그대로(단일 정의: `skills/fg-run/FORGE-ROOT.md`).
- **`fg-merge` 견고화** — ADR 재부여를 "전체 old→new 맵 선구축 → placeholder 일괄 치환, incoming 문서만" 으로 바꿔 순차 치환 캐스케이드/타깃 참조 오염 차단; 채번이 `retired/` 포함; 브랜치 backlog plan을 통합 목록에 추가(slug `-2`·task 번호 재부여)하고 halt 게이트를 진짜 in-flight 상태(active slot·executed/·pending quick 항목)로 축소; 통합 결과 커밋 리마인드 추가.
- **`fg-done` 봉인 절차 견고화** — STATUS 마감을 이동 전에 수행(close-out-before-move)하고, 중단된 봉인(half-seal)을 빈 상태 선언 전에 감지·완결; 검증·회고 게이트의 per-task 평가 명시(Run-all fail-stop 혼합 상태에서 통과 작업은 계속 봉인).
- **`fg-run` unpark 전제 구체화** — 활성 슬롯 점유 시 unpark하지 않고 대기, 슬롯이 비면 재진입 시 자동으로 최상위 회수 후보로 표면화.

### Fixed
- ADR 채번이 은퇴(`retired/`) 번호를 재사용할 수 있던 구멍(ADR-FORMAT·fg-merge 채번에 retired/ 포함, never-reuse 불변식 보존).
- `skills/fg-run/FORGE-ROOT.md`의 stale "fg-merge is not built yet" 블록 제거(수동 통합 지시가 7개 스킬에 전파되던 문제).
- README "모든 `.forge/...` 경로가 브랜치 루트로 해석" 과잉 진술에 전역 예외 2개(`config.json`·`codebase/`) 명시(README 양쪽·CLAUDE.md).
- fg-done의 봉인 가능 값을 fg-run과 동일한 `yes (<evidence>)` 형식으로 정렬, STATUS.md 템플릿 모양 통일(생산자 fg-run의 plain `key: value` 기준).
- fg-ask·fg-done·fg-quick·fg-learn의 "`.forge/` 통째 untracked" 단정을 브랜치별 서술로 한정.
- Run-all failed 파킹 provenance 모순(fg-run — Run all은 failed를 파킹하지 않음), fg-learn의 "fg-run은 executed/를 안 읽음" 오서술, fg-status 3b 상태의 스킬·트리거 누락(retro 여부로 fg-learn/fg-done 분기) 등 상태 머신 서술 정합.
- TDD 질문 조건 오서술(켜짐 여부와 무관하게 작업마다 질문, config는 기본 답) — fg-tdd·README 양쪽; fg-tdd config 키 2개(tdd·defaultBranch) 반영.
- README mermaid의 유령 'chores' 엣지 제거, README.ko 누락 트리거 3건 보충, fg-next "verify→done 확장" 절 영문판 보강.
- 회고 "per session" → "per task" 정정(RETRO-FORMAT·fg-learn), part-plan 정렬을 `part: N/M` 숫자 기준으로(10+ 파트 슬러그 오정렬), CLAUDE.md 화이트리스트에 `!.forge/config.json` 추가.
- ADR-0010에 개정 노트(기본 fg-next의 confirm-then-delegate 폐지를 역사로 명시), 코드베이스 지도(`.forge/codebase/`) 갱신.

## [0.4.2] - 2026-06-10

### Changed
- **`fg-run` — Run-all 절차를 `skills/fg-run/RUN-ALL.md`로 분리(progressive disclosure).** 흔한 호출 경로(1작업·단일선택)는 Run-all을 로드하지 않아 fg-run 본문이 ~12% 가벼워지고(28061→24579자), "Run all"을 실제로 고를 때만 그 파일을 참조 로드한다. **동작 불변** — 추출은 재배치일 뿐, rule census로 행동 규칙 19/19가 (SKILL ∪ RUN-ALL)에 보존됨을 입증.

### Added
- **`fg-done` — 봉인 후 codebase 지도 stale 감지 → `fg-map` 제안.** 작업이 `.forge/codebase/`가 서술하는 프로젝트 파일(`.forge/` 밖)을 바꿨고 지도가 존재하면, 봉인 wrap-up에서 `fg-map`을 **제안**한다(자동 실행 아님 — fg-map은 4-agent라 on-demand, ADR-0006의 offer-not-auto 선례). doc-only 작업이나 지도 부재 시엔 침묵. 봉인 가드·순서는 불변.

## [0.4.1] - 2026-06-09

### Added
- **`fg-ask` 진입 시 미봉인 이전 작업 알림** — 새 작업 그릴링을 시작할 때 이전 작업이 `status: executed`인데 봉인 안 됨(활성 `run.md` 미봉인 또는 `executed/` 파킹)이면, 한 번만 "먼저 마치기(`fg-next`) / 새 작업 계속"을 묻는다. 미완이 없으면 침묵하고 즉시 그릴링(평소 지연 0). 이 싼 체크는 retro 피드백·codebase 지도 읽기보다 먼저 수행. 미실행 plan(awaiting-run)은 트리거하지 않고, 백로그 공존 설계는 불변. learn-vs-done 판정은 `fg-next`에 위임(복제 없음).

## [0.4.0] - 2026-06-09

### Added
- **신규 `fg-cleanup` 스킬 — 오래된/대체된 ADR 은퇴 유틸리티(루프 밖).** 후보를 근거와 함께 제시하고 사람이 승인하면 각 ADR을 `.forge/adr/retired/<NNNN>-slug.md`로 이동(번호 불변·재사용 없음·삭제 없음, supersede/retire 마킹). `fg-ask`는 `retired/`를 정답소스로 안 읽어 은퇴분이 그릴링 연료에서 빠진다. 스킬 11개로 ([ADR-0012](./.forge/adr/0012-fg-cleanup-renamed-to-fg-done-cleanup-retires-adrs.md)).
- **`fg-merge` 스킬 — 브랜치 격리 통합 유틸리티(루프 밖).** `git merge` 뒤 `.forge/branch/<branch>/`를 `.forge/`로 통합 — ADR 재번호+교차참조 갱신·retro 이동(충돌 시 `-2`)·CONTEXT 용어 병합·done 합침·브랜치 폴더 제거. 기계적 자동, 진짜 충돌(용어 재정의·ADR 모순)에서만 멈춤. 대상 디렉터리는 lazy 생성. git은 직접 안 돌림 ([ADR-0011](./.forge/adr/0011-branch-isolated-forge-root.md)).
- **브랜치별 forge 루트 격리** — 비-기본 브랜치는 forge 루트 전체를 `.forge/branch/<branch>/`에서 운영(git 추적, 네임스페이스 격리로 병렬 브랜치 충돌 차단). 기본 브랜치는 종전대로 `.forge/`. 해석 규칙은 `skills/fg-run/FORGE-ROOT.md` 한 곳 정의 ([ADR-0011](./.forge/adr/0011-branch-isolated-forge-root.md)).
- **`fg-next all` 무인 완주(/goal 페어링) 패턴 문서화** — 하니스 `/goal`과 짝지어 백로그가 빌 때까지 자동 재개. 조건은 "완료 OR 사람 필요 벽"으로 적어 안전 벽에서 풀리게(스킬은 /goal 자동 발동 불가, 사용자가 침).

### Changed
- **봉인 ④단계를 `fg-cleanup` → `fg-done`으로 개명**하고, 루프 ④단계의 *단어*도 `cleanup`/`정리` → `done`/`완료`로 통일 — 흐름은 `질의·계획 → 실행 → 회고 → 완료`. "cleanup"은 이제 ADR 은퇴 스킬(`fg-cleanup`) 전용. fg-done 트리거 `작업 완료`·`봉인`(옛 `작업 정리`·`forge complete` alias) ([ADR-0012](./.forge/adr/0012-fg-cleanup-renamed-to-fg-done-cleanup-retires-adrs.md)).
- **`fg-next all`이 회고를 divergence와 무관하게 항상 자동 skip** — 고-divergence 회고에서 멈추던 것을 제거(forge-meta 작업이 거의 고-div라 매번 멈춰 모멘텀이 사라지던 문제). 멈춤은 `verified: failed`·미검증·진짜 fork·빈 상태 4개. 학습은 run.md에 보존, 승급은 추후 사람 ([ADR-0010](./.forge/adr/0010-fg-next-all-momentum-mode.md) 개정).

### Fixed
- `fg-merge`가 대상 디렉터리(`adr/`/`retro/`/`done/`)가 없을 때 lazy 생성하도록 명시 — 라이프사이클 e2e 검증(샌드박스)에서 발견·보강(없으면 folded done 이력이 유실되던 갭).

## [0.3.4] - 2026-06-08

### Fixed
- **`fg-next` 기본 모드가 진행하지 않던 문제** — 다음 단계를 알려주고 멈춰 `fg-status`처럼 행동하던 것을, 다음 단계를 한 줄로 알린 뒤 **곧바로 그 스킬을 호출(진행)**하도록 수정. 재실행 안전성은 `fg-run`·`fg-cleanup`의 기존 가드가 보장하므로 별도 확인 게이트가 불필요. 멈추는 경우는 입력이 필요한 진짜 fork·빈 상태로 한정. `all` 모드의 시작 1회 확인은 그대로 유지.

## [0.3.3] - 2026-06-07

### Fixed
- README(양 언어) 헤더가 루프 밖 스킬을 `fg-map` 하나만 세어 표·본문과 모순되던 것을 정정 — "nine fg-* skills — four loop + five utilities(`fg-map`·`fg-quick`·`fg-status`·`fg-next`·`fg-tdd`)".

## [0.3.2] - 2026-06-07

### Added
- **`fg-next` 스킬** — fg-status의 다음-단계 상태 머신을 참조해 다음 한 수를 도출하고, 한 번 확인 후 그 스킬을 실행하는 루프-밖 오케스트레이터. fg-status는 보고만 하고 fg-next는 행동까지 한다(기본 one-shot). 차갑게 재진입하는 진입점("어디까지 했는지 기억 안 날 때 다음 걸 해줘").
- **`fg-next all` 모멘텀 모드** (ADR-0010) — 백로그가 빌 때까지 선형 기계적 단계(run·n/a/자동검증 verify·저-div 회고 skip·cleanup·다음 승격)를 추천값으로 자동 진행하고, 대화의 벽(실패/검증불가 UAT·고-divergence 회고·진짜 fork·빈 상태)에서 멈춘다. `fg-run` "Run all"의 verify→cleanup 확장 상위집합.

### Changed
- **증거-우선 검증** (ADR-0009 보강) — `fg-run` 핸드오프 UAT가 `verified: yes`를 기록할 때 "어떻게 확인했는지"를 한 줄 증거로 동반한다(`yes (<evidence>)`, 예: `yes (npm test → 42 passing)`). TDD 모드에선 통과한 슬라이스 테스트가 곧 그 증거. 전면 덤프가 아닌 한 줄 경량. `n/a`/`skipped`/`failed`는 불변.

## [0.3.1] - 2026-06-05

### Added
- **봉인 전 검증(UAT) 게이트** (ADR-0009) — 회고 완료만으로 봉인하던 루프에 검증 게이트를 추가해, 한 번도 동작 확인되지 않은 작업이 `done`으로 봉인되는 것을 막는다. 루프 순서는 run → verify → learn → cleanup.
  - `fg-run` — 핸드오프에서 plan 목표/Definition of Done에 대고 UAT를 수행하고 결과를 STATUS `verified:` 필드에 기록(`yes`/`skipped`/`n/a`/`pending`/`failed`).
  - `fg-cleanup` — `verified:`가 봉인 가능 값(`yes`/`skipped`/`n/a`)이 아니면 봉인 차단(no-seal-without-verification), 회고 게이트보다 먼저 확인.
  - `fg-learn` — 검증 통과 시에만 회고 진입.
  - `fg-status` — `done`의 누락 `verified`는 legacy(pre-ADR-0009)로 해석, 활성/파킹의 `pending`과 의미 구분.

## [0.3.0] - 2026-06-05

### Added
- **선택적 TDD 모드 + forge 첫 설정 표면** (3 part로 분할 구현, ADR-0008):
  - `.forge/config.json` — git 추적 영속 설정 파일(`.gitignore` 화이트리스트). forge 첫 "설정" 상태 표면.
  - `fg-tdd` 스킬 — `fg-tdd on|off`로 TDD 모드 토글(인자 없으면 상태 표시), 루프 밖 유틸. 기본값 **off**.
  - `fg-ask` — 그릴링 시작 때 config 기본값으로 "이 작업 TDD로?"를 묻고 plan에 `<!-- tdd: on|off -->` 마커 기록.
  - `fg-run` — plan의 tdd가 on이면 test-first로 실행(슬라이스별 실패 테스트→구현→통과, 완료 기준에 테스트 포함). 외부 TDD 스킬은 선택적, 하드 의존 없음.

## [0.2.11] - 2026-06-05

### Added
- `fg-run`에 **조건부 코드 리뷰** — §3에서 계획-검증(항상)과 코드 품질 리뷰(조건부)를 구분. 변경이 위험 영역(인증·데이터·공개 API·마이그레이션)이거나 클 때만 워크플로우에 리뷰/adversarial-verify 단계(diff를 버그·보안·품질로 점검)를 포함(사소하면 생략). 워크플로우 자체 서브에이전트로 구성(외부 의존 없음), findings는 수정→재검증·잔여 중대건은 run.md 기록. 결정 기록 `.forge/adr/0007-fg-run-conditional-code-review.md`

## [0.2.10] - 2026-06-05

### Changed
- `fg-ask` 핸드오프가 fg-run 안내 직전에 **이번 그릴링이 만든/건드린 문서 경로를 나열** — 백로그 plan(항상) + 갱신한 CONTEXT.md·추가한 ADR(있으면). 사용자가 실행 전 검토하도록 안내

## [0.2.9] - 2026-06-05

### Added
- `fg-ask`에 **조건부 외부 리서치 참고 연료** 단계 — 작업이 리포에 없는 외부 지식(낯선 라이브러리·외부 API·미지 도메인)에 의존하거나 사용자가 요청할 때, 가용한 deep research 역량(예: deep-research 스킬)으로 근거를 모아 그릴링에 보탬. 선택적(없으면 조용히 건너뜀, 하드 의존 없음)·자동 실행 없음(먼저 제안)·그릴링 대체 아님(웹은 참고, 정답 원천은 CONTEXT/ADR). 결정 기록 `.forge/adr/0006-fg-ask-optional-deep-research-fuel.md`

## [0.2.8] - 2026-06-05

### Changed
- **작업에 고정 번호(#N) 부여** — fg-ask가 plan 생성 시 단조증가 번호를 `<!-- task: N -->` 마커로 매기고(max+1, forge-slug처럼 영속), fg-status No. 컬럼이 이 고정 번호를 표시, fg-run 메뉴가 `#N`을 보이고 번호로 지목·선택. priority는 정렬, 번호는 식별/지목용. 0.2.7의 위치 기반 행번호를 대체. 앞으로 생성분만 부여(기존 작업은 `—`), fg-quick 제외. 결정 기록 `.forge/adr/0005-monotonic-task-numbers.md`

## [0.2.7] - 2026-06-05

### Changed
- `fg-status` 표에 **순번(No.) 컬럼** 추가 — 섹션별 1부터 표시 순서 행 번호. 미완료 작업은 priority→part→slug 순(= #1이 fg-run이 다음 제시할 작업), done은 최근순. 새 순서 마커는 만들지 않음(순서는 기존 priority/part가 담당, 번호는 표시용)

## [0.2.6] - 2026-06-05

### Changed
- **큰 작업을 순서 힌트 가진 part-plan들로 분할** — fg-ask가 합의된 작업이 독립 배포/검증/봉인 가능한 덩어리로 분해되면(판단 기반) 거대 plan 대신 여러 part-plan(`<base>-NofM` 슬러그 + `<!-- part: N/M -->` 마커)으로 백로그에 적재. fg-run은 part를 순서대로 `(part N/M)` 라벨로 보여주고 하나씩 순차 완성을 권장(소프트 순서 — 하드 의존 아님, 각 part 독립 봉인 가능). PLAN-FORMAT 분할 규칙에 크기/분해 트리거 추가. 결정 기록 `.forge/adr/0004-split-oversized-tasks-into-ordered-parts.md`

## [0.2.5] - 2026-06-04

### Changed
- 백로그에 미실행 plan이 여럿일 때 `fg-run` 선택 메뉴를 **우선순위순(`high → medium → low`)으로 정렬** — plan의 `<!-- priority: high|medium|low -->` 마커 기준(무표기=medium, 동순위 slug 알파벳). "모두 실행" 순차 순서도 동일하게 따름. 자동 선택은 도입하지 않음(메뉴 선택 유지). PLAN-FORMAT에 priority 마커 정의, fg-ask가 그릴링 중 설정 가능

### Added
- `.forge/codebase/` 코드베이스 지도 7개 문서(fg-map 산출 — STACK·INTEGRATIONS·ARCHITECTURE·STRUCTURE·CONVENTIONS·TESTING·CONCERNS)

## [0.2.4] - 2026-06-04

### Changed
- `fg-status` 출력을 `Date | Task | Stage | Retro` 4열 테이블로 정리 — 단계는 현재 단계 하나만(버킷 매핑), 회고는 O/X(완료 O · 건너뜀 X · 미정 —). 직전의 파이프라인 배지를 대체
- `fg-status` SKILL.md 본문을 영문으로 통일(출력 라벨·테이블 컬럼은 canonical English, 출력은 사용자 언어로 렌더) — 스킬 본문 영문 작성 규약에 맞춤

## [0.2.3] - 2026-06-04

### Changed
- `fg-status` 출력에 **작업별 `ask · run · learn · done` 단계 배지** 추가 — 각 작업이 4단계 루프에서 어디까지 왔는지 한 줄로 표시(✓ 통과 · ▶ 현재 · — 미도달 · —(skip) 건너뜀). 버킷 위치 + STATUS `retro` 필드에서만 도출(읽기 전용 유지)

## [0.2.2] - 2026-06-04

### Added
- `fg-status` 스킬 — **루프 밖 읽기 전용 상태 리포터**. `.forge/`를 조사해 진행 중(active·backlog·executed)은 상세, 완료·빠른작업은 요약으로 출력하고, 상태 머신으로 지금 필요한 다음 단계 하나와 트리거를 표시한다. 아무 파일도 쓰지 않고 자동 실행도 하지 않는다. 트리거: "forge status", "어디까지 했지"

## [0.2.1] - 2026-06-04

### Added
- `fg-quick` 스킬 — 사소한 작업용 **루프 밖 경량 차선**. 그릴링은 유지(가볍게)하되 형식 산출물(ADR·plan·run·STATUS·done·회고)을 만들지 않고 `.forge/quick/LOG.md`에 한 줄만 기록한 뒤 직접 실행. 메인 루프의 활성 슬롯·backlog·done과 격리되며, 비-trivial로 드러나면 fg-ask로 bail. 결정 기록 `.forge/adr/0003-fg-quick-lightweight-lane.md`. 트리거: "forge quick", "이거 빨리 해줘"

## [0.2.0] - 2026-06-04

### Changed
- `fg-execute` 스킬을 **`fg-run`으로 개명** — 호출은 `/forge:fg-run`, 주 트리거는 "forge run"("forge execute"는 legacy alias로 유지). 디렉터리(`skills/fg-run/`, `PLAN-FORMAT.md` 동반)·식별자·전 문서의 참조를 fg-run으로 통일. 루프 스테이지 라벨 "② Execute"는 유지(skill id ≠ stage 라벨, fg-learn/Retro 선례와 동일). 동작·상태 계약은 불변

### Added
- 회고(fg-learn)를 **저-divergence 사소한 작업에 한해 건너뛸 수 있는 경로** — fg-run 핸드오프가 명시 선택지로 제시(자동 아님, 고-divergence 미제시), STATUS.md `retro: skipped (사유)` 기록, fg-cleanup이 봉인 가드 통과로 인정. plan의 `<!-- retro-hint: optional -->`는 비구속 힌트. 결정 기록 `.forge/adr/0002-optional-retro-skip.md`

### Fixed
- fg-ask verbatim 본문의 ADR·글로서리 경로(`docs/adr/`·루트 `CONTEXT.md`)를 forge `.forge/` 계약(`​.forge/adr/`·`.forge/CONTEXT.md`)에 맞춰 정합 — ADR이 추적·참조 안 되는 위치에 생성되던 버그
- README 스킬 카탈로그·태그라인·Mermaid를 실제 스킬 동작(fg-map 포함 5개, fg-run 조건부 메뉴·STATUS 출력)과 동기화

## [0.1.2] - 2026-06-04

### Added
- `fg-map` 스킬 — 코드베이스를 4개 병렬 서브에이전트로 분석해 `.forge/codebase/`에 7개 구조 문서(STACK·INTEGRATIONS·ARCHITECTURE·STRUCTURE·CONVENTIONS·TESTING·CONCERNS)를 직접 작성하는 루프 밖 온디맨드 유틸리티. 에이전트는 확인만 반환해 context rot을 줄이고, `last_mapped_commit` 스탬프로 신선도를 표시. fg-ask가 그릴링 전 이 지도를 읽음
- 결정 기록 `.forge/adr/0001-docs-into-forge.md`

### Changed
- 모든 forge 문서를 `.forge/` 단일 디렉터리 하위로 통합 — 영속 문서(`CONTEXT.md`·`adr/`·`retro/`·`codebase/`)는 `docs/`·루트에서 `.forge/` 하위로 이동
- `.gitignore`를 화이트리스트 패턴으로 교체 — `.forge/`를 기본 제외하고 영속 문서 4종만 추적, 휘발 상태(plan/run/STATUS/backlog/executed/done)는 제외
- 5개 스킬·4개 형식 문서·CLAUDE.md·README(영/한)의 경로 참조를 새 구조로 갱신 (멀티 컨텍스트는 코드 옆 배치 유지로 예외)
- worktree 폴더를 `.gitignore`에 추가

## [0.1.1] - 2026-06-04

### Changed
- `fg-complete`를 `fg-cleanup`으로 개명, 4단계 명칭을 "완료"에서 "정리"로 통일 (기존 "forge complete" 트리거는 alias로 유지)
- 매니페스트 설명 영문화 — `plugin.json`·`marketplace.json`의 description을 영문으로 통일
- README 태그라인을 4단계 표기(`ask·plan → execute → retro → cleanup`)로 정리, `fg-plan` 통합 문구 명확화
- README Install 섹션 보강 — 로컬 클론 설치, main 브랜치 노트, 업데이트·제거 명령
- CLAUDE.md에 배포 규칙 추가, JSON 검증을 python3에서 node로 교체

## [0.1.0] - 2026-06-03

### Added
- 최초 릴리스 — `fg-*` 4단계 루프 스킬: `fg-ask`(질의·계획·그릴링), `fg-execute`(Dynamic Workflow 실행), `fg-learn`(회고·문서 승급), `fg-cleanup`(정리·봉인·재실행 방지)
- `fg-ask`에 grill-with-docs 원문 verbatim 이식 (`CONTEXT-FORMAT.md`/`ADR-FORMAT.md` 포함), 기존 `fg-plan` 단계를 `fg-ask`로 통합
- 백로그·작업 선택 메뉴("모두 실행" 지원)·회고 환류 도입, 스킬 본문 영문화
- 스킬별 형식 문서 체계 (`PLAN-FORMAT.md`, `RETRO-FORMAT.md`)
- `README.md`(영문)/`README.ko.md`(한글) 번역 쌍과 동기화 규칙
