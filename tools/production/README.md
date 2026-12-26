# 制作管理表の更新

## R04　V11 の公開

次の比較基準は `.private/production/R04/managed.json`。V11 と同じ台本、画像、経路の記録を使い、更新履歴の16行目に公開を記録。公開版の `edition.json` では `edition.pages` に動作を確認した版指定付きの URL を設定すると、「はじめに」の「現在の版」から直接遊べる。開発時はこの項目を外す。

## V11　振り向く理由と声の位置

次の比較基準は .private/production/V11/managed.json。前版 R03 から初回と二夜目を再計測した。経路4・5は任意の振り向き、食事と部屋の前でのためらいを含む。初回の時計は経路3。画面の役名は dialogue.gd の CALLER、DATE と thoughts.gd の FRIEND から取り出す。台詞・独白は既存の非表示行を残し、200行目まで、ギミックは17行目まで、履歴は15行目までを対象とする。

## V10　終電の白い窓の修正

次の比較基準は .private/production/V10/managed.json。ステージ構成「終電」の画像は上から不具合の再現、修正後、白い画像が返る場合。進行時刻はV09を継続。

## V09　終電の窓に浮かぶ人影

次の比較基準は .private/production/V09/managed.json。長押し比較動画は上が修正前、下が修正後。変更は車窓の描画のみで、台詞と時刻はV06の計測結果を継続。

## V08　白い光と黒い題字

次の比較基準は .private/production/V08/managed.json。ステージ11と終幕の動画を更新。

## V07　雨の繁華街

次の比較基準は .private/production/V07/managed.json。本編の時刻はV06と同じため、計測結果を引き継いだ。次回は素材管理の読み取り範囲を345行より先まで広げる。

## V06　すみれの開幕と目覚め

次の比較基準は .private/production/V06/managed.json。ステージ構成の最初と最後にすみれの対の画面を登録。V05 の公開先は c104656。

## V05　タップで窓を見る

次の比較基準は .private/production/V05/managed.json。本編 6761fb5。乗車時間は窓を見ない経路で計測。Drive に案内と群衆の画面、短押しの無音動画を保存。

V04 は終電・ランドリーの開発版。本編は 0857502。台詞の内容は継続。V04 の資料には出口、車窓、ランドリーの画像と無音の確認映像を保存。

R02 は V03 を GitHub Pages に公開した版。資料は V03 と共通。

V03 は V02 の台本と計測時刻を継承。edition.json の edition.clip に場面動画の note と url を設定。ホテルの新画面は shots の6件目。初回の登録後は管理表「はじめに」の末尾に動画へのリンクがある。更新キットはローカルの /workspace/hotelB/V03-kit.zip に保存。Drive の更新キットは V02 まで。

V02 は R01 からの開発版。採用しなかった行は制作メモに記録し、行を非表示にした。再採用時はフィルタ範囲と行の表示を確認する。V02 の現行文面は DIALOGUE.md、履歴と計測条件は PROGRESS.md を参照。

ゲームを改修した節目に、Google Drive の「ChatGPT」内で作品名のフォルダを開き、同じ「制作管理表｜女装ハッテン場からの脱出」を更新する。管理表の「はじめに」から資料と更新キットを開ける。更新のたびに表を複製する必要はない。公開や共有範囲の変更は行わない。

## 表での作業

- 台詞・独白、メッセージは場面や周回で絞り込む。感想、修正案、採用判断は右端の「制作メモ」へ。行を並べ替えるときは全列を一緒に動かす。
- 改善リストは手動管理。課題ごとに固有のIDを付け、優先度、状態、判断を更新する。完了した課題も残す。
- 更新履歴は一版につき一行。検証稿、本編への採用、公開の区別を記録する。表の編集だけでゲームは書き換わらない。

## 次の改修を反映する手順

1. 「02　更新用ツールと引き継ぎ」の最新キットを取り出す。前版の managed.json を基準にする。V01 は 88fc4a9 の別コピーで調整した検証稿。復元用の差分は V01 資料内の ZIP を参照。採用範囲と作業ツリーを確認し、旧稿を誤って反映しない。
2. 改修した版の資料フォルダを作り、台本、比較HTML、画像、動画など変更した資料を保存する。更新キットの edition.json をコピーし、版名、出典、公開状況、計測結果、履歴、各リンクを更新する。shots は場面ID順。再利用する資料は旧版のままでよいか確認する。非公開のIDや資料は Git 管理外の .private/production に置く。
3. Python 3、Godot 4.8 で次を実行する。例では前版を R01、次版を V02 とする。キット単体では tools/production を展開先に読み替える。

```sh
D=.private/production
python3 tools/production/build.py --project . --links "$D/V02/edition.json" --version V02 --out "$D/V02"
```

4. build.py は台詞、受信、表示条件の一部、判定値、素材一覧を読み、初回と二周目を含む6経路を計測する。同じ版の再集計に限り --trace で既存の measured.tsv を指定できる。演出意図、話者、場面の境界、条件の注釈、再開地点などは編集者が確認する。変更に合わせ catalog.py、build.py、trace.gd.in を調整する。周回やシナリオの構造が変わった場合は経路も見直す。
5. Google Sheets 連携の get_spreadsheet_cells を各タブに使う。A1 から全管理列と最終グリッド行まで読み、cell_fields に userEnteredValue,hyperlink,chipRuns を指定。各応答の structuredContent を配列にして live.json に保存する。読み取り例は read.js 参照。更新直前にも読み直し、同時編集があれば再計算する。

```sh
python3 tools/production/plan.py --base "$D/R01/managed.json" --next "$D/V02/managed.json" --live "$D/live.json" --out "$D/V02/plan.json"
```

6. plan.py は書き込みを行わない。conflicts があれば書き込み候補は空になる。どちらを採用するか確認し、表での修正を失わないよう解消する。retained は本編から外れても旧行を残す項目で、制作メモに対象外の版を記録する。addedRows は新規行。追加時は新しい行に書式と行高を引き継ぎ、フィルタ範囲を必要に応じて広げる。
7. 変更対象と保存先を確認し、Google Sheets 連携の batch_update_spreadsheet で plan.json の requests のみを同じ管理表へ適用する。制作メモ、改善リスト、過去の履歴は変更対象外。追加行には上記の書式処理も行う。再取得して同じ比較を実行し、差分が消え、メモと資料リンクが残ったことを確認する。未反映ならその旨を記録する。
8. 確認後に新版の managed.json、edition.json、measured.tsv と更新用ツールを新しいキットとして「02」に保存する。過去版は保管する。常駐処理や認証情報の保存は不要。
