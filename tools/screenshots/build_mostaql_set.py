import os
from PIL import Image, ImageDraw, ImageFont
A='/home/claude/yas-martix/test/admin/screenshots/out'
M='/home/claude/yas-martix/test/screenshots/out'
O='/home/claude/mostaql'
admin=['dashboard_desktop','orders_desktop','orders_details_desktop','products_desktop','products_edit_full','products_desktop+loading','customers_details_desktop','media_desktop','banners_create_desktop+picker','coupons_desktop','pages_edit_desktop','settings_desktop']
app=sorted({f.rsplit('_',1)[0] for f in os.listdir(M)})
font='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
for mode in ['light','dark']:
  for kind,names,src in [('mobile_app',app,M),('admin_dashboard',admin,A)]:
    d=f'{O}/{mode}/{kind}'; os.makedirs(d,exist_ok=True)
    for i,n in enumerate(names,1):
      if '+' in n: b,s=n.split('+'); f=f'{src}/{b}_{mode}_{s}.png'; base=f'{b}_{s}'
      else: f=f'{src}/{n}_{mode}.png'; base=n
      if kind=='mobile_app': base=n.split('_',1)[1]
      Image.open(f).convert('RGB').save(f'{d}/{i:02d}_{base}.png')
  bg=(244,245,250) if mode=='light' else (18,18,24)
  fg=(20,20,30) if mode=='light' else (240,240,245)
  W,H=2400,1350
  c=Image.new('RGB',(W,H),bg); dr=ImageDraw.Draw(c)
  dr.ellipse((1550,330,2950,1730),fill=(76,96,255))
  pw,ph=430,931
  for i,p in enumerate(['03_home','05_product_details','07_cart','11_profile']):
    im=Image.open(f'{M}/{p}_{mode}.png').resize((pw,ph),Image.LANCZOS)
    x=230+i*520; y=330 if i%2 else 260
    mask=Image.new('L',(pw,ph),0); ImageDraw.Draw(mask).rounded_rectangle((0,0,pw,ph),48,fill=255)
    dr.rounded_rectangle((x-12,y-12,x+pw+12,y+ph+12),58,fill=(30,30,36))
    c.paste(im,(x,y),mask)
  dr.text((230,60),'Yas-Martix  ·  Flutter E-commerce App',font=ImageFont.truetype(font,64),fill=fg)
  dr.text((232,150),'Firebase · Cubit · Light & Dark · Responsive',font=ImageFont.truetype(font,34),fill=(76,96,255))
  c.save(f'{O}/{mode}/00_cover_mobile_app.png')
  c=Image.new('RGB',(W,H),bg); dr=ImageDraw.Draw(c)
  dr.ellipse((-600,700,700,2000),fill=(76,96,255))
  im=Image.open(f'{A}/dashboard_desktop_{mode}.png').resize((1920,1200),Image.LANCZOS).crop((0,0,1920,1000))
  x,y=240,280
  dr.rounded_rectangle((x-14,y-60,x+1920+14,y+1000+14),24,fill=(30,30,36))
  for k,col in enumerate([(255,95,87),(255,189,46),(40,200,64)]): dr.ellipse((x+10+k*34,y-42,x+32+k*34,y-20),fill=col)
  c.paste(im,(x,y))
  dr.text((240,60),'Yas-Martix  ·  Flutter Web Admin Dashboard',font=ImageFont.truetype(font,64),fill=fg)
  dr.text((242,150),'Orders · Products · Media · Customers · Store Pages',font=ImageFont.truetype(font,34),fill=(76,96,255))
  c.save(f'{O}/{mode}/00_cover_admin_dashboard.png')
