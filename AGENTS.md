# 制作を再開する人へ

1. [README](README.md)、[PROGRESS](PROGRESS.md)、[KNOWN_ISSUES](KNOWN_ISSUES.md) を読んでから、作業内容に応じて [DESIGN](DESIGN.md)、[ASSETS](ASSETS.md)、[検証手順](docs/TESTS.md) を確認する。
2. `git status --short --branch` で手元の変更を確認する。進捗と残る制約を更新し、復元可能な節目をコミットする。過去の版の確認には別の作業ツリーを使う。
3. `game/project.godot` が本編。Godot 4.8 stable 標準版、Compatibility、GDScript、1280×720 の設計座標。画面比率の違いは黒帯で合わせる。Web はスレッドなし。低解像度のブラウザでは描画だけを縮小し、座標を維持する。
4. この制作環境では `source /workspace/tools/env` で 4.8 と対応テンプレートを選べる。別環境では同じ版を用意し、`godot --version` を確認する。Python はテスト・素材加工・ローカルサーバー用。本編に Python の依存はない。
5. 入力は押す・離すの一つ。成人の主人公の演技、絵の統一、光、環境、相手の演技、調整、物量の順に重視する。服装や当事者性を危険の印にしない。予兆と行為で危険を区別する。
6. `journey.gd` の判定と描画を分けたままにする。停止は即時、振り向きは連続。変更時は両方の靴で任意の歩相からの停止、短押しと長押し、回復中の押し直し、階段と低姿勢を確認する。数値検査と実際に見た動きの評価を分ける。
7. `python3 qa/check.py --import-project` が新規環境での基本検査。描画を変えた場合は `qa/gallery.gd`、`qa/movie.gd` と Web 書き出しで評価する。静止画の比較基準は `docs/screens`。意図しない差を消すために比較基準を先に更新しない。
8. 台詞を変えたら書体のサブセットを確認する。背景は `Keep` と `art/back/*.webp` のエクスポートフィルターを両方維持する。画や音の再加工は作業用コピーで行う。
9. 公開版の保存先は `yukinooooooosan/escape-from-cussing`。この改訂作業はローカルのみ。push、Pages変更、外部公開、有料契約、破壊的更新はしない。build/、outputs/、未加工の資料や音源継続用データをコミットしない。
