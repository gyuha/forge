# forge

![forge](./docs/icon-sm.png)

> 에이전트 엔지니어링을 위한 Claude Code·Codex·opencode·Pi 워크플로우 플러그인 — 작업 하나를 **질의·계획 → 실행 → 완료**의 한 바퀴로(회고는 완료 단계에서 판정).
> 네 호스트가 함께 쓰는 25개의 `fg-` 스킬로 구성된 루프형 워크플로우 플러그인 — 루프를 이루는 3개와, 루프 밖 유틸리티 22개.

[English](./README.md)

아래 문서들은 **[gyuha.com/forge/docs](https://gyuha.com/forge/docs/)** 에 문서 사이트로도 배포돼 있다 — 사이드바 네비·검색·다크모드 (English: [gyuha.com/forge/docs/en](https://gyuha.com/forge/docs/en/)).

계획은 grill-with-docs식 대화형 그릴링으로 수행한다. 실행은 활성 호스트 어댑터—Claude Code Dynamic Workflow, Codex collaboration/subagent 또는 opencode/Pi의 순차 실행—를 사용하고, 봉인이 회고를 판정해 학습을 프로젝트 문서(`CONTEXT.md` · ADR · 회고 로그 · eval — 기계 확인 가능한 학습을 프로젝트 자신의 테스트 스위트로 승급)에 되돌리며, 작업을 봉인해 같은 작업이 두 번 실행되지 않게 한다.

워크플로우와 `.forge/` 상태 계약은 한 벌뿐이다. Claude Code·Codex·opencode·Pi가 같은 `skills/`와 결정론 스크립트를 사용하고, 질문·위임·훅·호스트 UI만 어댑터로 나뉜다. 지원 범위와 제한은 [Codex 사용 가이드](./docs/codex.md)·[opencode 사용 가이드](./docs/opencode.md)·[Pi 사용 가이드](./docs/pi.md)에 각각 정리돼 있다.

봉인은 완성된 아카이브를 만든 뒤 원본 파일을 정리하며, 복구 시에도 동일한 검증·회고 게이트를 적용합니다. 브랜치 통합은 깊이에 관계없이 중첩 브랜치를 탐색합니다. 지도 생성은 활성 호스트의 위임 능력을 따르고, Windows 훅 실행은 하위 훅의 종료 코드를 보존합니다.

## 빠른 시작 — 사실 3개만 쓰면 된다

스킬이 25개라 많아 보이지만, 평소엔 **3개**로 굴립니다:

```
fg-ask   →   fg-run   →   fg-next
 (계획)        (실행)        (다음 단계 자동: 검증 → 봉인)
```

- **`fg-ask`** — *모든* 작업은 여기서 시작. 계획을 한 질문씩 같이 그릴링합니다.
- **`fg-run`** — 활성 호스트의 실행 어댑터로 계획을 실행합니다.
- **`fg-next`** — *다음 한 단계*를 알아서 해줍니다(검증 또는 봉인). 또 부르면 계속 진행.

Claude Code에서는 `/forge:fg-*`, Codex에서는 `$fg-*`, opencode에서는 스킬 이름, Pi에서는 `/skill:fg-*`로 호출한다. 자연어 트리거는 네 호스트에서 동일하다.

**더 짧게** — 한 번 계획하고, 끝까지 알아서 굴리기:

```
/fg-ask   →   /fg-next all     (실행 → 검증 → 봉인까지, 사람이 필요한 벽에 닿을 때까지 반복)
```

길을 잃으면: **`/fg-status`** 는 *어디까지 했는지 보여만* 주고, **`/fg-next`** 는 *다음 걸 그냥 해*줍니다. 사소한 일회성 변경(오타·버전 범프)이면 **`/fg-quick`**. 결과를 출하하려면 **`배포`** 라고 치면 됩니다.

아래 카탈로그의 나머지는 전부 선택적 보조 — 특정 필요가 생길 때만 꺼내 쓰면 됩니다. 딱 한 줄만 기억한다면: **`/fg-ask` 한 뒤 `/fg-next`(또는 `/fg-next all`)를 계속 부르기.**

## 차선 고르기 — 관찰하고, 보조받고, 무인 주행

주행 스킬 3개는 **신뢰 사다리**를 이룬다 — loop engineering의 L1→L2→L3 배포(보고 → 보조 → 무인)와 같은 점진적 자율성 개념이다. 낮게 시작해, 해당 작업에서 루프를 신뢰하게 되면 올린다:

- **L1 — 관찰 (`/fg-status`)**: 읽기 전용. 모든 작업의 현황과 다음 단계 하나를 *보여주기만* 한다. 아무것도 실행하지 않는다. 결정하기 전에 판을 볼 때.
- **L2 — 보조 (`/fg-next`)**: 다음 *한* 단계만 하고 멈춘다. 단계 사이에 당신이 운전석에 남는다 — 검토하고 다시 부른다. 전환마다 지켜보고 싶을 때.
- **L3 — 무인 (`/fg-loop` 또는 `/fg-next all`)**: 작업 루프를 통째로 완료까지 주행한다. `/fg-next all`은 사람이 그릴링한 백로그를 빌 때까지 비우고, `/fg-loop`은 기계 검증 가능한 goal로 수렴하며 그 과정에서 한정된 fix-forward 작업을 생성한다. 둘 다 벽(검증 실패/불가, 진짜 fork, 무진전; `/fg-loop`은 추가로 체크 간 tension 진동·비가역/파괴적 액션·정체된 대기·실행 불가한 체크 명령)에서 멈추고 full-context로 인계한다. `/fg-loop`은 외부 증거(CI·배포)를 **기다리는 상태**를 실패와 구분한다 — 사람에게 아무것도 요구하지 않고 다음 트리거에서 그대로 재개한다. 선택적으로(`.forge/config.json`의 `driveCommit`, **기본 off**) 봉인마다 로컬 커밋을 남겨 무인 주행에도 태스크당 롤백 지점이 생긴다 — 커밋만 하고 push는 하지 않으며, 커밋이 거부되면 벽이다.
  - **L3를 무인으로 돌리는 데 사용자 조작이 필요하지 않다 — forge가 자기 `Stop` 훅을 배포한다**([ADR-0028](./.forge/adr/0028-unattended-drive-continuation-and-goal-pairing.md), 2026-08-22 개정). 턴은 모델이 도구 호출을 멈추면 끝나고, 그것을 막을 수 있는 메커니즘은 Stop 훅뿐이라 예전에는 `/goal`이 필요했다. 이제 주행이 진입 시 `drive.md` 마커를 쓰고 forge의 훅이 그 마커가 사는 동안 `exit 2`를 내므로, 주행이 스스로 턴 경계(백그라운드 워크플로우 완료, 일시 정지)를 넘어 완료 또는 벽까지 간다. **마커를 지우는 것이 주행이 "이제 멈춰도 된다"고 말하는 방법**이며, 모든 벽·종료 상태·사람만 끝낼 수 있는 대기(워크플로우 스크립트 승인은 여전히 사람이 필요하다) 직전에 지워진다. 상한 둘(**30분**·**차단 50회**)이 죽거나 도는 주행이 세션을 가두는 것을 막고, 훅의 모든 실패 경로는 정지를 허용한다. `/goal`은 **폴백**으로 남는다 — 훅은 세션 시작 시 로드되므로 forge를 설치·갱신하기 전에 시작된 세션에는 훅이 없고, 거기서는 종전 동작(한 사이클 후 트리거 재발행)이 그대로다.

요령: 먼저 `/fg-ask`로 계획을 그릴링하고 — 그 사람의 판단이 L1이며 절대 자동화되지 않는다 — 편한 가장 낮은 차선을 고른다. `/fg-loop`은 실행 가능한 체크(`grep`/test/build)로 못박을 수 있는 goal의 L3이고, `/fg-next all`은 이미 그릴링한 대기열의 L3이다.

## 무엇에 일을 담는가 — `fg-ask`·`fg-loop`·`fg-agenda`

한 단계보다 오래 사는 일을 담는 스킬이 셋이고, **셋 다 대화로 시작하기 때문에** 헷갈리기 쉽다. 다른 것은 *그 대화가 무엇을 못 박느냐*다:

> **`fg-agenda`는 계획의 상류에 있고 · `fg-ask`가 계획을 만들고 · `fg-loop`은 계획 하류를 주행한다.**

| 축 | `fg-ask` | `fg-loop` | `fg-agenda` |
| --- | --- | --- | --- |
| 위치 | 루프 ① 단계 | 루프 밖 — L3 무인 주행 | 루프 밖 — 계획 유틸리티 |
| 첫 대화가 못 박는 것 | Work slices + 완료 기준 | **기계 검증 가능한** 정지 체크 + 재계획 상한 | 목적지 + 열린 질문 |
| 담는 파일 | `backlog/<slug>.md` | `loop.md` | `agenda.md` |
| 답하는 사람 | 당신, 모든 질문 | 없음 — 무인으로 돈다 | 당신, 모든 질문 (에이전트는 *찾기*만 한다) |
| 끝나는 조건 | 실행 가능한 계획이 나오면 | 체크 전부 통과 (기계 판정) | 더 결정할 것이 없으면 (판단) |
| 진행할 수 없을 때 | 다음 질문을 한다 | 벽에서 멈추고 맥락과 함께 넘긴다 | fog에 적고 넘어간다 |
| 수명 | 한 세션 | 여러 세션 — goal 충족 시 `loop.md` 삭제 | 여러 세션 — 비면 `agenda.md` 삭제 |

**선택 기준 — 지금 무엇을 댈 수 있나?**

- 대략이라도 Work slices를 댈 수 있다 → **`fg-ask`**. 이것이 기본이고 나머지 둘이 예외다.
- "완료"를 통과/실패하는 명령으로 표현할 수 있다 → **`fg-loop`**.
- 둘 다 못 하고, *"무엇부터?"*에 대한 정직한 답이 *"뭘 결정해야 하는지도 모르겠다"*다 → **`fg-agenda`**.

셋은 경쟁하지 않고 이어진다 — 의제는 질문을 하나씩 그릴링으로 해소하고, 결정이 빌드 가능해지는 순간 그 줄은 백로그로 떠난다:

```
fg-agenda ──질문 하나──▶ (fg-ask의 그릴링) ──▶ "결정된 것"에 한 줄
    └──결정이 빌드 가능해지면──▶ fg-ask ──▶ backlog ──▶ fg-run ──▶ …
                                              └── 또는 fg-loop / fg-next all이 주행
```

`fg-agenda`는 스스로 `fg-ask`에 양보한다 — breadth-first로 훑어 **안개가 나오지 않으면** 의제를 만들지 않고 `fg-ask`를 가리킨다. 그러니 길이 정말 아직 안 보일 때만 꺼내면 된다. 그리고 `fg-loop`은 `fg-agenda`의 거울상이다 — 기계 정지 조건으로 무인 주행하는 쪽과, 판단 정지 조건으로 사람이 답하는 쪽. 그래서 둘이 하나가 아니라 둘이다.

## 사용 시나리오 — 유형별 흐름

상황에 맞는 순서를 고른다. 일상·무인 행은 위 섹션을 반복하지 않고 가리킨다.

| 상황 | 흐름 |
| --- | --- |
| **처음 셋업** (새 프로젝트/코드베이스) | `fg-map`(코드 지도) → `fg-agents`(도메인 에이전트 생성 — 로드되려면 **세션 재시작**, [ADR-0024](./.forge/adr/0024-fg-agents-and-domain-agent-execution.md)) → `fg-ask`(첫 작업) → 루프 |
| **일상 작업** | `fg-ask → fg-run → fg-next` — 위 *빠른 시작* 참조 |
| **사소한 1회 변경** (오타·버전 범프) | `fg-quick` — 가볍게 그릴링, 형식 산출물 없이 바로 실행 |
| **무인 주행 완료까지** | 그릴된 큐: `fg-ask` ×N → `fg-next all` · 기계 검증 가능 목표: `fg-loop` — *차선 고르기*(L3) 참조 |
| **재진입 / 점검** | *어디까지 했지*: `fg-status`(보여줌) / `fg-next`(다음 단계 실행) · *상태 건강한가*: `fg-doctor` |
| **마무리 / 배포** | (선택 적대적 검토: `fg-adversarial-review`) → `fg-done`(봉인 — 배울 게 있으면 회고 로그를 씀) → `배포` 입력 |
| **보안 점검** (코드베이스 전체) | `fg-security`(감사) → 심각도 게이트 통과분 승인 → `fg-run`(수정 plan 실행) → 재감사(업스트림이 복수 실행 권장) |
| **유지보수** | 오래된 ADR 은퇴 `fg-cleanup` · 머지된 브랜치 통합 `fg-merge` · 미완 작업 폐기 `fg-drop` · 설정 `fg-config` · 상태바 `fg-statusline` |
| **팀 사용** (브랜치 + CI) | 브랜치에서 봉인 → `git merge` → `fg-merge`(또는 `fg-merge <branch>`로 둘 다 한 번에, 또는 feature 브랜치에서 `fg-merge to main`으로 커밋·머지·통합까지 한 번에; CI에선 `forge-merge.sh`) · `forge-doctor` AI 없는 CI 게이트 — **[docs/team-workflow.md](./docs/team-workflow.md)** 참조 |

처음 셋업은 *빠른 시작*이 건너뛰는 유일한 순서다: 새 프로젝트에선 코드를 매핑하고 (선택적으로) 도메인 에이전트를 첫 `fg-ask` **전에** 만든다 — `fg-agents` 카드는 세션 시작 시에만 로드되므로 생성 후 한 번 재시작한다(ADR-0024).

## 스킬 카탈로그

루프 3단계, 그다음 루프 밖 유틸리티 22개:

| 스킬 | 단계 | 한 줄 역할 |
| --- | --- | --- |
| `fg-ask` | ① 질의·계획 | grill-with-docs 원문 그대로 — 계획을 도메인·용어·결정에 대고 그릴링 |
| `fg-run` | ② 실행 | 호스트 어댑터로 계획 실행—Claude Code는 Dynamic Workflow, Codex는 collaboration/subagent, opencode/Pi는 순차 실행(plan 하나면 즉시, 여럿이면 우선순위 선택 목록) |
| `fg-done` | ③ 완료 | 한 바퀴 정리 — 회고 판정(실행에서 배울 게 있으면 회고 로그를 쓰고, `CONTEXT.md`·ADR·eval 승급 후보가 바를 넘을 때만 한 번 물음 — [ADR `261024-191024`](./.forge/adr/261024-191024-fold-retro-into-seal.md)), `STATUS.md` 마감, 아카이브, 활성 상태 비우기, 봉인; 기계적 봉인은 세 봉인 경로가 공유하는 결정론 스크립트(`forge-done.sh`/`.js`)가 처리([ADR-0030](./.forge/adr/0030-fg-done-deterministic-seal-script.md)). `all` 모드는 이미 실행된 작업을 무인 봉인으로 일괄 처리(승급 질문 없음·백로그 불가침·검증 게이트 유지) |
| `fg-learn` | 유틸리티 | 미뤄 둔 학습의 일괄 승급 — 회고를 건너뛰었거나 무인으로 쓴 봉인 작업을 사람과 함께 검토해 바를 넘는 것을 `CONTEXT.md`·ADR·**eval**(기계 확인 가능한 학습은 프로젝트 자신의 테스트 스위트에 남는 영속 회귀 체크로; 스위트가 없는 리포는 상응하는 실행 착지점 — [ADR `260906-171420`](./.forge/adr/260906-171420-eval-promotion.md))·회고 로그로 승급. 작업별 회고는 더 이상 단계가 아니며 `fg-done`이 봉인 때 판정한다([ADR `261024-191024`](./.forge/adr/261024-191024-fold-retro-into-seal.md)) |
| `fg-map` | 유틸리티 | 코드베이스를 `.forge/codebase/`에 매핑해, 요청할 때 읽는 구조 개요를 만듦 (fg-ask는 기본으로 읽지 않음) |
| `fg-rules` | 유틸리티 | 근거 있는 프로젝트 규칙을 검토·채택해 저장하고 일반 AI 코딩 작업에 연결 |
| `fg-quick` | 유틸리티 | 사소한 작업용 경량 차선 — 가볍게 그릴링한 뒤 형식 산출물 없이 바로 실행 |
| `fg-status` | 유틸리티 | 읽기 전용 — `.forge/`를 조사해 모든 작업의 현황과 다음 단계 하나를 출력 |
| `fg-next` | 유틸리티 | fg-status의 상태 머신으로 다음 단계 하나를 도출해 실행; `all` 모드는 벽까지 주행 |
| `fg-loop` | 유틸리티 | goal 주도 한정 재계획 루프 — 기계 검증 체크가 통과할 때까지 run → UAT → 봉인 주행하며, 재개해도 필요한 결정·증거가 오기 전에는 미해결 벽을 유지한다. 봉인은 무인으로 하며 `fg-done`이 회고를 건너뛰거나 자동 회고 로그를 쓴다(CONTEXT·ADR 승급은 여전히 사람의 `fg-learn` 몫). 두 무인 차선 모두 **태스크당 롤백 커밋**을 남길 수 있다(옵트인 `driveCommit`, 기본 off. 커밋만 하고 push는 안 함) |
| `fg-config` | 유틸리티 | `.forge/config.json` 일곱 키(`simple` · `eco` · `tdd` · `driveCommit` · `driveCommitMessage` · `defaultBranch` · `monitorRetention`)의 통합 설정 진입점 — `simple`은 검증 후 같은 턴에 자동 봉인(검증 게이트는 불가침), `eco`·`tdd` 의미론은 종전 그대로(`tdd`는 `auto`도 받음 — 묻지 않고 추천 답 선택). 옛 키별 토글 스킬을 대체 |
| `fg-merge` | 유틸리티 | `git merge` 뒤 브랜치의 `.forge/branch/<branch>/`를 `.forge/`로 통합 — `fg-merge <branch>`면 그 `git merge`까지 대신 실행(대화형·기본 브랜치), `fg-merge to main`이면 현재 feature 브랜치를 커밋 → checkout → 머지 → 통합 → 커밋(확인 1회, push 안 함). 스크립트-백킹(`forge-merge.sh`/`.js`), AI 없이 CI에서 동작 |
| `fg-cleanup` | 유틸리티 | 오래된/대체된 ADR을 활성 집합에서 `.forge/adr/retired/`로 은퇴 |
| `fg-statusline` | 유틸리티 | statusline에 forge 루프 진행 상태 표시 — 방법 1(append)은 기존 statusline을 별도 줄로 래핑, 방법 2(merge)는 daleseo식 시스템 정보 + forge 진행을 담은 통합 스크립트 설치 |
| `fg-adversarial-review` | 유틸리티 | fg-run↔봉인(fg-done) 사이 선택적 적대적 검토 — 6개 렌즈, fix-forward findings |
| `fg-doctor` | 유틸리티 | `.forge/` 상태 계약과 문서/매니페스트 정합의 읽기 전용 무결성 검사 — 스크립트-백킹, AI 없는 CI 게이트로 사용 가능 |
| `fg-help` | 유틸리티 | 읽기 전용 사용법 도움말 — `/fg-help`는 forge 스킬 전체를 루프 단계 + 루프 밖 유틸리티로 그룹핑한 개요를, `/fg-help <명령>`은 4줄 상세를 출력; 각 스킬의 `description`을 단일 소스로 읽어 사용자 언어로 LLM 렌더(스크립트 트윈 없음) |
| `fg-drop` | 유틸리티 | 미완 작업(backlog/활성/executed/멈춘 루프) 폐기 — 위험도 표기 목록, 하드 삭제 또는 `.forge/dropped/` 보관 |
| `fg-agents` | 유틸리티 | 대화형 그릴링으로 Claude Code 프로젝트 도메인 에이전트(`.claude/agents/<role>.md`) 생성; Codex 네이티브 프로젝트 에이전트 materialize는 아직 미지원 |
| `fg-monitor` | 유틸리티 | Claude Code 세션의 작업·주/서브에이전트 읽기 전용 Node 대시보드. on/off, 최초 기록 보관 선택, localhost 기본 |
| `fg-showme` | 유틸리티 | 브라우저 시각 컴패니언(superpowers vendoring, MIT) — zero-dependency 로컬 서버가 에이전트가 push하는 HTML(목업·다이어그램·A/B 시각 비교)을 표시하고 당신의 답을 이벤트로 되읽음. **질문뿐 아니라 설명에서도 발동한다** — 분기 있는 흐름·상태 전이·다축 비교처럼 텍스트 흐름도(`A → B → C`)가 담지 못하는 구조를 *설명*할 때도 제안하며, 텍스트로 감당되면 터미널에 남는다 — `event_wake` 지원 호스트에서는 선택형 화면의 확정 버튼이 터미널 턴 없이 바로 당신을 깨우며, 미지원 호스트에서는 확정 뒤 터미널 입력 한 번이 필요하고 탐색 클릭만으로는 깨우지 않음; fg-ask 그릴링 중 just-in-time 1회 제안(거절하면 재제안 없음), `fg-showme stop`으로 종료. 프레임은 리포 루트 `DESIGN.md`가 정의하는 Anthropic/Claude 디자인 시스템(크림 캔버스 + 코랄 강조 + serif 디스플레이)으로 렌더되므로, 에이전트가 미는 모든 화면이 그것을 상속한다 |
| `fg-agenda` | 유틸리티 | 안개 속 작업의 결정 대기열 — 목적지를 함께 정한 뒤 무엇을 결정해야 하는지 캐내 `.forge/agenda.md`에 담고, 길이 밝아질 때까지 한 번에 하나씩 해소한 다음 스스로 삭제; 결정을 찾는 것은 에이전트, **답은 당신**이 하며, 빌드 가능해진 것은 백로그로 떠난다 |
| `fg-security` | 유틸리티 | 코드베이스 보안 감사(방법론은 cloudflare/security-audit-skill vendoring, MIT) — 공격 유형별 다중 에이전트 다단계 hunting, 산출물은 **리포 밖**(업스트림 `~/security-audit-skill/`)에 남아 커밋 경로가 애초에 없고, 심각도 게이트와 당신의 승인을 통과한 findings가 fix-forward 백로그 plan이 된다 |
| `fg-debug` | 유틸리티 | 어려운 버그의 대화형 진단 규율(mattpocock/skills의 diagnosing-bugs vendoring, MIT) — 진단 전용; 활성 실패 작업은 fg-run으로 복귀하고, 독립 진단만 fg-quick 또는 승인된 fix plan으로 갈린다. red 명령은 영속할 때만 eval이며, 원본 캡처는 리포 밖에 두고 모든 종료 경로에서 임시 산출물을 정리한다. 무인 주행에선 항상 skip |
| `fg-verify` | 유틸리티 | 앱을 사용자처럼 띄우고 조작해 동작을 증명하는 프로젝트 전용 검증 스킬 `verify-<app>`(기동·건강 점검·기능 구동·증거·정리 + 증명할 수 있는 사용자 경로의 기능 지도)을 만들거나 갱신한다 — 검증을 직접 하는 게 아니라 fg-run UAT가 쓸 도구를 만든다. 스킬은 `.claude/skills/`(커밋), 증거는 자체-ignore `.forge/verify/`. UAT는 스킬 파일을 직접 읽으므로 재시작 불필요; 무인 주행은 이 명령을 실행하지 않음 |

후속 후보는 `.forge/followups.md`에 출처·날짜·상태와 함께 보존됩니다. `fg-ask`에서 계획으로 채택하면 새 task 번호로 연결됩니다. 외부 도구는 `forge-status.sh --json` 또는 `forge-status.js --json`으로 전체 작업과 후보를 읽을 수 있습니다.

스킬별 상세 — 입력·출력·다음 단계, 트리거, 근거 ADR — 은 **[docs/skills.md](./docs/skills.md)** 에 있다. `fg-ask`가 루프의 진입점이며("forge 시작", "새 작업", "계획 다듬자" 등에서 트리거), 유틸리티는 각자 고유 발화로 트리거되는 온디맨드 스킬이다.

### fg-rules

`/forge:fg-rules [주제]`는 현재 프로젝트에서 근거와 적용 범위를 가진 규칙 후보를 제안합니다. **채택 전에는 파일을 쓰지 않으며**, 선택한 규칙만 최상위 `.forge/rules/`에 저장합니다. `AGENTS.md`·`CLAUDE.md`의 기존 위임과 중첩 지침을 보존하면서 색인과 해당 주제를 읽도록 연결합니다. 기존 지침과 충돌하는 후보는 보류하고, 재실행에서도 추가·수정·삭제를 검토해 선택한 변경만 반영하며 직접 수정은 보존합니다. 포매터·린터가 이미 강제하는 항목은 중복하지 않습니다.

`fg-map`은 현재 구현을 설명하고, `fg-rules`는 앞으로 따를 기준을 관리합니다. 지도가 없어도 실행하며, 오래된 지도는 현재 코드와 대조하고 자동 갱신하지 않습니다. 규칙 경로는 feature 브랜치에서도 `.forge/rules/`이며 일반 git 버전 관리를 따릅니다. 일반 코딩 작업으로의 **연결 검증**(읽기 지시·경로 확인)과 **로드 관측**(새 일반 세션에서 실제로 읽은 증거)은 구분해 보고합니다. 둘 모두 AI의 지속적인 준수를 보장하지는 않습니다.

## 전체 흐름

한 스킬이 끝나면 다음 스킬로 가는 길을 고정 4행 **핸드오프 표** — *방금 한 것 · 다음 단계 · 시작하는 법 · 대안* — 로 **알리고 멈춘다**. 가리킬 다음 단계가 실재하는 **16곳**에 적용되며(나머지 여덟은 가리킬 것이 없는 토글·유틸리티라 산문을 유지한다), 그래서 다음 단계가 문단 중간에 묻히지 않고 매번 같은 자리에 있다 — 이것이 고치는 통증은 **길이가 아니라 찾기 어려움**이다 ([ADR `260805-231104`](./.forge/adr/260805-231104-handoff-table.md)). `eco` 요약 표와는 다른 것이다 — 그쪽은 *무엇을 했나*에 답하고, 이 표는 *다음에 무엇을*에 답하며 `eco` on/off 무관하게 렌더된다. **진술형은 변하지 않았다** — 표는 텍스트 출력이고 결코 메뉴가 아니다: "이어갈까요?"라고 묻지 않으며, 다음 단계로 잇는 것은 여전히 `fg-next`의 몫이다 ([ADR-0015](./.forge/adr/0015-fg-run-handoff-menu-others-stated.md), 개정 2026-06-15 — fg-run의 과거 4지 메뉴는 변하지 않은 활성 슬롯 상태에서 다시 떠 반복되는 버그로 폐지됐다). 이는 `fg-run`의 단일작업 종료를 포함한 **모든** 핸드오프에 적용된다: `fg-done`으로 봉인(회고는 그 안에서 판정)하고, divergence가 높으면 `fg-ask` 재그릴을 대안으로 — 알리고 멈춘다. 루프는 `fg-done`이 작업을 봉인한 뒤, **새 작업**으로서만 `fg-ask`에서 다시 시작된다 — 같은 작업을 다시 실행하지 않는다. `fg-cleanup`이 루프 밖에서 `fg-ask`가 읽는 ADR 집합을 정비해 이 연료를 돌본다. (`fg-map`의 코드베이스 지도는 더 이상 기본 연료가 아니다 — 두 리포 측정에서 계획을 낫게 하지 못하고 비용만 늘어서, `fg-ask`는 요청할 때만 읽는다 — ADR `261212-154635`.)

```
fg-ask ───▶ fg-run ───▶ fg-done
① 질의/계획     ② 실행          ③ 완료
(그릴링·대화형) (Dynamic WF)   (회고 판정·재실행 방지)
```

**무엇을 어떻게 말하는지는 별개의 항상-on 규율이다.** 모든 스킬이 언어 규칙 옆에 `**Explaining forge**` 문단을 담는다 — forge 전문용어는 한 메시지 안 첫 등장에서 즉시 주석하고, 목적을 메커니즘보다 먼저 쓰고, 결론을 먼저 낸다. **`eco` 게이트와 무관하다** — 주석을 가장 필요로 하는 설치자가 바로 eco를 켜 봤을 리 없는 사람이기 때문이다 — 그리고 이 규율은 **어휘**를, `eco`의 간결 규칙은 **형태**를 지배하므로 간결함이 주석을 지우지 않는다. `fg-doctor` 검사가 각 스킬의 사본을 단일 canonical 정의에 대고 비교하므로, 규율이 어느 한 곳에서 조용히 어긋날 수 없다([ADR `260824-134246`](./.forge/adr/260824-134246-explaining-forge-always-on.md)).

**무엇을 주장해도 되는지는 두 번째 항상-on 규율이다.** 모든 스킬이 그 옆에 `**Evidence and candor**` 문단을 담는다 — 코드·상태·결과에 대한 주장은 같은 문장에 근거를 담거나 **측정 / 추론 / 추측** 라벨을 달고, 싸게 확인할 수 있으면 라벨 대신 확인하며, 동의는 기본값이 아니다 — 에이전트는 진짜 판단을 먼저 말하고, 새 사실·논증으로만 입장을 바꾸며, 결정은 사용자에게 남긴다. 설명 규율과 달리 forge가 쓰는 문서(plan·run 기록·회고·ADR)에도 걸린다 — 사실처럼 적힌 추측은 다음 계획의 출발점이 되기 때문이다. 같은 `fg-doctor` 검사가 지킨다([ADR `261025-005131`](./.forge/adr/261025-005131-evidence-and-candor-always-on.md)).

스킬 작성자는 특정 스킬의 출력을 검토할 때 선택적으로 [상황별 출력 예시](./skills/fg-next/OUTPUT-EXAMPLES.md)를 참고할 수 있다. 맥락 복원·절차 번호·정보를 빠뜨리지 않는 묶기를 보여준다. 일반 스킬 실행에는 예시 읽기를 요구하지 않으며, 기존 핸드오프와 출력 규칙을 따른다.

루프와 문서 산출물의 관계를 그린 상세 흐름도는 [docs/state-contract.md](./docs/state-contract.md)에 있다.

## 설치

### Claude Code

Claude Code 세션에서 GitHub 마켓플레이스로 추가한 뒤 플러그인을 설치한다.

```
/plugin marketplace add gyuha/forge
/plugin install forge@forge
```

로컬 클론에서 설치하려면(예: 개발 중) 리포 루트 경로를 넘긴다:

```
/plugin marketplace add /path/to/forge
/plugin install forge@forge
```

참고:

- GitHub 설치는 리포의 기본 브랜치(`main`)를 당긴다 — 변경을 설치로 테스트하려면 먼저 `main`에 push되어 있어야 한다.
- 스킬은 `skills/<name>/SKILL.md`에서 자동 탐색되므로 추가 설정이 필요 없다.
- 이후 업데이트는 `/plugin marketplace update forge`, 제거는 `/plugin uninstall forge@forge`.

### Codex

Forge는 `.codex-plugin/plugin.json`을 포함한다. Codex의 플러그인/마켓플레이스 UI에서 이 저장소를 로컬 플러그인으로 설치한 뒤 새 작업을 시작해 공통 스킬과 검토·신뢰한 훅을 로드한다. 스킬은 `$fg-ask`, `$fg-run`, `$fg-next`처럼 호출한다. Codex와 Claude Code는 동일한 `skills/`와 `.forge/` 상태를 사용하고 호스트 어댑터만 다르다. Codex 어댑터는 아직 영속 statusline 설치를 지원하지 않으므로 `$fg-status`를 사용한다.

현재 Codex는 핵심 루프, 상태 유틸리티, 직렬 fallback, 제한된 병렬 subagent, SessionStart 알림을 지원한다. `fg-next all`/`fg-loop` 무인 연속 실행과 Codex 네이티브 `fg-agents`는 제한적이므로 감독 실행을 권장한다. 자세한 내용은 [Codex 가이드](./docs/codex.md)를 참조한다.

### Pi

Pi는 로컬 forge 체크아웃에서 동일한 스킬 25개를 로드한다. `pi install /absolute/path/to/forge`를 실행하고 새 Pi 세션에서 `/skill:fg-ask`, `/skill:fg-run`, `/skill:fg-status`로 호출한다. 별도 매니페스트나 확장 없이 패키지의 `skills/` 디렉터리를 탐색한다. Pi 지원 변경이 포함된 체크아웃을 사용한다.

기본 지원은 텍스트 선택과 순차 실행이다. `fg-next all`과 `fg-loop`는 현재 턴 안에서 실행하고 다시 호출하면 재개한다. Pi 훅·statusline·커스텀 subagent는 포함하지 않는다. 설치 방법·능력 제한·검증 범위는 [Pi 가이드](./docs/pi.md)를 참조한다.

### opencode

opencode는 forge 전용 매니페스트가 필요 없다 — 스킬은 `SKILL.md` 탐색만으로 로드된다. 다만 **`/plugin install`로 설치한 forge는 `~/.claude/plugins/cache/…` 플러그인 캐시에 들어가고 opencode는 그 경로를 스캔하지 않으므로, `~/.config/opencode/skills/` 같은 탐색 경로에 링크를 한 번 걸어야 한다** — 다른 스킬은 보이는데 forge만 안 보인다면 이것이 원인이다. `git clone` + `ln -s` 두 줄이며, 절차와 주의점(버전 고정된 캐시 경로를 링크하면 조용히 옛 버전을 가리킨다)은 아래 가이드에 있다. 스킬은 이름으로 호출한다(`fg-ask`, `fg-run`, `fg-next` …).

`hosts/opencode/capabilities.json`의 9개 능력은 현재 전부 `false`인데, 이는 opencode가 그 일들을 못 한다는 주장이 아니라 계약의 "관측된 것만 `true`" 규칙을 문자 그대로 적용한 결과다 — 핵심 루프와 상태 유틸리티는 동작하고, 병렬 위임·역할 지정 위임·SessionStart 알림·statusline·무인 주행은 fallback으로 간다(`fg-next all`/`fg-loop`는 turn-bounded — 한 턴이 허용하는 만큼 주행하고 재트리거로 재개). 자세한 내용은 [opencode 가이드](./docs/opencode.md)를 참조한다.

설치 후 `fg-ask`(Claude Code는 `/forge:fg-ask`, Codex는 `$fg-ask`, opencode는 `fg-ask`, Pi는 `/skill:fg-ask`) 또는 "forge로 시작" 같은 발화로 루프를 시작한다.

## 공유 상태와 디렉터리

단계를 독립적으로 호출해도 흐름이 이어지도록 상태를 파일로 넘긴다. 모든 것을 `.forge/` 한 디렉터리에 둔다 — 휘발 루프 상태와 git 추적되는 영속 문서가 함께 산다(`.gitignore`가 `.forge/`를 기본 제외하고 영속 문서만 화이트리스트로 추적). 활성 슬롯은 항상 1개 — 한 `plan.md` = 한 `run.md` = 한 봉인. 비-기본 브랜치에서는 forge 루트 전체가 `.forge/branch/<branch>/`(git 추적)로 옮겨가 병렬 브랜치가 충돌하지 않는다 ([ADR-0011](./.forge/adr/0011-branch-isolated-forge-root.md)).

전체 디렉터리 구조, `.gitignore` 패턴, 브랜치 격리, 봉인 시점 회고 판정([ADR `261024-191024`](./.forge/adr/261024-191024-fold-retro-into-seal.md), [ADR-0002](./.forge/adr/0002-optional-retro-skip.md)를 다듬음), 봉인 전 검증 게이트([ADR-0009](./.forge/adr/0009-verification-gate-before-seal.md))는 **[docs/state-contract.md](./docs/state-contract.md)** 에 문서화돼 있다.

**그리고 다음 질문에서 닫는다.** 지난 작업이 봉인 안 된 채 남아 있는데 새 작업을 시작하면, fg-ask의 STEP 0이 남은 판단의 양으로 갈린다 — 판단이 없으면(검증이 봉인 가능값) **묻지 않고 무인 봉인**(fg-done이 회고를 판정하고 승급은 `fg-learn`으로 미룸)하고 한 줄 보고한 뒤 같은 턴에 그릴링을 계속한다. 판단이 남았으면(`verified: pending`/`failed`·멈춘 goal 루프) 묻지만, **당신의 요청을 붙들고 있다가 잔여를 닫은 뒤 그 자리로 돌아온다** — fg-ask를 다시 칠 필요가 없다. 사정거리는 활성 슬롯 1건이며, `executed/`에 park된 작업은 잔여가 아니라 의도된 대기이므로 보고만 하고 건드리지 않는다 ([ADR 260727-201115](./.forge/adr/260727-201115-fg-ask-auto-close-sealable-tail.md)).

**봉인을 까먹는 것은 세션 진입에서 잡는다.** forge는 훅 **둘**을 배포한다(`hooks/hooks.json` — 플러그인 설치만으로 걸리고 설정 편집이 필요 없다). 첫째는 `SessionStart`에서 **미봉인 잔여**(실행됐지만 봉인 안 된 작업·완료 대기로 park된 작업·멈춘 goal 루프)를 확인하고, 있을 때만 짧은 알림을 주입해 에이전트가 새 작업을 시작하기 전에 당신에게 알리도록 한다. 사용자가 답하기 전에 스스로 판단해 실행·봉인하지 않으며(fg-ask STEP 0의 자동 마감이 유일한 승인된 예외) 결정은 당신 몫이다. 깨끗한 리포나 백로그만 대기 중인 리포에서는 아무것도 뜨지 않는다. 둘째는 `Stop`에서, 무인 주행이 `/goal` 없이 턴 경계를 넘게 해 준다 — 주행의 `drive.md` 마커가 살아 있고 상한 안일 때만 막으므로 주행하지 않는 세션은 무영향이다([ADR-0028](./.forge/adr/0028-unattended-drive-continuation-and-goal-pairing.md)). 훅은 세션 시작 시 로드되므로, 새로 설치·수정한 훅은 **다음** 세션부터 적용된다([ADR 260727-201031](./.forge/adr/260727-201031-forge-ships-session-start-hook.md)).

forge를 쓰면서 git·브랜치를 운영하는 법 — git-abstinence 모델, 커밋 시점, 피처 브랜치 단계별 git CLI 워크스루 — 은 **[docs/git-workflow.md](./docs/git-workflow.md)** 에 있다.

## 두 기둥

1. **그릴링(계획)은 실행 워크플로우 밖의 대화형으로.** 위임 실행(Dynamic Workflow·Codex subagent)은 실행 중 사용자 입력을 받지 못한다 — 그래서 한 질문씩 주고받는 그릴링은 활성 호스트의 대화형 입력을 쓰고, 병렬 에이전트 실행 안에 넣지 않는다.
2. **문서는 산출물이 아니라 루프의 연료.** 계획에서 다듬은 용어가 실행의 기준이 되고, 회고의 학습이 다음 계획의 출발점이 된다.

## forge와 다른 하네스 비교

| 항목 | forge | GSD Core | GStack | Superpowers |
| --- | --- | --- | --- | --- |
| 순수 파일 기반 영속 상태(DB 불필요) | ✓ (`.forge/` 마크다운+JSON, git 추적) | ✓ (`STATE.md`/`CONTEXT.md`) | △ (GBrain은 기본적으로 DB 지향 — PGLite/Supabase/원격 MCP) | △ (설계 문서는 저장하나 구조화된 상태 계약은 미문서화) |
| 문서 승급에 명시적 절제 게이트 | ✓ (비가역·의아함·진짜 트레이드오프 셋 다 충족할 때만 ADR) | — | — | — |
| 회고 학습이 다음 계획 그릴링에 자동 환류 | ✓ | — | — | — |
| 증거-우선 다상태 검증 게이트(봉인 차단) | ✓ (5상태: yes/skipped/n·a/pending/failed) | △ (Verify 단계 존재) | △ (`/qa`, `/canary`) | △ (`verification-before-completion` 스킬) |
| 봉인 후 동일 작업 영구 재실행 방지 | ✓ (`done/` 아카이브) | — | — | — |
| 단계적 자율성(관찰→보조→무인) + 자동 정지 벽(tension·oscillation 감지 포함) | ✓ | — | — | — |
| TDD를 프로젝트/작업 단위로 켜고 끄는 토글 | ✓ (config 기본값 + 작업별 오버라이드) | — | — | △ (상시 강제, 끌 수 없음) |
| 프로젝트 전용 도메인 에이전트를 필요할 때만 생성 | ✓ (그릴링 기반, 자격 갖춘 역할만) | — | △ (25개 이상 고정 내장 전문가 스킬) | — |
| 비용 절감 내장 규율(서브에이전트 모델 캡+단순성 규율) | ✓ (eco 모드) | — | △ (모델 벤치마킹 도구, 결이 다름) | — |
| 보안 감사 전용 스킬 | ✓ (`fg-security` — cloudflare 방법론 vendoring; 산출물은 리포 밖) | — | ✓ (`/cso`) | — |
| 대상 플랫폼 폭 | Claude Code + Codex + opencode + Pi | 10+ 런타임 | 10개 에이전트 | 9개 이상 에이전트 |

범례: ✓ 명시적으로 지원 · △ 비슷한 것은 있으나 형태·엄격도가 다름 · — 공개 문서에서 확인 안 됨(없다고 단정하지 않음)

### forge의 강점

- 문서는 산출물이 아니라 루프의 연료다 — ADR은 세 조건(비가역·의아함·진짜 트레이드오프)을 모두 충족할 때만 만들어 문서 인플레이션을 구조적으로 막는다.
- 검증 없이는 봉인 없다 — pending/failed(사유)/skipped(사유)/n·a(사유)를 정직하게 구분해, 검증 안 된 작업이 조용히 "완료"로 둔갑하지 못한다.
- 무인 자동화도 사람이 정의한 벽(실패한 검증·해소 불가한 분기·tension 핑퐁·안전 등급 액션·외부 증거를 기다리다 정체된 대기·도구나 인증 부재로 막힌 체크 명령)에서 스스로 멈춘다.
- 봉인이 진짜 끝을 의미한다 — 봉인된 작업은 같은 작업이 다시 실행되는 걸 구조적으로 막는다.
- 런타임 인프라가 필요 없다 — DB나 서버 없이 호스트의 플러그인 또는 스킬 로딩 방식으로 설치한다.
- 고정된 전문가 세트를 들이미는 대신, 이 프로젝트에 실제로 반복되는 역할이 무엇인지 그릴링으로 찾아 그만큼만 에이전트 카드를 만든다.
- 정직한 트레이드오프: forge는 Claude Code·Codex·opencode·Pi를 지원하지만 일부 호스트 전용 기능은 비대칭이다(`fg-statusline`과 현재 `fg-agents` 출력은 Claude 중심, Codex 무인 연속 실행은 제한적, opencode는 모든 능력이 아직 미관측이라 전면 fallback, Pi 기본 지원은 순차 실행·턴 범위 내 주행). 공통 상태와 워크플로우 규칙은 복제하지 않고 동일하게 유지한다.

### forge가 하지 않는 것

- **크로스모델 벤치마킹** — GStack은 있음(`/codex`, `gstack-model-benchmark`), forge는 없음 (의도적: 모델 선택은 Claude Code 자체의 영역이지 forge의 영역이 아님)
- **브라우저 자동화·iOS QA·디자인 생성** — GStack은 있음(`/browse`, `/ios-qa`, `/design-*`), forge는 없음 (의도적: forge는 SDLC 전체가 아니라 계획→실행→봉인 루프에만 집중)
- **팀 공유 검색형 지식베이스** — GStack GBrain(Supabase 기반)은 프로젝트 간 공유·검색을 지원, forge의 `.forge/`는 리포 하나에 국한
- **상시 강제 TDD** — Superpowers는 테스트 없이 짠 코드를 삭제할 정도로 강제, forge의 TDD는 선택적 토글(프로젝트가 안 쓸 수도 있음)
- **작업별 git worktree 자동 격리** — Superpowers는 자동 생성, forge는 브랜치별 상태 격리(ADR-0011)만 하고 worktree 자동화는 안 함
- **계획 문서의 점수제 품질 게이트** — GStack `/spec`은 Codex 점수 7/10 미만이면 차단, forge의 ADR 게이트는 정성적 3조건이지 점수제 아님

## 크레딧

`fg-ask`의 그릴링·문서화 패턴(원문 포함)과 `CONTEXT-FORMAT.md`/`ADR-FORMAT.md`는 [mattpocock/skills의 grill-with-docs](https://github.com/mattpocock/skills/tree/main/skills/engineering/grill-with-docs)를 계승했다.

**eco 모드**(`fg-config`의 `eco` 키)가 쓰는 코드 단순성 규율 — `skills/fg-config/ECO.md`에 임베드되어 fg-run 서브에이전트·fg-ask 그릴링에 주입되는 laziness-first 결정 사다리 — 은 [DietrichGebert의 Ponytail 스킬](https://github.com/DietrichGebert/ponytail)에서 차용·각색했다.

같은 `ECO.md`의 출력 prose 압축 규칙 — 코드/에러는 verbatim으로 두고 그릴링 질문·생성 문서는 full로 보존하되 실행·보고 prose를 간결화해 컨텍스트를 아낀다 — 은 [JuliusBrussee의 caveman 스킬](https://github.com/JuliusBrussee/caveman)에서 차용·각색했다.

모든 `SKILL.md`가 담는 **항상-on `**Explaining forge**` 규율** — forge 전문용어를 첫 등장에서 주석하고, 목적을 메커니즘보다 먼저 쓰고, 결론을 먼저 낸다 — 은 [dreambigou의 eli5 스킬](https://github.com/dreambigou/eli5)(MIT)에서 **개념만** 각색했다. 코드 vendoring이 아니다 — 어휘 교정 규칙만 취하고 청중 표는 버렸으며(forge 출력의 독자는 한 명이다), 의도적으로 eco에 **넣지 않았다** — 주석을 가장 필요로 하는 설치자가 eco를 켜 봤을 리 없는 사람이기 때문이다. 이 규율은 **어휘**를, `ECO.md`의 간결 규칙은 **형태**를 지배하므로 간결함이 주석을 지우지 않는다(ADR `260824-134246`).

**항상-on `**Evidence and candor**` 규율** — 모든 주장에 근거 또는 측정/추론/추측 라벨, 그리고 "동의가 기본값이 아니다" — 은 [Lauren Tan의 pstack](https://github.com/cursor/plugins/tree/main/pstack)(MIT) poteto-mode 스킬에서 **개념만** 각색했다. 코드 vendoring이 아니다 — forge가 "결정은 사용자의 것" 절을 더하고 적용면을 생성 문서까지 넓혔다(ADR `261025-005131`).

`fg-verify`의 **검증 스킬 방법**은 같은 [pstack](https://github.com/cursor/plugins/tree/main/pstack)(MIT, 라이선스 사본 `skills/fg-verify/LICENSE`)의 `create-verification-skill`·`maintain-verification-skill` 스킬에서 **개념만** 각색했다. 업스트림과 바이트 동일로 둔 것은 `skills/fg-verify/references/feature-map-example/`의 기능 지도 예시뿐이고, 나머지는 forge가 새로 썼다 — 생성·갱신을 명령 하나로, 스킬 위치를 `.cursor/skills/` 대신 `.claude/skills/`로, PR 없이, 증거는 자체-ignore `.forge/verify/`에(ADR `261025-090138`).

상황별 출력 예시는 [ayghri/i-have-adhd](https://github.com/ayghri/i-have-adhd)(MIT)의 절차 번호·맥락 복원·목록 묶기 아이디어를 각색했다. forge 상황에 맞춘 예시이며, 원본 스킬을 vendoring하거나 출력 개선을 실측했다고 주장하는 것은 아니다.

랜딩 페이지(`docs/index.html`)는 [Superpowers(Jesse Vincent, obra)](https://github.com/obra/superpowers/blob/main/skills/brainstorming/visual-companion.md)의 **Visual Companion** — 코드를 짜기 전에 목업·레이아웃·색상 옵션을 브라우저 미리보기로 펼쳐 보여주는 디자인 도구 — 로 제작했다.

`fg-security`의 **보안 감사 방법론**은 [cloudflare/security-audit-skill](https://github.com/cloudflare/security-audit-skill)을 MIT 라이선스로 **vendoring**한 것이다 — 진입 파일과 공격 유형별 플레이북 9종, `report-schema.json`·`validate-findings.cjs`가 `skills/fg-security/`에 있고 라이선스 사본은 `skills/fg-security/LICENSE`다. 개명한 것은 진입 파일 하나뿐이며(`SKILL.md` → `AUDIT.md` — forge의 스킬 자동 탐색 경로와 충돌하지 않도록), 나머지 11개는 업스트림과 **바이트 동일**로 두어 이후 diff가 싸게 유지된다. forge가 더한 것은 루프 통합뿐이다 — 심각도 게이트, 승인 시 fix-forward plan, 그리고 산출물을 리포 밖에 두는 것.

`fg-debug`의 **버그 진단 규율**은 [mattpocock/skills의 diagnosing-bugs](https://github.com/mattpocock/skills/tree/main/skills/engineering/diagnosing-bugs)를 MIT 라이선스로 **vendoring**한 것이다 — 진입 파일과 `scripts/hitl-loop.template.sh`가 `skills/fg-debug/`에 있고 라이선스 사본은 `skills/fg-debug/LICENSE`다. 개명한 것은 진입 파일 하나뿐이며(`SKILL.md` → `DIAGNOSE.md` — forge의 스킬 자동 탐색 경로와 충돌하지 않도록), 파일들은 업스트림과 **바이트 동일**로 두어 이후 diff가 싸게 유지된다. forge가 더한 것은 루프 통합뿐이다 — 진단 전용이며 수정 크기보다 상태를 먼저 판정한다. 활성 `verified: failed` 작업은 수정이 trivial이어도 fg-run의 fix-and-re-run 경로로 복귀하고, 독립 진단만 trivial이면 fg-quick, non-trivial이면 사람 승인 fix-forward plan으로 간다. Phase 1 red 명령은 그 자체가 영속할 때만 plan의 eval이며, 아니면 영속 회귀 체크를 추가하거나 기계적 영속화가 불가능한 이유를 기록한다. 비밀 제거가 확인된 fixture와 테스트만 워킹 트리에 남길 수 있고, 원본 캡처는 밖에서 다루며 모든 종료 경로가 임시 계측과 산출물을 정리한다.

## fg-monitor — 세션 모니터링

Node 22+로 현재 프로젝트·시작 브랜치·Claude Code 세션의 작업과 주/서브에이전트를 읽기 전용 대시보드에서 봅니다. `/fg-monitor on`은 localhost에 빈 포트로 시작하며 접속 키 URL을 제공합니다. 외부 접속은 `/fg-monitor on --host 0.0.0.0`을 명시한 경우만 허용하며 실제 LAN 주소를 안내합니다. `/fg-monitor off`는 호출한 세션만 종료합니다.

첫 실행에서 기록을 종료 시 삭제(`delete`)할지 보관(`keep`)할지 묻고 `.forge/config.json`의 `monitorRetention`으로 저장합니다. 이후에는 재사용하며 `/fg-config monitorRetention delete|keep`으로 변경할 수 있습니다. 변경은 다음 시작부터 적용되며 과거 보관 기록을 일괄 삭제하지 않습니다. 보관분은 같은 프로젝트·브랜치의 모니터 기록에서 실시간 상태와 구분해 봅니다.

A안은 상단 단계 흐름과 하단 작업·에이전트 패널입니다. 관측되지 않은 상태는 확인 불가로 표시하고 대화·도구 입출력 전문을 노출하지 않습니다. Stop(응답 종료)은 서버를 끄지 않으며 SessionEnd 또는 실제 소유 Claude 프로세스 종료로 정리합니다. `/clear` 뒤 새 세션에 자동 연결하지 않습니다. 설치·훅 변경 후 새 Claude 세션이 필요합니다. Claude Code 2.1.303에서 exec-form Node 훅을 관측했으며 이전 버전은 미검증입니다. Codex/opencode/Pi 실시간 수집은 미지원입니다. macOS 실측을 Windows 동작 보장으로 확대하지 않습니다.

**보안.** 키가 든 URL이 유일한 자격 증명입니다. `key`를 아는 사람은 누구나 이 세션의 작업과 에이전트 활동을 읽을 수 있습니다. 기본은 루프백(`127.0.0.1`)이며 `--host 0.0.0.0`은 이 머신의 모든 인터페이스에 서버를 엽니다. 신뢰하는 네트워크에서만 URL을 공유하고 끝나면 `/fg-monitor off`로 종료하세요. 대시보드에는 실행·취소·설정 변경 기능이 없습니다.

**예시.** `on`은 `{"status":"started","host":"0.0.0.0","port":64303,"url":"http://127.0.0.1:64303/?key=…","urls":[…]}` 같은 JSON을 출력합니다. `url`은 로컬 주소이고 `urls`는 LAN 주소마다 하나씩 더합니다. `0.0.0.0` 자체는 접속 대상이 아닙니다. 로컬 URL은 가능하면 브라우저로 자동으로 열립니다. 화면은 상단 단계 흐름, 프로젝트·뷰 내비게이션, 아래쪽 작업·에이전트 패널로 구성됩니다.
