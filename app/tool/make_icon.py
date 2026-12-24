"""Writes the SafeLink launcher icons: a shield holding a link symbol.

Run from app/: python tool/make_icon.py
Geometry is on Android's 108-unit adaptive icon canvas. No libraries needed.
"""
import json, math, struct, zlib

PLUM, WHITE = (0x4A, 0x21, 0x58), (0xFF, 0xFF, 0xFF)
SHIELD = 'M54,25 L77,33 L77,52 C77,68 67,78 54,84 C41,78 31,68 31,52 L31,33 Z'
CENTRE = (54, 52)
# The link: two open ends and a bar, drawn along a 45 degree axis through CENTRE.
GAP, END, RADIUS, BAR, STROKE = 3, 9, 7.5, 7, 4.5
TURN = math.cos(math.radians(45))

def flatten(path):
    points = []
    for part in path.replace('Z', '').replace('M', '|M').replace('L', '|L').replace('C', '|C').split('|')[1:]:
        xy = [tuple(map(float, p.split(','))) for p in part[1:].split()]
        if part[0] != 'C':
            points += xy
            continue
        p0, (p1, p2, p3) = points[-1], xy
        for i in range(1, 25):
            t = i / 24
            points.append(tuple((1-t)**3*a + 3*(1-t)**2*t*b + 3*(1-t)*t*t*c + t**3*d
                                for a, b, c, d in zip(p0, p1, p2, p3)))
    return points

EDGES = list(zip(flatten(SHIELD), flatten(SHIELD)[1:] + flatten(SHIELD)[:1]))

def segment(x, y, a, b):
    dx, dy = b[0]-a[0], b[1]-a[1]
    t = max(0, min(1, ((x-a[0])*dx + (y-a[1])*dy) / (dx*dx + dy*dy or 1)))
    return math.hypot(x-a[0]-t*dx, y-a[1]-t*dy)

def shield(x, y):
    """Signed distance: negative inside."""
    inside = False
    for a, b in EDGES:
        if (a[1] > y) != (b[1] > y) and x < a[0] + (y-a[1]) * (b[0]-a[0]) / (b[1]-a[1]):
            inside = not inside
    d = min(segment(x, y, a, b) for a, b in EDGES)
    return -d if inside else d

def link(x, y):
    """Distance to the link's edge; both halves mirror each other, so fold the point."""
    dx, dy = x - CENTRE[0], y - CENTRE[1]
    u, v = abs((dx - dy) * TURN), abs((dx + dy) * TURN)
    arc = math.hypot(u - END, v) - RADIUS
    end = abs(arc) if u >= END else segment(u, v, (GAP, RADIUS), (END, RADIUS))
    return min(end, segment(u, v, (0, 0), (BAR, 0))) - STROKE / 2

def rounded(x, y, radius=16):
    qx, qy = abs(x-54) - (36-radius), abs(y-54) - (36-radius)
    return math.hypot(max(qx, 0), max(qy, 0)) + min(max(qx, qy), 0) - radius

def png(path, size, rounded_corners):
    """The visible middle 72 units of the canvas, filling the picture."""
    scale = size / 72
    cover = lambda d: max(0.0, min(1.0, 0.5 - d*scale))
    mix = lambda a, b, t: tuple(round(p + (q-p)*t) for p, q in zip(a, b))
    rows = bytearray()
    for j in range(size):
        rows.append(0)
        y = 18 + (j+0.5)/scale
        for i in range(size):
            x = 18 + (i+0.5)/scale
            colour = PLUM
            if 30 < x < 78 and 24 < y < 85:
                colour = mix(mix(PLUM, WHITE, cover(shield(x, y))), PLUM, cover(link(x, y)))
            rows += bytes(colour)
            if rounded_corners:
                rows.append(round(255 * cover(rounded(x, y))))
    chunk = lambda kind, data: struct.pack('>I', len(data)) + kind + data + struct.pack('>I', zlib.crc32(kind + data))
    head = struct.pack('>IIBBBBB', size, size, 8, 6 if rounded_corners else 2, 0, 0, 0)
    with open(path, 'wb') as out:
        out.write(b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', head) + chunk(b'IDAT', zlib.compress(bytes(rows), 9)) + chunk(b'IEND', b''))

def vector(name, body):
    with open(f'{RES}/drawable/{name}.xml', 'w', newline='\n') as out:
        out.write('<?xml version="1.0" encoding="utf-8"?>\n'
                  '<!-- Written by tool/make_icon.py -->\n'
                  '<vector xmlns:android="http://schemas.android.com/apk/res/android"\n'
                  '    android:width="108dp" android:height="108dp"\n'
                  '    android:viewportWidth="108" android:viewportHeight="108">\n' + body + '</vector>\n')

def stroke(data, colour, width=STROKE):
    return (f'    <path android:pathData="{data}"\n'
            f'        android:strokeColor="{colour}" android:strokeWidth="{width}"\n'
            f'        android:strokeLineCap="round" />\n')

def glyph(colour):
    r, x = RADIUS, f'{END},'
    data = (f'M{GAP},-{r} L{END},-{r} A{r},{r} 0 0 1 {x}{r} L{GAP},{r} '
            f'M-{GAP},-{r} L-{END},-{r} A{r},{r} 0 0 0 -{x}{r} L-{GAP},{r} M-{BAR},0 L{BAR},0')
    return (f'    <group android:translateX="{CENTRE[0]}" android:translateY="{CENTRE[1]}" android:rotation="-45">\n'
            + stroke(data, colour) + '    </group>\n')

RES = 'android/app/src/main/res'
hex_plum = '#%02X%02X%02X' % PLUM
vector('ic_launcher_foreground', f'    <path android:pathData="{SHIELD}" android:fillColor="#FFFFFF" />\n' + glyph(hex_plum))
# Themed icons use only the shape, so the shield is an outline here.
vector('ic_launcher_monochrome', stroke(SHIELD, '#FFFFFF', 3.5) + glyph('#FFFFFF'))
with open(f'{RES}/mipmap-anydpi-v26/ic_launcher.xml', 'w', newline='\n') as out:
    out.write('<?xml version="1.0" encoding="utf-8"?>\n'
              '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
              '    <background android:drawable="@color/ic_launcher_background" />\n'
              '    <foreground android:drawable="@drawable/ic_launcher_foreground" />\n'
              '    <monochrome android:drawable="@drawable/ic_launcher_monochrome" />\n'
              '</adaptive-icon>\n')
with open(f'{RES}/values/ic_launcher_background.xml', 'w', newline='\n') as out:
    out.write('<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
              f'    <color name="ic_launcher_background">{hex_plum}</color>\n</resources>\n')

# Android below 8.0.
for density, size in [('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)]:
    png(f'{RES}/mipmap-{density}/ic_launcher.png', size, True)

# iOS rounds the corners itself and rejects transparency.
IOS = 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
with open(f'{IOS}/Contents.json') as file:
    for image in json.load(file)['images']:
        size = float(image['size'].split('x')[0]) * int(image['scale'][0])
        png(f"{IOS}/{image['filename']}", round(size), False)
