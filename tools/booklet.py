from docx import Document
from docx.shared import Mm,Pt,RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH as Align, WD_TAB_ALIGNMENT
from docx.enum.style import WD_STYLE_TYPE
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from pathlib import Path
import argparse
d=Document()
s=d.sections[0]
s.page_width=Mm(172);s.page_height=Mm(258)
s.left_margin=s.right_margin=Mm(15);s.top_margin=Mm(15);s.bottom_margin=Mm(16)
s.footer_distance=Mm(7);s.different_first_page_header_footer=True
parser=argparse.ArgumentParser(description='Render a Japanese stage guide with the frames from qa/gallery.gd')
parser.add_argument('gallery',type=Path)
parser.add_argument('output',type=Path)
params=parser.parse_args()
art=params.gallery
out=params.output
out.mkdir(parents=True,exist_ok=True)
base='Cruising-plan'
ink='211F27';wine='772E43';muted='575763';teal='225954'
sans='Noto Sans CJK JP';serif='Noto Serif CJK JP'
def node(t,**attrs):
 e=OxmlElement('w:'+t)
 for k,v in attrs.items():e.set(qn('w:'+k),str(v))
 return e
def font(el,name,pt,bold,col):
 f=el.font;f.name=name;f.size=Pt(pt);f.bold=bold;f.color.rgb=RGBColor.from_string(col)
 pr=el._element.get_or_add_rPr();fs=pr.find(qn('w:rFonts'))
 for k in list(fs.attrib):del fs.attrib[k]
 for k in ['ascii','eastAsia','hAnsi','cs']:fs.set(qn('w:'+k),name)
 lang=node('lang',val='en-US',eastAsia='ja-JP');pr.append(lang)
def sty(n,face,sz,lh,clr=ink,b=False,bef=0,aft=0):
 st=d.styles[n] if n in d.styles else d.styles.add_style(n,WD_STYLE_TYPE.PARAGRAPH)
 font(st,face,sz,b,clr)
 pp=st._element.get_or_add_pPr()
 for el in list(pp):
  if el.tag in [qn('w:pBdr'),qn('w:contextualSpacing')]:pp.remove(el)
 pp.append(node('snapToGrid',val='0'))
 f=st.paragraph_format;f.space_before=Pt(bef);f.space_after=Pt(aft);f.line_spacing=Pt(lh);f.widow_control=False
 return st
sty('Normal',sans,11.5,18.5,ink,False,0,4)
sty('Title',serif,25,41,ink,True,10,0)
sty('Heading 1',serif,23,36,ink,True,3,3)
sty('Heading 2',sans,13.5,22,ink,True,10,3)
sty('Folio',sans,8.5,13,muted)
sty('Tagline',serif,14,23,wine,True,1,8)
sty('Kicker',sans,10,16,wine,True,0,1)
sty('Small',sans,9.5,15,muted,False,3,3)
sty('Tab',sans,10.5,16.7,ink)
sty('Lead',serif,15,25,ink,True,13,8)
sty('After',sans,11,18,muted,False,0,3)
sty('Credit',sans,9.5,15,muted,False,0,5)
sty('Beat',sans,12,21,ink,True,10,4)
sty('Bookend',serif,17,29,wine,True,1,6)
def p(txt,style='Normal',color=None,center=False,new=False):
 t=d.add_paragraph(style=style)
 if new:t.paragraph_format.page_break_before=True
 r=t.add_run(txt)
 if color:r.font.color.rgb=RGBColor.from_string(color)
 if center:t.alignment=Align.CENTER
 return t
def inline(q,path,w):
 image=q.add_run()
 font(image,sans,1,False,ink)
 image.add_picture(str(path),width=Mm(w))
def pic(path,caption):
 q=d.add_paragraph();q.paragraph_format.first_line_indent=Pt(0);q.alignment=Align.CENTER;q.paragraph_format.line_spacing=1.05;q.paragraph_format.space_after=Pt(1);q.paragraph_format.space_before=Pt(6)
 inline(q,path,141.4)
 p(caption,'Credit')
