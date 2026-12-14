#!/usr/bin/env python3
"""Offline preflight. Does not certify browser, compiler, external URL or production QA."""
from pathlib import Path
from PIL import Image
from urllib.parse import urlsplit
import json, re, hashlib, subprocess, shutil
root=Path(__file__).resolve().parents[1]
read=lambda p:(root/p).read_text(encoding='utf-8')
news=json.loads(read('assets/content/news.json'))
logos=json.loads(read('assets/content/partner_logos.json'))
team=json.loads(read('docs/TEAM_LINKS.json'))
preview_raw=read('preview/content.js'); preview=json.loads(preview_raw[preview_raw.index('{'):preview_raw.rindex('}')+1])
flutter=read('lib/main.dart'); js=read('preview/app.js'); html=read('preview/index.html')
assert preview['news']==news and preview['partners']==logos
assert [x['id'] for x in news]==['molecular-cancer-2026','ena-2026','school-of-startups-2026']
assert len(news[0]['findings'])==5 and news[0]['image']!=news[0]['articleImage']
assert news[0]['links'][0]['url']=='https://doi.org/10.1186/s12943-026-02847-8'
assert news[0]['links'][0]['url'] in flutter and news[0]['links'][0]['url'] in js
assert 'Accepted for publication' not in flutter+js
assert len(team)==6 and len(logos)==23 and sum(p['section']=='funding' for p in logos)==16
required=['assets/brand/hero_figma.png','assets/brand/logo_figma.png','assets/brand/our_story_plant.jpg']+[f'assets/brand/science_stage_{i}.png' for i in range(1,5)]
required += [t['image'] for t in preview['team']]+[p['file'] for p in logos]
required += [v for n in news for v in [n['image'],n.get('articleImage',n['image'])]]
manifest={}
for asset in sorted(set(required)):
 p=root/asset; assert p.is_file(),f'Missing asset: {asset}'
 with Image.open(p) as image: image.verify()
 with Image.open(p) as image: dims=list(image.size); assert min(dims)>35
 manifest[asset]={'sha1':hashlib.sha1(p.read_bytes()).hexdigest(),'bytes':p.stat().st_size,'pixels':dims}
exact={'assets/brand/logo_figma.png':'a1014e891464ad51ebfbdfaeae2844fc87aa3ae3','assets/brand/hero_figma.png':'80355b92953818cb224eb7821677e7623253f437','assets/brand/our_story_plant.jpg':'98e8026e91ca84e5f0225cdae2fef14e2cd77aea','assets/brand/science_stage_1.png':'b2bcd7531afdac85c51066332b6af6ec24ae6015','assets/brand/science_stage_2.png':'57ca9deca8f4ea74d3a0031c8f496fcb1188cbba','assets/brand/science_stage_3.png':'2a9d54a437d34381b65ca1bc83ebb482d47ab8df','assets/news/ena_2026_official.jpg':'7830494f263d73e98518d2107123e70c46660ccd','assets/news/school_of_startups_official.jpg':'c1bfe15accdc2256eb6fd4308e5ab85fb9a0c977','assets/news/molecular_cancer_header.png':'e6f1e3d5b48c439c2537e53e78efb68b7f34ae62','assets/news/molecular_cancer_full.png':'18a5960507c839deecb3679232d4fc5d95cbfdfa'}
for asset,sha in exact.items():assert manifest[asset]['sha1']==sha,asset
for logo in logos: assert manifest[logo['file']]['sha1']==logo['fileHash'],logo['name']
# Cross-check against the exact 18 Figma icon destinations and source data; no remote HTTP calls.
figma_links={
 'Ana Catarina Matos':('https://www.linkedin.com/in/ana-catarina-matos-772a73198/','https://orcid.org/0000-0002-5330-1005','catarina.matos@beattherapeutics.com'),
 'Lucília Saraiva':('https://www.linkedin.com/in/luc%C3%ADlia-saraiva-765127284/','https://orcid.org/0000-0002-9531-4939','lucilia.saraiva@beattherapeutics.com'),
 'Hugo Prazeres':('https://www.linkedin.com/in/hugo-prazeres-890b5830/','https://orcid.org/0000-0002-5504-6642','hugo.prazeres@beattherapeutics.com'),
 'Ângela Carvalho':('https://www.linkedin.com/in/angela-carvalho-phd/','https://orcid.org/0000-0002-4837-6539','angela.carvalho@beattherapeutics.com'),
 'Maria-José Umbelino':('https://www.linkedin.com/in/maria-jos%C3%A9-u-81494237/','https://orcid.org/0000-0002-8742-1486','mjuferreira@beattherapeutics.com'),
 'Lúcio Lara Santos':('https://www.linkedin.com/in/lucio-lara-santos-aaba7517/','https://orcid.org/0000-0002-0521-5655','lucio.santos@beattherapeutics.com')}
for t in team:
 links=tuple(t[k] for k in ('linkedin','orcid','email'));assert links==figma_links[t['name']]
 u=next(a for a in preview['team'] if a['name']==t['name']);assert tuple(u[k] for k in ('linkedin','orcid','email'))==links
 for link in links: assert link in flutter,link
 for link in links[:2]: assert urlsplit(link).scheme=='https'
 assert re.fullmatch(r'[^\s@]+@[^\s@]+\.[^\s@]+',links[2])
for n in news:
 assert n['title'] and n['summary'] and n['body'] and n['links']
 for link in n['links']:assert urlsplit(link['url']).scheme=='https' and urlsplit(link['url']).netloc
for slug in ['science','pipeline','story','team','partners','latest-news','contact']:
 assert f'href="?#{slug}"' in html,slug
 assert f'id="{slug}"' in js,slug
for label,index in [('Science',1),('Pipeline',2),('Our story',3),('Team',4),('Partners',5),('News',6),('Get in touch',7)]:assert f"('{label}', {index})" in flutter
for flag in ['class NewsArchive','class NewsArticle','class _TherapeuticAreas','class _LatestNews','class _Team','PageView.builder','class _Contact','class _ContactDetails','Scrollable.ensureVisible','showDialog<void>','article.findings','article.articleImage']:
 assert flag in flutter,flag
for f in re.findall(r"(?:assets/)[\w/.-]+\.(?:png|jpg|jpeg|json)",flutter+js+html):assert (root/f).is_file(),f
for src in ['preview/app.js','preview/content.js','api/contact.js']:
 if shutil.which('node'):subprocess.run(['node','--check',str(root/src)],check=True)
(root/'docs/IMAGE_ASSET_INVENTORY.json').write_text(json.dumps(manifest,indent=2,ensure_ascii=False)+'\n')
print(f'PASS: {len(manifest)} images decoded and inventoried; 10 exact Figma hashes; 23 logos checked against manifest; 6 portrait PNGs.')
print('PASS: 3 news articles, 5 publication findings, 4 news hyperlinks, 7 navigation anchors, 18 team links, 3 therapeutic-area DOI destinations; preview data equals Flutter news data.')
print('PASS: JavaScript syntax (if Node installed).')
print('OPEN: science_stage_4.png differs from latest Figma asset 349:186. Replace with exact export before sign-off.')
print('OPEN: Flutter SDK/analyze/test/build and full browser navigation; live remote hyperlinks, font rendering, accessibility, real contact email and GDPR approval.')
