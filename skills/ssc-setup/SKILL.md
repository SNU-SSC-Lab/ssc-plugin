---
name: ssc-setup
description: SSC 동아리 PC(ssc-pc)에 AI 도구가 비밀번호 없이 들어가도록 SSH 키를 한 번 등록한다. "PC에 연결해 줘", "동아리 PC 접속 설정", ssh ssc-pc가 실패할 때(Permission denied, Could not resolve hostname) 쓴다.
---

# 동아리 PC에 연결하기

끝나면 이 기기에서 `ssh ssc-pc <명령>`이 비밀번호 없이 돈다. 한 기기에서 한 번만 한다. 부원이 하는 일은 둘이다. 계정 이름을 말하고, 자기 터미널에서 `ssh ssc-pc-key`를 돌린다. 나머지는 모두 AI가 한다. 부원이 터미널을 처음 쓴다고 보고 쉬운 말로 안내한다.

**비밀번호는 묻지도, 받지도, 넣지도 않는다.** 부원이 알려 주려고 하면 말린다.

Codex처럼 명령을 격리 공간(sandbox)에서 돌리는 도구면 이 스킬의 명령은 처음부터 격리 밖에서 돌리게 승인을 받는다. 격리 안에서는 `ssh`가 부원의 설정을 보지 못하고 엉뚱한 `Permission denied`를 낸다. `tailscale`도 막힌다.

먼저 `ssh -o BatchMode=yes -o ConnectTimeout=10 ssc-pc whoami`를 돌린다. 나온 말에 따라 한다. 여기서도, 모두 마친 뒤에 연결이 안 될 때도 같다.

| 나온 말 | 할 일 |
| --- | --- |
| 계정 이름 | 이미 되어 있다. 끝낸다 |
| `Could not resolve hostname`, `Permission denied`, `Too many authentication failures` | 1번부터 한다 |
| `Password change required` | 2번의 `Host ssc-pc-key`가 있는지 보고 3번을 한다 |
| `Connection timed out`, `Operation timed out` | 설정을 고치지 않는다. 부원에게 Tailscale을 켜 달라고 한다. 그래도 안 되면 PC가 꺼진 것일 수 있으니 운영진에게 묻게 한다 |
| `Host key verification failed` | `~/.ssh/ssc_pc.hosts`가 없으면 1번부터 한다. 있으면 2번의 줄과 글자까지 같은지 본다. 같은데도 나오면 멈춘다 |
| `REMOTE HOST IDENTIFICATION HAS CHANGED` | 바로 위와 같다 |
| `Bad owner or permissions` (Windows) | 다른 계정도 `config`를 고칠 수 있어서 `ssh`가 거절했다. PowerShell에서 `icacls "$HOME\.ssh\config" /inheritance:r /grant:r "${env:USERNAME}:F"`를 돌리고 다시 한다 |

멈출 때는 다른 기계가 PC인 척하는 것일 수 있다고 말하고 운영진에게 먼저 묻게 한다. 저장된 키를 지우거나 확인을 끄지 않는다.

## 1. 주소를 찾고 계정을 묻는다

`tailscale status`를 돌린다. 이름이 `ssc-pc`이거나 `ssc-pc.`으로 시작하는 줄의 첫 칸이 PC의 주소다. 그런 명령이 없다고 나오면 앱 안에 있는 것을 쓴다.

- Windows(PowerShell): `& "C:\Program Files\Tailscale\tailscale.exe" status`
- macOS: `/Applications/Tailscale.app/Contents/MacOS/Tailscale status`

`Tailscale is stopped`나 `Logged out`이면 부원이 앱을 켜고 로그인한다. `ssc-pc`가 없으면 부원이 운영진에게 받은 초대 링크를 먼저 수락한다. 명령을 끝내 돌리지 못할 때만 부원에게 앱의 기기 목록에서 `ssc-pc`의 주소를 봐 달라고 한다.

부원에게는 PC의 계정 이름 하나만 묻는다. `ssc00` 같은 모양이다.

## 2. 파일 셋을 만든다

**키.** `~/.ssh/ssc_pc`가 없을 때만 만든다. `<기기>`는 부원이 알아볼 이 기기의 이름이고 영문자, 숫자, `-`만 쓴다. 작은따옴표가 들어가면 모든 SSH 연결이 안 된다. 기기를 잃어버렸을 때 어느 키를 지울지 알게 한다.

```bash
mkdir -p ~/.ssh
ssh-keygen -t ed25519 -N "" -f ~/.ssh/ssc_pc -C ssc-pc-<기기>
```

