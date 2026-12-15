"""Builds assets/data/cities.tsv from GeoNames cities15000 and countryInfo.

Source: https://download.geonames.org/export/dump/ (CC BY 4.0, credit GeoNames;
registry id `geonames-cities`). Usage:
python3 tool/make_cities.py cities15000.txt countryInfo.txt assets/data/cities.tsv
"""
import re, sys

cities, countries, out = sys.argv[1:4]
names = {}
for line in open(countries, encoding="utf-8"):
    if line.startswith("#"):
        continue
    f = line.rstrip("\n").split("\t")
    if len(f) > 4:
        names[f[0]] = f[4]
arabic = re.compile(r"[؀-ۿ]")
rows = []
for line in open(cities, encoding="utf-8"):
    f = line.rstrip("\n").split("\t")
    alt = [a for a in f[3].split(",") if arabic.search(a)]
    ar = alt[0] if alt else ""
    latin = [a for a in f[3].split(",") if a and a.isascii() and len(a) <= 25 and a != f[1] and a != f[2]]
    rows.append((f[1], f[2], ar, names.get(f[8], f[8]), f[4], f[5], f[17], f[14], ";".join(latin[:12])))
rows.sort(key=lambda r: -int(r[7] or 0))
with open(out, "w", encoding="utf-8") as o:
    o.write("# name\tascii\tarabic\tcountry\tlat\tlon\ttimezone\tpopulation\talternates  (GeoNames, CC BY 4.0)\n")
    for r in rows:
        o.write("\t".join(r) + "\n")
print(len(rows), "cities")
