# 開発記録

## 01　2026-12-24

指定の ZIP の MD5 は c6d796db4831a29677a48688507a1d5d。README、企画書 MD と PDF、next、atmosphere、interactions、付属テスト、基準画像 2 枚を確認。リンク先の表記は v0.3。

- 数値検証：qa/turn_smoke が Godot 4.6.3 と 4.8 stable で 0、15、30 度の順に PASS。
- 描画検証：Xvfb と llvmpipe の OpenGL Compatibility でネイティブの試験画面を保存。公式 4.8 の Web テンプレートで書き出し、ローカル HTTP 経由で Chromium に読み込み同じ絵を確認。
- 次は歩行リグ。開発時の未加工パーツは /workspace/sources、キャプチャは /workspace/evidence にある。

## 02　人形の演技

AnimationPlayer の固定カーブと、現在の歩相を保持できる解析的な二関節 IK を比較。後者を採用。GDScript と CanvasItem の三角形メッシュで袖、胸、裾、髪を個別に変形。短押しから戻る途中にも入力を受け付ける。タイミングは Motion、足裏と膝は Gait、前後関係と生地の変形は Actor。

- 数値：qa/pose_checks.gd の 52,368 フレーム分で、停止位置と接地誤差を検査。階段で再開時に膝が跳ねたので着地点を記憶し、1 フレームの最大膝移動量を 37.59 → 11.06 px へ低減。
- 実画：qa/actor.gd を Xvfb で描画。歩行の位相をずらした両衣装の比較 MP4、階段・低姿勢の連続画を確認。空中に残る靴の影、肩のはみ出し、バッグの紐の端、階段のつま先を修正。
- 次は公園のベンチ。主人公の中心で判定し、伸びた指の位置をワールドに固定する。
