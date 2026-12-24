# 再開手順

- まず PROGRESS.md と KNOWN_ISSUES.md、次に DESIGN.md と ASSETS.md を読む。節目ごとに ROADMAP.md、PROGRESS.md と検証結果を更新し、Git にコミットする。
- 本編は game/project.godot。Godot 4.8 stable 標準版、Compatibility、GDScript。1280×720 の固定ビューポートに黒帯で合わせる。Web はスレッドなし。ゲームの入力は押す・離すの一つだけ。
- 順序は主人公の演技、絵の統一、光、環境、相手の演技、調整、物量。登場人物は成人。服装や当事者性を危険の印にしない。予兆と行為で危険を区別する。
- 判定と演技を分離。停止は即時、振り向きは連続。変更時は任意の歩相から短押しと長押し、両方の靴で比較する。数値テストと実際に画像を見た結果は分ける。
- 公開・有料契約・破壊的更新はしない。配布元は非公開の yukinooooooosan/escape-from-cussing。build/ と outputs/、未加工の引き継ぎ資料や音源継続用データをコミットしない。
- この開発用クラウドでは /workspace/tools/env を source すると 4.8 とテンプレートを使用できる。別環境では PATH に godot と同版のテンプレートを用意する。テストは qa/、再加工用の補助コードは tools/。実行に Python は不要。
