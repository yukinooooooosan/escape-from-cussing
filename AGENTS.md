# 制作を再開する人へ

## V17.0　メニューと中断

引き続き最新の `main` を起点に開発する。メニューと中断中の本編の保持は `game/scripts/menu.gd`、章の開始地点、鍵の記録と回想の準備は `bookmarks.gd` にある。進行や失敗条件を変えたら `qa/menu.gd` で復帰と再生を確認する。

## V16.0　公開と今後の開発

新しい作業は最新の `main` からブランチを切り、動作確認後に履歴を保って `main` へ統合する。公開時は安定版にタグを付け、そのタグから書き出した Web 版を `gh-pages` に配信する。V16.0 のソースは `v16.0`（50d1d70）、配信は `gh-pages` の c80e2ef。

## V16　統合版

`integration/v16` の本編は c7444c4。親は V15 の 891e07e と `fix/venue-names-v12.3` の 0f16935。車体の描画は `main.gd` の `refresh_coach()`、車窓と寝落ちは `carriage.gd`、ホームの光は `screens.gd` が担当する。[画面](docs/integration/v16.jpg)と[検証手順](docs/TESTS.md)を参照。

## V15　ゲームオーバーの副題

`enhancement/game-over-subtitles` は 735f2d4 から分岐。本編は 85ae123。全9種類の副題と再挑戦ヒントは `game/scripts/dialogue.gd` の HINTS、表示は `after/direction.gd`。変更時は[台本](DIALOGUE.md)と書体を更新し、[初回と既読の画面](docs/TESTS.md)を確認する。

## V14　宿業台のタクシー

ローカルの `enhancement/yellow-cab` で V13 の f7d5668 から分岐。本編は caf19e2。公開版は R06 のまま。Google Drive の同期は終了済み。乗り場の位置とタップの判定は encounters/terminus.gd、見た目は after/yellow_cab.gd と cab.gdshader、演出の時間は after/sequence.gd。追試は [検証手順](docs/TESTS.md) を参照。

## V13　終電と宿業台

**今後の記録はリポジトリ内で管理する。** Google Drive への資料保存やスプレッドシートの同期は V13 で終了。以下の旧版にある管理表の更新手順や次回比較の記述は履歴として扱う。ユーザーが再開を明示した場合に限り、別途作業する。

開発ブランチは enhancement/night-terminus。本編 ade501d、公開版は R06 のまま。終電の後半は DOZE → ARRIVE → TERMINUS。新駅では run.x は HOME に置き、移動量は run.terminal.d で測る。動作は encounters/terminus.gd、背景と時計は terminal_view.gd、スマホは handset.gd。追試は docs/TESTS.md の V13 節を参照。

## R06　V12.2 と V12.3 の公開

