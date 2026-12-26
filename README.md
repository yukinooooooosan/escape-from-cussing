# 女装ハッテン場からの脱出 〜Escape from Cruising〜

## V17.0　公開版

**[GitHub Pages で遊ぶ](https://yukinooooooosan.github.io/escape-from-cussing/?v=26af5c4-cedba786ada7)**　スマートフォンは横向きで。 [遊び方](#遊び方)

- **一時停止**　プレイ中は右上の Ⅱ か Esc / P で止められます。タイトルへ戻っても同じページを開いている間は「つづきから」で再開できます。
- **チャプター選択**　タイトルと一時停止から、到達した章を選べます。全12章、左右の矢印かスワイプで切り替えます。寄り道を終えたら一時停止の「中断した本編に戻る」を選んでください。
- **ゲームオーバー一覧**　タイトルから、見たことのある演出を音と副題つきで再生できます。全9種類です。

章の到達状況と発見済みの演出は同じブラウザに保存されます。ページを閉じたり再読み込みしたりすると、中断した瞬間の状態は失われます。

[看板、赤いドレス、終電から宿業台までの実画面（ネタバレあり）](docs/integration/v16.jpg)

第二曙ビルのスナック「ROSE」から、弁天沼公園と新宿タイヨー劇場を経て、ホテル白鳥苑、女装サロン「すみれの部屋」へ。看板の[撮影手順](docs/TESTS.md)と[素材一覧](ASSETS.md)を参照。過去の開発記録の画像には旧名が残っています。

全9種類のゲームオーバーで、筆文字の下に場面ごとの副題が浮かびます。[ゲーム画面の一覧（ネタバレあり）](docs/after/subtitles.jpg)

終電で目を覚ますと、そこは見覚えのない駅。歩行速度はそのまま、光にたどり着くまで約5分45秒です。Godot 4.8 で game/project.godot を開き、F5 で開始します。

駅前の[タクシー乗り場](docs/terminus/rank.jpg)に寄り道を追加しました。タップで乗車、そのまま歩けば通過します。[乗車後の画面（ネタバレあり）](docs/terminus/yellow-cab.jpg)

## R06 までの変更点

橋を含む8種類のゲームオーバーに、それぞれ短い場面が続きます。見たことのある場面ではタップでスキップし、もう一度タップでリトライできます。扉に鍵が届かなかった夜は、そのままバーで目覚めます。[実際の画面一覧（結末を含みます）](docs/after/scenes.webp)

友人に返事を聞かれたら、画面をタップして既読を確かめます。見覚えのある服や音が気になったら、画面を長押し。誰かの言葉には話者を、着信には封筒を添えました。

| 返事を待たれる | 立ち止まって振り返る |
|---|---|
| ![バーの会話と操作](docs/looks/read.webp) | ![水たまりと着信](docs/looks/wet.webp) |

**V02 の改稿**　すみれを出てからの一晩を改稿しました。ロビーで男と並んで歩くとき、指を離さずにいると、男の言い方が変わります。[台詞と分岐](DIALOGUE.md)には結末が含まれます。

**三週間と四時間**　既読がついて、もう四時間。私も、ご飯の誘いには三週間返していない。メッセージは封筒の横の呼び方で送り手を見分けられます。

**公開版の背景**　[すみれの一枚絵](docs/JOINS.md)に続き、[繁華街から帰り道までのつなぎ目](docs/PASSAGES.md)を修正しました。

**すみれの階段と映画館**　すみれの扉を抜けて、[共用階段](docs/stairs/stairs.webp)から雨の繁華街へ下ります。映画館では、立ちかけても[座り直せます](docs/reseat/return.webp)。

**振り向く選択と二周目**　東京の夜、店で友人に返した手振りが、思いがけない場所で繰り返されます。[Godot で起動](#godot-で開く) ・ [変更点](PROGRESS.md) ・ [ギミックの交換](docs/ENCOUNTERS.md)

**公開記録 R05**　V12.1 のソースは `enhancement/game-over-scenes` の 0a053fd、配信データは `gh-pages` の 87b62ab です。

> 「もう帰っちゃうの？」

![雨の夜の行きつけの店。Godot の起動画面](docs/screens/title.webp)

いつもの店で手を振って、終電に乗って、家まで歩く。それだけのはずだった。止まっても続く足音、空いているのに埋まっていく隣の席。何度、振り向くことになるだろう。

横画面で遊ぶ日本語のワンボタン心理ホラー。**1プレイの目安は約5分45秒**。登場人物は全員成人です。成人映画のポスターや親密な場面、暗い場面、局所的な明滅、急な物音や接近、短い揺れを含みます。最初は音量を控えめにしてください。

## 遊び方

1. タイトルで「はじめから」を選びます。画面のタッチ、左クリック、スペース、Enter のうち一つを使います。
2. 友人が「返事は？」と聞いたら画面を一度タップ。席を離れた後、呼び止められたら **長押しして振り向き、手を振ったら離す**。取っ手に手を伸ばしたらタップで扉を開けます。
3. 途中で押している間は立ち止まり、背後を見ます。視線に少し遅れて光が動きます。個室、座席、シャワーでは同じ長押しで中に入り、離すとその場を出ます。
4. 捕まったらヒントを読んで、もう一度押して離します。少し前からやり直せます。白地に題名が出たらクリアです。バーで目を覚ましたら、そのまま次の夜が始まります。

![横画面の WebGL 版から採取した振り向きと復帰の連続コマ](docs/screens/mobile.webp)

**二つの言葉が浮かんだら**、長押しで振り向くか、そのまま歩くかを選びます。左右の文字をタップする必要はありません。映画館では長押しで座ります。指を離してから0.5秒以内に押し直すと、上映を続けたまま座り直します。離したままなら席を立ちます。

![繁華街で浮かぶ二つの気持ち](docs/choices/astreet.webp)

会話は基本的に自動で流れます。スマホを見たり、うなずいたりするときは、画面のどこをタップしても反応します。返事を迷っていると、相手がもう一言話すこともあります。持ち替えや別タブへの移動で止まったら横向きに戻し、「画面を押して再開」ならタップ、「長押しで再開」なら再び長押しします。再開地点はプレイ中だけ記憶します。

| 友人との別れ | ベンチの男 |
|---|---|
| ![バーの友人に手を振る](docs/animation/farewell.jpg) | ![空振りした腕](docs/animation/bench.jpg) |
| 夜桜の公園 | シネマすみれの窓口 |
| ![桜の下の二人](docs/late/park.webp) | ![二本立ての看板と窓口の係員](docs/late/foyer.webp) |
| 『蜜の終電』 | 客席を見つめる目 |
| ![上映中の右手に顔を寄せる二人](docs/late/seat.webp) | ![スクリーンに映る目元](docs/late/eyes.webp) |

![ブラウザの実画面から抜粋した振り向きと手振りの連続コマ](docs/animation/turn-mobile.webp)

## 今回の版で遊ぶ

このブランチでは [Godot で開く](#godot-で開く) か、[ローカルで書き出す](#ローカルで書き出す) 手順を使います。スマホを使う場合は生成した Web 版を同じネットワークから開きます。

### PC からスマホでも試す場合

手元で試す場合は [ローカルで書き出す](#ローカルで書き出す) 手順で Web 版を用意し、PC で `python3 tools/play_web.py --dir build/web --phone` を実行します。Python 3.9 以降と WebGL 2 対応ブラウザを使います。

旧配布物の **Hatten-web.zip** で遊ぶ場合は、PC で丸ごと展開します。下表のコマンドは展開した `Hatten-web` フォルダーで実行します。終了は起動した端末で Ctrl+C。

| 遊ぶ場所 | Windows | macOS・Linux |
|---|---|---|
| この PC | `Play-PC.cmd` または `py -3 play_web.py` | `python3 play_web.py` |
| 同じ家庭内 Wi-Fi のスマホ | `Play-Phone.cmd` または `py -3 play_web.py --phone` | `python3 play_web.py --phone` |

**スマホでは** PC と同じ信頼できる家庭内 Wi-Fi に接続し、PC に出た QR コードを読み、端末を横向きにします。遊び終わるまで PC 側のプログラムを開いておきます。接続先が複数ある場合は PC の Wi-Fi のプライベート IPv4 を選びます。ネットワークやファイアウォールによっては端末間の接続が制限されます。

通常の起動は PC 内限定です。`--phone` 指定時だけ、選択したプライベート IPv4 でゲームのファイルを配信します。QR は PC 上で作り、アドレスは起動ごとに変わります。HTTP の通信は暗号化されません。公衆 Wi-Fi や共有回線、ルーターのポート開放は避け、リンクは人に渡さないでください。スマホ実機での確認は今後の課題です。USB 接続した Android 用の手順も配布 ZIP の README.txt にあります。

### 映画館と鍵を追加した旧版の配布物

| ファイル | 用途 |
|---|---|
| Hatten-key.html | データを内蔵した単体版。WebGL 2 と DecompressionStream に対応する PC ブラウザ向けです。直接開けない環境では上の ZIP を使ってください。 |
| Hatten-key-source.zip | 当時のソース、加工済み素材、テストと開発文書。Godot で開けます。 |
| Hatten-reel-art.zip | 当時追加した原画4枚と切り出し用スクリプト。ゲームには加工後の素材が入っています。 |
| Key-film.mp4 | Godot のプレイ映像の抜粋。映画館、終幕の両ルート、再開までを含みます。 |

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

`tools/package_build.py` で書き出した単体版の名前は `Hatten.html` です。今回の配布用に `Hatten-key.html` としています。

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

最新のソースは [main](https://github.com/yukinooooooosan/escape-from-cussing/tree/main)、公開版のソースは [v17.0](https://github.com/yukinooooooosan/escape-from-cussing/tree/v17.0)、Web 公開用のファイルは [gh-pages](https://github.com/yukinooooooosan/escape-from-cussing/tree/gh-pages) にあります。Godot と同梱ライブラリの表記は [GODOT.txt](licenses/GODOT.txt)、書体は [OFL.txt](licenses/OFL.txt)、QR コードの生成用ライブラリは [QR.txt](licenses/QR.txt) に収録しています。
