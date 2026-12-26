# 改訂版の検証手順

## V17.0　メニュー

`godot --headless --path game --script "$PWD/qa/menu.gd"` は `qa/check.py` にも含まれる。実画面では、映画館で着席中に一時停止し、別の章へ移ってから「中断した本編に戻る」を選ぶ。再開操作が離席にならず、鑑賞時間と鍵の状態を保つことを確認する。未発見の回想は副題も伏せる。

## V16　統合後の確認

下記の看板と終電の撮影に加え、`qa/gallery.gd -- --selected --jpg` でタイトルから光までの画面と再挑戦を確認する。車体の切り替えは `qa/train_shots.gd` で BOARD と ARRIVE の各 0146、0154 を見比べる。宿業台の sent_0069 には友人の一通目だけ、sent_0166 には二通目も出る。単独の既読表示は出ない。

```sh
TEST_OUT=/tmp/v16-gallery godot --path game --audio-driver Dummy --script "$PWD/qa/gallery.gd" -- --selected --jpg
godot --path game --fixed-fps 20 --write-movie /tmp/v16-train.avi --script "$PWD/qa/movie.gd" -- --section 24522 28280
```

## V15　副題とリトライ

`python3 qa/subtitles.py` で各原因に固有の副題があること、台本との一致、両書体の文字を検査する。描画環境では以下で[初回](after/subtitles.jpg)と既読を見比べる。

```sh
TEST_OUT=/tmp/titles godot --path game --audio-driver Dummy --script "$PWD/qa/after_shots.gd" -- --titles
TEST_OUT=/tmp/titles-again godot --path game --audio-driver Dummy --script "$PWD/qa/after_shots.gd" -- --titles --repeat
godot --headless --path game --script "$PWD/qa/after_input.gd"
```

`title_085`、`title_116`、`title_145` は筆の開始から0.85、1.16、1.45秒の画面。`retry` は既読時のみヒントの出現を待つ。`wake_bar` で題字が残っていないことも確認する。

## V14　乗り場と YELLOW CAB

- `qa/glances.gd` で返信から長押しを続ける通過、受付の最初・中央・最後のタップ、スマホ、音の順序、鍵と周回の保持を確認する。`qa/after_input.gd` はスキップとリトライ、`qa/learning.gd` は9種類の連続失敗後に光まで進む。
- `TEST_OUT=/tmp/cab-shots godot --path game --audio-driver Dummy --script "$PWD/qa/after_shots.gd" -- --only cab` で乗車前から題字後までを採取。通過側は V13 の手順で stop4840、stop5010、x28270、x29170 を確認する。
- `godot --path game --fixed-fps 30 --write-movie /tmp/cab.avi --script "$PWD/qa/after_reel.gd" -- cab` で乗車と走行を録画。Web 全失敗の再生手順は V12 と共通で、現在は9回リトライする。

## V13　宿業台

- Godot 4.8 で godot --headless --path game --script "$PWD/qa/glances.gd"。時計の短押しと長押し、二夜の独白、押しっぱなしで送信されないこと、返信待ちと圏外での通知開封を確認。qa/windows.gd は車内からの長押し持ち越し、qa/run.gd は結末と再挑戦、qa/dream.gd は二夜分を確認。
- 描画環境で TEST_OUT=/tmp/night1 godot --path game --audio-driver Dummy --script "$PWD/qa/train_shots.gd" -- --jpg --sustain を実行。次は出力先を /tmp/night2、引数を --jpg --again --tap に切り替える。watch_0084、friend_0685、stop5010、x29910、x30145 を見比べる。

## 店名と公園名

描画を有効にして `TEST_OUT="$PWD/outputs/venues" godot --path game --audio-driver Dummy --script "$PWD/qa/venue_shots.gd"` を実行する。通常の操作で開幕から鏡台まで進み、9枚と frames.tsv を保存する。ROSE のネオンと催し、第二曙ビルの案内、弁天沼公園の門柱と案内図、新宿タイヨー劇場の窓口、ホテル白鳥苑の客室パネルとエレベーター前、すみれの部屋の鏡台を目視する。

## V12　ゲームオーバーと目覚め

リポジトリのルートから Godot 4.8 で実行。入力検査は本編と別のメモリ上の既読を使う。後半2行は描画可能な環境が必要。動画は各場面の直前まで通常の入力を早送りする。

