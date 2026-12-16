import os, json
from PIL import ImageFilter
from PIL import Image, ImageDraw, ImageFont
A='test/admin/screenshots/out'
M='test/screenshots/out'
O='build/mostaql'
admin=['dashboard_desktop','orders_desktop','customers_desktop','orders_details_desktop','products_desktop','products_edit_full','products_desktop+loading','customers_details_desktop','media_desktop','banners_create_desktop+picker','coupons_desktop','pages_edit_desktop','settings_desktop']
app=sorted({f.rsplit('_',1)[0] for f in os.listdir(M) if f.endswith('.png')})
def blurred(png):
  # Personal data marked by the screenshot test is blurred away.
  im=Image.open(png).convert('RGB')
  side=png[:-4]+'.json'
  for l,t,r,b in (json.load(open(side)) if os.path.exists(side) else []):
    l,t=max(l-6,0),max(t-4,0); r,b=min(r+6,im.width),min(b+4,im.height)
    if r<=l or b<=t: continue
    box=im.crop((l,t,r,b))
    small=box.resize((max(1,(r-l)//12),max(1,(b-t)//12)))
    im.paste(small.resize(box.size,Image.BILINEAR).filter(ImageFilter.GaussianBlur(6)),(l,t))
  return im
font='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
for mode in ['light','dark']:
  for kind,names,src in [('mobile_app',app,M),('admin_dashboard',admin,A)]:
    d=f'{O}/{mode}/{kind}'; os.makedirs(d,exist_ok=True)
    for i,n in enumerate(names,1):
      if '+' in n: b,s=n.split('+'); f=f'{src}/{b}_{mode}_{s}.png'; base=f'{b}_{s}'
      else: f=f'{src}/{n}_{mode}.png'; base=n
      if kind=='mobile_app': base=n.split('_',1)[1]
      blurred(f).save(f'{d}/{i:02d}_{base}.png')
  bg=(244,245,250) if mode=='light' else (18,18,24)
  fg=(20,20,30) if mode=='light' else (240,240,245)
  W,H=2400,1350
  c=Image.new('RGB',(W,H),bg); dr=ImageDraw.Draw(c)
  dr.ellipse((1550,330,2950,1730),fill=(76,96,255))
  pw,ph=430,931
  for i,p in enumerate(['09_home','15_product_details','19_cart','24_profile']):
    im=blurred(f'{M}/{p}_{mode}.png').resize((pw,ph),Image.LANCZOS)
    x=230+i*520; y=330 if i%2 else 260
    mask=Image.new('L',(pw,ph),0); ImageDraw.Draw(mask).rounded_rectangle((0,0,pw,ph),48,fill=255)
    dr.rounded_rectangle((x-12,y-12,x+pw+12,y+ph+12),58,fill=(30,30,36))
    c.paste(im,(x,y),mask)
  dr.text((230,60),'Yas-Martix  ·  Flutter E-commerce App',font=ImageFont.truetype(font,64),fill=fg)
  dr.text((232,150),'Firebase · Cubit · Light & Dark · Responsive',font=ImageFont.truetype(font,34),fill=(76,96,255))
  c.save(f'{O}/{mode}/00_cover_mobile_app.png')
  c=Image.new('RGB',(W,H),bg); dr=ImageDraw.Draw(c)
  dr.ellipse((-600,700,700,2000),fill=(76,96,255))
  im=blurred(f'{A}/dashboard_desktop_{mode}.png').resize((1920,1200),Image.LANCZOS).crop((0,0,1920,1000))
  x,y=240,280
  dr.rounded_rectangle((x-14,y-60,x+1920+14,y+1000+14),24,fill=(30,30,36))
  for k,col in enumerate([(255,95,87),(255,189,46),(40,200,64)]): dr.ellipse((x+10+k*34,y-42,x+32+k*34,y-20),fill=col)
  c.paste(im,(x,y))
  dr.text((240,60),'Yas-Martix  ·  Flutter Web Admin Dashboard',font=ImageFont.truetype(font,64),fill=fg)
  dr.text((242,150),'Orders · Products · Media · Customers · Store Pages',font=ImageFont.truetype(font,34),fill=(76,96,255))
  c.save(f'{O}/{mode}/00_cover_admin_dashboard.png')

# ---------- Mostaql upload set: 1 cover + 20 gallery images ----------
U=f'{O}/upload'; os.makedirs(U,exist_ok=True)
BLUE=(76,96,255)
def F(n): return ImageFont.truetype(font,n)
def phone(img,w):
  h=int(w*img.height/img.width); im=img.resize((w,h),Image.LANCZOS)
  r=int(w*0.11); fr=Image.new('RGBA',(w+24,h+24),(0,0,0,0))
  ImageDraw.Draw(fr).rounded_rectangle((0,0,w+23,h+23),r+12,fill=(28,28,34))
  m=Image.new('L',(w,h),0); ImageDraw.Draw(m).rounded_rectangle((0,0,w-1,h-1),r,fill=255)
  fr.paste(im,(12,12),m); return fr
def board(name,title,sub,shots,mode='light'):
  W,H=2400,1500
  bg=(244,245,250) if mode=='light' else (18,18,24); fg=(20,20,30) if mode=='light' else (240,240,245)
  c=Image.new('RGB',(W,H),bg); d=ImageDraw.Draw(c)
  d.ellipse((W-700,H-600,W+500,H+600),fill=BLUE)
  d.text((120,70),title,font=F(68),fill=fg); d.text((122,165),sub,font=F(34),fill=BLUE)
  n=len(shots); pw=460 if n<=4 else 390; gap=(W-240-n*(pw+24))//max(n-1,1)
  for i,(s,m) in enumerate(shots):
    p=phone(blurred(f'{M}/{s}_{m}.png'),pw)
    x=120+i*(pw+24+gap); y=270+(40 if i%2 else 0)
    c.paste(p,(x,y),p)
  c.save(f'{U}/{name}.jpg',quality=92)
def desk(name,title,sub,src,mode):
  W,H=2400,1500
  bg=(244,245,250) if mode=='light' else (18,18,24); fg=(20,20,30) if mode=='light' else (240,240,245)
  c=Image.new('RGB',(W,H),bg); d=ImageDraw.Draw(c)
  d.ellipse((-500,H-500,600,H+600),fill=BLUE)
  d.text((120,60),title,font=F(64),fill=fg); d.text((122,150),sub,font=F(32),fill=BLUE)
  im=blurred(src); im=im.resize((2112,int(2112*im.height/im.width)),Image.LANCZOS).crop((0,0,2112,1180))
  x,y=144,270
  d.rounded_rectangle((x-12,y-52,x+2112+12,y+1180+12),20,fill=(30,30,36))
  for k,col in enumerate([(255,95,87),(255,189,46),(40,200,64)]): d.ellipse((x+8+k*30,y-38,x+28+k*30,y-18),fill=col)
  c.paste(im,(x,y)); c.save(f'{U}/{name}.jpg',quality=92)
L='light'; D='dark'
boards=[
 ('01_welcome','Welcome & Onboarding','Animated onboarding and a friendly first screen',[('01_onboarding_1',L),('02_onboarding_2',L),('03_onboarding_3',L),('07_account_created',L)]),
 ('02_auth','Sign In & Sign Up','Email, Google and Facebook sign-in, email verification, password reset',[('04_login',L),('05_sign_up',L),('06_verify_email',L),('08_forgot_password',L)]),
 ('03_home_store','Home & Store','Categories, banners, featured brands and popular products',[('09_home',L),('10_store',L),('11_category',L),('12_brand_products',L)]),
 ('04_browse','Browse, Search & Wishlist','Sorting, search by product or brand, saved favourites',[('13_all_products',L),('14_search',L),('18_wishlist',L)]),
 ('05_product','Product Details & Reviews','Gallery, colours and sizes, ratings and customer reviews',[('15_product_details',L),('16_reviews',L),('17_write_review',L)]),
 ('06_checkout','Cart & Checkout','Promo codes, tax and shipping, six payment methods',[('19_cart',L),('20_checkout',L),('21_choose_payment',L),('22_order_placed',L)]),
 ('07_account','Orders & Account','Order tracking, profile and saved addresses',[('23_orders',L),('24_profile',L),('25_edit_profile',L),('26_addresses',L)]),
 ('08_settings','Account Settings','Addresses, payment methods, coupons and notifications',[('27_add_address',L),('28_payment_methods',L),('29_my_coupons',L),('30_notifications',L)]),
 ('09_pages','Help, Privacy & Terms','Store pages edited from the admin panel',[('31_account_privacy',L),('32_help',L),('33_privacy_policy',L),('34_terms',L)]),
 ('10_dark_mode','Dark Mode','Every screen follows the phone\'s light or dark setting',[('09_home',D),('15_product_details',D),('19_cart',D),('24_profile',D)]),
]
for b in boards: board(*b)
desks=[
 ('11_admin_dashboard','Admin Dashboard','Sales, average order value, weekly sales and order status','dashboard_desktop','light'),
 ('12_admin_order_details','Order Details','Change status, items, totals; customer data hidden until needed','orders_details_desktop','light'),
 ('13_admin_products','Products','Search, filters, pagination and shimmer loading','products_desktop','light'),
 ('14_admin_product_form','Add & Edit Product','Single or variable products, attributes, images, stock & pricing','products_edit_full','light'),
 ('15_admin_customers','Customers','Orders and money spent per customer, contact details masked','customers_desktop','light'),
 ('16_admin_customer_details','Customer Details','Profile, address and every order in one place','customers_details_desktop','dark'),
 ('17_admin_media','Media Library','Folders, drag & drop uploads to Cloudinary, load more','media_desktop','light'),
 ('18_admin_banners','Banners','Pick images from the library and link them to a screen','banners_create_desktop_light_picker','light'),
 ('19_admin_store_pages','Store Pages','Edit help, privacy and terms with a live preview','pages_edit_desktop','light'),
]
for n,t,s,f,m in desks:
  src=f'{A}/{f}.png' if f.endswith('_picker') else f'{A}/{f}_{m}.png'
  desk(n,t,s,src,m)
# 20: responsive admin on tablet and phone
W,H=2400,1500; c=Image.new('RGB',(W,H),(18,18,24)); d=ImageDraw.Draw(c)
d.ellipse((W-700,-500,W+500,700),fill=BLUE)
d.text((120,60),'Responsive Admin Panel',font=F(64),fill=(240,240,245)); d.text((122,150),'The same panel on desktop, tablet and phone',font=F(32),fill=BLUE)
t=blurred(f'{A}/dashboard_tablet_dark.png'); t=t.resize((1360,int(1360*t.height/t.width)),Image.LANCZOS).crop((0,0,1360,1020))
d.rounded_rectangle((108,258,108+1360+24,258+1020+24),30,fill=(40,40,48)); c.paste(t,(120,270))
for i,f in enumerate(['dashboard_mobile_dark','orders_mobile_dark']):
  p=phone(blurred(f'{A}/{f}.png'),350); c.paste(p,(1580+i*400,300+i*60),p)
c.save(f'{U}/20_admin_responsive.jpg',quality=92)
# cover: phones + desktop together
W,H=2400,1500; c=Image.new('RGB',(W,H),(244,245,250)); d=ImageDraw.Draw(c)
d.ellipse((1300,-400,2900,1200),fill=BLUE)
d.text((120,90),'Yas-Martix',font=F(110),fill=(20,20,30))
d.text((124,230),'Flutter E-commerce App + Web Admin Panel',font=F(46),fill=(20,20,30))
d.text((124,300),'Firebase  ·  Cloudinary  ·  Cubit  ·  Light & Dark',font=F(36),fill=BLUE)
dk=blurred(f'{A}/dashboard_desktop_light.png').resize((1500,938),Image.LANCZOS)
x,y=820,430; d.rounded_rectangle((x-12,y-46,x+1500+12,y+938+12),20,fill=(30,30,36))
for k,col in enumerate([(255,95,87),(255,189,46),(40,200,64)]): d.ellipse((x+8+k*28,y-34,x+26+k*28,y-16),fill=col)
c.paste(dk,(x,y))
for i,(s,m) in enumerate([('09_home','light'),('15_product_details','dark')]):
  p=phone(blurred(f'{M}/{s}_{m}.png'),400); c.paste(p,(110+i*360,470+i*90),p)
c.save(f'{U}/00_cover.jpg',quality=92)
