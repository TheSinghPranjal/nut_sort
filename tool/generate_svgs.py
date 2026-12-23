"""Writes the game's original vector artwork (icons and island objects).

    python3 tool/generate_svgs.py
"""
import math, os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'assets')


def lg(id, *stops, v=True):
    x2, y2 = (0, 1) if v else (1, 0)
    s = ''.join(f'<stop offset="{o}" stop-color="{c}"/>' for o, c in stops)
    return f'<linearGradient id="{id}" x1="0" y1="0" x2="{x2}" y2="{y2}">{s}</linearGradient>'


def svg(path, body, defs='', size=64):
    d = f'<defs>{defs}</defs>' if defs else ''
    with open(os.path.join(ROOT, path), 'w') as f:
        f.write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {size} {size}">{d}{body}</svg>\n')


W = lg('w', (0, '#FFFFFF'), (1, '#D9CFFF'))      # UI glyph fill
GOLD = lg('g', (0, '#FFE893'), (.5, '#FFC947'), (1, '#F0962A'))
STEEL = lg('s', (0, '#7C82AA'), (.3, '#FFFFFF'), (.6, '#B9BFDC'), (1, '#6A6F98'), v=False)


def star(cx, cy, R, r=None, n=5):
    r = r or R * .5
    pts = []
    for i in range(n * 2):
        a = -math.pi / 2 + i * math.pi / n
        q = R if i % 2 == 0 else r
        pts.append(f'{cx + q * math.cos(a):.1f},{cy + q * math.sin(a):.1f}')
    return ' '.join(pts)


def hexa(cx, cy, R, flat=True):
    off = 0 if flat else math.pi / 6
    return ' '.join(f'{cx + R * math.cos(off + i * math.pi / 3):.1f},{cy + R * math.sin(off + i * math.pi / 3):.1f}' for i in range(6))


def stroke(w=7):
    return f'fill="none" stroke="url(#w)" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"'


