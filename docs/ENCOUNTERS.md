# ギミックの差し替え方

## 視線と操作待ち

V11 の glances.gd は進行に関わる場所でのみ x を止める。stop が空なら通過できる。画面のタップは r.tick() の押下開始、長押しでの視認は motion.look と motion.sight の両方で判定する。振り向くか選べる場面は元の選択肢を残す。演出中に別の二択を重ねない。声は dialogue.gd、任意の反応は thoughts.react() を経由すると、同じ場面の台詞が先に読める。再試行時には glances と thoughts の保留を作り直す。

本編の設定は `game/scripts/encounters/lineup.gd` の DEFAULTS。各役に対して一つのスクリプトを割り当てる。例えば次の二行に差し替えると、読書だけのベンチと、座らずに通れる映画館になる。元に戻すには bench.gd と seat.gd に戻す。

```gdscript
"bench":preload("quiet_bench.gd"),
"seat":preload("optional_seat.gd"),
```

比較用に同じプロセスで別の設定を走らせる場合は `qa/swaps.gd` のように `Run.new({"seat":preload("res://scripts/encounters/optional_seat.gd")})` を使う。別のプレイに設定を持ち込まない。リトライ時には同じ規則を使い、進行状態は Run.begin で初期化する。共有する規則にはプレイ中の状態を保持しない。

姿見と帰り道だけは `lineup.gd` でスクリプトを登録し、開始・再挑戦ごとに `Run.begin` が `mirror` と `echo` を作る。歩行、目が合うまでの時間、距離は `encounters/mirror.gd` と `footfalls.gd` で調整する。描画はそれぞれ `looking_glass.gd` と `other_self.gd`。交換時は元の規則を継承し、描画が参照する値を保つ。

`memory.gd` はバーと街の関節の動き、映画を観た長さ、鍵とバッグの有無を保持する。チェックポイントより前の場面に限って引き継ぎ、タイトルへ戻るか、鍵なしで目を覚ますと消す。映画館を差し替えるときは、脱出可能な経路で memory.has_key を立てる。鍵は x=17600 以降の再試行で保持する。端末への録画や通信は行わない。

## 既存の演技を使う場合

- ベンチと追手は Beat が経過時間と解決状態を持つ。advance で更新し、prompt で案内を返す。ベンチの人物の描画は draw_actor で選ぶ。座面、地形、追手のポーズは引き続き描画側で扱う。
- 個室・空席・シャワーは hold.gd を継承する。configure の引数は受付開始・終了のワールド X、自動停止、停止時の台詞 ID、操作案内、台詞の秒数。approach は前進した時、entered は押した瞬間、advance は動作中、missed は通過判定で呼ぶ。進行と入力は 60 Hz。離した時は最後に表示済みの時刻で判定する。判定を描画やオーディオに書かない。draw_room(view) は人物より奥を、draw_front(view) は手前を描く。差し替え側で両方を上書きするか、既存の演技を継承する。
- 失敗時は r.lose、離脱開始は r.depart、演技終了は r.finish。台詞と失敗時の表示は dialogue.gd。背景画像に操作案内やプレイヤーを合成しない。
- 受付幅だけを変える場合は configure を変更。位置、個室・浴室の建具の切り出し、固定カメラの範囲は positions.gd を参照。建具・床・カメラの位置、衣装引き継ぎ、セーブ地点、特殊な手足の演技が変わる場合は、それぞれ interiors、stage、journey、actor などの更新も必要。新しい動作は Action に追加する。

## 確認

`python3 qa/check.py --import-project` と `python3 qa/subtitles.py`。既定版の通し入力は標準の難易度専用。別ルールの検証は swaps.gd に例を追加する。新しい日本語は DIALOGUE.md に記載し `python3 tools/typeface.py` で書体を更新する。描画順と衣装の隠れ方は gallery と occlusion の実描画で検査する。
