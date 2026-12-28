---
name: ssc-setup
description: SSC 동아리 PC(ssc-pc)에 AI 도구가 비밀번호 없이 들어가도록 SSH 키를 한 번 등록한다. "PC에 연결해 줘", "동아리 PC 접속 설정", ssh ssc-pc가 실패할 때(Permission denied, Could not resolve hostname) 쓴다.
---

# 동아리 PC에 연결하기

끝나면 이 기기에서 `ssh ssc-pc <명령>`이 비밀번호 없이 돈다. 한 기기에서 한 번만 한다.

먼저 `ssh -o BatchMode=yes -o ConnectTimeout=10 ssc-pc whoami`를 돌린다. 계정 이름이 나오면 이미 되어 있다. 끝낸다.

## 1. 부원에게 묻는다

세 가지를 한꺼번에 묻는다.

- PC의 계정 이름. `ssc07` 같은 모양이다.
- PC의 주소. 부원의 Tailscale 앱에서 `ssc-pc`를 누르면 보인다. 목록에 없으면 운영진에게 초대를 받아야 한다. 여기서 멈춘다.
- PC에 한 번 로그인해서 첫 비밀번호를 바꿨는가. 안 바꿨으면 부원이 터미널에서 `ssh <계정>@<주소>`로 들어가 먼저 바꾼다. 바꾸면 연결이 끊기는 것이 정상이다.

비밀번호는 묻지 않는다. 부원이 알려 주려고 하면 말린다.

## 2. 키를 만들고 이름을 붙인다

- `~/.ssh/ssc_pc`가 없을 때만 만든다. `ssh-keygen -t ed25519 -N "" -f ~/.ssh/ssc_pc -C ssc-pc`
- `~/.ssh/config`에 `Host ssc-pc`가 없을 때만 아래를 끝에 더한다. 이미 있으면 그 블록만 고친다. 다른 줄은 건드리지 않는다.

```text
Host ssc-pc
    HostName <주소>
    User <계정>
    IdentityFile ~/.ssh/ssc_pc
    IdentitiesOnly yes
```

키에는 암호가 없다. 기기를 잃어버리면 운영진에게 알려야 한다고 부원에게 말한다. 운영진이 PC에서 그 키를 지운다.

## 3. 부원이 비밀번호를 한 번 넣는다

AI는 비밀번호를 넣지 못한다. 아래 한 줄을 부원에게 보여 주고, 자기 터미널에서 돌려 달라고 한다. PowerShell과 bash에서 같은 줄이다.

```bash
cat ~/.ssh/ssc_pc.pub | ssh ssc-pc "umask 077; mkdir -p .ssh; cat >> .ssh/authorized_keys"
```

처음에는 PC의 키를 믿을지 묻는다. `yes`를 넣는다. 비밀번호를 다섯 번 틀리면 한 시간 막힐 수 있다.

## 4. 확인한다

```bash
ssh -o BatchMode=yes ssc-pc ssc-tcad
```

TCAD의 예약 현황이 나오면 끝이다. `command not found`면 PC에 예약 프로그램이 아직 없는 것이고 연결은 된 것이다.

## 5. 매번 묻지 않게 할지 묻는다

`ssh ssc-pc`로 시작하는 명령을 앞으로 묻지 않고 돌려도 되는지 부원에게 묻는다. 그 계정으로 할 수 있는 모든 일이 들어간다고 말한다. 좋다고 할 때만 지금 쓰는 도구의 설정에 더한다. 파일의 다른 내용은 그대로 둔다.

| 도구 | 파일 | 더할 것 |
| --- | --- | --- |
| Claude Code | `~/.claude/settings.json` | `permissions.allow`에 `"Bash(ssh ssc-pc *)"` |
| Codex | `~/.codex/rules/default.rules` | `prefix_rule(pattern = ["ssh", "ssc-pc"], decision = "allow")` |
| Antigravity CLI | `~/.gemini/antigravity-cli/settings.json` | `permissions.allow`에 `"command(ssh ssc-pc)"` |