def icons():
    i = lambda n: f'icons/{n}.svg'
    svg(i('coin'),
        '<circle cx="32" cy="34" r="27" fill="#B5650C"/><circle cx="32" cy="31" r="27" fill="url(#g)"/>'
        '<circle cx="32" cy="31" r="20.5" fill="#F2A127"/><circle cx="32" cy="32" r="19.5" fill="#FFD363"/>'
        f'<polygon points="{hexa(32, 32, 13)}" fill="#E58F1C" stroke="#E58F1C" stroke-width="3" stroke-linejoin="round"/>'
        '<circle cx="32" cy="32" r="5.5" fill="#FFE28A"/>'
        '<path d="M13 22a21 21 0 0 1 14-11" fill="none" stroke="#FFF9DD" stroke-width="4" stroke-linecap="round"/>', GOLD)
    threads = ''.join(f'<path d="M24.5 {y + 2.5}L39.5 {y - 1.5}" stroke="#6A3FC4" stroke-width="2.6" stroke-linecap="round"/>' for y in range(29, 53, 6))
    svg(i('screw'),
        '<path d="M25 24h14v26l-7 10-7-10z" fill="url(#p)"/>' + threads +
        '<path d="M11 20C11 9 20 4 32 4s21 5 21 16c0 4-3 6-7 6H18c-4 0-7-2-7-6z" fill="url(#q)"/>'
        '<path d="M26 11h12M32 7v8" stroke="#5B2DB0" stroke-width="4" stroke-linecap="round"/>'
        '<path d="M16 17c1-4 3-6 6-7" fill="none" stroke="#fff" stroke-opacity=".8" stroke-width="3" stroke-linecap="round"/>',
        lg('p', (0, '#8E5BEA'), (.35, '#E4D2FF'), (1, '#7A45D6'), v=False) + lg('q', (0, '#D9B8FF'), (1, '#8B4DF0')))
    svg(i('undo'), f'<path d="M22 12L10 24l12 12M11 24h25a14 14 0 0 1 0 28H22" {stroke()}/>', W)
    svg(i('restart'), f'<path d="M51 33a19 19 0 1 1-6-14M47 7v13H34" {stroke()}/>', W)
    th = ''.join(f'<path d="M19 {y + 1.5}L31 {y - 1.5}" stroke="#7A80A8" stroke-width="2"/>' for y in range(16, 44, 6))
    svg(i('add_bolt'),
        '<rect x="19" y="8" width="12" height="38" rx="4" fill="url(#s)"/>' + th +
        '<rect x="8" y="45" width="34" height="11" rx="5.5" fill="url(#s)"/>'
        '<circle cx="46" cy="22" r="14" fill="#1E9E62"/><circle cx="46" cy="20.5" r="14" fill="#4ED68A"/>'
        '<path d="M46 13.500v14M39 20.500h14" stroke="#fff" stroke-width="5" stroke-linecap="round"/>', STEEL)
    svg(i('hint'),
        '<path d="M32 4a20 20 0 0 0-12 36c2.500 2 3.500 4 3.500 7h17c0-3 1-5 3.500-7A20 20 0 0 0 32 4z" fill="url(#g)"/>'
        '<path d="M26 47V32l6 4 6-4v15" fill="none" stroke="#C26F10" stroke-width="3" stroke-linejoin="round"/>'
        '<rect x="23" y="47" width="18" height="6" rx="3" fill="#D7DBF2"/><rect x="25" y="54" width="14" height="6" rx="3" fill="#A3A9CC"/>'
        '<path d="M20 22c1-5 4-8 8-9" fill="none" stroke="#FFFBE6" stroke-width="4" stroke-linecap="round"/>', GOLD)
    teeth = ''.join(f'<rect x="26" y="4" width="12" height="16" rx="4" transform="rotate({a} 32 32)"/>' for a in range(0, 360, 45))
    svg(i('settings'), f'<g fill="url(#w)">{teeth}</g><path fill="url(#w)" fill-rule="evenodd" d="M32 12a20 20 0 1 0 0 40 20 20 0 0 0 0-40zm0 12a8 8 0 1 1 0 16 8 8 0 0 1 0-16z"/>', '<linearGradient id="w" gradientUnits="userSpaceOnUse" x1="0" y1="4" x2="0" y2="60"><stop offset="0" stop-color="#fff"/><stop offset="1" stop-color="#D9CFFF"/></linearGradient>')
    svg(i('home'), '<path d="M30 8.500a3 3 0 0 1 4 0l23 20c2.500 2.200 1 5.500-2 5.500h-3v17a5 5 0 0 1-5 5h-8V42a3 3 0 0 0-3-3h-8a3 3 0 0 0-3 3v14h-8a5 5 0 0 1-5-5V34H9c-3 0-4.500-3.300-2-5.500z" fill="url(#w)"/>', W)
    svg(i('back'), f'<path d="M40 12L20 32l20 20" {stroke(9)}/>', W)
    svg(i('close'), f'<path d="M17 17l30 30M47 17L17 47" {stroke(9)}/>', W)
    svg(i('play'), '<path d="M18 12.500c0-4 4-6 7.500-4l27 18.500c3.500 2.400 3.500 7.600 0 10l-27 18.500c-3.500 2-7.500 0-7.500-4z" fill="url(#w)"/>', W)
    svg(i('next'), f'<path d="M12 14l18 18-18 18M34 14l18 18-18 18" {stroke(8)}/>', W)
    svg(i('levels'), ''.join(f'<rect x="{x}" y="{y}" width="14" height="14" rx="4.500" fill="url(#w)"/>' for x in (7, 25, 43) for y in (7, 25, 43)), W)
    svg(i('island'),
        '<ellipse cx="32" cy="51" rx="27" ry="8" fill="#4CC9F0"/><path d="M8 50c4-11 14-15 24-15s20 4 24 15c-9 5-39 5-48 0z" fill="#FFDf94"/>'
        '<path d="M30 42c1-9 3-15 6-21" stroke="#A86A35" stroke-width="5" fill="none" stroke-linecap="round"/>'
        '<path d="M37 21C30 12 21 13 16 20c8-2 14-1 21 1zM37 21c-4-9-1-15 7-18 0 8-2 13-7 18zM37 21c7-7 16-6 21 1-8-1-14-2-21-1zM37 21c8 0 13 5 13 14-7-3-11-8-13-14zM37 21c-8 2-13 8-12 16 7-3 11-9 12-16z" fill="#3ECF7A"/>')
    svg(i('lock'), '<path d="M20 30V20a12 12 0 0 1 24 0v10" fill="none" stroke="#E4DFFF" stroke-width="6" stroke-linecap="round"/><rect x="11" y="27" width="42" height="31" rx="9" fill="url(#w)"/><path d="M32 38v8" stroke="#5A45A8" stroke-width="6" stroke-linecap="round"/>', W)
    svg(i('check'), f'<path d="M13 33l13 13 25-27" {stroke(9)}/>', W)
    svg(i('star'),
        f'<polygon points="{star(32, 36, 26, 14)}" fill="#B8690F" stroke="#B8690F" stroke-width="8" stroke-linejoin="round"/>'
        f'<polygon points="{star(32, 33, 26, 14)}" fill="url(#g)" stroke="url(#g)" stroke-width="7" stroke-linejoin="round"/>'
        '<path d="M22 28l6-1.500 3-7" fill="none" stroke="#FFFBE2" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>', GOLD)
    svg(i('star_empty'),
        f'<polygon points="{star(32, 34, 26, 14)}" fill="#2A1D62" stroke="#2A1D62" stroke-width="8" stroke-linejoin="round"/>'
        f'<polygon points="{star(32, 34, 22, 11.5)}" fill="#3D2D82" stroke="#3D2D82" stroke-width="6" stroke-linejoin="round"/>')
    svg(i('music'), '<path d="M24 46V16l26-6v30" fill="none" stroke="url(#w)" stroke-width="6.500" stroke-linejoin="round" stroke-linecap="round"/><ellipse cx="17" cy="47" rx="10" ry="8" fill="url(#w)"/><ellipse cx="43" cy="41" rx="10" ry="8" fill="url(#w)"/>', W)
    svg(i('sound'), f'<path d="M8 25h9l13-11c1.500-1.200 4-.2 4 2v32c0 2.200-2.500 3.200-4 2L17 39H8a3 3 0 0 1-3-3v-8a3 3 0 0 1 3-3z" fill="url(#w)"/><path d="M43 24a11 11 0 0 1 0 16M50 16a22 22 0 0 1 0 32" {stroke(5.5)}/>', W)
    svg(i('haptic'), f'<path fill="url(#w)" fill-rule="evenodd" d="M24 8h16a6 6 0 0 1 6 6v36a6 6 0 0 1-6 6H24a6 6 0 0 1-6-6V14a6 6 0 0 1 6-6zm1 8v26h14V16z"/><path d="M9 22v20M55 22v20" {stroke(5)}/>', W)
    svg(i('language'), f'<circle cx="32" cy="32" r="24" {stroke(5)}/><ellipse cx="32" cy="32" rx="10.500" ry="24" {stroke(4)}/><path d="M9 25h46M9 39h46" {stroke(4)}/>', '<linearGradient id="w" gradientUnits="userSpaceOnUse" x1="0" y1="4" x2="0" y2="60"><stop offset="0" stop-color="#fff"/><stop offset="1" stop-color="#D9CFFF"/></linearGradient>')
    svg(i('appearance'), f'<circle cx="26" cy="32" r="14" {stroke(5)}/><path d="M40 16a18 18 0 1 0 0 32 14 14 0 0 1 0-32z" fill="url(#w)"/><path d="M26 10v5M26 49v5M10 32h5M37 32h5M14.5 20.5l3.5 3.5M34 41l3.5 3.5M14.5 43.5l3.5-3.5M34 23l3.5-3.5" {stroke(4)}/>', W)
    svg(i('privacy'), '<path d="M32 5l22 8v17c0 14-9 24-22 29C19 54 10 44 10 30V13z" fill="url(#w)"/><path d="M22 32l8 8 14-16" fill="none" stroke="#6B4FD0" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/>', W)
    svg(i('trash'), '<path d="M14 22h36l-3 30a6 6 0 0 1-6 5H23a6 6 0 0 1-6-5z" fill="url(#w)"/><path d="M11 16h42M26 9h12" stroke="#fff" stroke-width="6" stroke-linecap="round"/><path d="M27 31v16M37 31v16" stroke="#8D72DB" stroke-width="4" stroke-linecap="round"/>', W)
    svg(i('ad'), '<rect x="5" y="11" width="54" height="42" rx="10" fill="url(#w)"/><path d="M26 22.500c0-2 2-3 3.800-2l13 9.500c1.600 1 1.600 3 0 4l-13 9.500c-1.800 1-3.800 0-3.800-2z" fill="#6B4FD0"/>', W)
    svg(i('challenge'),
        '<path d="M34 3c2 10 17 17 17 35a19 19 0 0 1-38 0c0-8 4-13 8-17 0 5 2 8 5 9 0-11 2-20 8-27z" fill="url(#f)"/><path d="M33 31c1 5 8 8 8 16a9 9 0 0 1-18 0c0-5 3-7 5-10 1 3 2 4 3 4 0-4 0-7 2-10z" fill="#FFE27A"/>',
        lg('f', (0, '#FF8A3D'), (1, '#F23B57')))


