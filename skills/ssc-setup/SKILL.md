---
name: ssc-setup
description: SSC 동아리 PC(ssc-pc)에 AI 도구가 비밀번호 없이 들어가도록 SSH 키를 한 번 등록한다. "PC에 연결해 줘", "동아리 PC 접속 설정", ssh ssc-pc가 실패할 때(Permission denied, Could not resolve hostname) 쓴다.
---

# 동아리 PC에 연결하기

끝나면 이 기기에서 `ssh ssc-pc <명령>`이 비밀번호 없이 돈다. 한 기기에서 한 번만 한다.

먼저 `ssh -o BatchMode=yes -o ConnectTimeout=10 ssc-pc whoami`를 돌린다. 나온 말에 따라 한다.

- 계정 이름이 나오면 이미 되어 있다. 끝낸다.
- `Could not resolve hostname`이나 `Permission denied`면 1번으로 간다.
- `Host key verification failed`뿐이고 아래의 긴 경고가 없으면 PC에 처음 붙는 것이다. 2번의 설정을 확인하고 3번으로 간다.
- `Connection timed out`이면 이 기기의 Tailscale이나 PC가 꺼진 것이다. 설정을 고치지 않는다. 부원에게 Tailscale을 켜 달라고 하고, 그래도 안 되면 운영진에게 묻게 한다.
- `REMOTE HOST IDENTIFICATION HAS CHANGED`면 멈춘다. 다른 기계가 PC인 척하는 것일 수 있다. 저장된 키를 지우지 말고 운영진에게 먼저 묻게 한다.

## 1. 부원에게 묻는다

세 가지를 한꺼번에 묻는다.

- PC의 계정 이름. `ssc00` 같은 모양이다.
- PC의 주소. 부원의 Tailscale 앱에서 `ssc-pc`를 누르면 보인다. 목록에 없으면 운영진에게 초대를 받아야 한다. 여기서 멈춘다.
- PC에 한 번 로그인해서 첫 비밀번호를 바꿨는가. 안 바꿨으면 부원이 터미널(Windows는 PowerShell)에서 `ssh <계정>@<주소>`로 들어가 먼저 바꾼다. 바꾸면 연결이 끊기는 것이 정상이다.

비밀번호는 묻지 않는다. 부원이 알려 주려고 하면 말린다.

## 2. 키를 만들고 이름을 붙인다

`~/.ssh/ssc_pc`가 없을 때만 키를 만든다. `.ssh` 폴더가 없으면 먼저 만든다. `<기기>`는 부원이 알아볼 이 기기의 이름이고 영어로 쓴다. 기기를 잃어버렸을 때 어느 키를 지울지 알게 한다.

macOS와 Linux(bash·zsh):

```bash
mkdir -p ~/.ssh
ssh-keygen -t ed25519 -N "" -f ~/.ssh/ssc_pc -C ssc-pc-<기기>
```

Windows PowerShell(명령 프롬프트가 아니라 PowerShell에서 실행한다. `$PSVersionTable.PSVersion` 첫 숫자가 5이면 `-N '""'`, 7 이상이면 `-N ""`을 쓴다):

```powershell
New-Item -ItemType Directory -Force "$HOME\.ssh" | Out-Null
ssh-keygen -t ed25519 -N '""' -f "$HOME\.ssh\ssc_pc" -C ssc-pc-<기기>
```

`~/.ssh/config`에 `Host ssc-pc`가 없으면 아래를 파일의 **맨 앞**에 더한다. 뒤에 두면 앞의 `Host *`가 계정 이름을 먼저 정한다. 이미 있으면 그 블록만 고친다.

```text
Host ssc-pc
    HostName <주소>
    User <계정>
    IdentityFile ~/.ssh/ssc_pc
    IdentitiesOnly yes
```

- 고치기 전에 `config`를 `config.bak`으로 복사한다. 다른 줄은 건드리지 않는다.
- 파일을 고치는 도구로 쓴다. 인코딩은 BOM이 없는 UTF-8이다. PowerShell의 `>>`로 더하면 UTF-16이 되어 모든 SSH 연결이 안 된다.
- `ssh -G ssc-pc`를 돌려 `hostname`과 `user`가 맞는지 본다. 오류가 나오면 `config.bak`으로 되돌린다.

