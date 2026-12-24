# 素材台帳

基準は提供 ZIP 内の reference/salon.png と reference/park.png。成人主人公の足線は画面高の 86.4%、身長は約 53%。絵と判定を分ける。原画は未加工のまま開発用ディレクトリに保管し、ゲームには加工済みのレイヤーのみを入れる。

- 画像生成で制作した原画は背景・表題・結末の23点と人物・衣装・小道具・映写用などの13点。基準画を参照して作成し、画面ごとに検品した。原画は静止画で、動作はコードとリグで制作。
- 音は Sound で生成した非音楽の環境音と効果音を使用。
- 試験画面は qa/actor.gd の比較用背景のみ。本編の円と文字は撤去。

## 主人公

画像生成で原画 heads、paperdoll、arms を用意。tools/cutouts.py で輪郭を抽出し、接線の色を内側から延長、まぶたのレタッチ、脚用 UV 素材への加工を行った。game/art/actor/ に PNG とインポート設定を収録。左右の横顔は別々の絵。追加の expressions と tools/expressions.py で左斜めの中間姿勢、まぶた、驚き、笑う鏡像を仕上げ、計 7 角度を使う。表情、腰、腕の前後関係と靴の接地を別々に制御。

## 夜の公園

- 支給の park.png からベンチと赤い椅子、手前の植栽、木目を切り出した。画像生成で無人画 4 枚、男性の 7 姿勢と携帯を持つ別人、追手の関節パーツ、柱・幕・樹木を制作。tools/stage_art.py で独立レイヤー化した。
- 環境用のグロー・湯気は描画用濃度マスク。光、蛾、花びら、遊具はゲーム内で動かす。
- tools/foley.py は Sound で作成した靴、重い足、衣擦れ、錠、息づかいに似た換気音、映画映写機などの録音から必要な箇所を抽出、接続、音量調整する。game/audio 内は実行用の WAV と Ogg。音楽なし。

## 室内と紙面

- 画像生成で用意した無人の絵を WebP にし、縁をなじませて連結。鏡、扉、鍵、服、手、椅子、階段、映写光には別の層がある。タイトルと鏡の結末は専用の描き下ろし用原画に組版。動作や接触は GDScript。
- tools/typeface.py で Noto Serif CJK JP Regular / Bold を使用文字に絞って別名のサブセット化。台詞追加時に再実行。フォントは licenses/OFL.txt を参照。

## 衣装と追加素材

tools/wardrobe.py で jackets、skirts の原画を加工。サロンの生成りと臙脂、ロッカーの水色とチェック、公園の白襟の紺セーラー、名画座のベルベットとレース、非常階段のニット、悪夢の花柄。出口で最初の服に戻る。ピン、リボン、スカーフ、ベルト、口金の異なる鞄も部位ごとに描く。

- 追加の reachB は tools/stage_art.py の acting で分解。姿勢の時系列は reach0, 4, 1, 5, 2, 3, 6。reach7 が電話を持つ男。
- ロード画面とアイコンは crest の鍵。ロッカーで繰り返す 404 の番号や「撮影禁止」の表示はゲーム側で組む。名画座用の projection は2コマに分解し、映写膜の明滅とタイミングを合わせる。
- 動作中の本編には試験図形や欠損時の仮画像を使っていない。立ち姿や環境の比較用グリッドは qa/ だけに置く。
- エンジンとサードパーティのライセンスを tools/notices.gd から licenses/GODOT.txt に出力。素材を配布する際は licenses/ の 2 文書を同梱する。

## 現行のファイルと再加工手順

| 場所 | 実行用素材 | 再加工 |
| --- | --- | --- |
| game/art/actor/ | 成人主人公の顔、まぶた、腕、袖、靴、髪、衣装と布 | cutouts.py、expressions.py、wardrobe.py |
| game/art/people/ | ベンチの男、手、背後の人影 | stage_art.py |
| game/art/back/ | 連結用の背景21枚、表題と鏡の結末 | stage_art.py と plates.gd |
| game/art/props/ | 椅子、樹木、ドア、階段、映写フィルム、光の濃度マスク | stage_art.py |
| game/audio/ | 室内、公園、映写機、朝のループ4本と短い効果音17本 | foley.py |
| game/ui/ | 専用の鍵の絵、明朝体2種、Web 起動画面 | ImageMagick、typeface.py、web.html |

Godot プロジェクト内には加工済み素材をすべて収録した。ゲーム中の仮素材は残っていない。骨や位置を点検する線とグリッドはテスト専用。

### 原画と音から作り直す

別添の Hatten-originals.zip を作業用コピーの隣に展開する。画像生成による36点の原画、提供された2点の基準画、Sound の16本の WAV、説明書を収録。提供元の企画書、生成サービスの内部データ、継続用のファイルは同梱していない。加工済みの絵と音を上書きするため、元の作業ツリーで未保存の変更がある場合は新しいコピーで試す。

- 検証環境は Linux、Python 3.12.14、Pillow 12.3.0、NumPy 2.3.5、SciPy 1.17.0、fontTools 4.61.1、FFmpeg 7.1.5、ImageMagick 7.1.1。
- `NotoSerifCJK-Regular.ttc` と `NotoSerifCJK-Bold.ttc` の日本語フェイスを使用。標準の検索先は `/usr/share/fonts/opentype/noto`。異なる場合は `--fonts` でディレクトリを指定する。

```sh
python3 tools/rebuild.py ../Hatten-originals
godot --headless --path game --import
python3 qa/check.py
```

絵だけなら `--skip-audio` を付ける。台詞だけ変えたら `python3 tools/typeface.py` の missing が空のことを確認して再インポートする。音だけなら `python3 tools/foley.py ../Hatten-originals/sound`。同じ環境でキットから再制作し、ファイルの比較で加工後の画像、フォント、WAV の一致を確認した。Ogg はストリーム番号が変わるため、4本とも FFmpeg で16ビット PCM にデコードして比較した。

### 背景の取り扱い

背景だけは Godot のインポート設定を Keep にして WebP のまま格納する。`game/export_presets.cfg` の両プリセットで `art/back/*.webp` を含める。`plates.gd` が必要な画像だけ読み込み、カメラ周辺の区間を保持する。`qa/compare.gd` で23枚の復号結果を元の画素と比較できる。