```sh
godot --headless --path game --script "$PWD/qa/after_input.gd"
godot --headless --path game --script "$PWD/qa/learning.gd"
TEST_OUT=/tmp/after godot --path game --audio-driver Dummy --script "$PWD/qa/after_shots.gd"
godot --path game --audio-driver Dummy --fixed-fps 20 --write-movie /tmp/after.avi --script "$PWD/qa/after_reel.gd" -- bench gaze late early row room glass hands wake
```

画面採取は末尾に `-- --only room` を付ければホテルに絞れる。動画でウィッグを落とした後の失敗も見る場合は `hands` と `wake` の間に `short` を追加。Web は既存の `python3 qa/web_replay.py --build build/web --out outputs/after --mobile --failures` で8回のリトライを経て光まで通す。

## V11　振り向く理由と声の位置

qa/check.py に qa/glances.gd を含めた。最長間隔は通常の鍵ルートで、押していない間を解放から次の押下まで数え、最後は追跡開始で区切る。操作指示待ちの放置記録とは区別する。既存の比較用画像は保持。失敗時は目覚めの顔と現行のすみれを別々に確認する。

```sh
godot --headless --path game --script "$PWD/qa/glances.gd"
TEST_OUT="$PWD/outputs/looks" godot --path game --audio-driver Dummy --script "$PWD/qa/glance_shots.gd" -- --jpg
python3 qa/web_replay.py --build build/web --out outputs/mobile --mobile --sustain --reseat --glances
python3 qa/web_replay.py --build build/web --out outputs/again --mobile --quick --glances
TEST_OUT="$PWD/outputs/prompts" godot --path game --audio-driver Dummy --script "$PWD/qa/gallery.gd" -- --selected --jpg
python3 qa/by_sight.py --build build/web --gallery outputs/prompts --out outputs/visible
```

--glances はブランコ、マネキン、ランドリー、靴音を確認。台詞はそのフレームの WebGL 出力を直接保存する。qa/glance_shots.gd の --clip は20fpsで五場面の抜粋を出す。既定の経路でのみ使う。

アニメーション改修版と演出強化版の結果は [開発記録](../PROGRESS.md)、旧版の結果は [VERIFICATION.md](VERIFICATION.md)、残る問題は [KNOWN_ISSUES.md](../KNOWN_ISSUES.md)。ここでは新しい作業コピーから同じ条件を作る。各コマンドはリポジトリのルートで実行する。生成先には空のフォルダーを選ぶ。旧7区間の試験は [過去の記録](legacy/TESTS.md) に保管している。

## 映画館と扉の再確認

初回読み込み後、表示と音のある実行環境で以下を使う。静止画は着席と走り出しから各ルートを独立に確認する。録画では三回のプレイの間の道中を早送りし、映画の記憶と鍵の有無を実際の押下時間で作る。通しプレイは第5節の Web 試験を使う。

```sh
mkdir -p outputs
TEST_OUT="$PWD/outputs/key" godot --path game --script "$PWD/qa/keyshots.gd" -- --jpg
godot --path game --write-movie "$PWD/outputs/reel.avi" --disable-vsync --fixed-fps 30 --script "$PWD/qa/key_reel.gd"
```

## 1　環境と初回読み込み

Godot 4.8 stable 標準版と、同じ版の Web・Linux 用エクスポートテンプレートを使う。動作検査の Python は3.12.14。ヘッドレスの基本検査は標準ライブラリのみ。字幕は fontTools、画像は Pillow、信号と画面の比較は NumPy、ブラウザは Playwright 1.62、QR 読取りは libzbar を使った。制作素材から再加工する場合は [ASSETS.md](../ASSETS.md) 参照。

```sh
godot --version
python3 qa/check.py --import-project --log outputs/checks.txt
python3 qa/subtitles.py
```

- 初回インポート、ゲーム起動、AnimationPlayer の動作確認、WebP 復号、平地・階段・低姿勢、短押し・中断・再入力、敷居・ノブ・バッグ、ベンチと追手の判定、入力、全シナリオ、リトライ、低い描画頻度を順に試す。失敗・スクリプトエラー・リークで異常終了する。
- `qa/windows.gd` は判定の1コマ前後で、個室、早出、即退席、男の在席、不在の開始・終了、退出中の再出現、最後の押下などを確認する。`qa/controls.gd` は検証用の操作方針で本編には含まれない。`qa/learning.gd` のヒント読みは1回2.5秒と仮定。
- 低頻度試験の `qa/cadence.gd` は60Hz の物理時計に対して入力が届く位置をずらす。実機の性能を測る試験ではない。
- `qa/subtitles.py` は [DIALOGUE.md](../DIALOGUE.md) の台詞と使用中の文字を照合する。GDScript の文言を更新した後は台詞一覧と二書体を確認。描画で最初の2行と最後の題字も見る。