def island():
    o = lambda n: f'island/{n}.svg'
    sh = lambda cx, cy, rx, ry: f'<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" fill="#1B4A3A" opacity=".28"/>'
    # The island itself: sea ring, foam, beach, cliffs and lawn.
    svg('island/island_base.svg',
        '<ellipse cx="256" cy="352" rx="252" ry="118" fill="url(#sea)"/>'
        '<ellipse cx="256" cy="346" rx="232" ry="102" fill="#8FE9FF" opacity=".45"/>'
        '<path d="M36 330c-4-46 52-84 108-100 70-20 170-22 236 4 56 22 104 56 98 100-8 58-112 92-224 92S42 388 36 330z" fill="#D9A45A"/>'
        '<path d="M36 318c-4-46 52-84 108-100 70-20 170-22 236 4 56 22 104 56 98 100-8 58-112 92-224 92S42 376 36 318z" fill="url(#sand)"/>'
        '<path d="M78 306c-6-38 36-70 86-82 62-15 150-16 206 6 44 17 74 44 68 78-8 44-96 66-184 66S84 350 78 306z" fill="#2E9A55"/>'
        '<path d="M78 294c-6-38 36-70 86-82 62-15 150-16 206 6 44 17 74 44 68 78-8 44-96 66-184 66S84 338 78 294z" fill="url(#lawn)"/>'
        '<path d="M150 336c40-40 70-30 100-58s70-34 120-28" fill="none" stroke="#F6DFA2" stroke-width="15" stroke-linecap="round" opacity=".85"/>'
        '<g fill="#7BE39B" opacity=".7"><ellipse cx="180" cy="242" rx="40" ry="9"/><ellipse cx="330" cy="318" rx="46" ry="10"/><ellipse cx="130" cy="296" rx="26" ry="7"/></g>'
        '<g fill="#fff" opacity=".8"><rect x="22" y="398" width="46" height="5" rx="2.500"/><rect x="420" y="420" width="54" height="5" rx="2.500"/><rect x="200" y="446" width="70" height="5" rx="2.500"/><rect x="458" y="282" width="36" height="5" rx="2.500"/></g>',
        lg('sea', (0, '#3FB4F2'), (1, '#2463D6')) + lg('sand', (0, '#FFEFC0'), (1, '#FBD283')) + lg('lawn', (0, '#63DB86'), (1, '#3DBD68')), 512)
    leaf = lambda a, s=.86: f'<path d="M0 0C12 -16 34 -18 50 -2C34 -6 14 -2 0 0z" transform="translate(70 46) rotate({a}) scale({s})" fill="{{}}"/>'
    svg(o('palm'), sh(62, 118, 34, 7) +
        '<path d="M56 118c0-30 4-54 12-78l8 2c-8 26-10 48-8 76z" fill="url(#t)"/><path d="M57 104l11 1M58 90l11 1M60 76l10 1M63 62l9 2" stroke="#7A4A22" stroke-width="2.500"/>' +
        ''.join(leaf(a).format(c) for a, c in ((150, '#239A55'), (30, '#239A55'), (200, '#2FB566'), (-20, '#2FB566'), (235, '#49D483'), (-65, '#49D483'), (100, '#2FB566'))) +
        '<circle cx="66" cy="45" r="6" fill="#8A4F24"/><circle cx="76" cy="46" r="6" fill="#A5642F"/>', lg('t', (0, '#C98B4C'), (1, '#94602F'), v=False), 128)
    svg(o('pine'), sh(64, 118, 32, 7) + '<rect x="57" y="96" width="14" height="22" rx="4" fill="#94602F"/>'
        '<path d="M64 50l36 46c2 4 0 7-5 7H33c-5 0-7-3-5-7z" fill="#1F8A4D"/><path d="M64 30l29 40c2 4 0 6-4 6H39c-4 0-6-2-4-6z" fill="#2BA660"/><path d="M64 8l22 34c2 4 0 6-4 6H46c-4 0-6-2-4-6z" fill="#42CC7C"/>'
        '<path d="M64 14l-12 20M62 38L46 62" stroke="#9BF0BC" stroke-width="4" stroke-linecap="round" opacity=".7"/>', size=128)
    svg(o('beach'), sh(62, 112, 46, 8) +
        '<path d="M22 100l62-8 22 10-62 10z" fill="#FF6B8A"/><path d="M34 98.500l62 -1M44 102l60-.5" stroke="#fff" stroke-width="3" opacity=".8"/>'
        '<path d="M58 30l10 78" stroke="#F3EDE2" stroke-width="5" stroke-linecap="round"/>'
        '<path d="M14 52C16 24 36 12 57 14s42 14 46 40z" fill="url(#u)"/><path d="M14 52c8-8 18-8 26 0C42 34 48 20 57 14 34 12 16 24 14 52zM70 52c10-8 22-6 33 2C99 28 78 16 57 14c9 8 13 22 13 38z" fill="#fff"/>'
        '<circle cx="104" cy="98" r="11" fill="#FFD83D"/><path d="M95 92c6 2 12 8 14 15M104 87c-2 6-2 14 0 22" stroke="#278BFF" stroke-width="3" fill="none"/>', lg('u', (0, '#FF8A5C'), (1, '#FF4F6D')), 128)
    fl = lambda x, y, c: ''.join(f'<circle cx="{x + 5.5 * math.cos(a):.1f}" cy="{y + 5.5 * math.sin(a):.1f}" r="4.600" fill="{c}"/>' for a in [k * 2 * math.pi / 5 for k in range(5)]) + f'<circle cx="{x}" cy="{y}" r="4" fill="#FFE27A"/>'
    stems = ''.join(f'<path d="M{x} {y}V94" stroke="#2B9C57" stroke-width="3.500"/>' for x, y in ((28, 62), (48, 48), (66, 60), (84, 46), (102, 62)))
    svg(o('garden'), sh(64, 112, 54, 8) + stems +
        fl(28, 60, '#FF55A8') + fl(48, 46, '#A04BFF') + fl(66, 58, '#FF4058') + fl(84, 44, '#FF9E26') + fl(102, 60, '#FF55A8') +
        '<path d="M12 92c0-12 14-16 20-8 6-9 20-9 25 0 6-8 18-8 23 0 7-9 20-7 22 2 8-4 14 0 14 8v12H12z" fill="#36B566"/>'
        '<path d="M8 96h112l-6 18H14z" fill="url(#w)"/><path d="M8 96h112l-2 6H10z" fill="#D39A5C"/><path d="M36 102l2 12M64 102v12M92 102l-2 12" stroke="#7C4C22" stroke-width="2.500"/>', lg('w', (0, '#BD8145'), (1, '#8F5B2B')), 128)
    svg(o('cottage'), sh(64, 116, 50, 8) +
        '<rect x="86" y="22" width="13" height="28" rx="2" fill="#B55A4A"/><rect x="83.500" y="18" width="18" height="7" rx="2" fill="#D8796A"/>'
        '<path d="M24 60h80v54a3 3 0 0 1-3 3H27a3 3 0 0 1-3-3z" fill="url(#w)"/><path d="M24 60h80v9H24z" fill="#C9B48F" opacity=".6"/>'
        '<path d="M60 14a6 6 0 0 1 8 0l48 43c4 4 2 9-3 9H15c-5 0-7-5-3-9z" fill="url(#r)"/><path d="M26 53h76M40 41h48M54 28h20" stroke="#B92F4C" stroke-width="3" stroke-linecap="round" opacity=".6"/>'
        '<path d="M54 117V92a10 10 0 0 1 20 0v25z" fill="#8A5429"/><circle cx="70" cy="104" r="2" fill="#FFD83D"/>'
        '<rect x="31" y="78" width="16" height="17" rx="3" fill="#7FDBFF" stroke="#fff" stroke-width="3"/><rect x="81" y="78" width="16" height="17" rx="3" fill="#7FDBFF" stroke="#fff" stroke-width="3"/>',
        lg('w', (0, '#FFF5DF'), (1, '#F0DDB8')) + lg('r', (0, '#FF7A8E'), (1, '#E5415F')), 128)
    svg(o('bridge'), '<ellipse cx="64" cy="106" rx="56" ry="13" fill="#39B3F0"/><ellipse cx="64" cy="104" rx="46" ry="8" fill="#8FE4FF" opacity=".6"/>'
        '<path d="M6 92C24 56 104 56 122 92v13h-16C94 78 34 78 22 105H6z" fill="url(#w)"/><path d="M6 92C24 56 104 56 122 92" fill="none" stroke="#E8B77A" stroke-width="6"/>'
        '<path d="M6 72C24 36 104 36 122 72" fill="none" stroke="#A8693A" stroke-width="6" stroke-linecap="round"/>'
        + ''.join(f'<path d="M{x} {y}v{h}" stroke="#A8693A" stroke-width="6" stroke-linecap="round"/>' for x, y, h in ((8, 68, 24), (34, 49, 21), (64, 43, 23), (94, 49, 21), (120, 68, 24))), lg('w', (0, '#C88A4E'), (1, '#8F5B2B')), 128)
    svg(o('fountain'), sh(64, 112, 48, 8) +
        '<g fill="none" stroke="#A9ECFF" stroke-width="5" stroke-linecap="round"><path d="M64 34C50 14 34 24 34 48"/><path d="M64 34c14-20 30-10 30 14"/><path d="M64 34C58 10 48 18 48 40"/><path d="M64 34c6-24 16-16 16 6"/></g>'
        '<path d="M58 34h12l3 52H55z" fill="url(#s)"/><ellipse cx="64" cy="54" rx="32" ry="8" fill="#AEB6D8"/><ellipse cx="64" cy="51" rx="32" ry="8" fill="#E7EBFB"/><ellipse cx="64" cy="51" rx="26" ry="5" fill="#59CBF5"/>'
        '<path d="M14 88h100v12c0 10-22 16-50 16s-50-6-50-16z" fill="url(#s)"/><ellipse cx="64" cy="88" rx="50" ry="13" fill="#EDF0FD"/><ellipse cx="64" cy="88" rx="42" ry="9.500" fill="#42BDF0"/><ellipse cx="54" cy="86" rx="16" ry="3" fill="#BDF1FF" opacity=".8"/><circle cx="64" cy="32" r="6" fill="#FFC947"/>',
        lg('s', (0, '#9AA2C8'), (.35, '#F8F9FF'), (1, '#8D95BD'), v=False), 128)
    sail = ''.join(f'<g transform="rotate({a} 64 46)"><rect x="62" y="4" width="4" height="42" fill="#8F5B2B"/><path d="M66 6h13v30H66z" fill="#FFF6E2" stroke="#D9B98A" stroke-width="1.500"/><path d="M66 14h13M66 21h13M66 28h13" stroke="#D9B98A" stroke-width="1.500"/></g>' for a in (20, 110, 200, 290))
    svg(o('windmill'), sh(64, 119, 36, 6) +
        '<path d="M48 48h32l10 68a3 3 0 0 1-3 3H41a3 3 0 0 1-3-3z" fill="url(#w)"/><path d="M42 92h44M45 72h38" stroke="#DCC59B" stroke-width="3"/>'
        '<path d="M44 50c0-14 8-24 20-24s20 10 20 24z" fill="url(#r)"/><path d="M56 119v-16a8 8 0 0 1 16 0v16z" fill="#8A5429"/><rect x="58" y="74" width="12" height="12" rx="3" fill="#7FDBFF" stroke="#fff" stroke-width="2.500"/>' + sail +
        '<circle cx="64" cy="46" r="6" fill="#FFC947" stroke="#B8690F" stroke-width="2"/>', lg('w', (0, '#FFF8E8'), (1, '#EBD8B2')) + lg('r', (0, '#8F7BFF'), (1, '#5B3FD0')), 128)
    svg(o('statue'), sh(64, 119, 36, 6) +
        '<path d="M34 100h60l6 16a3 3 0 0 1-3 3H31a3 3 0 0 1-3-3z" fill="url(#s)"/><rect x="40" y="86" width="48" height="16" rx="3" fill="#C9D0EC"/>'
        '<rect x="56" y="22" width="16" height="66" rx="5" fill="url(#g)"/>' + ''.join(f'<path d="M56 {y + 2}l16-4" stroke="#B8690F" stroke-width="2.500"/>' for y in range(30, 48, 6)) +
        f'<polygon points="{hexa(64, 64, 25)}" fill="url(#g)" stroke="#F0962A" stroke-width="4" stroke-linejoin="round"/><circle cx="64" cy="64" r="11" fill="#B8690F"/><circle cx="64" cy="64" r="8" fill="#FFE28A"/>'
        f'<polygon points="{star(64, 14, 10, 5)}" fill="#FFF1B0"/><path d="M46 60l6-11" stroke="#FFFBE2" stroke-width="4" stroke-linecap="round"/>', GOLD + STEEL, 128)
    svg(o('lighthouse'), sh(64, 120, 34, 6) +
        '<path d="M66 30l58-16v34z" fill="#FFF2A8" opacity=".55"/><path d="M62 30L4 14v34z" fill="#FFF2A8" opacity=".35"/>'
        '<path d="M50 44h28l10 72a4 4 0 0 1-4 4H44a4 4 0 0 1-4-4z" fill="#FFFFFF"/><path d="M47.500 62h33l2.300 17H45.200zM42.900 96h42.300l2.300 17H40.600z" fill="#FF4F6D"/>'
        '<path d="M70 44h8l10 72a4 4 0 0 1-4 4h-6z" fill="#3B2A78" opacity=".13"/>'
        '<rect x="52" y="22" width="24" height="20" rx="2" fill="#FFE27A"/><path d="M60 22v20M68 22v20" stroke="#53608F" stroke-width="2.500"/><rect x="44" y="40" width="40" height="6" rx="3" fill="#53608F"/>'
        '<path d="M48 23C50 12 57 7 64 7s14 5 16 16z" fill="#E5415F"/><circle cx="64" cy="6" r="3.500" fill="#FFC947"/><path d="M58 120v-9a6 6 0 0 1 12 0v9z" fill="#53608F"/>', size=128)
    svg(o('balloon'),
        '<path d="M50 88l6 16M78 88l-6 16" stroke="#B98552" stroke-width="2.500"/>'
        '<path d="M64 6c26 0 42 18 42 40 0 20-18 34-28 44H50C40 80 22 66 22 46 22 24 38 6 64 6z" fill="url(#b)"/>'
        '<path d="M64 6c12 0 20 18 20 40 0 20-8 34-12 44H56c-4-10-12-24-12-44C44 24 52 6 64 6z" fill="#FFD83D"/><path d="M64 6c4 0 7 18 7 40 0 20-3 34-4 44h-6c-1-10-4-24-4-44 0-22 3-40 7-40z" fill="#FF9E26"/>'
        '<path d="M34 40c1-11 6-19 13-24" fill="none" stroke="#fff" stroke-width="5" stroke-linecap="round" opacity=".7"/>'
        '<rect x="52" y="103" width="24" height="18" rx="5" fill="url(#w)"/><path d="M52 110h24" stroke="#7C4C22" stroke-width="2.500"/>', lg('b', (0, '#FF7FC0'), (1, '#E23A8C')) + lg('w', (0, '#D39A5C'), (1, '#8F5B2B')), 128)
    tower = lambda x, y, w, r: (f'<rect x="{x}" y="{y}" width="{w}" height="{118 - y}" fill="url(#s)"/><path d="M{x - 4} {y + 2}L{x + w / 2} {y - r}L{x + w + 4} {y + 2}z" fill="url(#r)" stroke="#5B3FD0" stroke-width="2" stroke-linejoin="round"/>'
                                f'<path d="M{x + w / 2} {y - r}v-9" stroke="#8D95BD" stroke-width="2"/><path d="M{x + w / 2} {y - r - 9}l11 3.500-11 3.500z" fill="#FFC947"/><rect x="{x + w / 2 - 3.5}" y="{y + 12}" width="7" height="12" rx="3.500" fill="#4B3A92"/>')
    svg(o('castle'), sh(64, 119, 56, 6) + tower(52, 42, 24, 24) +
        '<path d="M28 68h8v6h8v-6h8v6h8v-6h8v6h8v-6h8v6h8v-6h8v50H28z" fill="#DCE1F7"/><path d="M28 82h72" stroke="#B3BADB" stroke-width="3"/>'
        '<path d="M53 118v-18a11 11 0 0 1 22 0v18z" fill="#7C4C22"/><path d="M64 89v29M54 104h20" stroke="#5A3615" stroke-width="2.500"/>' + tower(12, 58, 22, 22) + tower(94, 58, 22, 22),
        lg('s', (0, '#FFFFFF'), (1, '#BAC2E4'), v=False) + lg('r', (0, '#A793FF'), (1, '#6A4BE0')), 128)


icons()
island()
print('ok')
