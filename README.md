# ssc-plugin

SNU 반도체 동아리(SSC) 부원의 AI 도구에 넣는 스킬 셋이다. 설치하면 AI에게 말로 부탁할 수 있다.

| 스킬 | 이렇게 말한다 |
| --- | --- |
| `ssc-setup` | "동아리 PC에 연결해 줘" |
| `ssc-tcad` | "내일 오후에 TCAD 예약해 줘", "이 구조 파일 돌려 줘" |
| `ssc-search` | "지난 세미나 자료 찾아 줘" |

동아리 PC의 계정이 있는 부원만 쓸 수 있다. 이 저장소에는 PC의 주소도 비밀번호도 없다. 주소는 AI가 부원의 Tailscale에서 찾는다.

## 설치한다

**Claude Code.** 터미널에서 두 줄을 돌린다.

```bash
claude plugin marketplace add SNU-SSC-Lab/ssc-plugin
claude plugin install ssc-plugin@ssc
```

**Codex.** 터미널에서 두 줄을 돌리고 새 세션을 연다.

```bash
codex plugin marketplace add SNU-SSC-Lab/ssc-plugin
codex plugin add ssc-plugin@ssc
```

**Antigravity CLI.**

```bash
agy plugin install https://github.com/SNU-SSC-Lab/ssc-plugin
```

Tailscale에서 `ssc-pc` 초대를 수락한 뒤 "동아리 PC에 연결해 줘"라고 말한다. AI가 PC의 계정 이름을 묻고 연결을 준비한다. 그다음 부원이 자기 터미널에서 `ssh ssc-pc-key` 한 줄을 돌리고 비밀번호를 직접 넣는다. AI에게는 비밀번호를 알려 주지 않는다.

## 새 버전을 받는다

| 도구 | 명령 |
| --- | --- |
| Claude Code | `claude plugin marketplace update ssc` 다음에 `claude plugin update ssc-plugin@ssc` |
| Codex | `codex plugin marketplace upgrade ssc` 다음에 `codex plugin add ssc-plugin@ssc` |
| Antigravity CLI | 설치 명령을 다시 돌린다 |

## 고친다

- 예약 규칙과 명령의 사용법은 여기에 적지 않는다. 원본은 PC에 있는 명령의 `--help`다.
- 스킬의 머리말에는 세 도구가 모두 아는 필드만 쓴다(`name`, `description`, `license`, `compatibility`, `metadata`, `allowed-tools`).
- 저장소는 공개다. 주소, 사람 이름, 이메일, 비밀번호, 키를 넣지 않는다.
- PC의 공개 호스트 키(`ssh-ed25519 …`)는 비밀이 아니라서 `ssc-setup`에 적는다. PC의 호스트 키가 바뀌면 그 줄도 바꾼다.
- 무엇이든 고치면 `plugin.json`과 `.claude-plugin/plugin.json`의 `version`을 함께 올린다. 도구는 버전이 같으면 새로 받지 않는다.
- 머지하기 전에 `bash check.sh`를 돌린다. Claude Code와 Antigravity CLI가 있으면 두 도구의 검사도 함께 돌고, 없으면 `skipped`로 건너뛴 것을 말한다. GitHub의 검사에는 두 도구가 없다.

## 라이선스

[MIT](LICENSE)