## 2　実画面の撮影

画面を持つ Godot を使う。Linux でデスクトップがない場合は Xvfb と Mesa llvmpipe を組み合わせる。例として別端末で `Xvfb :96 -screen 0 1800x1024x24 -nolisten tcp -noreset` を起動し、空いている同じ番号を `export DISPLAY=:96 LIBGL_ALWAYS_SOFTWARE=1` で指定する。この制作環境では `source /workspace/tools/env` 後、必要なら `/workspace/tools/x/usr/bin/Xvfb` を使う。ブラウザと録画を同一画面で競合させない。

```sh
mkdir -p outputs
TEST_OUT="$PWD/outputs/gallery" godot --path game --audio-driver Dummy --disable-vsync --script "$PWD/qa/gallery.gd" -- --jpg
TEST_OUT="$PWD/outputs/prints" godot --path game --audio-driver Dummy --disable-vsync --script "$PWD/qa/gallery.gd" -- --selected
TEST_OUT="$PWD/outputs/changes" godot --path game --audio-driver Dummy --disable-vsync --script "$PWD/qa/changes.gd" -- --jpg
TEST_OUT="$PWD/outputs/cover" godot --path game --audio-driver Dummy --disable-vsync --script "$PWD/qa/occlusion.gd"
```

| 別途確認する動作 | `--script` で指定するもの | 引数例 |
|---|---|---|
| 4衣装の連続コマ、骨、階段 | qa/actor.gd | `-- --wardrobe --video --long`、`-- --ik --stairs` |
| 12通りの歩相で停止 | qa/stance.gd | なし |
| 姿勢の比較台 | qa/rehearsal.gd | なし |
| 3地点から座る、即退席 | qa/changes.gd | `-- --sitting --jpg` |
| 間合いの違う振り向き | qa/first_step.gd | `-- --jpg` |
| ノブと出入り | qa/thresholds.gd | `-- --jpg` |
| サロンの手元 | qa/vanity.gd | `-- --jpg` |

テストごとに `TEST_OUT` を変える。通しの [frames.tsv](revision/frames.tsv) と別撮りの [details.tsv](revision/details.tsv) の列は、通し番号、採取名、進行位置、プレイ秒、衣装、動作、台詞、操作案内、動作開始からの秒。衣装は0私服、1セーラー、2スーツ、3ローブ。ファイル名の数字は採取目標で、実測には表の値を使う。

`qa/occlusion.gd` は同じポーズ・時刻で主人公だけを非表示にした画像と比較する。隠れたコマの差分が0、前後に見えるコマは180画素より多いことを確認。個室では入口3地点で最初の靴と次の靴の切替コマ自体も確認する。[画素数の記録](revision/occlusion.tsv) を参照。

## 3　通し録画、短編と音

専用のディスプレイで本編の入力・描画・音を実行する。録画中のフォーカス喪失は検査失敗にする。録画に約900 MB の空きが必要。FFmpeg と ffprobe を使う。アニメーション改修版は開始から光まで272.13秒、前後を含めて8,427コマ（280.90秒）。カット位置は今回の30 fps の既定ルート用で、判定や尺を変えた場合は時刻を測り直す。

```sh
godot --path game --write-movie "$PWD/outputs/night.avi" --disable-vsync --fixed-fps 30 --script "$PWD/qa/movie.gd"
python3 qa/levels.py outputs/night.avi --whole
python3 tools/films.py outputs/night.avi outputs
python3 tools/preview.py outputs/night.avi outputs/Cruising-preview.mp4
python3 qa/levels.py outputs/Cruising-playthrough.mp4 --whole
python3 qa/levels.py outputs/Cruising-salon.mp4
python3 qa/levels.py outputs/Cruising-preview.mp4
```

動画は本編の音のまま。ダイジェストでは切り替わりの短いフェードを使う。開始画面が無音、左右に環境音があり、黒い道には弱い足音、手が去った後には呼吸が残ることを数値と試聴で見る。改修版の結果は [PROGRESS](../PROGRESS.md) 冒頭。旧版の記録は [録画の時刻](revision/movie.txt)、[音量](revision/levels.txt)、[MP4 変換後](revision/mp4-levels.txt)、[章と時間](revision/media.txt) を参照。

## 4　配布物の作成と別フォルダーでの起動

[README の書き出し手順](../README.md) で `build/` と `outputs/` を用意してから実行。Linux 試験は Xvfb、libX11、libXtst、xwininfo、xprop を使う。Xvfb のパスを明示するには `qa/native.py` に `--xvfb 実行ファイルのパス` を付ける。