키에는 암호가 없다. 기기를 잃어버리면 운영진에게 알려야 한다고 부원에게 말한다. 운영진이 PC에서 그 키를 지운다.

## 3. 부원이 비밀번호를 한 번 넣는다

AI는 비밀번호를 넣지 못한다. 아래 한 줄을 부원에게 보여 주고, 자기 터미널에서 돌려 달라고 한다. Windows에서는 명령 프롬프트(cmd)가 아니라 PowerShell에서 돌리게 한다. PowerShell 5.1·7과 bash에서 같은 줄이다(줄 끝 `\r`과 UTF-8 BOM을 PC 쪽에서 떼고 적는다).

```bash
cat ~/.ssh/ssc_pc.pub | ssh ssc-pc "umask 077; mkdir -p .ssh; tr -d '\r' | sed '1s/^\xef\xbb\xbf//' >> .ssh/authorized_keys"
```

처음에는 PC의 키를 믿을지 묻는다. `yes`를 넣는다. 비밀번호를 다섯 번 틀리면 한 시간 막힐 수 있다.

## 4. 확인한다

```bash
ssh -o BatchMode=yes ssc-pc ssc-tcad
```

TCAD의 예약 현황이 나오면 끝이다. `command not found`면 PC에 예약 프로그램이 아직 없는 것이고 연결은 된 것이다.

## 5. 매번 묻지 않게 할지 묻는다

찾기와 예약을 앞으로 묻지 않고 돌려도 되는지 부원에게 묻는다. 계산을 돌리는 명령, 남의 예약을 이어받는 명령, 예약을 끝내는 명령은 그래도 보통 묻는다고 말한다. 늘 묻는 것은 아니라고 함께 말한다. 규칙은 명령의 앞부분만 견주므로, AI가 이 명령들을 따옴표로 묶거나 찾기 뒤에 이어 붙이면 묻지 않고 돌 수 있다. 동아리 PC의 그 계정에서 하는 다른 일도 같다. 좋다고 할 때만 지금 쓰는 도구의 설정에 아래 줄을 그대로 더한다. 파일의 다른 내용은 그대로 둔다.

**`ssh ssc-pc`까지만 적은 규칙은 더하지 않는다.** `ssh`는 기계 이름 뒤에도 옵션을 받는다. 그런 옵션 하나로 부원의 기기에서 아무 명령이나 돌릴 수 있다.

**Claude Code.** `~/.claude/settings.json`의 `permissions`에 더한다. PowerShell 도구를 쓰면 `Bash`를 `PowerShell`로 바꾼 줄도 더한다.

```json
"allow": ["Bash(ssh ssc-pc ssc-search *)", "Bash(ssh ssc-pc ssc-tcad)", "Bash(ssh ssc-pc ssc-tcad *)"],
"ask": ["Bash(ssh ssc-pc ssc-tcad take-over *)", "Bash(ssh ssc-pc ssc-tcad end *)", "Bash(ssh ssc-pc ssc-tcad end)",
        "Bash(ssh ssc-pc ssc-tcad cancel *)", "Bash(ssh ssc-pc ssc-tcad stop *)"]
```

**Codex.** `~/.codex/rules/default.rules`에 더한다.

```python
prefix_rule(pattern = ["ssh", "ssc-pc", ["ssc-search", "ssc-tcad"]], decision = "allow")
prefix_rule(pattern = ["ssh", "ssc-pc", "ssc-tcad", ["take-over", "end", "cancel", "stop"]], decision = "prompt")
```

**Antigravity CLI.** macOS와 Linux에서만 `~/.gemini/antigravity-cli/settings.json`의 `permissions`에 더한다. Windows에서는 줄 전체가 같아야 해서 더하지 않는다. 매번 묻는다.

```json
"allow": ["command(ssh ssc-pc ssc-search)", "command(ssh ssc-pc ssc-tcad)"],
"ask": ["command(ssh ssc-pc ssc-tcad take-over)", "command(ssh ssc-pc ssc-tcad end)", "command(ssh ssc-pc ssc-tcad cancel)",
        "command(ssh ssc-pc ssc-tcad stop)"]
```