[公開版](https://yukinooooooosan.github.io/escape-from-cussing/?v=b85f07a-4a0bfd97b1c9) の書き出し元は `enhancement/game-over-scenes` の 3d92e90、配信は `gh-pages` の b85f07a。当時の比較基準は R06。

## V12.3　ご飯の人とワンナイトの人

開発版はローカルの 9de20c3。次の管理表比較には `.private/production/V12.3/managed.json` を使う。公開版は R05。食事とホテルの話者名は messages.gd の DINNER_NAME に揃える。初夜のサロンでは通知ごとに独白を予約し、ウィッグに振り向いた反応が割り込まないようにしている。

## V12.2　既読表示の調整

本編はローカルの fc1821b。次の管理表比較には `.private/production/V12.2/managed.json` を使う。公開版は下記 R05。

## R05　V12.1 の公開

[公開版](https://yukinooooooosan.github.io/escape-from-cussing/?v=87b62ab-837cd29c2d53) の書き出し元は `enhancement/game-over-scenes` の 0a053fd。配信は `gh-pages` の 87b62ab。管理表の次回の比較基準は `.private/production/R05/managed.json`。

## V12　ゲームオーバーと扉

開発ブランチは `enhancement/game-over-scenes`。R04 の記録 1775620 から分岐。本編は 6afdd39 とホテルの影 beddb06。開発中の公開版は R04。ホテルの影は V12.1（8173282）で再調整。当時の管理表の基準は V12.1。

判定は journey.gd、演出の時計と既読は after/sequence.gd、描画は after/direction.gd が受け持つ。通常の失敗を調べるときは run.showing_loss() と loss.wake を使う。短髪のまま失敗する場合があるため、髪型から戻り先を推定しない。橋は通常歩行と失敗後で同じ前景を共有する。素材は Keep と Web の art/after/*.webp を維持する。再現は [検証手順](docs/TESTS.md) の冒頭を参照。

## V11　振り向く理由と声の位置

公開版 R04 は `enhancement/looks-and-voices` の 618d5ac（V11 の本編は 2a13bcd）、配信は `gh-pages` の f1a17e3。起点は R03 の aeb587a。Google Drive の制作管理表は次回、R04-kit.zip の R04/managed.json と比較する。手入力のメモは維持する。

視線の受付、操作待ち、怪異の時間は game/scripts/encounters/glances.gd。台詞待ちは thoughts.gd、ロビーのうなずきは encounters/lobby.gd。表示は dialogue.gd の speaker()、cards.gd の voice_center() と inbox.gd の thread()。操作を増やすときは qa/controls.gd の標準経路と tools/production/trace.gd.in の寄り道も確認する。qa/glances.gd で表示条件と間隔を測り、qa/glance_shots.gd で画面を確認する。詳細は [検証手順](docs/TESTS.md) と [台本](DIALOGUE.md)。

## V10　終電の白い窓の修正

白い窓の追試は画面描画を有効にして godot --path game --audio-driver Dummy --script "$PWD/qa/train_reflections.gd"。TEST_OUT に出力先を指定すると6枚保存。通常の長押しはV09を参照。

## V09　終電の窓に浮かぶ人影

終電の長押しは qa/train_shots.gd の --sustain。乗車後0.65秒から降車に入るまで押す。--jpg --clip を併用すると20fpsで記録。qa/trace.gd でも --sustain でWeb再生用の入力列を生成できる。

## V08　白い光と黒い題字

終幕は cards.gd の ending()。qa/ending_shots.gd で鍵あり経路を通って最後の10秒を TEST_OUT に収録。Web の新しい照合画像は docs/rain/ending.webp。

## V07　雨の繁華街

V07 の本編は enhancement/rain-title の 1e3e464。背景は rain_title.gd と neon.gdshader、題字と案内は cards.gd。qa/title_shots.gd は TEST_OUT に通常、押下、開幕、クリア後を出力。-- --jpg --clip で6秒分を20fpsで保存。

## V06　すみれの開幕と目覚め

開発ブランチ enhancement/sumire-opening の本編は 812d993。STOOL と DREAM は cards.gd の counter() が描画し、journey.gd の counter_cut() で退席する。台詞を変えたら最後の発話と暗転の間隔を確認。TEST_OUT に出力先を指定し qa/sumire_shots.gd で初回から鍵なしの手振りまで追試できる。Pages は V05 の c104656。

## V05　タップで窓を見る

V05 は enhancement/last-train-window の 6761fb5。qa/train_shots.gd の --tap で短押し、--hold で長押し、両方省くと車窓を見ない。駅の選択は --ignore で独立して指定。管理表の次の比較基準は V05。

開発版 V04 は enhancement/last-train-window。本編 0857502。電車の進行は journey.gd の RIDE、車窓は carriage.gd と window.gdshader、ランドリーは rooms.gd。qa/train_shots.gd は --ignore（駅で通過）、--again、--early（鍵なし）、--hold、--clip に対応。制作公開版は以下の R02。

公開版 R02 は enhancement/hotel-b の f797305。配信は gh-pages の 631dcc1。V02 の 38b77ed から分岐。本編は 53b1fba。管理表の基準は R02。ロビーの進行と207号室の範囲は encounters/lobby.gd、二人の描画は visitors.gd、客室の姿勢は interiors.gd。qa/hotel_shots.gd で成功、--fail で客室の失敗を撮影。前回の V02 と現在の公開版の記録は以下。

前作業版は enhancement/story-v02。起点は 52cbd8d。V02 の台詞と選択は DIALOGUE.md、ロビーの状態は encounters/lobby.gd、同行者と公園の座る男は visitors.gd。qa/story_shots.gd で二夜分を撮影できる。当時の管理表の基準は V02。以下の公開版とは別に扱う。

V01〜V13 の[旧管理表の記録](tools/production/README.md)。V01 の元稿は 88fc4a9 の別コピーで検証。公開版と区別し、手入力の制作メモ・改善リスト・過去の履歴を保持する。

前回の公開版 R01 は `enhancement/story-v01`。受信のみの試作から分岐し、通し検証稿 V01 を採用。起点は 2698603。

前版の作業ブランチは `enhancement/unread`（enhancement/continuous-backdrops の 2bbed97 から分岐）。路面は pavement.gd、バーの一枚絵は sumire.gd。背景の[新旧比較](docs/PASSAGES.md)は qa/joins.gd、遮蔽物の検査は qa/occlusion.gd で再現。階段の検査は qa/stair_checks.gd、画面は docs/stairs/。前版の本体は 73e2922、Pages は gh-pages の be026b8。通知の内容と時計は messages.gd、描画と食事の回想は inbox.gd。qa/inbox_shots.gd で二夜分の画面を採取。再着席の検査は qa/windows.gd と qa/input.gd、連続画面は qa/reseat_shots.gd。選択肢は thoughts.gd、文言は dialogue.gd、表示は cards.gd。周回確認は qa/choices.gd と qa/choice_shots.gd、画像は docs/choices/。速度と再加速の検査は qa/windows.gd。前版の実画面は docs/late/。B案の顔の形はそのまま使う。横顔・斜め顔のマスクは tools/tokyo.py。アニメーションの進捗は PROGRESS.md 冒頭、実画面は docs/animation/。前版は [東京版](docs/TOKYO.md)、ギミックは [役割別の登録](docs/ENCOUNTERS.md) を先に確認。前版のログと区別する。

1. [README](README.md)、[PROGRESS](PROGRESS.md)、[KNOWN_ISSUES](KNOWN_ISSUES.md) を読んでから、[検証結果](docs/VERIFICATION.md)、[DESIGN](DESIGN.md)、[DIALOGUE](DIALOGUE.md)、[ASSETS](ASSETS.md)、[検証手順](docs/TESTS.md) を確認する。
2. `git status --short --branch` で手元の変更を確認する。進捗と残る制約を更新し、復元可能な節目をコミットする。過去の版の確認には別の作業ツリーを使う。
3. `game/project.godot` が本編。Godot 4.8 stable 標準版、Compatibility、GDScript、1280×720 の設計座標。画面比率の違いは黒帯で合わせる。Web はスレッドなし。低解像度のブラウザでは描画だけを縮小し、座標を維持する。
4. この制作環境では `source /workspace/tools/env` で 4.8 と対応テンプレートを選べる。別環境では同じ版を用意し、`godot --version` を確認する。Python はテスト・素材加工・ローカルサーバー用。本編に Python の依存はない。
5. 入力は押す・離すの一つ。成人の主人公の演技、絵の統一、光、環境、相手の演技、調整、物量の順に重視する。服装や当事者性を危険の印にしない。予兆と行為で危険を区別する。
6. `journey.gd` の判定と描画を分けたままにする。停止は即時、振り向きは連続。変更時は両方の靴で任意の歩相からの停止、短押しと長押し、回復中の押し直し、階段と低姿勢を確認する。数値検査と実際に見た動きの評価を分ける。
   - 動きの時計は `journey.gd` と `motion.gd` に置く。歩行姿勢や足元に前回の描画結果を使わない。仕草は `performance.gd`、腕と手首は `puppet_arm.gd`、落とし物と持ち手の位置は `wardrobe_flight.gd` で確認する。
7. `python3 qa/check.py --import-project` が新規環境での基本検査。描画を変えた場合は `qa/gallery.gd`、`qa/movie.gd` と Web 書き出しで評価する。静止画の比較基準は `docs/screens`。意図しない差を消すために比較基準を先に更新しない。
8. 台詞を変えたら DIALOGUE.md と書体のサブセットを更新し、`python3 qa/subtitles.py` で照合する。背景は `Keep` と `art/back/*.webp` のエクスポートフィルターを両方維持する。画や音の再加工は作業用コピーで行う。
9. 公開版の保存先は `yukinooooooosan/escape-from-cussing`。現在のソースは main、公開用の Web 出力は gh-pages にある。配布 ZIP から再開する場合は別の作業用コピーで続ける。明示的な追加指示があるまでローカルのみ。push、Pages変更、外部公開、有料契約、破壊的更新はしない。build/、outputs/、未加工の資料や音源継続用データをコミットしない。
10. 最新の順路は **女装バー → 繁華街 → 夜桜の公園 → 公衆トイレ → 成人映画館 → 食事の回想 → ラブホテル → 女装サロン → 郊外の駅 → 終電 → 宿業台 → 帰り道 → 暗闇と光**。サロンには白いローブで入り、鏡台で冒頭の私服に戻る。最初の「もう帰っちゃうの？」と最後の呼びかけが対応する。映画館で鍵を受け取ると白地の文面と独白を経て白地のタイトルへ。鍵がなければ手に捕まり、友人の声で目覚める。Mode.DREAM から開幕の Mode.WALK へ自動で戻る。
11. 追試は `docs/revision/` の記録と比較。旧版の実画面と検査は `docs/legacy/` に保管している。Web の照合で使う `docs/screens/bye.webp` と `light.webp` を自動で更新しない。すみれの新しい一枚絵と今の字幕に合わせた qa/web.py の比較基準は docs/unread/bye.webp。