```sh
python3 qa/distribution.py outputs
mkdir -p outputs/expanded
unzip outputs/Hatten-web.zip -d outputs/expanded
unzip outputs/Hatten-linux.zip -d outputs/expanded
chmod +x outputs/expanded/Hatten-linux/Hatten.x86_64
python3 qa/native.py outputs/expanded/Hatten-linux/Hatten.x86_64 --out outputs/native
python3 qa/phone.py outputs/expanded/Hatten-web --out outputs/phone
```

起動試験では既存のユーザーの画面に触れず、専用の X11 画面を作る。QR の検査は PC 内の接続に限定し、アドレスの選択、PC 限定の招待画面、読取後のリンクを検査する。LAN 内の実際の端末での追試は [README](../README.md) 参照。

## 5　ブラウザ

Playwright、PATH 上の Chromium、および Playwright 版 Firefox と WebKit を用意する。すべて PC 内限定の HTTP。Firefox と WebKit は Linux の仮想画面でウィンドウ表示。Chromium ではソフトウェア WebGL 2、844×390 CSS px のタッチを使用。描画と動画変換を同時に走らせると速度が大きく変わる。特に更新間隔は単独測定する。

```sh
web=outputs/expanded/Hatten-web/web
python3 qa/web_perf.py --build "$web"
python3 qa/thumb.py --build "$web" --out outputs/thumb
python3 qa/mobile_audio.py --build "$web" --out outputs/audio
python3 qa/mobile_audio.py --engine webkit --width 844 --height 390 --dpr 1 --build "$web" --out outputs/audio
python3 qa/web.py --build "$web" --mobile --start-portrait --rotate-hold --retry --out outputs/touch
python3 qa/web.py --file outputs/Hatten.html --mobile --dpr 2 --start-portrait --rotate-hold --out outputs/single
python3 qa/web.py --build "$web" --engine webkit --headed --retry --out outputs/webkit
python3 qa/web.py --build "$web" --engine firefox --headed --retry --out outputs/firefox
python3 qa/by_sight.py --build "$web" --gallery outputs/prompts --out outputs/visible
```

- `thumb.py` は幅の狭い568×320、横に長い960×412、タブレット相当の1024×768、932×430のDPR 3で、画面端から28 CSS px の位置を押す。右下でゲームを開始し、左上から長押し、対角線上を滑らせ、離す。黒帯の内外のタッチも含め、友人の呼びかけ、明暗の反転、指が移動した時の停止、歩行再開、ページの意図しないスクロールを検査する。
- `web.py` は本編の出力ファイルをそのまま使う。長押し中の縦持ち、横に戻した後の押し直し、2本指から1本だけ離す操作、別タブ、フォーカス・ページ凍結と復帰、ベンチで捕まった後の再開を画像で比較する。単体 HTML は最初の1応答を読み終えてからオフラインに切り替える。
- `by_sight.py` はゲームの内部時計・座標・入力列を使わず、表示された WebGL キャンバスの画像から次の操作を決める。既読、扉、赤い服、食事、部屋の提案、時計、帰り道の通知に反応し、赤い服と時計は振り返った時の独白まで待つ。公園では顔を上げた男、路面に落ちた携帯、追手への独白を使う。個室の足元、映写面の金色の鍵、ベッド上の姿、姿見の2周目、終幕の手と題字、雨の店先に揃った靴と再スタート後のバーも確認する。各入力には検出後の待ち時間があり、画像の取得、ブラウザへの配送や描画の遅れも加わる。ここでの秒数は実経過時間。照合画像は同じ版で `qa/gallery.gd -- --selected --jpg` を使って生成する。失敗時は検出候補と最終画面を保管する。端末、負荷、描画設定で成否が変わり得る。
- `mobile_audio.py` はスマホ相当の Chromium と WebKit で既存のゲームの音を観測する。一般の HTTP では予約ドメイン night.test 宛てのページ要求をブラウザ内で受け止め、展開したファイルを渡す。PC 用の試験は出力内の AudioWorklet が独立してモジュールを読むため、127.0.0.1 のサーバーを使う。音声出力直前のノードに AnalyserNode を並列で接続し、開始画面1.4秒とタップ後7.2秒を観測する。観測にマイクや新しい音源は使わない。一般の HTTP での動作はブラウザとそのバージョンに依存する。
- `web_perf.py` は起動してからバーで8.5秒の `requestAnimationFrame` 間隔を測る。ゲームの固有 fps やスマホの実測 fps の代用にはしない。

