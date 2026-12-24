# 旧版 cce5dd2 の検証手順と結果

以下は改訂前の記録。手順と数値は旧版用。現行版は [こちら](../TESTS.md)。

2026年12月24日（UTC）、Godot 4.8.stable.official.6b1d9928d の標準版と同版のテンプレートを使用。Compatibility、1280×720、物理処理60 Hz。描画は Xvfb と Mesa llvmpipe、Web は Chromium の WebGL 2。すべてローカルで実施した。

## 通しプレイと失敗

| 条件 | ゲーム内の所要時間 | 結果 |
| --- | ---: | --- |
| 予兆から0.35秒で入力 | 239.27 秒 | 朝帰り、本編中11回の押下 |
| 予兆から0.42秒で入力、最後に振り向く | 234.78 秒 | 鏡の向こう、本編中12回の押下 |
| 3回失敗して各2.5秒ヒントを読む | 269.98 秒 | 朝帰り |
| 5回失敗して各2.5秒ヒントを読む | 275.65 秒 | 朝帰り |
| 10回失敗して各2.5秒ヒントを読む | 325.92 秒 | 朝帰り |

表題で決定してから結末に入るまでを計測。映写光だけは座席の位置に合わせて入力している。これは自動入力による測定で、初見の人の所要時間には幅がある。録画には表題と結末の余韻も含む。

- 30・60・120 Hz の数値試験で反応遅延0.16秒、0.47秒の計6条件を完走。無入力、最初から押し続ける、0.1秒ずつ押して離す連打を試し、290秒以内に脱出できないことを確認した。
- 14か所の危険を一つずつ失敗させ、各再開地点から正しい入力で通過した。再開地点は開始位置を含めて15か所。最初のロッカーは予告用の安全な例である。
- ベンチは無操作と予兆から0.60秒後の押下で接触し、予兆直後と0.35秒後の押下で空振りした。空振り後にもう一度立ち止まっても、相手は復活しない。
- 位置と時刻の境界検査37項目、入力や割り込みの検査21項目を通過。座席の中心より74 px 手前なら回避でき、86 px 手前では光に当たった。光の通過中に離すと失敗し、通過後なら再開できた。

## 反復できる検査

新しいコピーのルートで実行する。Godot 4.8 と Python 3 が必要。基本検査は追加の Python パッケージを使わない。

```sh
python3 qa/check.py --import-project --log outputs/checks.txt
```

[記録した出力](checks.txt) も参照。入力トレースには分岐に至る操作列が含まれる。

| テスト | 主な検査 |
| --- | --- |
| qa/turn_smoke | AnimationPlayer の0度、15度、30度の補間 |
| qa/compare.gd | 背景、表題、結末の23枚を復号し、読込後の画素の不一致0枚 |
| qa/pose_checks.gd | 平地、上り下り、低姿勢、両方の靴で52,368フレーム分。接地点の誤差は最大0.002 px、階段の膝の移動は最大11.0634 px/フレーム |
| qa/motion_limits.gd | 途中解除・押し直し計420通り。60 Hz での旋回の中間点は顔0.283秒、肩0.383秒、腰0.500秒。視界の98%反転は0.700秒 |
| qa/bench.gd、qa/windows.gd | ベンチの手の不動点、回避後の反応、危険の始点と終点、結末の短押しと長押し |
| qa/input.gd | 接触のキャンセル、同時タッチ、離したときの誤決定、保留と復帰 |
| qa/run.gd、qa/learning.gd | 通し、結末、失敗、再開、時間の集計 |
| qa/cadence.gd | 画面に予兆が現れる時刻と入力の遅れを分離。ベンチ176通りと通し48通りを検査 |
| qa/trace.gd | Web のフレーム単位で送る入力の時刻を出力 |

### 表示の遅れとベンチの判定

物理処理は60 Hz。画面に出た手掛かりに応じて操作すると仮定し、画面に相当する観測を1、2、3、4、6物理フレームおきに行った。例えば10 Hzなら、物理処理が6回進んでから次の表示になる。物理処理と表示のずれを0〜5フレームの全通り試す。観測から操作が届くまでの時間は押す側と離す側に等しく加えた。

表の数は、予兆が現れた時点からの入力の遅れに対して、空振りする組み合わせの数を示す。初見のプレイヤーの成功確率を表すものではない。

| 操作の遅れ | 60 Hz | 30 Hz | 20 Hz | 15 Hz | 10 Hz |
| --- | ---: | ---: | ---: | ---: | ---: |
| 0.35秒 | 1/1 | 2/2 | 3/3 | 4/4 | 6/6 |
| 0.45秒 | 1/1 | 2/2 | 3/3 | 4/4 | 6/6 |
| 0.50秒 | 1/1 | 2/2 | 3/3 | 3/4 | 3/6 |
| 0.55秒 | 0/1 | 0/2 | 0/3 | 0/4 | 0/6 |

