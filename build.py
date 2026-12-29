"""Builds the site: index.html, figures.json, the skill and its zip, from content/ (charts.json, types.json, notes/, SKILL.src.md) and do/, png/.   python3 build.py"""
import difflib, hashlib, html, io, json, re, zipfile
from pathlib import Path
R = Path(__file__).resolve().parent; C = R / "content"; e = html.escape
SITE = json.loads((C / "site.json").read_text())
charts = sorted(json.loads((C / "charts.json").read_text())["charts"], key=lambda c: (-c["list_year"], c["rank"]))
T = {t["slug"]: t for t in json.loads((C / "types.json").read_text())["types"]}
ORDER = [t for t in T if any(c["type"] == t for c in charts)]
F = []
for c in charts:
    n = json.loads((C / "notes" / f'{c["id"]}.json').read_text()); assert (R / "do" / f'{c["id"]}.do').exists() and (R / "png" / f'{c["id"]}.png').exists(), c["id"]
    F.append({"id": c["id"], "type": c["type"], "type_name": c["type_name"], "title": n["title"], "answers": n["message"], "why_it_works": n["why"], "change_first": n["change"], "differs_from_original": n["differs"],
              "do_file": f'do/{c["id"]}.do', "list_year": c["list_year"], "aea_title": c["chart_title"], "aea_page": c["aea_page"], "figure": c["figure"], "citation": c["citation"], "doi": c["doi_url"],
              "replication_package": c["replication"]["urls"] if c["replication"]["found"] else []})
assert len(F) == 60 and len({f["title"] for f in F}) == 60, [t for t in {f["title"] for f in F} if [f["title"] for f in F].count(t) > 1]
types = [{k: T[t][k] for k in ("slug", "name", "question", "use_when", "do_not_use_when")} | {"figures": [f["id"] for f in F if f["type"] == t]} for t in ORDER]
index = {"name": "aea-featured-graph", "site": SITE["url"], "data": "All data in the do-files are made up.", "license": "CC BY 4.0, https://creativecommons.org/licenses/by/4.0/. Credit: Rentian Zhu, Figure Out, " + SITE["url"], "rights": "The do-files are our own code. The published charts belong to the AEA and the authors: follow the links, do not copy them. Cite the paper whose design you follow.", "types": types, "figures": F}
(R / "figures.json").write_text(json.dumps(index, ensure_ascii=False, indent=1) + "\n")
yrs = f'{min(f["list_year"] for f in F)} to {max(f["list_year"] for f in F)}'
table = "| The question | Type | Figures |\n|---|---|---|\n" + "\n".join(f'| {t["question"]} | {t["name"]} | {", ".join(t["figures"])} |' for t in types)
skill = (C / "SKILL.src.md").read_text().replace("{years}", yrs).replace("{site}", SITE["url"]).replace("{table}", table); assert "{" not in re.sub(r"`[^`]*`", "", skill)
(R / "SKILL.md").write_text(skill)
buf = io.BytesIO()
with zipfile.ZipFile(buf, "w", zipfile.ZIP_DEFLATED) as z:      # a fixed date: the same input gives the same zip
    for name, body in [("SKILL.md", skill), ("figures.json", (R / "figures.json").read_text())] + [(f["do_file"], (R / f["do_file"]).read_text()) for f in F]:
        i = zipfile.ZipInfo("aea-featured-graph/" + name, (2026, 1, 1, 0, 0, 0)); i.compress_type = zipfile.ZIP_DEFLATED; i.external_attr = 0o644 << 16; z.writestr(i, body)
(R / "aea-featured-graph.zip").write_bytes(buf.getvalue())
pic = lambda path: f'{path}?v={hashlib.md5((R / path).read_bytes()).hexdigest()[:8]}'      # a changed picture gets a new address, so no browser shows the old one
link = lambda u, t: f'<a href="{e(u)}" target="_blank" rel="noopener">{t}</a>'
ZH = json.loads((C / "zh.json").read_text()); page = (C / "page.html").read_text()
NZ = {c["id"]: json.loads((C / "notes_zh" / f'{c["id"]}.json').read_text()) for c in charts}
for f in F:
    n = json.loads((C / "notes" / f'{f["id"]}.json').read_text()); z = NZ[f["id"]]
    assert set(n) == set(z) and len(n["why"]) == len(z["why"]) and bool(n["differs"]) == bool(z["differs"]), f["id"]