def h(x):p(x,'Heading 2')
def text2(a,b):h(a);p(b)
def table(rows,widths=(35,107),col=None,pad=67):
 t=d.add_table(rows=0,cols=len(widths));t.autofit=False
 for k,w in enumerate(widths):t.columns[k].width=Mm(w)
 cm=node('tblCellMar')
 for edge,val in [('top',pad),('bottom',pad),('left',112),('right',101)]:cm.append(node(edge,w=val,type='dxa'))
 t._tbl.tblPr.append(cm)
 for i,row in enumerate(rows):
  rr=t.add_row()
  if i==0:rr._tr.get_or_add_trPr().append(node('tblHeader'))
  for j,(c,tx) in enumerate(zip(rr.cells,row)):
   c.width=Mm(widths[j]);shade=(col or accent) if i==0 else ('F3EFEA' if i%2==1 else 'FBF9F6')
   c._tc.get_or_add_tcPr().append(node('shd',fill=shade))
   para=c.paragraphs[0];para.style='Tab';r=para.add_run(tx)
   if i==0:r.font.color.rgb=RGBColor.from_string('FFFFFF');r.bold=True
   elif not j:r.bold=True
 return t
foot=s.footer.paragraphs[0];foot.style='Folio';foot.add_run('ESCAPE FROM CRUISING        ステージ企画書')
foot.paragraph_format.tab_stops.clear_all();foot.paragraph_format.tab_stops.add_tab_stop(Mm(141), WD_TAB_ALIGNMENT.RIGHT);foot.add_run('\t')
foot._p.append(node('fldSimple',instr='PAGE'))
def start(tag,title,subtitle,clr=wine):
 global accent
 accent=clr
 p(tag,'Kicker',clr,new=True);p(title,'Heading 1');p(subtitle,'Tagline',clr)
def stage(num,title,sub,costume,clr=wine):
 start('STAGE  '+num+'      ／      '+costume,title,sub,clr)
def note(title,txt):
 p(title,'Beat',accent);p(txt,'After')
d.core_properties.title='女装ハッテン場からの脱出 〜Escape from Cruising〜　ステージ企画書'
d.core_properties.subject='女装サロンを含む実装版の進行と演出'
d.core_properties.author='Escape from Cruising'
def screen(n):
 path=art/(n+'.jpg')
 if not path.exists():path=art/(n+'.png')
 return path

def pair(a,b,cap):
 t=d.add_table(rows=1,cols=3)
 t.autofit=False
 t._tbl.tblPr.append(node('tblCellMar'))
 cm=t._tbl.tblPr[-1]
 for edge in ['top','bottom','left','right']:cm.append(node(edge,w=0,type='dxa'))
 for j,w in enumerate([69.75,2.5,69.75]):
  t.columns[j].width=Mm(w)
  c=t.cell(0,j)
  c.width=Mm(w)
  if j==1:continue
  q=c.paragraphs[0]
  q.alignment=Align.CENTER
  q.paragraph_format.line_spacing=1.02
  q.paragraph_format.space_after=Pt(1)
  inline(q,screen(a if not j else b),w-.3)
 p(cap,'Credit')

