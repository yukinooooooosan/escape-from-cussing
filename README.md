# 女装ハッテン場からの脱出 〜Escape from Cruising〜

**アニメーション改修版**　東京の夜、店で友人に返した手振りが、思いがけない場所で繰り返されます。[Godot で起動](#godot-で開く) ・ [変更点](PROGRESS.md) ・ [ギミックの交換](docs/ENCOUNTERS.md)

ローカルの `enhancement/character-animation` で、主人公と相手の動きを作り直しました。**今回の版は下のローカル起動手順か Godot で遊べます。** 以前の [GitHub Pages 公開版](https://yukinooooooosan.github.io/escape-from-cussing/?v=da337d7) は演出強化版 da337d7 です。

> 「もう帰っちゃうの？」

![雨の夜の行きつけの店。Godot の起動画面](docs/screens/title.webp)

いつもの店で手を振って、終電に乗って、家まで歩く。それだけのはずだった。止まっても続く足音、空いているのに埋まっていく隣の席。何度、振り向くことになるだろう。

横画面で遊ぶ日本語のワンボタン心理ホラー。**約4〜5分**。登場人物は全員成人です。暗い場面、局所的な明滅、急な物音や接近、短い揺れを含みます。最初は音量を控えめにしてください。

## 遊び方

1. 雨の店先で一度押して離します。画面のタッチ、左クリック、スペース、Enter のうち一つを使います。
2. 店で友人が呼び止めたら、**長押しして振り向き、手を振ったら離す**。主人公は自分で歩きます。
3. 途中で押している間は立ち止まり、背後を見ます。視線に少し遅れて光が動きます。個室、座席、シャワーでは同じ長押しで中に入り、離すとその場を出ます。
4. 捕まったらヒントを読んで、もう一度押して離します。少し前からやり直せます。白地に題名が出たらクリアです。

![横画面の WebGL 版から採取した振り向きと復帰の連続コマ](docs/screens/mobile.webp)

台詞送りは不要です。持ち替えや別タブへの移動で止まったら横向きに戻し、「画面を押して再開」ならタップ、「長押しで再開」なら再び長押しします。再開地点はプレイ中だけ記憶します。制限時間はありません。

| 友人との別れ | ベンチの男 |
|---|---|
| ![バーの友人に手を振る](docs/animation/farewell.jpg) | ![空振りした腕](docs/animation/bench.jpg) |
| 公園の奥の扉 | 映画館の客席 |
| ![奥へ踏み替える](docs/animation/turn.jpg) | ![席を立って視線を浴びる](docs/animation/cinema.jpg) |

![ブラウザの実画面から抜粋した振り向きと手振りの連続コマ](docs/animation/turn-mobile.webp)

## 今回の版で遊ぶ

まず `Hatten-web.zip` を使うのがおすすめです。PC では、ブラウザがローカルの HTML に対応していれば単体版 `Hatten-animation.html` も使えます。雨の店先で一度押して離すと始まります。

### PC からスマホでも試す場合

配布物の **Hatten-web.zip** を PC で丸ごと展開します。Python 3.9 以降と WebGL 2 対応ブラウザを使います。追加パッケージは不要です。下表のコマンドは展開した `Hatten-web` フォルダーで実行します。終了は起動した端末で Ctrl+C。

| 遊ぶ場所 | Windows | macOS・Linux |
|---|---|---|
| この PC | `Play-PC.cmd` または `py -3 play_web.py` | `python3 play_web.py` |
| 同じ家庭内 Wi-Fi のスマホ | `Play-Phone.cmd` または `py -3 play_web.py --phone` | `python3 play_web.py --phone` |

**スマホでは** PC と同じ信頼できる家庭内 Wi-Fi に接続し、PC に出た QR コードを読み、端末を横向きにします。遊び終わるまで PC 側のプログラムを開いておきます。接続先が複数ある場合は PC の Wi-Fi のプライベート IPv4 を選びます。ネットワークやファイアウォールによっては端末間の接続が制限されます。

通常の起動は PC 内限定です。`--phone` 指定時だけ、選択したプライベート IPv4 でゲームのファイルを配信します。QR は PC 上で作り、アドレスは起動ごとに変わります。HTTP の通信は暗号化されません。公衆 Wi-Fi や共有回線、ルーターのポート開放は避け、リンクは人に渡さないでください。スマホ実機での確認は今後の課題です。USB 接続した Android 用の手順も配布 ZIP の README.txt にあります。

### ほかの配布物

| ファイル | 用途 |
|---|---|
| Hatten-animation.html | データを内蔵した単体版。WebGL 2 と DecompressionStream に対応する PC ブラウザ向けです。直接開けない環境では上の ZIP を使ってください。 |
| Hatten-linux.zip | Linux x86-64、OpenGL 3.3 以上。展開先で `chmod +x Hatten.x86_64` の後に `./Hatten.x86_64` を実行します。 |
| Hatten-animation-source.zip | このソース、加工済み素材、テストと開発文書。Godot で開けます。 |
| Hatten-angles.zip | 追加した原画9枚。切り出し直す場合のみに必要です。 |
| Hatten-movement.mp4 | 4着の歩きと長押し・短押しを通常速度と半分の速度で確認する映像。物語の展開は含みません。 |
| Hatten-animation-comparison.mp4 | 改修前後を同じ入力で並べた比較映像。冒頭は長押しと短押しの見本で、終盤の場面も含みます。 |
| Cruising-playthrough.mp4 | ゲーム開始から結末まで、ゲーム内の音付き。 |

## Godot で開く

**Godot 4.8 stable 標準版**で [game/project.godot](game/project.godot) をインポートして F5 を押します。初回の素材読み込みが終わるまで待ってください。GDScript、2D Compatibility、1280×720 基準。ゲームの実行に Python は不要です。コマンドはこの README のある場所で実行します。

```sh
godot --headless --path game --import
godot --path game
```

### ローカルで書き出す

同じ版のエクスポートテンプレートを導入します。Web はスレッドなし、Linux は実行ファイルに PCK を埋め込む設定です。下記は POSIX シェル用です。

```sh
mkdir -p build/web build/linux
godot --headless --path game --export-release Web "$PWD/build/web/index.html"
godot --headless --path game --export-release Linux "$PWD/build/linux/Hatten.x86_64"
python3 tools/play_web.py --dir build/web
```

Ctrl+C で終了後、配布ファイルを作れます。通常の Web 出力はフォルダー一式を HTTP 経由で開きます。`index.html` 単独では動きません。

```sh
python3 tools/offline.py build/web build/Hatten.html
python3 tools/package_build.py build outputs
python3 qa/distribution.py outputs
```

`tools/package_build.py` で書き出した単体版の名前は `Hatten.html` です。今回の配布用に `Hatten-animation.html` としています。

### テストと引き継ぎ

```sh
python3 qa/check.py --import-project --log outputs/checks.txt
```

[今回の結果](PROGRESS.md) と [追試の手順](docs/TESTS.md) で、自動入力の条件と、実機で未確認の範囲を確認できます。各文書には攻略情報を含みます。

| 文書 | 内容 |
|---|---|
| [AGENTS](AGENTS.md)・[再開用プロンプト](docs/RESUME.txt) | 作業前の確認事項 |
| [DESIGN](DESIGN.md)・[DIALOGUE](DIALOGUE.md) | 順路、演技、判定と復帰、台詞の条件 |
| [ASSETS](ASSETS.md) | 原画、効果音、ライセンス、再加工手順 |
| [PROGRESS](PROGRESS.md)・[ROADMAP](ROADMAP.md) | 開発経緯と復元地点、残る試験 |
| [KNOWN_ISSUES](KNOWN_ISSUES.md) | 動作条件と制約 |

東京版のソースは [revision/tokyo](https://github.com/yukinooooooosan/escape-from-cussing/tree/revision/tokyo)、Web 公開用のファイルは [gh-pages](https://github.com/yukinooooooosan/escape-from-cussing/tree/gh-pages) にあります。Godot と同梱ライブラリの表記は [GODOT.txt](licenses/GODOT.txt)、書体は [OFL.txt](licenses/OFL.txt)、QR コードの生成用ライブラリは [QR.txt](licenses/QR.txt) に収録しています。
