# ゲームオーバー演出案

捕まった直後に一度暗くする。明かりが戻ったとき、何が変わったのかをプレイヤーが見つけるまで、ヒントの文字を待つ。桜の下では服が落ちきるまで、映画館では座席の上にわずかに見える髪に目が行くまで。サロンでは、鏡の外に並ぶ二人の姿を残す。

このフォルダは素材と実装案の保管場所。本編への組み込みは未実施。以下は `fix/train-reflections` の `1b9189f` を基準にした提案。時間は試作の初期値で、ゲームの難易度や失敗判定は変えない。

## 場面から探す

| 場面・実装メモ | 失敗理由 | 暗転のあと | 絵を見せる秒数 | 通常ルートの再開 X |
| --- | --- | --- | ---: | ---: |
| [公園のベンチ](Sakura-Toss.md) | `bench` | 桜の幹の裏から服が二度飛んでくる | 5.00 | 7300 |
| [橋の追手](bridge.md) | `gaze` | 欄干の赤いスカーフ、男の視線の先に泡 | 3.60 | 9530 |
| [公衆トイレ](toilet.md) | `late` / `early` | 閉まった個室の使用中の札、床の下着 | 2.60 | 12422 |
| [映画館](cinema.md) | `row` | 逆光で浮かぶ人の輪、背もたれの上の髪 | 3.00 | 15000 |
| [ラブホテル](hotel.md) | `room` | ベッドに残ったローブ、曇りガラスの向こうの二人 | 3.40 | 18560 |
| [女装サロン](salon-mirror-kiss.md) | `glass` | 姿見の前でキスする二人、空の鏡 | 3.60 | 21590 |
| [逃走中の振り向き／鍵なし](Hands-Cutin.md) | `hands` / 鍵なし | 顔を覆う手、無人の扉、消える光 | 共通部 8.23 | 31660 / バーで目覚める |

上の6場面で7種類の失敗を扱う。`hands` は別メモの専用演出。鍵なしは `DREAM` に戻る分岐で、再試行のカードを出さない。表の X は確認用。実装では常に `retry()` の保存地点を使う。

## 先に共通部分を作る

### 1. 失敗後だけ、表示時間を足す

[journey.gd](../../game/scripts/journey.gd) の `lose()` は原因を保存し、`HIT` の間は `tick()` が歩行処理より先に戻る。ここを利用し、最初の1.28秒は既存の動きと効果音に使う。`HIT` の終了条件だけを原因別に延ばす。判定を行う [encounters](../ENCOUNTERS.md) や `SAVES` は変更しない。

```gdscript
# journey.gd への追加案
const HIT_BASE := 1.28
const AFTER_SECONDS := {
    "bench": 5.00, "gaze": 3.60, "late": 2.60, "early": 2.60,
    "row": 3.00, "room": 3.40, "glass": 3.60,
}

func hit_duration() -> float:
    return HIT_BASE + float(AFTER_SECONDS.get(cause, 0.0))

func after_time() -> float:
    if not AFTER_SECONDS.has(cause):
        return -1.0
    if mode == Mode.HIT:
        return mode_time - HIT_BASE
    if mode == Mode.LOST:
        return float(AFTER_SECONDS[cause])
    return -1.0
```

- `tick()` 内の `if mode_time>=1.28` を `if mode_time >= hit_duration()` に置き換える。既存の `mode = Mode.LOST` と `mode_time = 0` を保つ。`aftershock()` が既存の動きに返す時間は `HIT` 中も `minf(mode_time, HIT_BASE)` に収める。
- 各メモの `t` は `after_time()`。対象の原因で負ならまだ元の画面。`LOST` では `mode_time` がゼロに戻るので、最後の絵をこの関数で保持する。音・判定・遷移を `_draw()` や素材の再生完了通知に依存させない。
- 終幕メモと併用しても `hands` は辞書に加えない。未登録の原因は従来どおり。素材が読めない場合も黒を描き、時間どおりヒントと再試行を出す。

### 2. 絵とヒントの順序を固定する

[main.gd](../../game/scripts/main.gd) の `_ready()` で `street` の後、`cards` の前に演出用の `Node2D` を1個置く。`render_state()` から `run` を渡して更新する。ステージのカメラに追従させない。描画順は本編・映写 → 演出 → ヒント・一時停止。演出自身は入力を処理しない。`run.cause` が `AFTER_SECONDS` にないとき、または `HIT` / `LOST` 以外では層を非表示にする。

| 区間 | 描画 |
| --- | --- |
| `HIT` 0〜0.96秒 | 現行の芝居を残す。映画館の光が消えるのは0.95秒 |
| 0.96〜1.28秒 | 演出層で黒の不透明度を `smoothstep(0.96, 1.28, mode_time)` まで上げる。既存のレンズだけでは完全な黒にならない |
| `t >= 0` | 黒を全面に敷いたまま、各メモの絵を表示。桜だけはシーン内の明転を使う |
| `LOST` | 最終画に黒を約55%重ね、その上に [cards.gd](../../game/scripts/cards.gd) の既存の理由・ヒント・「もう一度」を出す |
| 再試行・タイトル | 演出を非表示にし、子シーンと音を片付ける。前の原因が残ったまま再生しない |

原画はこのフォルダに保存したままにする。本編には採用分だけを `game/art/game_over/` に用意し、固定パスの `preload` 等でエクスポート対象にする。静止画は1672×941。1280×720の画面中央に縦横比を保って合わせ、はみ出す上下だけ切る。桜は1280×720のシーン。Web版で全差分を同時に展開しない。

### 3. 入力、音、再試行

- [main.gd](../../game/scripts/main.gd) が `LOST` で新しく押し、離したときだけ `retry()` を呼ぶ経路を使う。失敗につながった指を離しただけでは進まない。画面回転や中断時は `run.tick()` と同時に絵・音も止める。
- [sound.gd](../../game/scripts/sound.gd) の `HIT` / `LOST` の音量処理を基準にする。場面別の追加音は `tick()` から `once()` と `cue()` で一度だけ送る。再試行の `sound.flush()` が管理しないプレイヤーは個別に止める。
- [dialogue.gd](../../game/scripts/dialogue.gd) の `HINTS[run.cause]` をそのまま使う。絵を共有するために失敗理由を上書きしない。[memory.gd](../../game/scripts/encounters/memory.gd) の鍵・鑑賞時間の復元にも手を加えない。

## 実装後の検証順

1. まずトイレで同じ絵・異なる原因を確認。次に映画館で映写層、桜でアニメーションと停止処理を確認してから他の3場面へ展開する。
2. [input.gd](../../qa/input.gd) のベンチの `advance(138)`、[windows.gd](../../qa/windows.gd) の個室通過の220ステップなど、従来の尺を前提にした待ちを点検する。失敗判定の時刻は従来のまま検証し、カード到達は `HIT` に入ってから `ceil(hit_duration() * 60) + 2` ステップを上限に待つ。押下状態は保持する。
3. [gallery.gd](../../qa/gallery.gd) の `hit_*` に加え、完全暗転、各場面の見せ場、`LOST`、再試行直後を撮る。10 fps相当でも音の重複、旧画面の露出、ヒントの欠けがないか確認する。
4. [trace.gd](../../qa/trace.gd) の `--failures` は現在420秒が上限。7回で計23.8秒延びるため、終幕も含め通しの実測に余裕を加えて上限を見直す。`python3 qa/check.py --import-project` と [Web再試行試験](../TESTS.md) で確認する。通常クリアと鍵なしの操作判定も比較する。
