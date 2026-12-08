from PIL import Image, ImageDraw, ImageFont, ImageFilter
import os

SRC = 'C:/Users/ahmed/AppData/Local/Temp/claude/1214a49a07e709b1/29839032-e5ee-4682-8f94-347410f7346c/images/'
LOGOS = 'E:/heraj-meem/assets/base/'
OUT = 'E:/heraj-meem/store_assets/'
os.makedirs(OUT + 'screenshots', exist_ok=True)

BOLD = 'C:/Windows/Fonts/segoeuib.ttf'
REG = 'C:/Windows/Fonts/segoeui.ttf'
BLUE_TOP = (0, 77, 243)
BLUE_BOTTOM = (6, 40, 150)


def font(path, size):
    return ImageFont.truetype(path, size)


def vgrad(size, top, bottom):
    w, h = size
    base = Image.new('RGB', size, top)
    px = base.load()
    for y in range(h):
        t = y / (h - 1)
        c = tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
        for x in range(w):
            px[x, y] = c
    return base


def rounded_mask(size, radius, scale=3):
    w, h = size
    m = Image.new('L', (w * scale, h * scale), 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, w * scale - 1, h * scale - 1), radius * scale, fill=255)
    return m.resize(size, Image.LANCZOS)


def load_screen(n):
    """Screenshot without the status bar and the Android navigation bar."""
    im = Image.open(SRC + f'{n}.jpg').convert('RGB')
    w, h = im.size
    return im.crop((0, 100, w, h - 100))


def phone(screen, width):
    """Screenshot inside a dark bezel, returned as RGBA with soft shadow margin."""
    bezel = max(8, round(width * 0.02))
    sw = width - 2 * bezel
    sh = round(screen.height * sw / screen.width)
    scr = screen.resize((sw, sh), Image.LANCZOS)
    outer = (width, sh + 2 * bezel)
    r_out = round(width * 0.115)
    r_in = max(4, r_out - bezel)
    body = Image.new('RGBA', outer, (0, 0, 0, 0))
    body.paste(Image.new('RGBA', outer, (18, 20, 28, 255)), (0, 0), rounded_mask(outer, r_out))
    body.paste(scr, (bezel, bezel), rounded_mask((sw, sh), r_in))
    pad = 60
    canvas = Image.new('RGBA', (outer[0] + 2 * pad, outer[1] + 2 * pad), (0, 0, 0, 0))
    shadow = Image.new('RGBA', outer, (0, 0, 0, 110))
    sh_layer = Image.new('RGBA', canvas.size, (0, 0, 0, 0))
    sh_layer.paste(shadow, (pad, pad + 18), rounded_mask(outer, r_out))
    sh_layer = sh_layer.filter(ImageFilter.GaussianBlur(26))
    canvas = Image.alpha_composite(canvas, sh_layer)
    canvas.alpha_composite(body, (pad, pad))
    return canvas, pad


def wrap(draw, text, fnt, max_w):
    words, lines, cur = text.split(), [], ''
    for w in words:
        t = (cur + ' ' + w).strip()
        if draw.textlength(t, font=fnt) <= max_w:
            cur = t
        else:
            lines.append(cur)
            cur = w
    lines.append(cur)
    return lines


# ---------------------------------------------------------------- icon 512x512
def make_icon():
    logo = Image.open(LOGOS + 'logo.jpeg').convert('RGB')
    # keep the house inside Play's safe zone (it masks the corners)
    box = (77, 20, 1177, 1120)
    icon = logo.crop(box).resize((512, 512), Image.LANCZOS)
    icon.convert('RGBA').save(OUT + 'icon_512x512.png')


# ------------------------------------------------------------ store screenshots
SHOTS = [
    (12, 'Every category,', 'one marketplace', 'Cars, devices, furniture, services and more'),
    (10, 'See every detail', 'before you buy', 'Photos, price, ratings and seller info'),
    (13, 'Great deals', 'near you', 'Browse listings from nearby sellers'),
    (9, 'Save the ads', 'you love', 'Keep your favorites one tap away'),
    (2, 'Easy sign in,', 'your way', 'Use your phone number or Google'),
]


def make_screenshot(idx, n, l1, l2, sub):
    W, H = 1080, 1920
    img = vgrad((W, H), BLUE_TOP, BLUE_BOTTOM).convert('RGBA')
    # soft decorative circles
    deco = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(deco)
    d.ellipse((650, -250, 1250, 350), fill=(255, 255, 255, 22))
    d.ellipse((-300, 1300, 300, 1900), fill=(255, 255, 255, 14))
    img = Image.alpha_composite(img, deco)

    draw = ImageDraw.Draw(img)
    f1, f2 = font(BOLD, 92), font(REG, 44)
    y = 120
    for line in (l1, l2):
        w = draw.textlength(line, font=f1)
        draw.text(((W - w) / 2, y), line, font=f1, fill='white')
        y += 108
    for line in wrap(draw, sub, f2, 880):
        w = draw.textlength(line, font=f2)
        draw.text(((W - w) / 2, y + 14), line, font=f2, fill=(220, 232, 255))
        y += 58

    ph, pad = phone(load_screen(n), 720)
    px = (W - ph.width) // 2
    py = 520 - pad
    img.alpha_composite(ph, (px, py))
    img.convert('RGB').save(OUT + f'screenshots/0{idx}.png', optimize=True)


# ------------------------------------------------------------- feature graphic
def make_feature():
    W, H = 1024, 500
    img = vgrad((W, H), (0, 77, 243), (8, 45, 170)).convert('RGBA')
    deco = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(deco)
    d.ellipse((560, -220, 1100, 320), fill=(255, 255, 255, 22))
    d.ellipse((-160, 300, 220, 680), fill=(255, 255, 255, 14))
    img = Image.alpha_composite(img, deco)

    logo = Image.open(LOGOS + 'logo_white.png').convert('RGBA')
    bbox = logo.getbbox()
    logo = logo.crop(bbox)
    lh = 150
    logo = logo.resize((round(logo.width * lh / logo.height), lh), Image.LANCZOS)
    img.alpha_composite(logo, (70, 70))

    draw = ImageDraw.Draw(img)
    draw.text((70, 250), 'Buy & sell', font=font(BOLD, 62), fill='white')
    draw.text((70, 318), 'near you', font=font(BOLD, 62), fill='white')
    draw.text((72, 400), 'Browse ads, chat with sellers\nand save your favorites', font=font(REG, 25),
              fill=(220, 232, 255), spacing=8)

    for n, x, y in ((12, 575, 55), (10, 790, 120)):
        ph, pad = phone(load_screen(n), 235)
        img.alpha_composite(ph, (x - pad, y - pad))
    img.convert('RGB').save(OUT + 'feature_graphic_1024x500.png', optimize=True)


make_icon()
for i, s in enumerate(SHOTS, 1):
    make_screenshot(i, *s)
make_feature()
print('done')