ベンチだけでは入力遅れ11通りと表示のずれ計16通りを組み合わせた。通しでは0.20、0.35、0.45秒の遅れで計48通り。全条件で朝の結末まで進み、所要時間は241.87〜242.37秒。全区間で手掛かりを正しく判別できる自動入力を用いた。キーを離す時刻も遅らせるため、先の表とは操作列が異なる。

## 実画面と音

描画可能な環境を使う。Linux で画面が無い場合は Xvfb、ソフトウェア描画なら Mesa を利用できる。下記は Bash での例。テスト用のスクリプトはゲームの外側から読み込む。

```sh
mkdir -p outputs/stills
TEST_OUT="$PWD/outputs/stills" godot --path game --audio-driver Dummy --script "$PWD/qa/gallery.gd" -- --selected
godot --path game --write-movie "$PWD/outputs/dawn.avi" --disable-vsync --fixed-fps 30 --script "$PWD/qa/movie.gd"
godot --path game --write-movie "$PWD/outputs/turn.avi" --disable-vsync --fixed-fps 30 --script "$PWD/qa/movie.gd" -- --section 15 850 --turn
python3 qa/levels.py --dawn outputs/dawn.avi
python3 tools/preview.py outputs/dawn.avi outputs/turn.avi outputs/preview.mp4
python3 qa/levels.py outputs/preview.mp4
ffmpeg -i outputs/dawn.avi \
  -vf 'scale=in_range=full:out_range=tv:in_color_matrix=bt601:out_color_matrix=bt709,format=yuv420p,setparams=range=tv:color_primaries=bt709:color_trc=bt709:colorspace=bt709' \
  -c:v libx264 -threads 2 -preset fast -crf 19 -maxrate 2900k -bufsize 5800k \
  -c:a aac -b:a 144k -movflags +faststart outputs/Hatten-playthrough.mp4
python3 qa/levels.py --dawn outputs/Hatten-playthrough.mp4
```

- 追跡対象のファイルからソース ZIP を作成し、別のフォルダで初回インポートから再実行した。シーンを改めて描画し、49枚すべての PNG が配布用の画面集とバイト単位で一致した。同じ Godot と仮想画面を使った結果で、別の GPU やフォント処理では画素差が生じることがある。
- 通しの録画は表題で画面を押して離し、以降はタッチイベントだけを本編に送り、判定座標を直接設定しない。もう一方の通し録画には最後に `-- --mirror` を追加する。
- `--section` は一部の場面を調べるための指定。短い録画では長押し、振り向き途中の解除、ごく短いタップを順に試す。本編への操作の記録は `qa/movie.gd` で確認できる。
- `gallery.gd` では通しの各地点と発生時刻を指定し、さらに鏡の分岐とベンチの失敗を個別に再現する。選抜した49枚を保存した。ファイル名の x はゲーム内の位置、末尾の3桁は危険の予兆から経過した物理フレーム数。
- 音量検査には NumPy と FFmpeg を使用。動画のフレームと音を確認し、左右の波形、ピークと無音も検査した。音楽と収録台詞は使っていない。
- 配布用の通し映像は 1280×720、30 fps、7,441フレーム。映像248.033秒、音声248.033秒。紹介映像は1,133フレームで映像37.767秒、音声37.766秒。両方とも H.264 と AAC 48 kHz ステレオ。デコードした左右のサンプルのピークは通し映像が −13.8 dBFS、紹介映像が −9.5 dBFS。紹介映像のカット間は短くフェードし、全体を4 dB持ち上げた。
- 制作記録を再作成する場合は、元画像のキットの展開先を確認する。次の操作は `docs/screens` の基準画像を更新するため、作業用コピーで行う。

```sh
python3 tools/review.py outputs/stills --turn outputs/turn.avi --reference ../Hatten-originals/hand/hatten-escape/reference --output outputs
python3 qa/report.py outputs/Hatten-report.html --out outputs/report
```

## 書き出したファイルの検査

[README の書き出し手順](../../README.md) の後に実行する。Python 3.12、Pillow、Playwright 1.62 と PATH 上の Chromium を使用。Linux 用の入力試験は Xvfb、libX11、libXtst、xwininfo、xprop を使う。配布用 Web、Linux、単体 HTML にはテスト用コードを入れていない。

```sh
python3 qa/distribution.py outputs
python3 qa/web.py --build build/web --retry --out outputs/browser
python3 qa/web.py --file outputs/Hatten.html --mobile --retry --out outputs/touch
python3 qa/web.py --build build/web --start-portrait --dpr 2 --out outputs/double
python3 qa/web_replay.py --build build/web --poses --out outputs/poses
python3 qa/web_perf.py --build build/web
python3 qa/web_replay.py --build build/web --mirror --out outputs/mirror
python3 qa/web_replay.py --build build/web --mobile --out outputs/dawn
python3 qa/native.py build/linux/Hatten.x86_64 --out outputs/linux
```

