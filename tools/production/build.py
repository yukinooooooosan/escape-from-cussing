"""Produce keyed V01-compatible workbooks from a specified game tree. No credentials."""
import argparse,ast,hashlib,json,re,subprocess
from collections import defaultdict
from pathlib import Path
from catalog import STAGES,CHOICES,NOTES,ISSUES

here=Path(__file__).resolve().parent
def literal(src,key):
    return ast.literal_eval(re.search(r'const '+key+r'\s*:=\s*(\{.*?\})',src,re.S)[1])
def mm(t):return '%02d:%02d'%divmod(int(t),60)
def build(root,out,links,version,trace=None):
    edition=links['edition']
    if version!=edition['version'] or len(links['shots'])!=len(STAGES):
        raise ValueError('版と資料、場面別画像の件数を確認してください')
    game=root/'game'
    src=game/'scripts'
    def read(f):return (src/(f+'.gd')).read_text()
    d,m,j=map(read,['dialogue','messages','journey'])
    dinner_name=ast.literal_eval(re.search(r'const DINNER_NAME\s*:=\s*("[^"]+")',m)[1])
    w,questions,hints=[literal(d,k) for k in ('WORDS','CHOICES','HINTS')]
    msg,stamps,receipts,pages=[literal(m,k) for k in ('TEXT','STAMPS','RECEIPTS','PAGES')]
    if not all(isinstance(v,str) for v in msg.values()):raise ValueError('受信専用の形式と一致しません。messages.gd の仕様を確認してください。')
    out.mkdir(parents=True,exist_ok=True)
    if trace is None:
        p=out/'trace.gd'
        p.write_text((here/'trace.gd.in').read_text().replace('"qa/controls.gd"',json.dumps(str(root/'qa/controls.gd'))))
        log=subprocess.run(['godot','--headless','--path',str(game),'--script',str(p)],capture_output=True,text=True,timeout=150)
        if log.returncode or 'ERROR:' in log.stderr:raise RuntimeError(log.stderr[-1000:])
        trace=out/'measured.tsv'
        trace.write_text(log.stdout)
    log=trace.read_text().splitlines()
    if len([z for z in log if z.startswith('OK ')])!=6 or any(z.startswith('LOSS ') for z in log):raise RuntimeError('通し確認が未完了です。操作条件を確認してください。')
    marks={}
    for row in log:
        if row.startswith(('LIGHT ','DREAM ')):
            tag,i,t=row.split()
            marks.setdefault((int(i),tag),float(t))
    routes=defaultdict(list)
    for line in log:
        if line.count('\t')!=6:continue
        path,n,l,k,start,life,x=line.split('\t')
        i=int(path)
        routes[i,int(n)].append((float(start)-marks.get((i,'DREAM'),0)*int(n),int(l),k,float(life),int(x)))
    starts={'leaving':0,'hello':1,'sailor':2,'wide':3,'seen':4,'age':4,'long_time':5,'belong':6,'back':6,'test':7,'found':7,'train':8,'where':9,'cute_today':9,'echo':10,'dream':12}
    lines=defaultdict(list)
    timing={}
    for (i,n),events in routes.items():
        scene=0
        for t,l,k,life,x in sorted(events):
            if l==0:scene=starts.get(k,scene)
            if l==1 and k=='week':scene=9
            if l==1 and k=='clothes':scene=2
            if i==3:timing.setdefault(scene,t)
            lines[l,k].append((n,t,life,scene,i,x))
    if set(timing)!=set(range(11)):raise ValueError('場面の境界が変化しました。更新してください。')
    timing[11]=marks[3,'LIGHT']
    ep=float(re.search(r'const EPILOGUE:=([\d.]+)',j)[1])
    timing[12]=timing[11]+ep+.38
    results={}
    def add(tab,head,widths,rows,manual=0):
        h=head.split()
        assert len(widths)==len(h) and all(len(r)==len(h) for r in rows),tab
        assert len(set(r[0] for r in rows))==len(rows),tab
        results[tab]={'headers':h,'widths':widths,'rows':rows,'manual':manual}
    def stage(i):return '%02d %s'%(i,STAGES[i][0])
    def clock(l,k):
        hit=lines[l,k]
        if not hit:return '特殊条件','—','—'
        ns={a[0] for a in hit}
        return ('両方' if len(ns)>1 else '初回' if 0 in ns else '二周目',*[mm(min(a[1] for a in hit if a[0]==n)) if n in ns else '—' for n in (0,1)])
    def srange(durations):
        a,b=min(durations),max(durations)
        return ('%.2f'%a if b==a else '%.2f〜%.2f'%(a,b))
    def place(l,k):
        if k in ['closer','loop'] and l==0:return 6
        if k in ['tomorrow','soonish'] and l==0:return 11
        hits=lines[l,k]
        if not hits:raise ValueError('条件が未登録です '+k)
        return min(h[3] for h in hits)
    inbox=read('inbox').replace('Mail.DINNER_NAME',json.dumps(dinner_name,ensure_ascii=False))
    reply=re.search(r'var reply:=smoothstep\(([0-9.]+),.*?smoothstep\([0-9.]+,([0-9.]+),t',inbox)
    last=float(re.search(r'WORDS.soonish,.*?smoothstep\(([0-9.]+),',inbox)[1])
    fade={'tomorrow':(float(reply[1]),float(reply[2])),'soonish':(last,ep)}
    talk=[]
    friends=re.search(r'const FRIEND:=(\[.*?\])',read('thoughts'),re.S)[1]
    roles={k:'友人' for k in ast.literal_eval(friends)}
    for group,role in [('CALLER','通りの男'),('DATE',dinner_name)]:
        ids=ast.literal_eval(re.search(r'const '+group+r':=(\[.*?\])',d,re.S)[1])
        roles.update(dict.fromkeys(ids,role))
    roles['echo']='背後の声'
    roles['announcement']='車内放送'
    for k,line in w.items():
        i=place(0,k)
        role=roles.get(k,'主人公' if line.startswith('「') else '独白')
        both,a,b=clock(0,k)
        hit=lines[0,k]
        if k in ('tomorrow','soonish'):
            both='鍵あり'
            onset,finish=fade[k]
            a=b='光＋%.2f秒'%onset
            life='%.2f'%(finish-onset)
        elif not hit:life=re.search(r'say\("'+k+r'",([0-9.]+)',read('encounters/mirror'))[1]
        else:life=srange([e[2] for e in hit])
        sort=(i,min((t[0]*400+t[1] for t in hit),default={'closer':999,'loop':998,'tomorrow':1,'soonish':2}.get(k,0)))
        talk.append((sort,[k,stage(i),role,line,both,a,b,life,NOTES.get(k,'場面進行'),'']))
    add('台詞・独白','台詞ID 場面 話者 台詞・独白 周回 初回 二周目 表示秒 条件・合図 制作メモ',[142,184,100,405,103,104,104,128,275,236],[r for _,r in sorted(talk)],1)
    mail=[]
    sources={}
    for group,name in re.findall(r'([\"a-z_,]+):return "([^"]+)"',inbox[inbox.index('func thread'):inbox.index('func notice')]):
        for page in ast.literal_eval('['+group+']'):sources[page]=name
    for page,seq in pages.items():
        for p in range(1,max(2,len(seq)),2):
            k=seq[p] if len(seq)>1 else page
            i=place(1,k)
            location='07 駅・08 終電・12 目覚め' if k=='check' else stage(i)
            when,a,b=clock(1,k)
            event='状態表示' if k in receipts else '履歴' if k=='old' else '受信'
            body=receipts[k] if k in receipts else msg[k].replace('／','\n')
            note='・'.join(filter(None,[sources.get(page,''),stamps.get(k,'')]))
            mail.append([k,location,event,body,note,page,a,b,0 if p==1 else seq[p-1],seq[0] or '返信待ち',''])
    assert len(mail)==len(receipts)+len(msg)-1
    for i,k in enumerate(('busy','meet')):
        mail.append([k if not i else 'meet_light',stage(11),'白地の文字',msg[k],'鍵あり','dawn','光＋0.42秒','光＋0.42秒',2.65*i,5.3,''])
    add('メッセージ','通知ID 場面 区分 画面の文面 補足 グループ 初回 二周目 追加時刻秒 全体秒 制作メモ',[122,216,106,358,113,126,95,95,118,104,232],sorted(mail,key=lambda r:r[6]),1)
    stages=[]
    for i,(name,dress,play,goal,join,again) in enumerate(STAGES):
        start=mm(timing[i]) if i<12 else '鍵なし'
        dur=round(timing[i+1]-timing[i],1) if i<12 else '別経路'
        stages.append(['S%02d'%i,name,start,dur,dress,play,goal,again,join,links['shots'][i],''])
    add('ステージ構成','場面ID 場面 開始 尺の目安秒 衣装 操作・出来事 演出意図 二周目 幕のつなぎ 実画面 制作メモ',[95,187,100,122,226,316,343,321,260,246,220],stages,1)
    q=[]
    for k,labels in questions.items():
        i,cond,yes,no=CHOICES[k]
        q.append([k,stage(i),cond,*labels,yes,no,''])
    q+=[['key',stage(11),'扉まで逃げる','鍵あり','鍵なし','白地に二通の文面と独白、題字へ','自分から振り向く。短髪のカットインを経てすみれで目を覚ます',''],['chase',stage(10),'画面に選択肢を出さない','振り向く','走り続ける','手に捕まる。髪型は振り向いた時点で決まり、暗闇から再開','扉で鍵の有無を判定','']]
    add('分岐管理','分岐ID 場面 発生条件 左・条件A 右・条件B Aの結果 Bの結果 制作メモ',[158,185,236,226,220,310,310,234],q,1)
    params=dict(re.findall(r'const (\w+):=([0-9.]+)',read('encounters/positions')+'\n'+read('encounters/mirror')))
    def param(k):return '%g'%float(params[k])
    rules=[
    (0,'友人の声','長押しで振り向いて離す','初回の手振り','すみれ'),
    (2,'携帯の画面が消える','掴む直前に停止','男の空振りを待つ','ベンチ手前'),
    (2,'足音がひとつ増える','振り向いて牽制','相手がひるんだら離す','橋の下り'),
    (3,'中央の個室','扉の前で長押し','そのまま進むと失敗','入口'),
    (3,'男の足が横切る','鍵が開いてから離す','入室後 '+param('STALL_SAFE')+' 秒以上','入口'),
    (4,'上映中の鍵','鍵を見て離す',param('KEY_FRAME')+' 秒以上、'+param('LIMIT')+' 秒未満。再着席は '+param('RESEAT')+' 秒以内','客席前'),
    (5,'ベッドの男','消えている間に離す','最初の目安 '+param('BED_EMPTY')+'〜'+param('BED_RETURN')+' 秒。繰り返し '+param('BED_REPEAT')+' 秒','浴室手前'),
    (6,'姿見の自分','目が合ったら離す','目が合ってから '+param('GRACE')+' 秒で失敗','姿見の手前'),
    (9,'タクシーの後部ドアが開く','タップで乗る','そのまま歩けば乗り場を通り過ぎる','不動産店の前'),
    (10,'暗闇で友人の声','振り向かず走る','靴とウィッグが脱げ、手が引く','暗闇')]
    ids=['bar','bench','gaze','late','early','row','room','glass','cab','hands']
    assert set(hints)==set(ids[1:])
    ids.extend(['open_read','bar_door','red_coat','cover','room_panel','reverse_clock','first_notice','arrival_clock','safe_reply'])
    rules.extend([
        (0,'「返事は？」','タップでスマホを見る','初回のみ。タップすると「既読」と表示される','すみれ'),
        (0,'扉に手を伸ばす','タップで扉を開ける','取っ手の音から階段へ。押したままでも振り向かない','すみれ'),
        (1,'タクシーと同じ赤い服','後ろを長押しで見る','前にいた一人が消え、背後の一人が残る','繁華街'),
        (5,'食卓の画面が光る','タップで画面を消す','ためらうと独白が変わる','映画館出口'),
        (5,'一番安い部屋を提案される','タップでうなずく','2.3秒待たせるともう一言。男が207を押す','ロビー'),
        (7,'背後の時計が鳴る','長押しで振り返る','文字盤に寄る。十一時、秒針が戻る','ホーム'),
        (9,'新着メッセージ','タップで通知を開く','圏外のまま服装を言い当てられる','帰り道'),
        (9,'待合室の時計','長押しで振り返る','初回は午前1時17分、二周目は乗車前と同じ11時','宿業台'),
        (9,'無事に帰れた？','タップで返信する','返事の内容は出さず、既読のあとに友人からの返信','宿業台')
    ])
    outcomes={
        'bench':'無人のベンチ。桜の裏から上着、スカートの順に落ちる。',
        'gaze':'暗転で橋に戻る。欄干の男と赤いスカーフ。水面に泡。',
        'late':'洗面台の鏡を横切る影。閉まった個室から衣類が出る。',
        'early':'扉が勢いよく閉じる。靴が残り、内側からノックが二度響く。',
        'row':'逆光の観客が席を囲み、頭が背もたれの下へ沈む。',
        'room':'曇りガラスの奥で男が腰をつかむ。二人の影の動きがずれる。',
        'glass':'鏡の前で二人の自分がキスする。',
        'cab':'YELLOW CAB',
        'hands':'手で目を覆った瞬間に音が消える。扉の光だけが残る。'}
    def headline(k):
        if k not in outcomes:return 'なし'
        return 'Game Over　'+(hints[k][0] if k=='hands' else outcomes[k])
    add('ギミック','判定ID 場面 合図 操作 時間・反応 失敗見出し 再挑戦ヒント 再開地点 制作メモ',[114,184,189,214,345,241,357,169,223],[[k,stage(i),cue,control,detail,headline(k),hints[k][1] if k in hints else 'なし',point,''] for k,(i,cue,control,detail,point) in zip(ids,rules)],1)
    assets=[]
    groups={'art/back':'背景','art/actor':'主人公','art/props':'小物','art/people':'登場人物','art/reel':'映写','art/late':'夜の演出','art/after':'ゲームオーバー','audio':'効果音','ui':'画面・書体'}
    for parent in ['art','audio','ui']:
        for f in sorted((game/parent).rglob('*')):
            if f.suffix not in ('.png','.webp','.otf','.wav','.ogg','.svg','.ttf'):continue
            rel=f.relative_to(game)
            assets.append([str(rel),groups.get(str(rel.parent),'人物・演出'),f.name,f.suffix[1:].upper(),f.stat().st_size,hashlib.sha256(f.read_bytes()).hexdigest()[:16],''])
    add('素材管理','素材ID・game内のパス 種類 ファイル 形式 バイト数 内容識別子 制作メモ',[346,140,245,99,120,190,266],assets,1)
    clip=edition.get('clip')
    add('はじめに','項目 内容 補足・リンク',[192,505,430],[
        ['現在の版',version+'　'+edition['name'],edition['status']],
        ['台本の読み方','「台詞・独白」で場面や周回を絞り込めます。発話は話者のそばに、独白は地の文で表示します。','受信文と送り手の区別は「メッセージ」を参照'],
        ['内容',f'台詞・独白 {len(talk)}件　文面 {len(msg)}種　選択表示 {len(questions)}件','失敗は8種類。既読の演出はタップでスキップ。再挑戦のヒントは既読時に3秒待つと現れます。'],
        ['台本の全文',edition['book'],links['source']],
        ['画面付き台本','ダウンロードしてブラウザで開くと、場面ごとの画面と初回・二周目の台詞を確認できます。',links['html']],
        ['終幕の動画',edition['video'],links['video']],
        ['場面別の画像','各場面の代表カット。「ステージ構成」の実画面列にもリンクがあります。',links['pics']],
        ['本稿の保存先','固定した資料と再検証用のデータを保存します。',links['snapshot']],
        ['開始時刻と尺','ステージは初回に振り向き、上映15.8秒で立つ鍵ありの経路。各場面の最初の台詞などを起点に計測。',edition['pace']],
        ['台詞の時刻','初回・二周目の各開始を0分として、6経路で最も早い出現を分秒で記載。表示秒は最短〜最長。','「—」は該当なし。白地の文字は設定値。採用を見送った行は非表示。'],
        ['受信時刻','追加時刻は同じグループの表示開始からの秒数。全体秒は設定上限。友人への返信は時間制限なし。','途中で転換した場合は短くなります。扉の先では端末も吹き出しも表示しません。'],
        ['判断の記録','制作メモ、改善リスト、更新履歴は手入力を保持します。並べ替えは必ず行全体で行ってください。','IDを変えずにメモを追記できます。'],
        ['更新方法','ゲーム改修時にGodotで再計測し、IDで差分を照合して同じ表へ反映。常時同期はありません。',links['tools']],
        *([['場面の動画',clip['note'],clip['url']]] if clip else []),
        ['出典',edition['source'],'本文は dialogue.gd、受信は messages.gd、判定は encounters/ を参照。']
    ],3)
    add('改善リスト','課題ID 優先度 状態 確認したいこと 次の作業 判断・メモ',[108,118,140,302,425,324],[row+[''] for row in ISSUES],5)
    add('更新履歴','版 区分 対象 変更内容 確認結果 保存先',[122,151,260,384,345,290],[[version,*edition['history'],links['snapshot']]],5)
    labels={'場面の動画':'場面の動画を見る','台本の全文':'全文を読む','画面付き台本':'画面付き台本を開く','終幕の動画':'終幕の動画を見る',
            '場面別の画像':'実画面の一覧を開く','本稿の保存先':version+' の資料を開く','更新方法':'更新用ツールと引き継ぎ'}
    for tab,index in [('はじめに',2),('ステージ構成',9),('更新履歴',5)]:
        table=results[tab]
        table['urls']={}
        for row in table['rows']:
            if tab=='はじめに' and row[0] not in labels:continue
            if not row[index].startswith(('https://docs.google.com/','https://drive.google.com/')):
                raise ValueError('資料のURLを確認してください '+row[0])
            table['urls'][row[0]]=[index,row[index]]
            row[index]=labels[row[0]] if tab=='はじめに' else row[1]+'の画面' if tab=='ステージ構成' else version+' の資料'
    if edition.get('pages'):
        if not re.fullmatch(r'https://yukinooooooosan\.github\.io/escape-from-cussing/\?v=[0-9a-f]+(?:-[0-9a-f]+)?',edition['pages']):
            raise ValueError('公開版のURLを確認してください')
        results['はじめに']['urls']['現在の版']=[2,edition['pages']]
    data={'version':version,'tables':results,'links':links,'source':hashlib.sha256(''.join(read(s) for s in ('dialogue','thoughts','messages','journey','inbox')).encode()).hexdigest()}
    (out/'managed.json').write_text(json.dumps(data,ensure_ascii=False,indent=1)+'\n')
    print({k:len(v['rows']) for k,v in results.items()})
if __name__=='__main__':
    a=argparse.ArgumentParser()
    a.add_argument('--project',type=Path,default=here.parents[1])
    a.add_argument('--out',type=Path,required=True)
    a.add_argument('--version',required=True)
    a.add_argument('--links',type=Path,required=True)
    a.add_argument('--trace',type=Path)
    opt=a.parse_args()
    build(opt.project.resolve(),opt.out.resolve(),json.loads(opt.links.read_text()),opt.version,opt.trace)
