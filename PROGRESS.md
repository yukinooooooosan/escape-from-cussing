# 開発記録

## 01　2026-12-24

指定の ZIP の MD5 は c6d796db4831a29677a48688507a1d5d。README、企画書 MD と PDF、next、atmosphere、interactions、付属テスト、基準画像 2 枚を確認。リンク先の表記は v0.3。

- 数値検証：qa/turn_smoke が Godot 4.6.3 と 4.8 stable で 0、15、30 度の順に PASS。
- 描画検証：Xvfb と llvmpipe の OpenGL Compatibility でネイティブの試験画面を保存。公式 4.8 の Web テンプレートで書き出し、ローカル HTTP 経由で Chromium に読み込み同じ絵を確認。
- 次は歩行リグ。開発時の未加工パーツは /workspace/sources、キャプチャは /workspace/evidence にある。
