# AGENT.md

## 概要
- 個人用 dotfiles 管理リポジトリ。
- 主対象: zsh, vim, inputrc, starship, mise。
- パッケージ管理は Brewfile、実行環境は config/mise/config.toml。
- 設定本体は zshrc, vimrc, inputrc, config/starship.toml, zsh_plugins.txt。
- 検証補助として Dockerfile と Makefile（docker-build, test）を持つ。

## インストール方法
```
$ git clone https://github.com/tona0516/dotfile-v4.git && cd dotfile-v4/
$ make
```

## 原則
- Code is Truth。説明より実装を優先。

## ルール
- 変更は最小差分。
- 無関係な整形をしない。
- 秘密情報を追加しない。
- 既存の macOS/Linux 両対応を壊さない。