### 別の作業コピーから出力した Web と照合

新規ソースを別フォルダーに展開し、初回インポートと Web 書き出しを行う。検証ログは画像や音を含まない。比較の両側とも本作を Godot 4.8 stable で作ったものを使う。

```sh
python3 qa/compare_web.py outputs/expanded/Hatten-web/web build/web
```

配布物の Web 9ファイルを比較する。HTML に書かれた容量の数字は、対応する PCK の実サイズと一致していることを先に検査する。通常のファイルと展開した各項目はバイト比較。唯一のルートノードに Godot が自動付与する番号、UID の並び、Keep にした背景の過去の登録だけを区別する。ステージでは WebP をファイル名から読み、UID を参照しない。背景そのものに1バイトでも違いがあれば失敗する。変更点があるときは配布版と作業中のどちらに変更を含めるかを調べる。

### 進行を揃えた再生

```sh
python3 qa/web_replay.py --build "$web" --poses --out outputs/poses
python3 qa/web_replay.py --build "$web" --mobile --out outputs/long
python3 qa/web_replay.py --build "$web" --mobile --sustain --out outputs/train-web
python3 qa/web_replay.py --build "$web" --quick --out outputs/quick
python3 qa/web_replay.py --build "$web" --mobile --failures --out outputs/failures
python3 qa/recovery.py outputs/failures --gallery outputs/gallery
python3 qa/web_replay.py --build "$web" --engine webkit --headed --out outputs/long-webkit
python3 qa/web_replay.py --build "$web" --engine firefox --headed --out outputs/long-firefox
```

この試験だけは HTML の起動引数に `--fixed-fps` を足す。WASM と PCK は配布したものを使用する。入力を事前に `qa/trace.gd` で組み、ブラウザでタッチまたはスペースを送る。10 fps 相当では描画1回に対して60Hz の物理処理6回。振り向きだけは15 fps 相当で39枚。通常経路は白地の題字を照合。`--quick` は鍵なしのため、目覚めの二つの字幕を撮影し、再び操作できる別れの場面を `docs/animation/again.webp` と照合。失敗8種のときはヒントと再開直後の16枚を独立に撮影した Godot 画像のグループと照合する。トイレの直進と早出だけは同じ場所に戻る。

WebKit では保持した描画バッファの再転送で問題があったため、`game/ui/web.html` が Apple 系の vendor で保持なしの WebGL 2 を先に確保する。試験では `preserveDrawingBuffer` の値を確認する。配布テンプレートの更新時には通常起動、入力、画像の読み戻しと終了を再確認する。

終電の窓を早くから長押しする場合は `--sustain` を付け、Webでは first_faces と x27000 を確認。最初の一秒をコマ送りで比較するには次を実行する。20fpsの記録で0079は押す直前、0083は約0.2秒後、0096は踏切の赤い光が射す直前。短押しは `--sustain` を `--tap` に差し替える。

```sh
TEST_OUT="$PWD/outputs/train" godot --path game --audio-driver Dummy --script "$PWD/qa/train_shots.gd" -- --jpg --clip --sustain
```

## 6　実画面集と企画書

原画キットの基準画像、上で撮影した映像・実画面を使う。実画面集はローカル単体 HTML。実画面付きの検証結果には pandoc、Pillow を使用。企画書は python-docx、Noto Sans CJK JP、Noto Serif CJK JP、LibreOffice を使用した。

```sh
python3 tools/review.py outputs/gallery --movie outputs/night.avi --poses outputs/poses --details outputs/changes --output outputs --reference ../Hatten-originals/hand/hatten-escape/reference --cover outputs/cover --prints outputs/prints
python3 qa/report.py outputs/Cruising-review.html --out outputs/review-test
python3 tools/verification.py outputs/failures outputs/Cruising-verification.html
python3 qa/verification.py outputs/Cruising-verification.html --out outputs/verification
python3 tools/booklet.py outputs/gallery outputs
soffice --headless --convert-to pdf --outdir outputs outputs/Cruising-plan.docx
```

`qa/report.py` は PC・縦長・横長でスクロール幅、場面送り、コマ送り、速度、再生、2枚のスライド比較、失敗と再開、全画像のデコードを検査する。`qa/verification.py` は5つの画面サイズで検証資料の全41枚を拡大表示し、矢印キーやタップによる画像の移動、ログの展開、リンクを確認する。PDF は15ページであることと、第9ページのサロン、画面、見出し・本文の対応を開いて確認する。
