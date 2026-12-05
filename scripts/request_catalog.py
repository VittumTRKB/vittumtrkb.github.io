"""Fetch only game titles (no ROMs/checksums) during deployment. Fail softly."""
import json,re,sys,urllib.request,urllib.parse,concurrent.futures
from pathlib import Path
base='https://raw.githubusercontent.com/libretro/libretro-database/master/metadat/'
sources={'PS2':('redump','Sony - PlayStation 2'),'NDS':('no-intro','Nintendo - Nintendo DS'),'N3DS':('no-intro','Nintendo - Nintendo 3DS'),'PS1':('redump','Sony - PlayStation'),'PSP':('redump','Sony - PlayStation Portable'),'NES':('no-intro','Nintendo - Nintendo Entertainment System'),'SNES':('no-intro','Nintendo - Super Nintendo Entertainment System'),'GB':('no-intro','Nintendo - Game Boy'),'GBC':('no-intro','Nintendo - Game Boy Color'),'GBA':('no-intro','Nintendo - Game Boy Advance'),'N64':('no-intro','Nintendo - Nintendo 64'),'GameCube':('redump','Nintendo - GameCube'),'Wii':('redump','Nintendo - Wii'),'Mega Drive':('no-intro','Sega - Mega Drive - Genesis'),'Saturn':('redump','Sega - Saturn'),'Dreamcast':('redump','Sega - Dreamcast')}
def extract(raw,platform):
    titles=set()
    for name in re.findall(r'(?m)^\s*game\s*\(\s*name\s+"([^"\n]+)"',raw):
        title=re.split(r'\s+\(',name,maxsplit=1)[0].strip()
        if title and len(title)<=150 and not title.startswith('['): titles.add(title)
    return [{'title':t,'platform':platform} for t in sorted(titles,key=str.casefold)]
def fetch(item):
    p,(folder,name)=item
    try:
        url=base+urllib.parse.quote(folder+'/'+name+'.dat')
        with urllib.request.urlopen(url,timeout=25) as r: raw=r.read(32*1024*1024).decode('utf-8-sig','replace')
        rows=extract(raw,p)
        print(p,len(rows));return rows
    except Exception as e: print(p,'unavailable:',e,file=sys.stderr);return []
if __name__=='__main__':
    with concurrent.futures.ThreadPoolExecutor(max_workers=6) as pool: rows=[x for part in pool.map(fetch,sources.items()) for x in part]
    Path(sys.argv[1]).write_text(json.dumps(rows,ensure_ascii=False),encoding='utf-8')