assert len({z["title"] for z in NZ.values()}) == len(F) and set(ZH["types"]) == set(ORDER)


def figure(f, zh):
    """The card in the library, and the window that it opens."""
    s, root, n = (lambda x: ZH["cards"][x]) if zh else (lambda x: x), "../" if zh else "", NZ[f["id"]] if zh else {"title": f["title"], "message": f["answers"], "why": f["why_it_works"], "change": f["change_first"], "differs": f["differs_from_original"]}
    kind = ZH["types"][f["type"]] if zh else f["type_name"]
    pack = "".join(" · " + link(u, s("Authors' replication package")) for u in f["replication_package"][:1])
    cite = e(f["citation"]) + " " + link(f["doi"], e(f["doi"].replace("https://doi.org/", "doi:")))
    words = " ".join([n["title"], n["message"], kind, f["title"], f["type_name"], f["aea_title"], f["citation"], f["id"]]).lower()
    differs = f"""<p class="chg"><b>{s("Not as in the original:")}</b> {e(n["differs"])}</p>""" if n["differs"] else ""
    src, alt = root + pic(f"png/{f['id']}.png"), e(n["title"]) + s(", drawn with made-up data")
    card = f'''<a class="card" href="#f{f["id"]}" data-t="{f["type"]}" data-y="{f["list_year"]}" data-w="{e(words)}"><h3>{e(n["title"])}</h3><span class="shot"><img src="{src}" alt="{alt}" loading="lazy"></span><span class="kind">{e(kind)} · {f["list_year"]}</span></a>'''
    show = f'''<div class="show" id="show"><div class="head"><span class="no">Fig. {f["id"]}</span><h2>{e(n["title"])}</h2><a class="view" href="#c{f["id"]}">{s("View code")}</a></div>
<a class="shot" href="#f{f["id"]}"><img src="{src}" alt="{alt}"></a>
<div class="foot"><em>{s("Made-up data")}</em><span class="pos" aria-live="polite">01 / {len(F)}</span><span><button type="button" class="turn" aria-label="{s("Previous figure")}">←</button><button type="button" class="turn" aria-label="{s("Next figure")}">→</button></span></div></div>'''
    return card, show, f'''<dialog id="f{f["id"]}" aria-label="{e(n["title"])}"><div class="shut"><button type="button" aria-label="{s("Close")}">×</button></div><div class="fig">
<div class="pic"><img src="{src}" alt="{alt}" loading="lazy"></div>
<div class="txt"><p class="kind">{e(kind)} · {s("AEA list of")} {f["list_year"]}</p>
<h3 class="t">{e(n["title"])}</h3>
<p>{e(n["message"])}</p>
<ul>{"".join(f"<li>{e(w)}</li>" for w in n["why"])}</ul>
<p class="chg"><b>{s("Change first:")}</b> {e(n["change"])}</p>{differs}
<p class="cite"><b>{s("Design after")} {e(f["figure"])}{s(" of")}</b> {cite}<br>{link(f["aea_page"], s("Original chart at the AEA"))}{pack}</p></div>
<div class="code" data-box><h4>{s("Stata code")}</h4><div class="bar"><button type="button" class="copy">{s("Copy")}</button><a href="{root}{f["do_file"]}" download>{s("Download")} {f["id"]}.do</a></div><pre><code>{e((R / f["do_file"]).read_text())}</code></pre></div>
</div></dialog>'''


