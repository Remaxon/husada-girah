"""Separate ground mist and upright motifs from the project's original border SVG."""
from pathlib import Path
from copy import deepcopy
import xml.etree.ElementTree as ET

root = Path(__file__).resolve().parents[3]
out = root / "assets/preview/sudut_girah"
ns = "http://www.w3.org/2000/svg"
ET.register_namespace("",ns)
source = ET.parse(root/"assets/stage01/girah/ambang_teluh.svg").getroot()
mist = ET.Element(source.tag,source.attrib)
for group in [source[0],*source[16:80]]:
    mist.append(deepcopy(group))
ET.ElementTree(mist).write(out/"kabut.svg",encoding="utf-8")
reeds = ET.Element(source.tag, width="960",height="720",viewBox="0 0 960 720")
for i, old in enumerate(source[1:16]):
    g=deepcopy(old)
    g.set("transform",f"translate({(i%5)*192+96} {(i//5)*240+217})")
    reeds.append(g)
ET.ElementTree(reeds).write(out/"buluh.svg",encoding="utf-8")
post = ET.Element(source.tag,width="18",height="40",viewBox="22 188 18 40")
for path in source[80:82]:
    post.append(deepcopy(path))
ET.ElementTree(post).write(out/"patok.svg",encoding="utf-8")
