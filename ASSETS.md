# 素材台帳

## V17.0　メニュー

`game/art/back/menu_c.webp` は全12章のプレビュー、`menu_g.webp` は全9種の回想のサムネイル。いずれも本編を Godot で描画して各一覧の順にまとめた。回想自体は本編の描画と効果音を使う。メニューの文字を含めて明朝2書体を更新。

## V16　統合版の素材

看板4枚と `dress.png` を取り込み、乗降用の `coach.gdshader` は宿業台への移行にも使う。看板と全9種類の副題を含む文字から明朝の二書体を再生成。[16枚の実画面](docs/integration/v16.jpg)は本編の描画から採取。

## V15　失敗時の文字

副題には `game/ui/mincho.otf` を使う。新しい字を収録するため `python3 tools/typeface.py` で `inscription.otf` と合わせて再生成した。筆文字と音は既存素材。[一覧](docs/after/subtitles.jpg)は Godot の初回リトライ画面を3列に並べたもの。

## V14　YELLOW CAB

画像生成で用意した黒いタクシー `game/art/after/cab.webp` と雨の住宅街 `suburb.webp` は各2172×724、Keep で収録。車体の原寸座標に窓、ドア、ホイールの中心を合わせている。黄色はシェーダーで塗り、横顔とブラウスは主人公の既存素材を使う。走行音 `game/audio/tread.wav` は帯域別のノイズと路面の継ぎ目を合成した効果音。ドアと筆音は既存素材。

## V13　宿業台の新規素材

画像生成で用意した5点を game/art/back に WebP のまま収録。last_stop は上段が寝顔、下段が目覚め。shukugodai は駅名標と山並み、hall_night は無人の待合室、rank は閉店後の駅前とタクシー乗り場。dial は針のない文字盤。針、照明、蛾、圏外表示、地図と吹き出しはコードで描画する。旧到着駅の絵は保存。音は既存の走行音、到着ベル、扉、衣擦れなどを再配置。新規の声は作成・保存していない。

## 繁華街の女性

既存の red.png を画風の参考に画像生成した dress.png をスーツの男の隣に配置。赤いコートの red.png は薬局前とランドリーの反射に使う。タクシーへの人物の合成は外した。

## 看板と催し

| 場所 | 表示と素材 |
|---|---|
| スナック ROSE | `sumire.webp` のネオンとバラの照明。カラオケ機器は無地。`sumire.gd` の掲示は「4/26　ROSE会」。 |
| 第二曙ビル | `stairwell.webp` の縦看板と入居案内。ほかの入居者は変更なし。 |
| 弁天沼公園 | `park_b.webp` の門柱と案内図。 |
| 新宿タイヨー劇場 | `cinema_c.webp` の窓口上部。 |
| ホテル白鳥苑 | `stage.gd` の hotel_sign() で客室パネルの上に描画。 |
| すみれの部屋 | `stage.gd` の salon_name() で女装サロンの鏡台の上に描画。 |

既存の背景4枚は看板付近を部分的に画像生成で差し替え、ほかの画素を保つため可逆 WebP で保存。解像度、Keep 設定、ファイル名は維持。表示用の2書体は `tools/typeface.py` で更新する。

## V12　ゲームオーバー用の絵と音

`game/art/after/` に55点の WebP。元資料は fix/train-reflections の 1b9189f にある docs/game-over-ideas。Sakura-Toss-Godot の公園と布の軌道を park、sheet0、sheet1、cloth_frames.gd に移した。Hands-Cutin と短髪版から各22枚を抜き出し、bob と short に分けた。次の絵が必要になるまで同じテクスチャを使う。扉が消える順序は recede.gdshader で制御。

画像生成と制作した素材を組み合わせ、橋の石組み masonry、両端の灯りまで一続きの手前の欄干 front、男とスカーフ rail、映画館の客 crowd、床に残る品 items、浴室の三つの影 silhouettes、鏡の二人 twin、口紅の題字 lip を用意。浴室は男性、主人公の正面と横顔を一枚に格納。指の動きと水滴はコードで描く。客は8人の絵を13人に使い分ける。

Sound で生成し整音した効果音は game/audio/pond.wav（水泡）、silver.wav（鏡）、wax.wav（口紅）。その他は既存音を再配置。制作素材の原寸画像、動画、音声の原本は書き出しに含めない。