def steps(zh):
    """The seven steps from Stata's default to a finished figure: what is shown is the code of steps/<k>.do that drew steps/<k>.png."""
    root, z = ("../", "_zh") if zh else ("", ""); L = json.loads((C / "steps.json").read_text()); pics = says = nav = ""; old = []
    c, s_ = next(f for f in F if f["id"] == "2026-01"), (lambda x: ZH["cards"][x]) if zh else (lambda x: x)      # the design that the steps end in
    for k, s in enumerate(L, 1):
        new = (R / "steps" / f"{k}.do").read_text().split("* THE FIGURE\n")[1].split("graph export")[0].strip().split("\n")
        flat = lambda code: [re.sub(r",?\s*///$", "", x).strip() for x in code]      # a line that only got another line after it has not changed
        same = {i for b in difflib.SequenceMatcher(None, flat(old), flat(new), False).get_matching_blocks() for i in range(b.b, b.b + b.size)}
        code = "".join(f"<span{'' if k == 1 or i in same else ' class="new"'}>{e(x)}</span>" for i, x in enumerate(new)); old = new; on = ' class="on"' if k == 1 else ""
        pics += f'<img{on} src="{root}{pic(f"steps/{k}.png")}" width="1300" height="945" alt="{e(s["title" + z])}">'
        says += f'<div{on}><h3>{k}. {e(s["title" + z])}</h3><p>{e(s["why" + z])}</p><pre><code>{code}</code></pre></div>'
        nav += f'<button type="button" data-k aria-label="{k}. {e(s["title" + z])}"{' aria-current="step"' if k == 1 else ""}>{k}</button>'
    return f'<div class="nav"><button type="button" class="play">{{{{PLAY}}}}</button>{nav}</div>\n<div class="stage"><div class="pics">{pics}</div><div class="says">{says}</div></div>\n<p class="cite"><b>{s_("Design after")} <a href="#f{c["id"]}">{e(c["figure"])}</a>{s_(" of")}</b> {e(c["citation"])} {link(c["doi"], e(c["doi"].replace("https://doi.org/", "doi:")))}</p>'


def write(zh):
    out = page
    if zh:
        for a, b in ZH["page"]:      # the English sentence of page.html, then the Chinese one
            assert out.count(a) == 1, (out.count(a), a); out = out.replace(a, b)
    opts = "".join(f'<option value="{t["slug"]}">{e(ZH["types"][t["slug"]] if zh else t["name"])} ({len(t["figures"])})</option>' for t in types)
    s = (lambda x: ZH["cards"][x]) if zh else (lambda x: x)
    tag, end = (e(SITE[k + ("_zh" if zh else "")]) for k in ("tagline", "tagline_end")); assert tag.endswith(end)
    cards, shows, dialogs = zip(*(figure(f, zh) for f in F))
    for k, v in {"NAME": e(SITE["name"]), "TAGLINE": tag.replace(end, f"<em>{end}</em>"), "TITLE": e(SITE["tagline_zh" if zh else "tagline"].rstrip(".。")), "SELF": SITE["url"] + ("zh/" if zh else ""), "URL": SITE["url"], "ROOT": "../" if zh else "", "LANG": "zh-CN" if zh else "en",
                 "ZH": "zh/" if zh else "", "LANGS": '<a href="../" lang="en">EN</a> / <span>中文</span>' if zh else '<span>EN</span> / <a href="zh/" lang="zh-CN">中文</a>', "N": str(len(F)), "YEARS": yrs.replace(" to ", " 至 ") if zh else yrs, "TOPTS": opts, "SPAN": yrs.replace(" to ", "–"),
                 "COPY": s("Copy"), "COPIED": s("Copied"), "PRESS": s("Press Ctrl+C"), "STEPS": steps(zh), "SHOW": shows[0], "PLAY": s("Play"), "PAUSE": s("Pause"),
                 "YOPTS": "".join(f"<option>{y}</option>" for y in sorted({f["list_year"] for f in F}, reverse=True))}.items():
        out = out.replace("{{" + k + "}}", v)
    assert not re.search(r"\{\{(?!CARDS|DIALOGS)[A-Z]", out); out = out.replace("{{CARDS}}", "\n".join(cards)).replace("{{DIALOGS}}", "\n".join(dialogs))
    (R / ("zh/index.html" if zh else "index.html")).write_text(out); return out


(R / "zh").mkdir(exist_ok=True)
print(f"built {len(F)} figures in {len(types)} types; pages {len(write(False)) / 1000:.0f} and {len(write(True)) / 1000:.0f} KB, zip {len(buf.getvalue()) / 1000:.0f} KB")
