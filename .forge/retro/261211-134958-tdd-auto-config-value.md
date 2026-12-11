# 2026-12-11 — `tdd` 설정에 `auto` 값 추가 (묻지 않고 추천값 자동 선택)

## Plan vs actual
- What went as planned: S1·S3·S4·S5·S6 계획대로. fg-ask verbatim 본문 불변(diff hunk 146·151행뿐), plan 마커 값 `on|off` 불변이라 스크립트 무변경.
- Divergences: S2 — fg-config frontmatter `description`에 `auto` 설명을 넣었다가 forge-doctor B16(600자 상한)에 걸려(582 → 617자) 괄호 설명을 되돌리고 트리거 문구(`tdd auto`·`TDD 자동`)만 남겼다. 의미는 본문 `tdd` 절이 담는다. 또 `npm run docs:build`는 node_modules 부재로 첫 실행이 `vitepress: command not found` — `npm ci` 후 통과.

## Learnings
- Do differently next time: 스킬 `description`에 문구를 더할 땐 B16 600자 상한을 먼저 본다 — fg-config처럼 키 목록을 다 담은 description은 이미 상한 근처(582자)라 설명이 아니라 **트리거 문구만** 추가 여지가 있다. 새 값의 의미는 본문 절에 쓴다.
- Do differently next time: DoD에 `npm run docs:build`를 넣을 땐 계획 시점 baseline에서 실제로 실행해 본다 — 이번엔 baseline을 안 돌려 의존성 부재를 실행 중에 발견했다.

## Doc updates
- CONTEXT.md promotion: none
- ADR added: none (ADR-0008은 작업 본체로 개정됨 — 회고 승급 아님)