## V11　振り向く理由と声の位置

新規の人物画像や音源はなし。赤い服はタクシーの客、路上の二人、ランドリーの反射で同じ素材を使う。水たまり、靴、額、ウィッグ、時計の針は元の素材と描画を組み合わせ、振り向きに応じて部分的に変える。新着封筒、短い罫線、吹き出しのしっぽは Godot の描画命令。既存のラッチ、鎖、靴、ベルなどの音を位置付きで再利用した。

game/ui/mincho.otf と inscription.otf は tools/typeface.py で再抽出。docs/looks/ は Godot の実画面から作った比較用 WebP。read、door、street、wet、panel、glass は順に冒頭の返事、バーの扉、繁華街、水たまり、客室選択、洗濯機の窓。ゲーム本体には含めない。

## V10　終電の白い窓の修正

rail_crowd.webp（1536×864）は車窓Sprite2Dの主画像として1280×720に合わせる。rail_frame.webpは窓枠用。素材追加なし。window.gdshaderは群衆の絵の中央が暗いことを利用して白一色の代替画像を判別する。画像変更時はqa/train_reflections.gdで確認する。

## V09　終電の窓に浮かぶ人影

素材の追加なし。window.gdshader で rail_crowd の増加中の色倍率を固定1.23から0.85〜1.04へ変更。最終カットは1.09のまま。rail_guest の手の合成率は1以下に制限。

## V08　白い光と黒い題字

game/ui/ending.png は採用した透過黒文字ロゴを936×225に縮小。英題との間の透明部分で描画を上下に分ける。

## V07　雨の繁華街

game/art/back/front.webp は採用したB案の立ち止まった背景を1280×720に変換。旧背景は5016681に保存。game/ui/title.png は確定した白文字透過版の縮小。題字の色と口紅の筆跡は共通。

## V06　すみれの開幕と目覚め

game/art/back/sumire_bye.webp は採用した寄りの生成画。sumire_wake.webp は同じ絵から生成した目覚め差分。両方1280×720、Keep。game/audio/ice.wav は減衰する複数の振動を合成した氷とグラスの短い効果音。店内の環境音は既存の pub.ogg。

## V05　タップで窓を見る

game/art/back/rail_crowd.webp は今回生成した終電の群衆と主人公の絵。window.gdshader で周囲から順に映し、暗がりを挟んで全景に切り替える。案内の文字は既存の両書体に収録。

## V04　終電と帰り道

game/art/back/rail_frame.webp は前回生成した車窓の原画を窓枠に使用。rail_night はその夜景、rail_self と rail_gaze はつり革を握る主人公の視線差分。rail_guest は駅の cross_mask をもとにした男。いずれも画像生成で制作し、WebP で格納。鍵がある場合はゲーム内の成人主人公の公園衣装を再描画。shutters.webp は駐車場の隣の飲食店をコインランドリーに変更した背景。走行音は既存の inside.ogg を継続。

## V03　ホテルの同行者

B案のロビーと客室を参照し、成人男性の私服・白いローブと主人公の紺のスーツを画像生成。二枚のシートを透過処理し、関節の重なりを残して分割。game/art/people/escort_* は歩行、立ち止まり、背面、首、袖、腕時計のある左手。panel_* は主人公の横向き、背面、髪とバッグ。guest0〜6 は着座から立ち上がりと掴み。額にも guest1 を使用。ロビーの背景は既存の hotelhall.webp。game/audio/panel.wav は合成した短い電子音と接点ノイズ。外部録音なし。

[ロビー](docs/hotel/207.webp) ／ [客室](docs/hotel/robe.webp)

## V02　公園とホテルの人物

新規生成した成人男性のシートから背景色を抜き、人物ごとに切り分けた。game/art/people の watcher と watch_left は座る男、glance は桜の下で視線を寄こす男。escort_top、escort_front、escort_back、escort_stop はロビーの上体、両脚、立ち止まる姿。脚は歩行距離で変形する。背景・主人公の顔は従来のものを使用。衣装の丈と靴下は actor.gd で調整。

## 通知と食後のテーブル

