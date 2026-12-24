# 女装ハッテン場からの脱出（仮）

> そろそろ帰ろうと思った。ただ、それだけだった。

![夜桜の下を歩く主人公と、街灯の下のベンチ。Godotの実行画面](docs/screens/park.webp)

古いサロンのカーテンを開けると、そこは夜桜の公園だった。靴音が二人分に増える。背後を見たとき、目の前の扉が闇に沈む。

Godot 4.8 stable / GDScript / 2D Compatibility / 1280 × 720。横画面で遊ぶ、約4分のワンボタンホラー。登場人物は全員成人です。局所的な明滅、突然の接近や物音、短い画面の揺れを含みます。音量を控えめにしてから始めてください。

## 遊び方

**押している間、足を止めて振り向きます。離すと前を向いて歩きます。**

![小画面の Web 版で、歩行中に止まり、顔から順に振り向いて復帰する様子](docs/screens/mobile.webp)

画面のどこかをタッチするか、左クリック、スペース、Enter のどれか一つを使います。表題で一度押して離すと始まります。階段と低い通路では主人公が自分で体勢を変えます。

- 体が止まった後も視線は動き続けます。止まる位置、振り向く長さ、振り向かずに進む判断が大切です。
- 捕まったら画面のヒントを読んで、もう一度押して離してください。少し手前に戻れます。
- スマートフォンでは端末を横向きにしてください。途中で画面を縦にしたり別のタブへ移ったりしたら、横画面に戻して一度押すと再開できます。
- 制限時間はありません。最後の選択によって結末が変わります。再開地点はその回のプレイ中だけ有効です。

| サロン | 名画座 |
| --- | --- |
| ![サロンの洗面台と古いブラウン管](docs/screens/salon.webp) | ![赤い背もたれの陰で光が通り過ぎるのを待つ](docs/screens/cover.webp) |

## 配布版を遊ぶ

配布物は別添です。リポジトリを取得した場合は次の「Godot から起動する」へ進んでください。

| ファイル | 手順 |
| --- | --- |
| Hatten-web.zip | 展開した Hatten-web フォルダで `python3 play_web.py` を実行。Windows は `py play_web.py`。WebGL 2 対応ブラウザで開きます。 |
| Hatten.html | ゲームを内蔵した単体 HTML です。WebGL 2 と DecompressionStream が使えるブラウザ向けです。直接開けない場合は上の ZIP の手順を使ってください。 |
| Hatten-linux.zip | Linux x86-64 で展開し、`chmod +x Hatten.x86_64` を実行してから `./Hatten.x86_64` を起動します。 |
| Hatten-source.zip | 同じ版のソースと加工済みの絵・音、文書、テストが入っています。 |
| Hatten-originals.zip | 原画や音源から再加工する人向けです。実行、通常の編集、書き出しには不要です。 |

起動ツールは Python 標準ライブラリを使い、その PC だけからアクセスできる 127.0.0.1 で動作します。終了は Ctrl+C。別の端末からはこの URL に接続できません。

スマートフォンの実機で確認するときは、端末内で Web 版のファイルを開けるローカル HTTP サーバーを使用します。Android の開発環境がある場合は、USB デバッグを許可した自分の端末を接続して、PC で `python3 play_web.py --port 8765 --no-browser` を実行します。別の端末ウィンドウで `adb reverse tcp:8765 tcp:8765` を実行すると、端末の Chrome から `http://127.0.0.1:8765/` を開けます。終了後は `adb reverse --remove tcp:8765` で接続を解除します。実機でのこの手順は未検証です。

## Godot から起動する

Godot 4.8 stable 標準版で [game/project.godot](game/project.godot) をインポートし、読み込みが終わったら F5 でプロジェクトを実行します。初回インポートには時間がかかります。

コマンドはこの README がある場所から実行します。

```sh
godot --headless --path game --import
godot --path game
```

## ローカルで書き出す

Godot と同じ版のエクスポートテンプレートを導入します。Web 版はスレッドなしの WebGL 2、Linux 版は PCK を埋め込んだ x86-64 実行ファイルです。

```sh
mkdir -p build/web build/linux
godot --headless --path game --export-release Web "$PWD/build/web/index.html"
godot --headless --path game --export-release Linux "$PWD/build/linux/Hatten.x86_64"
python3 tools/play_web.py --dir build/web
```

Web 版は書き出したファイル群を同じディレクトリに置いて HTTP で開きます。Ctrl+C で終了した後、必要なら配布用ファイルを作れます。Python 3.12 で検査しています。

```sh
python3 tools/offline.py build/web build/Hatten.html
python3 tools/package_build.py build outputs
python3 qa/distribution.py outputs
```

## テスト

```sh
python3 qa/check.py --import-project --log outputs/checks.txt
```

1回目の起動、足の接地、途中で離したときの復帰、危険の判定とリトライ、再開を含むプレイ時間、二つの結末を調べます。補助コードは game の外にあり、エクスポートには入りません。描画試験、録画、ブラウザの通し試験、測定結果は [検証手順と結果](docs/TESTS.md) にあります。

## 制作を続ける

| 文書 | 内容 |
| --- | --- |
| [AGENTS.md](AGENTS.md) | 再開前に読むこと、変更時の検査 |
| [DESIGN.md](DESIGN.md) | 順路、演技、視界、各事件の判定と分岐。攻略情報を含みます。 |
| [ASSETS.md](ASSETS.md) | 原画、効果音、加工ツール、フォントの再生成 |
| [PROGRESS.md](PROGRESS.md) | 開発の経緯、観察した問題と修正内容 |
| [ROADMAP.md](ROADMAP.md) | フェーズ別の復元地点と今後の実機確認 |
| [KNOWN_ISSUES.md](KNOWN_ISSUES.md) | 資料の版、対応環境、残る制約 |
| [検証手順と結果](docs/TESTS.md) | ローカルでの追試と計測条件 |

このプロジェクトは非公開です。Godot と同梱ライブラリの表記は [GODOT.txt](licenses/GODOT.txt)、フォントのライセンスは [OFL.txt](licenses/OFL.txt) にあります。
