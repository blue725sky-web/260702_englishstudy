from PIL import Image, ImageDraw, ImageFont
import sys
F='/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc'; FB='/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc'
import os
if not os.path.exists(FB): FB=F
f=lambda s,b=False: ImageFont.truetype(FB if b else F, s, index=0)
BG=(251,248,242); INK=(52,62,80); RED=(216,68,58); GOLD=(190,140,40); SUB=(110,118,130)
P=760; CAP=250; M=40; W=3*P+4*M
steps=[
 ("台座を本体・下にはめる","金の台座を下からはめ込む。","ゆるい時は点で接着剤を数か所。"),
 ("つり輪キャップを内側から通す","本体・上の内側から差し込み、","上の穴へ押し上げる（断面図）。"),
 ("笠をかぶせる","キャップの頭に通し、上の円すいへ","かぶせる。ゆるければ接着してOK。"),
 ("ハトメを糸の出口にさす","外側から押し込む（接着しない）。","→ 下の「ハトメの開け閉め」へ"),
 ("毛糸を入れて、上をのせて回す","出口を後ろに、ツメを溝に合わせて","のせ、上から見て時計回りに35°カチッ。"),
 ("完成！カバンに吊るす","つり輪に丸カン＋ナスカンを付ける。","糸は後ろの泡の出口から引き出す。"),
]
H=150+2*(P+CAP+M)+560
S=Image.new('RGB',(W,H),BG); d=ImageDraw.Draw(S)
d.text((M,40),"金魚提灯 Yarn Holder　組み立て方",font=f(64,True),fill=INK)
d.text((M+1080,62),"部品：本体・下／本体・上（青）　台座・キャップ・笠・ハトメ（金）",font=f(32),fill=SUB)
for i,(t,a,b) in enumerate(steps):
    cx=M+(i%3)*(P+M); cy=150+(i//3)*(P+CAP+M)
    d.rounded_rectangle([cx,cy,cx+P,cy+P+CAP],radius=28,fill=(255,255,255),outline=(225,218,205),width=3)
    im=Image.open(f'as{i+1}.png').convert('RGBA').resize((P-20,P-20),Image.LANCZOS)
    bg=Image.new('RGBA',im.size,(255,255,255,255)); bg.alpha_composite(im)
    S.paste(bg.convert('RGB'),(cx+10,cy+10))
    d.ellipse([cx+24,cy+24,cx+104,cy+104],fill=RED); n=str(i+1)
    tw=d.textlength(n,font=f(52,True)); d.text((cx+64-tw/2,cy+26),n,font=f(52,True),fill='white')
    d.text((cx+30,cy+P+12),t,font=f(42,True),fill=INK)
    d.text((cx+30,cy+P+90),a,font=f(32),fill=INK); d.text((cx+30,cy+P+140),b,font=f(32),fill=INK)
# 下段：ハトメの開け閉め
by=150+2*(P+CAP+M); d.rounded_rectangle([M,by,W-M,by+520],radius=28,fill=(255,255,255),outline=(225,218,205),width=3)
d.text((M+30,by+20),"ハトメの開け閉め（出口を外から見たところ）",font=f(42,True),fill=GOLD)
for k,(fn,lab,col) in enumerate([('as7a.png','ひらく：すき間を下（本体の切れ目側）に',RED),('as7b.png','とじる：180°回してすき間を上に',(40,120,200))]):
    x=M+30+k*470; im=Image.open(fn).convert('RGB').resize((420,420),Image.LANCZOS); S.paste(im,(x,by+85))
    d.rounded_rectangle([x,by+85,x+420,by+505],radius=6,outline=col,width=4)
    d.text((x+12,by+92),['ひらく','とじる'][k],font=f(34,True),fill=col)
tx=M+30+2*470+30; ty=by+95
lines=[("編みかけの毛糸を入れるとき",True),
 ("① ハトメのすき間を下（切れ目側）に向ける",False),
 ("② 本体・上のふちの切れ目から糸をすべらせ、",False),
 ("　 ハトメの穴まで送る",False),
 ("③ ハトメを180°回して、すき間を上に → 糸が戻らない",False),
 ("あける時",True),
 ("本体・上を反時計回り（上から見て）に35°回して持ち上げる",False),
 ("※ ハトメは接着しないこと。印刷のふち（ブリム）・バリは先に取る",False)]
for s_,b in lines:
    d.text((tx,ty),s_,font=f(36 if b else 31,b),fill=GOLD if b else INK); ty+=56 if b else 50
S.save(sys.argv[1]); print(S.size)