- Web 通常起動では表題、前進、振り向き、復帰、失敗と再開の順に画像を点検。明暗が逆転し、失敗時の文字が出たことを判別してから操作する。端末回転試験では844×390から390×844に変更して復帰。再開操作前の2枚の輝度差は0だった。
- Web 通し検査は書き出した WASM と PCK を使用。ローカルの HTML が渡す起動引数に固定描画刻みを加え、DOM にキーまたはタッチのイベントを送る。物理処理は60 Hz。10 fps 設定では1回の描画ごとに6回分の物理処理を進める。結末の文字と画面全体をネイティブのキャプチャと比較し、途中の画面も目視する。設定した時間刻みは端末の実測速度を表さない。
- 管理環境では直接の file スキームを検査できない。単体 HTML は最初の HTML のみローカルから読み、オフラインに切り替えて検査した。
- Linux 版は別の仮想ディスプレイでキーを送り、表題から歩行、振り向き、復帰、ウィンドウの終了まで確認した。

## ブラウザの互換性と小画面

- Chromium 154.0.8037.57 では横画面 844×390 と縦画面 390×844 を切り替えた。画素比1倍、2倍の両方でテストした。2倍の描画面は 1688×780。先に縦向きで立ち上げ、案内が出ている間のタッチで本編が始まらないことも確認した。
- 低解像度の Web 版で、従来の描画、画面サイズでの描画、人物の縮小処理を切った場合、その中間の4方式を比較。表題を押し、39コマ分の歩行と振り向き、復帰を同じタイミングで切り出した。髪の線がぎらつく方式と輪郭がぼやける方式を避け、人物だけを0.67段精細な側に調整した。8コマの抜粋を [mobile.webp](screens/mobile.webp) に収録。再取得は `qa/web_replay.py --poses` で行う。
- `qa/web_perf.py` は通常の Web 版を開き、最初のサロンで約8.5秒間、ブラウザの `requestAnimationFrame` の呼び出し間隔を集計する。収録や通し試験を行っていないときの単独測定で、変更前は秒間11.74回、変更後の2回は17.74回と23.86回。中央値は66.7 msから50.0 ms、33.4 msに変化した。SwiftShader による CPU 描画で、試行ごとの差が大きい。画面が実際に更新された回数や実機での速度までは測定していない。
- Firefox 153 と WebKit 26.5 は Linux 版 Playwright のブラウザを Xvfb 上で起動。キーとマウスで表題、歩行、振り向き、復帰、試着室での失敗、リトライを確認した。iPhone 版 Safari、Android 版 Chrome は未確認。

```sh
python3 qa/web.py --engine firefox --headed --build build/web --retry --out outputs/firefox
python3 qa/web.py --engine webkit --headed --build build/web --retry --out outputs/webkit
python3 qa/web_replay.py --engine webkit --headed --mirror --build build/web --out outputs/webkit-end
```

### 配布版の最後の画面

最終の Web 版 ZIP を展開し、タイトルで一度押して離すところから、結末の表示後5秒までイベントを送った。2種類の入力で異なる結末になることを確認した。途中の14地点と結末を目視し、最後の絵を320×180のグレースケールに正規化して Godot の基準画像とも比較した。表は0〜255の階調で、画素ごとの明るさの差の絶対値を平均したもの。

| ブラウザと入力 | 表示領域 | 結末 | 全画面の差 | 文字周辺の差 |
| --- | --- | --- | ---: | ---: |
| Chromium、タッチ | 844×390 | 朝帰り | 1.89 | 4.51 |
| WebKit、スペースキー | 1280×720 | 鏡の向こう | 0.21 | 0.25 |

![WebKitのキー操作とChromiumのタッチ操作を14か所で比較](screens/browsers.jpg)

横に並ぶ2枚のうち、左は WebKit、右は Chromium。1段に2地点を収録。両方とも目標位置を通過した後の画面を取得するため、足の位置や映写光の時刻には数フレームの差がある。

### WebKit 26.5 の画面転送

最初は画面を転送するたびに `glBlitFramebuffer` の `INVALID_OPERATION` が出た。Godot を使わない WebGL 2 の試験で、オフスクリーンの色を描画面に転送し、元の描画先を選び直すと、前の画面を保持する設定で12フレーム中11回再現した。保持を切ると0回。エンジンの代替描画処理に固定する案では、表題から先の画面が更新されなかった。

本編は毎回描き直すため、WebKit が使うキャンバスを `game/ui/web.html` で先に作り、`preserveDrawingBuffer` を無効にした。テンプレートの JavaScript や WASM には手を加えず、Godot で通常どおり書き出せる。再度書き出した配布用 ZIP の展開先で実行し、コンテキストの保持設定が false、WebGL エラーが0件、リトライまでの画面が正しいことを確認した。
