# MyDevTools

備份與還原本機開發環境設定。

## Symlink 設計

本 repo 把「家目錄裡的設定檔」指到 repo 內的檔案，這樣只維護一份來源、換機或改設定都從 repo 出發。

| 家目錄路徑 | 指向（repo 內） | 用途 |
|------------|-----------------|------|
| `~/.gitconfig` | `Mac/.gitconfig` | Git 全域設定（含 VS Code 作為 merge/diff tool）；`[user]` 身分改由 `~/.gitconfig.local` 提供 |
| `~/.zshrc` | `Mac/.zshrc` | zsh 入口；會 `source` 下面模組 |
| `~/.myzsh` | `Mac/zsh`（目錄） | zsh 模組（例如 `alias.zsh`） |
| `~/.ssh/config` | `Mac/ssh/config` | OpenSSH 設定；含兩組 GitHub 帳號：`github.com` 用 `~/.ssh/fork_ssh_key`（公司），`github-personal` 用 `~/.ssh/personal_ssh_key`（個人，remote 寫成 `git@github-personal:WeiChun0911/<repo>.git`） |

### Git 身分（每台電腦各自設定）

`Mac/.gitconfig` 不寫 `[user]`，改用 `[include] path = ~/.gitconfig.local`。這個檔案不進 repo，每台電腦自己建立，例如公司電腦用公司 email、個人電腦用個人 email：

```bash
git config --file ~/.gitconfig.local user.name "Willy Liu"
git config --file ~/.gitconfig.local user.email "you@example.com"
```

`~/.zshrc` 與 `~/.myzsh` 會一起處理：入口檔載入 `~/.myzsh/` 下的腳本，兩者缺一都會壞。

### 安裝腳本怎麼做

`Mac/install.sh` 會對每個目標：

1. 確認 repo 內來源存在  
2. `rm -rf` 該路徑（若已存在檔案或舊 symlink 會被刪掉，**沒有自動備份**）  
3. `ln -s` 建立 symbolic link  

因此：**重複執行結果相同（實務上可視為冪等）**，但每次都會先刪再建；若路徑上曾是你手寫的檔案，請先自行備份。

目前**不包含** `~/.aws/config` 等 AWS 設定；之後若要再加，再擴充 `install.sh` 即可。

## 安裝

```bash
cd ~/Project/MyDevTools-v2
bash Mac/install.sh
source ~/.zshrc
```

## 驗證

```bash
ls -ld ~/.gitconfig ~/.zshrc ~/.myzsh ~/.ssh/config
git config --get user.email
git config --get merge.tool
git config --get diff.tool
```

預期：`ls` 顯示上述路徑皆為 symlink（`->` 指向本 repo 的 `Mac/...`），且 `merge.tool` / `diff.tool` 為 `vscode`（若 `Mac/.gitconfig` 內有設定）。SSH 可再測：`ssh -T git@github.com`（成功會看到 GitHub 歡迎或權限提示）。