- game/art/back/izakaya.webp はこの版のために画像生成した日本の居酒屋の食卓。1672×941、Keep。inbox.gd で光とカメラを制御。[使用画面](docs/unread/dinner.webp)
- 吹き出しと端末は図形描画。着信は既存の pulse を小さく再生。新規の外部音声、実在の連絡先、端末連携はない。mincho.otf と inscription.otf は tools/typeface.py で再構成。

## 繁華街から帰り道の境界

新規画像は使用していない。pavement.gd で既存背景の舗装を切り出し、bridge.png の下端を地面に沿わせる。以前の橋に重ねていた tread.png は原本を残し、Web と Linux への出力を除外。客席は seat.png、トイレの角は partition.png、出入口の陰影は grad.png と glow.png を共用する。

## ROSEの横長背景

`game/art/back/sumire.webp` は従来の店内と出口を参照して画像生成で新規制作した 2172×724 の一枚絵。旧版は WebP 品質94。看板の改訂後は可逆 WebP を Keep で読み込む。旧 bar.webp、foyer.webp は比較用に保存し、Web と Linux の出力から除外。掲示板の予定は sumire.gd で描き、tools/typeface.py で両書体に「会」を追加した。

## 第二曙ビルの共用階段

- `game/art/back/stairwell.webp` は本作用に画像生成した雑居ビルの踊り場と階段。原画 exec-73ccaeac-f2e7-4007-8d7d-f22c2336fc8f.png を1536×1024の WebP に変換し Keep で使用。`stairwell.gd` の U/V は原画上の段の位置、X/Y は靴が接する描画位置。店内、開閉する扉、照明、街路は別に描画。
- 既存のヒール音を105ミリ秒遅らせて小さく鳴らし、階段室の反響を表現。環境音は pub、hall、night を使用。

## 選択と二周目

- `game/audio/nextdoor.wav` はこの作品向けに Sound で生成した短い笑い声をモノラルに編集したもの。公園で通過した場合のホテルで一度だけ鳴る。元の生成データは配布しない。
- 二周目の公園は既存の `park_duet.png` に `shade_mask.png` と `short3.png` を重ねる。ホテルの額、映画館の男の顔、電車の座席は本編の素材を再利用した。上映の乱れは投影中の画面から作る。
- 独白と選択肢に合わせて両書体を更新。収録文字は `qa/subtitles.py` で照合する。

## 新宿タイヨー劇場の深夜興行

`game/art/late/` は本作向けに画像生成した架空の映画広告と劇中映像。実在の映画や俳優の素材は使っていない。`train.png` は『蜜の終電』初稿、`call.png`・`rates.png`・`night.png` は三連の印刷物（exec-f7355a02）から分割。上映用の `film.png` は exec-ae05ae19 の上2カットを832px角に縮小。下段の鍵の絵は含めない。5枚ともミップマップあり、Godot圧縮品質0.89。係員は既存の振り向き姿、煙と電球は描画命令で重ねている。

## 公園の二人

`game/art/park_duet.png` は公園用の初稿をもとに、この作品用に描き直した透過素材。1024×1536に二人の全身、上腕と前腕、指の開き方3種を配置した。元データは exec-80442eac。ゲーム側の `park_duet.gd` が領域を切り替えて描画する。ポスターは含まない。

## 映画館と終幕

- `game/art/reel/` の17点はこの作品用に生成した原画4枚から加工。透明な衣装・髪・鍵のシート、成人の観客8人のシート、劇場正面、逃走時の扉の順。原画名の先頭は順に exec-a38709b1、exec-ffd79f32、exec-51f60ec7、exec-bdf404e3。`tools/cinema_assets.sh` にこの順で渡す。実行に必要な加工後の素材は同梱済み。
- 映画の冒頭は今のプレイ中の身振りを再描画。カメラや端末の画面収録は使わない。扉と鍵は映画と終幕で共用。鍵の音、椅子、ノブ、衣擦れ、雑踏は既存の効果音。台詞は字幕。`tools/typeface.py` で新しい台詞の字形を両書体に追加。

## アニメーション改修版

B案の顔、既存の衣装、背景、音源を維持。追加の原画はこの作品向けに画像生成した透過 PNG 9枚。ImageMagick で切り分け、靴・肩・指先の基準位置を実際の描画に合わせた。本編で使う38枚と Godot の取り込み設定はソースに含めた。追加の仮絵はない。

