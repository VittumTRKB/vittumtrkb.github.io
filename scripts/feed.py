"""Generate RSS for first public releases only. Uses repository history for stable dates."""
import json, re, subprocess, sys
from pathlib import Path
from datetime import datetime, timezone
from zoneinfo import ZoneInfo
from email.utils import format_datetime
from urllib.parse import urlsplit, quote
import xml.etree.ElementTree as ET


def projects(html):
    m = re.search(r'<script\s+id="site-data"\s+type="application/json">(.*?)</script>', html, re.S)
    if not m:
        return []
    return json.loads(m[1]).get('projects', [])


def published(p):
    patch = p.get('patch', '').strip()
    u = urlsplit(patch)
    valid = (u.scheme in ('http', 'https') and bool(u.netloc)) or bool(re.fullmatch(r'\.?/?[\w-]+(?:/[\w. ()-]+)*\.[\w]+', patch) and '..' not in patch and not patch.startswith('/'))
    return p.get('status') == 'Publicado' and valid and bool(p.get('id'))


def first_dates():
    dates = {}
    result = subprocess.run(['git','log','--format=%H%x09%cI','--reverse','--','index.html'], capture_output=True, text=True, check=True)
    for line in result.stdout.splitlines():
        sha, stamp = line.split('\t', 1)
        old = subprocess.run(['git','show',f'{sha}:index.html'], capture_output=True, text=True)
        if old.returncode != 0:
            continue
        for p in projects(old.stdout):
            if published(p):
                dates.setdefault(p['id'], datetime.fromisoformat(stamp))
    return dates


def generate(html, base, dates):
    base = base.rstrip('/') + '/'
    rss = ET.Element('rss', version='2.0')
    channel = ET.SubElement(rss, 'channel')
    for k, v in [('title','Vittum Traducciones — Lanzamientos / Releases'),('link',base),('description','Nuevas traducciones de videojuegos / New video game translations')]:
        ET.SubElement(channel,k).text = v
    entries = [p for p in projects(html) if published(p)]
    fallback = datetime(2000,1,1,tzinfo=timezone.utc)
    for p in sorted(entries, key=lambda p: dates.get(p['id'], fallback), reverse=True):
        item = ET.SubElement(channel,'item')
        title = p['title']
        lang = p.get('language','')
        link = base + '#' + quote(p['id'], safe='-')
        ET.SubElement(item,'title').text = f'{title} — {lang}' if lang else title
        ET.SubElement(item,'link').text = link
        ET.SubElement(item,'guid',isPermaLink='true').text = link
        if p['id'] in dates:
            ET.SubElement(item,'pubDate').text = format_datetime(dates[p['id']])
        ET.SubElement(item,'description').text = 'Nueva traducción / New translation: ' + ' · '.join(str(x) for x in [title,p.get('platform'),lang] if x) + '. Consulta la ficha / Visit the project page.'
    ET.indent(rss)
    return ET.tostring(rss, encoding='utf-8', xml_declaration=True)

if __name__ == '__main__':
    if len(sys.argv) != 3 or urlsplit(sys.argv[1]).scheme != 'https':
        sys.exit('Usage: python scripts/feed.py https://username.github.io/repository/ OUTPUT.xml')
    html = Path('index.html').read_text(encoding='utf-8')
    dates = first_dates()
    output = Path(sys.argv[2])
    output.write_bytes(generate(html, sys.argv[1], dates))
    # Only the deployed copy is enriched: the source/editor remains unchanged.
    target = output.parent / 'index.html'
    if target.exists() and target.resolve() != Path('index.html').resolve():
        public_html = target.read_text(encoding='utf-8')
        def add_dates(match):
            data = json.loads(match[2])
            data['releaseDates'] = {p['id']: dates[p['id']].astimezone(ZoneInfo('America/Argentina/Buenos_Aires')).date().isoformat() for p in data.get('projects', []) if published(p) and p['id'] in dates}
            payload = json.dumps(data, ensure_ascii=False).replace('<', chr(92) + 'u003c')
            return match[1] + payload + match[3]
        public_html, count = re.subn(r'(<script id="site-data" type="application/json">)(.*?)(</script>)', add_dates, public_html, flags=re.S)
        if count != 1:
            raise ValueError('Missing or duplicate site-data block')
        target.write_text(public_html, encoding='utf-8')
