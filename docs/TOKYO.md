# 東京版の実装と検証

2026年12月24日 UTC。ソースは revision/tokyo の c42a84f、[公開版](https://yukinooooooosan.github.io/escape-from-cussing/) は gh-pages の d337211 です。

## 主人公

横顔と斜め顔は指定された B 案から切り抜き、骨格には手を加えていません。正面、間の向き、表情、短髪は同じ原画をもとに補いました。横顔でまばたきをするときは髪の輪郭を固定し、目の部分だけを置き換えます。斜め顔は劇中映画の最初のカットでも見られます。

![スマホ相当のWeb版での振り向き](screens/mobile.webp)

## 一晩の変化

| すみれで手を振る | 雨上がりの雑居ビル |
|---|---|
| ![友人が応える](screens/bar.webp) | ![小さな飲食店と電柱](screens/street.webp) |
| 桜の下の予兆 | 池に映る団地 |
| ![手が伸びる](screens/bench.webp) | ![階段を上る](screens/stairs.webp) |
| 公園の個室 | 空席を通り過ぎられない |
| ![通過する男](screens/stall.webp) | ![画面上の自分](screens/movie.webp) |
| 花柄の壁紙と曇りガラス | 鏡にだけ残るローブ |
| ![空いたベッド](screens/shower.webp) | ![鏡と404](screens/salon.webp) |
| 白い蛍光灯の下 | 最後の住宅街 |
| ![向かいの人物](screens/station.webp) | ![帰り道](screens/home.webp) |

主人公の通り道は25区画。店先と通過列車を含めて背景27枚を更新。前後の建具・光・反射を絵に合わせ、橋の階段はゲーム側の歩幅に合わせました。室内では個室、座席、シャワーの規則が手前と奥のどちらに何を描くかを選びます。[ギミックの交換手順](ENCOUNTERS.md)に標準版と比較用の二つの例があります。

## 検証結果

Godot 4.8 stable、Compatibility、Linux の Xvfb と Mesa llvmpipe、Chromium 154 での自動検査です。

| 項目 | 結果 |
|---|---|
| [判定・アニメーション](tokyo/checks.txt) | 通常のクリアは265.98秒、映画館で即退席する例は252.65秒。7種の失敗を続けてリトライし、最後の光まで到達。タイミング359件、接触234,958件、読書のみのベンチと任意着席版の比較が通過 |
| [実画面](tokyo/frames.tsv) | Godotで長めに映画を観る経路を描画。274.17秒で終幕へ。失敗・リトライを含め257枚。別に振り向きや途中解除を91枚確認 |
| [衣装の遮蔽](tokyo/cover.tsv) | 桜、個室、鏡台の27枚。主人公の表示を切り替えて画素を比較。切り替えの瞬間は該当範囲に差がなく、前後の対照フレームでは姿を検出 |
| [Webの通し](tokyo/web.txt) | 844×390相当、物理60 Hz・描画10 Hzの固定刻み。タッチの押下と解放計20件で終幕の文字を確認。人の所要時間や実機描画速度とは異なる |
| [画面回転](tokyo/touch.txt) | 縦から横、長押しの中断と復帰、複数指、フォーカスとタブの切り替えを確認。別撮りした39枚から8コマを抜粋 |
| Linux版 | Xvfb 上で起動、キーを押す・離す、ウィンドウの終了を確認 |
| [台詞](tokyo/subtitles.txt)・[素材](tokyo/materials.txt) | 21件の台詞と失敗7種の案内、2書体を照合。空のフォルダーで248ファイルを再生成。Oggは復号した音声、その他はバイト単位で一致 |

通し検査後、案内板前の人のベンチを背景から独立した部品として復元しました。変更は描画のみ。Godotで全経路を再描画し、再書き出ししたWeb版は[橋の手前まで](tokyo/park-web.png)再検査しました。iPhone と Android の実機、初見の人による難易度の確認は未実施です。[既知の課題](../KNOWN_ISSUES.md)も参照してください。

## 追試

[通常のテスト手順](TESTS.md)のほか、次の2本が東京版用です。録画は14場面の抜粋で、各区間の冒頭で開始位置を指定します。

```sh
mkdir -p outputs
TEST_OUT="$PWD/outputs/poses" godot --path game --audio-driver Dummy --disable-vsync --script "$PWD/qa/tokyo.gd" -- --jpg
godot --path game --write-movie "$PWD/outputs/tokyo.avi" --disable-vsync --fixed-fps 30 --script "$PWD/qa/tokyo_reel.gd"
```