| 別添の原画 | 出力先と用途 |
|---|---|
| `turn.png`, `back.png` | `art/actor/` のパンプス、ローファー、スリッパの向き、背中と後ろ髪 |
| `hands.png` | 同じく `brush`, `cheek`, `brace`, `clutch`, `curl`, `break_fall` の手 |
| `bough.png` | `art/props/bough.png`、公園の低い桜の枝 |
| `reader.png`, `watch.png` | `art/people/` の `reach8–11` と `watch1–3` |
| `caller.png`, `stepper.png`, `guest.png` | 同じく `hawk3–6`, `rise4–7`, `guest3–6` |

切り出しを変更する場合は別添 `Hatten-angles.zip` を展開し、リポジトリの作業用コピーで `bash tools/angles.sh /path/to/angles` を実行する。既存の加工済み PNG に上書きする。通常の編集と実行には不要。以前の版の一括再生成を走らせる前には今回の追加分を保全する。

演出強化版は東京版の人物・背景・効果音を再利用。劇中映画は `projection.gd` が現在のプレイの関節座標から描く。鏡、車窓、帰り道の分身にも同じ主人公のパーツを使う。新しい字幕を2書体に収録した。

## 東京版を再加工する場合

東京版の絵だけなら、作業用コピーで `python3 tools/tokyo.py ../Hatten-originals/tokyo` を実行する。通常の実行には素材集は不要。各原画の分割、扉と手が重なる座標への補正、画面内の表示、色調、切り抜き、表情、橋の段の間隔はこのスクリプトにまとめた。元の PNG は変更しない。B案の左の全身像が通常の横顔、右の大きな顔が斜め顔と映画の最初のカット。衣装と関節は従来の人形を継続使用。東京版の[再生成検査](docs/tokyo/materials.txt)で全248点が一致した。

## 使うファイルと保管場所

ゲームの実行に必要な絵、音、書体はすべて `game/` に収録した。外部の画像サーバーや素材サービスへアクセスしない。別添の **Tokyo-originals.zip** は制作素材の再加工用。展開後のフォルダー名はツールとの互換性のため `Hatten-originals` になっている。

| 出所 | 別添の場所 | 内容 |
|---|---|---|
| 引き継ぎ資料 | hand/hatten-escape/reference/ | salon.png、park.png。いずれも画像を開いて比較した。提供された公園の絵からベンチ、赤い椅子、手前の木と枝、木目も加工した |
| 東京版の原画14点 | tokyo/ | B案、追加の表情と短髪、すみれと繁華街、各区間の背景、劇中映画、歩道橋。加工は tools/tokyo.py |
| 画像生成で制作した原画36点 | 直下の PNG | 前の版で制作した顔、衣装、四肢、ベンチの男、追手、サロン、夜桜、映画館など。旧版用の絵も保管 |
| 画像生成で制作した追加原画36点 | revision/art/ | 16枚の背景原画、私服とスーツの座り姿、ローブ、短い髪の各方向、振る手、ウィッグ、街の人、観客、駅の人物、通過する男、映写用の絵、扉と橋など |
| Sound の効果音・環境音16本 | sound/ | 靴音、背後の足音、金具、布、ベル、鎖、室内、公園、映写機などの WAV |
| Sound の追加素材10本 | revision/sound/ | 椅子、吐息、車内、鍵、夜道、通過音、ホーム、店内、水音、走る音の WAV |

音楽は使用していない。台詞・内面とタイトルコールは文字。音は既存の生成素材から切り出し、つなぎ、音量と再生速度を調整した。人物と舞台は本作用に制作。引き継ぎ資料や制作原画を無断で再配布しない。

## 加工した素材

| 場所 | 本編での使い方 | 加工手順 |
|---|---|---|
| game/art/actor/ | 左右別の横顔を含む7角度、まばたき、表情、短髪、肘と手指、靴底、布、バッグ、座位と疾走の差分 | tools/cutouts.py、expressions.py、wardrobe.py、night_art.py |
| game/art/people/ | バーの友人、ナンパの男、追手、通りすがり、ベンチの男の姿勢、映画館で移る男と観客、ベッドの客、終幕の手 | stage_art.py、night_art.py |
| game/art/back/ | 背景など41枚の WebP を保管。旧版の未使用分も含む。東京版は店先、25区画、車体の計27枚を使用 | stage_art.py、night_art.py、plates.gd |
| game/art/props/ | 幹、桜、ベンチ、戸とノブ、鏡、橋、カーテン、スクリーン、座席、タクシー、釣り革、霧と光の濃度マスク | stage_art.py、night_art.py |
| game/audio/ | 効果音26本の WAV と環境音9本の Ogg を保管。改訂版で使う環境音は8本。旧版の dawn.ogg は書き出し対象外 | foley.py、sound.gd |
| game/ui/ | 鍵のアイコン、明朝体2種、Web の読み込み・横向き案内 | ImageMagick、typeface.py、web.html |