Windows에서는 Windows에 들어 있는 `ssh-keygen`을 쓴다. Git Bash의 것으로 만들면 부원의 터미널에서 `bad permissions`가 나오고 키가 통하지 않을 수 있다.

- Git Bash: 위에서 `ssh-keygen`을 `/c/Windows/System32/OpenSSH/ssh-keygen.exe`로 바꾼다.
- PowerShell: 아래를 돌린다. `$PSVersionTable.PSVersion` 첫 숫자가 5이면 `-N '""'`, 7이면 `-N ""`을 쓴다.

```powershell
New-Item -ItemType Directory -Force "$HOME\.ssh" | Out-Null
ssh-keygen -t ed25519 -N '""' -f "$HOME\.ssh\ssc_pc" -C ssc-pc-<기기>
```

**PC의 호스트 키.** `~/.ssh/ssc_pc.hosts`에 아래 한 줄을 그대로 적는다. 접속한 곳이 진짜 동아리 PC인지 `ssh`가 이 줄과 견준다. 그래서 부원에게 `yes`를 묻지 않는다.

```text
* ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDqU+FRyrKb8jEHys15tWms9ZkQw+iW5dUMquRDTgOLL
```

**설정.** `~/.ssh/config`의 **맨 앞**에 아래를 더한다. 뒤에 두면 앞의 `Host *`가 계정 이름을 먼저 정한다. `ssc-pc`의 블록이 이미 있으면 먼저 지운다. 있던 자리에서 고치면 그 앞의 줄이 이긴다. `<공개 키>`는 `~/.ssh/ssc_pc.pub`의 한 줄 전체다.

```text
Host ssc-pc ssc-pc-key
    HostName <주소>
    User <계정>
    IdentityFile ~/.ssh/ssc_pc
    IdentitiesOnly yes
    UserKnownHostsFile ~/.ssh/ssc_pc.hosts
    StrictHostKeyChecking yes

Host ssc-pc-key
    PubkeyAuthentication no
    RequestTTY yes
    RemoteCommand k='<공개 키>'; umask 077; mkdir -p .ssh; grep -qsxF "$k" .ssh/authorized_keys || echo "$k" >> .ssh/authorized_keys && echo DONE

Host *
```

- 끝의 `Host *`를 빼지 않는다. 없으면 부원의 파일 맨 앞에 있던 `Include` 같은 줄이 `ssc-pc-key`에만 듣고, 다른 접속이 안 될 수 있다.
- 고치기 전에 `config`를 `config.bak-<날짜와 시각>`으로 복사한다. 다른 줄은 건드리지 않는다.
- 두 파일은 파일을 고치는 도구로 쓴다. 인코딩은 BOM이 없는 UTF-8이다. PowerShell의 `>>`로 더하면 UTF-16이 되어 모든 SSH 연결이 안 된다.
- `ssh -G ssc-pc`를 돌려 `hostname`과 `user`가 맞는지 본다. 오류가 나오면 복사해 둔 것으로 되돌린다.

키에는 암호가 없다. 기기를 잃어버리면 운영진에게 알려야 한다고 부원에게 말한다. 운영진이 PC에서 그 키를 지운다.

## 3. 부원이 한 줄을 돌린다

비밀번호를 넣는 일이라 AI가 대신 돌리지 않는다. 부원에게 아래를 안내하고 끝나면 알려 달라고 한다.

1. 새 터미널 창을 연다. Windows는 시작 메뉴에서 `PowerShell`, macOS는 Spotlight에서 `터미널`을 찾는다.
2. 이 줄을 넣고 Enter를 누른다.

   ```bash
   ssh ssc-pc-key
   ```

3. `password:`가 나오면 30초 안에 PC의 비밀번호를 넣는다. 넣는 글자는 화면에 보이지 않는다.
4. 처음 로그인이면 PC가 비밀번호를 바꾸게 한다. 지금 비밀번호를 한 번 더 넣고 새 비밀번호를 두 번 넣는다. 바꾸면 연결이 끊기는 것이 정상이다.
5. 끝에 `DONE`이 나오면 다 됐다. 나오지 않았으면 같은 줄을 한 번 더 돌린다. 비밀번호를 바꿨으면 이번에는 새 비밀번호를 넣는다. 여러 번 돌려도 괜찮다. 그래도 나오지 않으면 화면에 나온 말을 AI에게 알려 준다.

비밀번호를 다섯 번 틀리면 한 시간 막힐 수 있다. 세 번 틀려 `Permission denied`로 끝나면 더 넣지 말고 운영진에게 계정 이름과 비밀번호를 확인하게 한다. 너무 짧거나 쉬운 새 비밀번호는 거절되고, 그때는 첫 비밀번호가 그대로다.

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