p('ゲーム企画書　　　横スクロール心理ホラー　　　　　  実装版  02','Kicker')
p('女装ハッテン場からの脱出','Title')
p('〜Escape from Cruising〜','Bookend')
pic(screen('BYE_0189'),'一晩の始まり。バー「夜桜」で、友人に手を振る。')
p('最初は、友人に別れを告げるために振り向く。\n最後は、振り向かずに走り抜ける。','Lead')
p('いつものバーから家に帰る。歩くたび、誰かとの距離が近くなる。夜桜の公園を抜ける頃には、今いたはずの場所さえ信用できない。駅へ向かう前に、見覚えのある女装サロンでもう一度、鏡の前に立つ。')
p('Godot 4.8　／　スマートフォン横画面・PC　／　ワンボタン\n想定 3〜5分　　登場人物は全員成人','Beat',wine)
p('以下に攻略の手がかりと結末を含む。掲載画像はすべて本編の動作画面。','Small')
start('構成一覧      ／      実装した順路','一晩の帰り道','ラブホテルを出ると、女装サロンの鏡台がある。')
p('場所を示す字幕や章の切れ目は置かず、同じ歩みでつなぐ。衣装の変化を知る手掛かりは、靴音、鏡、手元に戻ってくるバッグ。')
table([('場面','身につけるもの','そこでの判断'),('00　女装バー','私服・パンプス','振り向いて手を振る。'),('01　繁華街','同じ私服','呼びかけへの返事は自由。'),('02　公園','セーラー服','腕をかわし、追手を見る。'),('03　公衆トイレ','制服からOL姿','個室で足音を聞く。'),('04　成人映画館','OL姿','いつ映画を切り上げるか。'),('05　ラブホテル','白いバスローブ','男のいない時に出る。'),('06　女装サロン','冒頭の私服','鏡に残るものを確かめる。'),('07　駅','私服・バッグ','向こう側の男を見てもよい。'),('08　終電','同じ私服','窓に映る自分を通り過ぎる。'),('09　帰り道','同じ私服','明かりがなくなっても進む。'),('終幕　暗闇と光','靴とウィッグを失う','呼ばれても振り向かない。')],(37,39,66),pad=62)
note('場所で意味が変わる操作','指を離すと歩く。触れている間は足を止めて振り向く。個室、座席、シャワーの前では、同じ長押しがその場の行動に変わる。数字は本書の整理用。')
note('人から、夢へ','序盤は友人と、早合点した通りの男。公園からは、歩調を合わせる人や距離を詰めてくる人。映画館とホテルの先では時間や間取りが狂い、帰り道の最後に初めて、持ち主のいない手が現れる。')
stage('00','女装バー「夜桜」','「もう帰っちゃうの？」','生成りのブラウス・臙脂のスカート','8C3550')
pic(screen('STOOL_0057'),'「じゃ、そろそろ帰るね」　主人公はまだスツールに腰掛けている。')
h('最初の一往復')
p('店先の画面で一度押して離す。スツールから立ち上がり、バッグの紐を持ち直して歩く。友人が呼ぶと、主人公は店の中で足を止める。')
table([('入力','演技と反応'),('長押し','まず顔が動き、肩、腰がついていく。友人も手を上げる。'),('「またね」','主人公が手を振る。案内も、指を離す言葉に変わる。'),('指を離す','腕が下がり、前へ向き直って歩き出す。')])
note('外へ','店の扉に手を伸ばす。金具が鳴り、通りの光が絨毯に差す。店の外壁を通るうちに店内の声が遠くなる。')
stage('01','深夜の繁華街','「ねえ、お姉さん。ひとり？」','バーと同じ私服・パンプス','693E68')
pic(screen('x03860'),'横丁から交差点に出る。濡れた路面に看板の光とタクシーの灯りが伸びる。')
text2('返事はどちらでもいい','振り向くと男は「えっ！？　女装？」と身を引く。通り過ぎると「……あ、どうも」。どちらでも、この後の展開は同じ。')
pair('x05280','x05920','左はコンビニの白い光。右は視界を横切る前景の桜。')
note('次の一歩','桜の幹が全身を隠す。同じ歩調のまま、足元からローファーの音がする。着替えを説明しない。')
stage('02','夜桜の公園','二つのベンチ。手を止めるのは、どちらの男か。','セーラー服・ローファー','20534B')
pic(screen('bench_0047'),'身を乗り出す二人目の男。判断の合図は腰と手の動き。')
text2('早く止まりすぎても、もう一度近づける','一人目は携帯を見ている。二人目が腰を浮かせたら長押しし、手が空を切るまで待つ。男は周囲をうかがい、座り直す。')
pair('x08820','gaze_0110','左は池に架かる橋。右は主人公の後ろから足音を重ねる追手。')
note('振り向く理由が変わる','下りたところで他人の足音が混じる。今度は後ろを見続けて、目をそらさせる。池の向こうに残る影と、空のブランコに判定はない。')
stage('03','公衆トイレ','息、止めなきゃ。','ローファーからパンプスへ','235C58')
pic(screen('STALL_0184'),'空いているのは中央の個室。男が戸口の前で一度立ち止まる。')
text2('指を離す瞬間','空室の前で長押しする。通り過ぎても、男のいる間に飛び出しても捕まる。鍵の音を聞き、男の歩く向きを見送ってから外へ。')
pair('STALL_0273','STALL_0395','男の両脚で隠れた数コマのうちに、ストッキングとパンプスに替わる。')
note('出口の向こう','姿を現すと、濃い色のスーツを着ている。目隠しのタイル壁を抜ける。換気扇に混じっていた音が、映写機の音に変わっている。')
stage('04','成人映画館','あの席から、誰が撮ってたの？','OL姿・パンプス','61355B')
pic(screen('SEAT_0459'),'映画に映るのは、さっき別れた友人と、彼女に手を振る自分。')
text2('続きを見ていたい','立ち見で一度止まる。長押しで明るい空席に腰を下ろす。指をすぐ離しても先へ進める。座っていると、離れた席の男が二度席を替えて隣まで来る。')
pair('SEAT_0754','SEAT_1592','隣の男。背後に増える客。やがて、映画を観ているのは自分だけになる。')
note('立つ理由','長居をすると囲まれる。数字で急かさず、座面のきしみと視線で知らせる。立ち去っても移った男はその席に残る。')
stage('05','ラブホテル','まだ、沈んでる。','OL姿からバスローブへ','87364E')
pic(screen('BATH_0260'),'曇りガラスの奥に主人公の輪郭。右には白いローブの男が座っている。')
text2('視線はベッドへ','浴室前で長押し。水を浴びている間は安全で、何度でも機会が来る。テレビが暗くなっても、男の輪郭は消えない。確かめるのはベッドの上。')
pair('BATH_0443','x19633','消えた後のくぼみ。白いバスローブとスリッパで外へ。')
note('離した瞬間に決まる','男がいれば捕まる。いないときに離せば、出る途中で男が戻っても通れる。もう一つの「302」の扉の先に、見覚えのある灯りがある。')
stage('06','女装サロン','この鏡、知ってる。','白いバスローブから、冒頭の私服へ','81354D')
pic(screen('VANITY_0331'),'バッグも、ここに。振り向く前から、鏡の中だけが少し遅れている。')
text2('戻ってくるもの','ホテルからローブ姿のまま入る。鏡台で足を止め、バッグに手を伸ばす。電球が一度消え、灯りが戻ると、バーを出た時の服とパンプスに戻っている。')
pair('VANITY_0134','x21740','左は着替え前の鏡台。右は振り向いた時だけ顔が残る、もう一枚の鏡。')
note('与えられた一息','ここでの振り向きは任意。「撮影禁止」の札が「撮影中」になる。映画館で感じた視線をもう一度思い出させ、誰にも捕まらず駅へ送り出す。')
stage('07','郊外の駅','歩くたび、向こうのホームも一歩進む。','私服・バッグ・パンプス','314F62')
pic(screen('x22928'),'線路の向こう、街の灯りとホームの間に帽子の男がいる。')
text2('同じ歩調','ホームは空が見えるほど広い。立ち止まると向こうの男も歩みを止める。振り向いても襲ってはこない。次の瞬間、列車が間を横切る。')
pair('x23580','x24420','一度列車が通ると、向かいのホームにはもう誰もいない。時計の針だけが戻る。')
note('乗車','手前の車体が画面を覆っている間に乗り込む。衣装もバッグもそのまま。帰ろうとしている人の日常を、しばらく取り戻す。')
stage('08','終電','……あと一駅。','私服・バッグ・パンプス','445164')
pic(screen('x25730'),'窓の暗がりに、自分の顔が透ける。吊り革は車両の揺れから少し遅れて動く。')
text2('過ぎていく窓明かり','赤い座席、くすんだ金属、流れる窓の灯り。向かいの男と目を合わせていた場合だけ、もう一つの顔が一瞬現れる。ここでも正解は求めない。')
pair('x26730','ARRIVE_0147','座席の終わりまで進むと、車体がもう一度視界を遮る。')
note('降車','ドアが過ぎると、さっきの駅を左右から見直したような景色になる。時計がさらに速く戻っている。住宅街へ向かう。')
stage('09','帰り道','空が消える。家が消える。足元が消える。','冒頭の私服','374653')
pic(screen('x29930'),'閉じた商店街。輪郭の残る道の先で、最後の明かりが消えていく。')
text2('光が一つずつなくなる','車内音が離れ、ホームの響きも消える。屋根と空、建物、路面の照り返しの順に暗くなる。残るのは主人公の足音と歩く姿。')
pair('x31010','x31891','道の名残から、地面さえない黒へ。約5秒、追ってくるものはいない。')
note('走り出す前に','何もないうちは普通に振り向ける。まだ誰かがいる気がして、一度確かめる時間。ここで押していた指や、アプリ復帰の入力で即座に捕まることはない。')
stage('FINAL','暗闇と光','「もう帰っちゃうの？」','パンプスとウィッグが外れる','433549')
pic(screen('CHASE_0618'),'片方の靴を落としてよろめく。もう片方の靴は、次の一歩を支えている。')
text2('ここだけは振り向かない','背後から手がいくつも伸びてくる。初めて全力で走り、バッグ、靴、ウィッグを落とす。最初に聞いた言葉がもう一度だけ届く。ここで画面に触れると捕まる。')
pair('CHASE_1076','CHASE_1966','髪が短くなっても同じ人が走る。追う手のほうが先に力を失い、呼吸と光が戻る。')
note('終わり','駆け足が歩みに戻り、光が画面を包む。白い画面に初めて正式タイトルが現れる。家に帰れたかどうかは描かない。')
start('操作設計      ／      ここからは検証用の数値','長押しと、離す瞬間','画面には、あと何秒かを表示しない。',teal)
p('操作はタッチ、左クリック、スペースキーのいずれか一つ。押した時点で進行を止め、顔、肩、腰を順に動かす。視界が少し遅れて背後に移る。')
table([('場面','操作と判定の目安'),('バー','友人を見るまで長押し。「またね」の後、離す。'),('ベンチ','腰を上げ始めたら止まる。そこから0.55秒で接触判定。0.75秒で空振りが確定。'),('追手','後ろを見続ける。顔と視界が向いた後、約0.38秒で相手がひるむ。'),('個室','入口で押し、3.84秒以上待つ。靴の切り替えは2.73秒付近。'),('映画館','着席動作に入った直後でも離せる。17.60秒で囲まれる。'),('ホテル','7.80秒ごとに繰り返す。4.35秒から7.18秒の直前までが安全。'),('終幕','追跡開始0.72秒後から15.10秒の直前までに新しく押すと捕まる。手が引く間に光が戻る。')],(31,111),pad=70)
note('失敗と復帰','7種類の失敗演技と短いヒントがある。同じ操作で少し手前から再開。画面の縦横切替やタブ移動の際は、復帰操作までゲーム内の時計を止める。')
note('一つのボタンで違う判断をさせる','友人の声には応えてほしい。公園では早めに足を止める。個室は通り過ぎるまで待ち、映画館では居心地の悪さに気づいて立つ。ホテルでは人が消えたら離し、最後の声は受け流す。')
start('試遊記録      ／      計測と検証','どれくらいの夜か','映画を観る長さと、失敗後の立て直しが時間を変える。')
table([('自動入力で試した遊び方','所要時間'),('街の声を無視し、映画館ですぐ退席','4分13秒'),('寄り道あり、映画を8.8秒鑑賞','4分26秒'),('寄り道あり、映画を16.8秒鑑賞','4分34秒'),('ベンチで失敗、個室で早出、ホテルで失敗','4分54秒'),('7通りの失敗をすべて経験','5分56秒')],(101,41),pad=80)
p('上3行は開始から白い画面まで。下2行は映画6.5秒、ヒント各2.5秒、題字が揃うまでの2.33秒を含む。初見の人の実測時間ではない。','Small')
text2('画面で確認したこと','座るときの膝と裾、片足だけの靴、鏡に残るローブ。個室では押す位置を3通り変え、着替え前後の4コマで足元が隠れることを確かめた。')
pair('VANITY_0331','LIGHT_0250','改訂版のサロンと結末。実画面の連続比較は別冊の画面記録に収録。')
note('検証の範囲','Godot 4.8 とローカルのWeb版で通しを確認。スマートフォンは画面サイズとタッチの再現で、実機の熱や電池消費、人による難易度の評価は別途確認が必要。')
d.save(out/(base+'.docx'))
print(out/(base+'.docx'))
