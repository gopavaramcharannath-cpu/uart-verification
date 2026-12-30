"""Plot single-bit signals from an Icarus VCD with 1 ps ticks."""
from pathlib import Path
import sys

limit = int(sys.argv[1])
nets, events = {}, {}
t = 0
for line in Path('trace.vcd').read_text().splitlines():
    if line.startswith('$var'):
        _, kind, width, key, name, *_ = line.split()
        if width == '1':
            nets[key] = name
            events[key] = []
    elif line.startswith('#'):
        t = int(line[1:]) / 1000
        if t >= limit:
            break
    elif line and line[0] in '01xz' and line[1:] in nets:
        events[line[1:]].append((t, line[0]))

def x(time):
    return round(132 + 828 * time / limit, 2)

h = 88 + len(nets) * 48
svg = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1000 {h}" width="1000" height="{h}">',
       '<rect width="100%" height="100%" fill="#101d30" rx="14"/>',
       '<g font-family="monospace" font-size="16" fill="#dceaff">',
       '<text x="24" y="32" fill="#63dfc6">RTL SIMULATION</text><text x="972" y="32" text-anchor="end">TIME (ns)</text>']
for j in range(7):
    t = limit * j / 6
    svg.append(f'<path d="M{x(t)} 48V{h-36}" stroke="#30435b"/><text x="{x(t)}" y="{h-13}" text-anchor="middle">{t:g}</text>')
for row, (key, name) in enumerate(nets.items()):
    y = 69 + row * 48
    svg.append(f'<text x="24" y="{y+5}">{name}</text>')
    points = []
    for time, v in events[key]:
        level = y + {'1':-12, '0':12, 'x':0, 'z':0}[v]
        if points:
            points.append(f'{x(time)},{prev}')
        points.append(f'{x(time)},{level}')
        prev = level
    points.append(f'{x(limit)},{prev}')
    color = ['#8caacc','#67dfc5','#ffc579','#88c7ff'][row % 4]
    svg.append('<polyline fill="none" stroke="'+color+'" stroke-width="2.4" points="'+' '.join(points)+'"/>')
Path('waveform.svg').write_text('\n'.join(svg+['</g></svg>']))