左右に対応する手足や袖を個別に切り、端の色を延長し、テクスチャを貼ったメッシュに沿わせた。ゲーム内の動作は GDScript で支持足、膝、重心、目、顎、肩、腕の順に組み、髪と服は遅れを別に持つ。4衣装は私服、セーラー服、スーツ、白いローブ。キャラクターの高さは通常およそ画面の53%、足線は下端から約14%。背景に対する輪郭と足元の光は [実画面](docs/screens/) で確認できる。

## 仮素材と旧版の区別

- 稼働中の本編に仮の絵やデバッグ用グリッドはない。姿勢検査の骨、基準線、無地の床は `qa/` のみ。画像生成由来の看板の細かな文字には不鮮明な箇所がある。進行判断に必要な文字はゲーム内で組んだ。
- 古い衣装と結末、部屋などは再加工と履歴のためソースに残した。両方の出力で `game/export_presets.cfg` の除外フィルターを適用する。ロッカーの絵に使う素材まで外さないよう、変更時はサロンと映画館の実画面も確認する。
- 背景だけはインポート設定を Keep とし、両プリセットで `art/back/*.webp` を明示的に含める。`plates.gd` が必要になったときに復号する。`stage.gd` はカメラの前後にある最大4区画を保持する。

## 再加工

**作業中の変更を保存して、別の作業用コピーで行う。** `tools/rebuild.py` は加工済み素材を上書きする。再現性だけを確かめたい場合、最初のコマンドは一時フォルダーを使い、手元の素材に書き込まない。

```sh
python3 qa/materials.py ../Hatten-originals
```

一式を作り直す場合は次を使う。

```sh
python3 tools/rebuild.py ../Hatten-originals
godot --headless --path game --import
python3 qa/check.py
python3 qa/subtitles.py
```

- 検証環境は Linux、Python 3.12.14、Pillow 12.3.0、NumPy 2.3.5、SciPy 1.17.0、fontTools 4.61.1、FFmpeg 7.1.5、ImageMagick 7.1.1。Noto Serif CJK JP の Regular、Bold と Noto Sans CJK JP の Regular を使う。標準は `/usr/share/fonts/opentype/noto`。再生成・照合ツールの `--fonts` で TTC の場所を変更できる。
- 音を変えない場合は `tools/rebuild.py` に `--skip-audio` を付ける。音だけの再加工は `python3 tools/foley.py ../Hatten-originals/sound` と `python3 tools/foley.py ../Hatten-originals/revision/sound --cruising`。Ogg のストリーム番号は作成ごとに変わるためデコード後の32ビット浮動小数点 PCM を照合する。[照合記録](docs/revision/materials.txt) は東京版の前に行った全245点の照合。
- 台詞の変更時は `python3 tools/typeface.py` で両書体を作り直し、missing が空であることを確認する。`game/scripts/**/*.gd` から文字を収集。外部に文章を移したら収集対象と `qa/subtitles.py` も更新する。[文字照合](docs/revision/subtitles.txt) も参照。

## ライセンス

- [GODOT.txt](licenses/GODOT.txt) に Godot と同梱ライブラリの表記を保存した。使用版を変更したら `tools/notices.gd` で更新する。
- [OFL.txt](licenses/OFL.txt) は Noto Serif CJK JP のライセンス。使用字に絞り、書体名を Rouge JP に変更して収録した。
- [QR.txt](licenses/QR.txt) は ReportLab 由来の QR エンコーダーの著作権表示と条件。PC で QR コードを作るため `tools/vendor/` に必要な部分を同梱した。起動時のライブラリ取得は不要。
- 書き出した ZIP には `licenses/` を同梱する。ゲーム、原画、基準画の利用権と、上記のエンジンや書体のライセンスは個別に扱う。
