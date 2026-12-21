"""Compile the repository's editable information leaf; merge without rasterizing body pages."""
from __future__ import annotations
import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

try:
    import fitz  # PyMuPDF
except ImportError as exc:
    raise SystemExit("Install PyMuPDF for PDF assembly: python -m pip install PyMuPDF") from exc

HERE = Path(__file__).resolve().parent
TITLE = "开源信息与交流"
JOIN = "https://qm.qq.com/q/aqbX3nQoWA"
GROUP = "496182293"

def labels_for_insert(original, at, size):
    rules = sorted(original or [{"startpage": 0, "prefix": "", "firstpagenum": 1, "style": "D"}], key=lambda z: z["startpage"])
    moved = [dict(v, startpage=v["startpage"] + int(v["startpage"] >= at)) for v in rules]
    moved.append({"startpage": at, "prefix": TITLE})
    if at < size and not any(r["startpage"] == at for r in rules):
        previous = max((r for r in rules if r["startpage"] < at), key=lambda z: z["startpage"], default=dict(startpage=0,firstpagenum=1,style="D"))
        moved.append(dict(previous,startpage=at+1, firstpagenum=previous.get("firstpagenum",1) + at-previous["startpage"]))
    return sorted(moved,key=lambda r:r["startpage"])

def write_labels(doc,rules):
    # PDF Unicode text strings are UTF-16-BE with BOM, rather than unmarked UTF-8.
    nodes=[]
    for r in rules:
        pieces=[]
        style=r.get("style","")
        if style in ("D","r","R","a","A"):
            pieces.append("/S /"+style)
            pieces.append("/St "+str(r.get("firstpagenum",1)))
        prefix=r.get("prefix","")
        if prefix:
            if prefix==TITLE:
                encoded="<FEFF"+prefix.encode("utf-16-be").hex().upper()+">"
            elif re.fullmatch(r"<[0-9a-fA-F]+>",prefix):
                encoded=prefix
            else:
                encoded=fitz.get_pdf_str(prefix)
            pieces.append("/P "+encoded)
        nodes.append(str(r["startpage"])+" << "+" ".join(pieces)+" >>")
    doc.xref_set_key(doc.pdf_catalog(),"PageLabels","<< /Nums [ "+" ".join(nodes)+" ] >>")

def decoded_label(label):
    match=re.match(r"<(FEFF[0-9A-Fa-f]+)>(.*)$",label)
    return bytes.fromhex(match[1]).decode("utf-16")+match[2] if match else label

def draw(xe, run, box, url):
    default_env = os.environ.copy()
    for name in ("TEXINPUTS", "FONTCONFIG_FILE", "FONTCONFIG_PATH", "TEXFONTMAPS"):
        default_env.pop(name, None)
    for file in ("book-info.tex", "book-info-qq-vector.tex"):
        shutil.copyfile(HERE / file, run / file)
    settings = (
        f"\\def\\BookInfoPaperWidth{{{box.width:.6f}bp}}\n"
        f"\\def\\BookInfoPaperHeight{{{box.height:.6f}bp}}\n"
        f"\\def\\BookInfoRepoURL{{{url}}}\n"
        f"\\def\\BookInfoQQGroup{{{GROUP}}}\n"
        f"\\def\\BookInfoJoinURL{{{JOIN}}}\n"
    )
    (run / "book-info-settings.tex").write_text(settings, encoding="utf-8")
    args = [xe,"-no-shell-escape","-halt-on-error","-file-line-error","-interaction=nonstopmode","book-info.tex"]
    for i in range(2):
        result = subprocess.run(args,cwd=run,env=default_env,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
        if result.returncode:
            raise RuntimeError(result.stdout[-9000:].decode("utf-8",errors="replace"))
    return run / "book-info.pdf"

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("body",type=Path,help="existing generated PDF without an information page")
    parser.add_argument("output",type=Path,help="a new PDF path; existing files are protected")
    parser.add_argument("--leaf",type=Path,help="optional standalone generated information leaf")
    args=parser.parse_args()
    if args.output.exists() or args.body.resolve()==args.output.resolve() or args.leaf and args.leaf.exists():
        raise SystemExit("Use an unused output path; no existing edition is overwritten.")
    cfg=json.loads((HERE/"project.json").read_text(encoding="utf-8"))
    url=cfg["repository"]
    if not re.fullmatch(r"https://github\.com/ai-npee/[a-z0-9-]+",url):
        raise SystemExit("The project URL is not a recognized repository URL.")
    position=cfg["position"]
    if position not in ("after-cover","append","before-last"):
        raise SystemExit("Invalid configured insertion position.")
    xe=shutil.which("xelatex")
    if not xe:
        raise SystemExit("XeLaTeX is required.")
    args.output.parent.mkdir(exist_ok=True,parents=True)
    with fitz.open(args.body) as doc, tempfile.TemporaryDirectory(dir=args.output.parent,prefix="book-info-") as scratch:
        n=len(doc); at={"after-cover":1,"append":n,"before-last":n-1}[position]
        if n<2 or any(decoded_label(p.get_label())==TITLE for p in doc):
            raise SystemExit("The input is not a book without an information leaf.")
        original=doc.get_page_labels()
        reference=doc[at-1].rect
        leaf_path=draw(xe,Path(scratch),reference,url)
        with fitz.open(leaf_path) as new:
            if len(new)!=1:
                raise RuntimeError("The information page did not compile to exactly one page.")
            if abs(new[0].rect.width-reference.width)>.02 or abs(new[0].rect.height-reference.height)>.02:
                raise RuntimeError("The information page paper size does not match the body.")
            if sorted(a.get("uri","") for a in new[0].get_links())!=sorted([url,JOIN,JOIN]):
                raise RuntimeError("The compiled information leaf does not have its three intended clickable areas.")
            if new[0].get_images():
                raise RuntimeError("The information leaf contains a raster image.")
            doc.insert_pdf(new,from_page=0,to_page=0,start_at=at,links=True,annots=True)
        write_labels(doc,labels_for_insert(original,at,n))
        if len(doc)!=n+1 or decoded_label(doc[at].get_label())!=TITLE:
            raise RuntimeError("Information page labels or count are not correct.")
        scratch_pdf=Path(scratch)/"with-info.pdf"
        doc.save(scratch_pdf,garbage=0,deflate=False)
        with fitz.open(scratch_pdf) as confirm:
            if sorted(a.get("uri","") for a in confirm[at].get_links())!=sorted([url,JOIN,JOIN]):
                raise RuntimeError("The insertion changed the information page links.")
        with args.output.open("xb") as out, scratch_pdf.open("rb") as candidate:
            shutil.copyfileobj(candidate,out)
        if args.leaf:
            with args.leaf.open("xb") as out, leaf_path.open("rb") as compiled:
                shutil.copyfileobj(compiled,out)
    print(f"Added one information page ({at+1}) to {args.output.name}")

if __name__=="__main__":
    main()
