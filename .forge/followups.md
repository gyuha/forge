# Follow-ups

<!-- followup: fu-3e1a8884964b | source: fold-retro-into-seal-4of4 | task: 173 | date: 2026-10-24 | status: open | taken: - | bundle: docs-numbers -->
- `docs/config-modes.md` 쌍에 `monitorRetention`을 추가하고 키 개수를 일곱으로 맞춘다.
  근거: 페이지가 `monitorRetention`을 다루지 않아 "여섯 키"로 남아 있다.

<!-- followup: fu-a296177faba3 | source: fold-retro-into-seal-4of4 | task: 173 | date: 2026-10-24 | status: open | taken: - | bundle: docs-site-visual -->
- `docs/og-image.png`가 4단계 루프를 그리는지 확인하고 필요하면 다시 만든다.
  근거: 루프가 3단계로 바뀌었지만 공유 미리보기 이미지는 확인하지 않았다.

<!-- followup: fu-9e860205cc53 | source: verify-skill-adoption-1of2 | task: 180 | date: 2026-10-25 | status: open | taken: - | bundle: fg-verify -->
- 구동 가능한 앱이 있는 실제 프로젝트에서 세션을 재시작한 뒤 `fg-verify`를 실행해, 생성·자기 증명·갱신이 실제로 동작하는지 확인한다.
  Evidence: forge 리포에는 구동할 앱이 없어 이번 UAT는 문서·카탈로그 정합까지만 확인했다(계획 Non-goals).

<!-- followup: fu-e5194ef221b8 | source: verify-skill-adoption-1of2 | task: 180 | date: 2026-10-25 | status: open | taken: - | bundle: fg-verify -->
- Pi의 프로젝트 로컬 스킬 경로를 확인하고, 확인되면 `verify-<app>` 링크 위치를 fg-verify에 추가한다.
  Evidence: ADR `261025-090138`이 Pi를 "경로 미확인"으로 범위에서 뺐다.

<!-- followup: fu-a8902c518a5d | source: verify-skill-adoption-1of2 | task: 180 | date: 2026-10-26 | status: open | taken: - | bundle: docs-numbers -->
- 스킬 개수·루프 밖 유틸리티 개수·핸드오프 적용 지점 수를 문서에 하드코딩하지 않거나, `skills/*/SKILL.md` 실측과 대조하는 fg-doctor 검사를 둔다.
  Evidence: 이번 작업에서 finder가 대소문자·숫자 리터럴·헤딩 형태를 놓쳐 9곳이 남았고, B18은 HANDOFF·CONTEXT가 함께 낡으면 통과한다.

<!-- followup: fu-55deddf68dd5 | source: fg-map-effect-measurement-1of2 | task: 182 | date: 2026-12-12 | status: taken | taken: 183 -->
- 2/2(`fg-map-effect-measurement-2of2`, task 183) 계획에서 사람 블라인드 판정 입력을 걷어 낸다. S1이 읽는 `human.md`는 없고, 판정 규칙의 "불확정" 칸은 입력이 없다. 재현율·토큰만으로 판정하도록 fg-ask로 다듬어야 2/2가 막히지 않는다.
  근거: 1/2 run.md의 DoD 7 제외 기록.

<!-- followup: fu-c01eb5d51c7f | source: fg-map-effect-measurement-biblemap | task: 184 | date: 2026-12-12 | status: taken | taken: 185 -->
- "함께 바뀐 파일" 힌트 실험: 계획자에게, 계획에 넣을 파일과 git 이력상 자주 함께 바뀐 파일 목록을 주고 같은 16개 사례(forge·BibleMap)로 재현율을 다시 잰다. 기준(+10%p)을 넘을 때만 fg-ask에 넣는다.
  근거: 두 측정에서 놓친 파일의 한 종류가 짝 파일(이중언어 쌍·교차 참조·테스트)이었다. 측정 장치는 `~/forge-measure/`에 있다.

<!-- followup: fu-4e24d35d6561 | source: fg-map-effect-measurement-biblemap | task: 184 | date: 2026-12-12 | status: taken | taken: 185 -->
- "새 파일 전에 기존 파일 검색" 규칙 실험: 계획자 프롬프트에 "새 파일을 계획하기 전에 같은 일을 하는 기존 파일을 이름·개념으로 검색하라"를 넣고 같은 사례로 다시 잰다.
  근거: BibleMap 24ca232·d01231d에서 두 조건 모두 기존 파일(`generate_bible_text.py`·`gen_face_detail.py`)을 고치는 대신 새 파일을 지어냈다.

<!-- followup: fu-50daf03363c4 | source: fg-map-effect-measurement-2of2 | task: 183 | date: 2026-12-12 | status: taken | taken: 187 -->
fg-map 축소 검토: ADR 261212-154635의 합산 결론(지도는 계획 품질을 높이지 않는다)에 따라 fg-ask의 기본 지도 읽기 해제와 fg-done의 지도 갱신 권유 제거를 그릴링한다. fg-map을 사람용 선택 도구로 남길지 은퇴시킬지도 함께 정한다. 근거: forge +2.2%p·BibleMap +6.0%p, 두 리포 모두 지도가 탐색을 줄이지 않음.

<!-- followup: fu-de3c8a3c5966 | source: fg-map-retire-1of2 | task: 188 | date: 2026-12-15 | status: open | taken: - | bundle: docs-numbers -->
- `.forge/CONTEXT.md:32` 핸드오프 표 항목의 "루프 4단계 + … 나머지 7곳"을 현재 구성에 맞춘다.
  Evidence: HANDOFF.md는 루프 3 + 루프 밖 12 = 15곳 적용, 8곳 비적용인데 CONTEXT는 "루프 4단계·나머지 7곳"으로 적혀 있다.

<!-- followup: fu-61d6331fba12 | source: fg-map-retire-1of2 | task: 188 | date: 2026-12-15 | status: open | taken: - | bundle: docs-site-visual -->
- 문서 사이트를 브라우저로 확인한다: 랜딩 카드 그리드(27개)와 state-contract Mermaid의 다크모드 명암비.
  Evidence: 이 실행은 `docs:build` exit 0만 확인했고 화면은 열어 보지 않았다.

<!-- followup: fu-9c333cd9aaae | source: fg-map-retire-1of2 | task: 188 | date: 2026-12-15 | status: dismissed | taken: - -->
- 배포 때 CHANGELOG의 Removed 항목에 fg-map 은퇴와 "남은 `.forge/codebase/`·`.gitignore`의 `!.forge/codebase/`는 지워도 된다"를 넣는다.
  Evidence: 계획이 이전 안내를 CHANGELOG로 미뤘고(Non-goals), README·docs 고지는 넣었지만 CHANGELOG는 아직 없다.

<!-- followup: fu-ef571c3b167e | source: fg-map-retire-1of2 | task: 188 | date: 2026-12-15 | status: open | taken: - | bundle: docs-site-visual -->
- `docs/public/og-image.png`를 다시 만든다 — "twenty-two fg- skills"와 옛 루프(ask·plan → execute → retro → done)가 찍혀 있다.
  Evidence: 적대적 리뷰가 이미지를 열어 확인했다. 이번 변경 이전부터 틀린 상태다.
