# dotfiles

開発環境のための個人用 dotfiles リポジトリ。
設定ファイルの配置は [XDG Base Directory Specification](https://specifications.freedesktop.org/basedir-spec/latest/) に従います。

## VS Code Dev Containers に従った設計

このリポジトリは [VS Code Dev Containers](https://code.visualstudio.com/docs/devcontainers/containers) の dotfiles 機能に従って設計されています。
しかしながら、開発時に任意のエディタで利用できるようにするため、 Dockerfile内で明示的に利用されることを想定しています。

次のように明示的に呼び出してください:

```Dockerfile
RUN cd /home/${user_name} && \
    git clone ${dotfiles_repository} && \
    cd dotfiles && \
    git checkout ${dotfiles_commit} && \
    ./install.sh
```

サンプルとなるDockerfileは [hello-javascript/Dockerfile.dev.container](https://github.com/uraitakahito/hello-javascript/blob/7fae0a52f9b760efc5ffc8816d5ba205de2b8b31/Dockerfile.dev.container#L213-L220)にあります。

### VS Code Dev Containers機能を使う場合

`settings.json` に以下を追加してください：

```json
{
    "dotfiles.repository": "https://github.com/your-username/dotfiles",
    "dotfiles.targetPath": "~/dotfiles",
    "dotfiles.installCommand": "install.sh"
}
```

## Mac で Rust を使う（Homebrew の rustup）

今の Homebrew の `rustup`（1.29.3 で確かめた）は `rustup-init` を入れない（`brew install` の Caveats に「This formula no longer provides `rustup-init`.」と出る）。`rustup-init -y --no-modify-path …` は打たず、次のようにする。

```sh
brew install rustup
exec zsh               # 新しい shell で、config/zsh/conf.d/05-platform.zsh が /opt/homebrew/opt/rustup/bin を PATH の先に置く
rustup default stable  # 既定の toolchain を入れる
```

- `rustup` は keg-only なので、PATH は brew でなく上の zsh の設定が足す。設定は folder が在る時だけ足すので、`brew install rustup` の後は新しい shell を開く。
- 既定の toolchain を持たない（`--default-toolchain none` の）形にしたい時は、`rustup default stable` を打たない。`rust-toolchain.toml` のある repo の中で `cargo` を打てば、その版が入って使われる。
- `cargo install` で入れた道具は `~/.cargo/bin` に入る（同じ設定が PATH に足す）。この folder も在る時だけ足すので、初めての `cargo install` の後も新しい shell を開く。

## Codex CLI の置き場

Codex CLI の設定・login・履歴の置き場（`CODEX_HOME`）は、`config/zsh/conf.d/03-codex.zsh` が `~/.config/codex` に決める（Claude Code の `CLAUDE_CONFIG_DIR` を決める `02-claude.zsh` と同じ式。先に `CODEX_HOME` が在ればその値、`XDG_CONFIG_HOME` が在ればその下）。folder が無ければ、同じ file が権限 700 で作る（Codex は、名指された folder が無いと誤りで止まり、自分では作らない）。

- login は置き場ごとに別。初めての Mac では、新しい shell で `codex login` を打つ。
- `config.toml` は dotfiles で持たない（Codex が自分で書き換え、Mac ごとの絶対 path が入るため）。前の置き場 `~/.codex` の設定を持っていく時は、手で `cp ~/.codex/config.toml ~/.config/codex/` と写す。
- zsh を通らずに起きる物（Finder・Dock から起こす app、エディタの拡張）には、この変数は届かない。
