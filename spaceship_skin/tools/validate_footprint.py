#!/usr/bin/env python3
"""Validate ship_footprint.json for malformed/self-crossing perimeter."""
import json, math
from pathlib import Path
p=Path(__file__).resolve().parents[1]/"config/ship_footprint.json"
d=json.loads(p.read_text())
pts=[tuple(map(float,x)) for x in d["deck_outline"]]
assert len(pts)>=3, "Need at least 3 outline points"
assert len(set(pts))==len(pts), "Duplicate outline vertices"
def orient(a,b,c): return (b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0])
def intersects(a,b,c,e):
    o1,o2,o3,o4=orient(a,b,c),orient(a,b,e),orient(c,e,a),orient(c,e,b)
    return o1*o2 < 0 and o3*o4 < 0
n=len(pts)
for i in range(n):
    a,b=pts[i],pts[(i+1)%n]
    for j in range(i+1,n):
        c,e=pts[j],pts[(j+1)%n]
        if j==i or j==(i+1)%n or (j+1)%n==i: continue
        assert not intersects(a,b,c,e), f"Edges {i} and {j} intersect"
area=sum(pts[i][0]*pts[(i+1)%n][1]-pts[(i+1)%n][0]*pts[i][1] for i in range(n))/2
assert abs(area)>0.001, "Polygon area is zero"
print(f"OK: {n} vertices, area={abs(area):.2f} square units; no crossing edges.")
