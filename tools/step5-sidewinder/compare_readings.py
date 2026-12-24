#!/usr/bin/env python3
# Copyright 2026 Arnaud Dupuis
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

"""Compares two independent transcriptions of the KISS Predive Checklist, item by item.

usage: python3 -I compare_readings.py first.md second.md
Each file holds one line  - Text: "..."  per item, in printed order. Reports exact matches,
matches after normalising typography (spaces, hyphens, apostrophes, backticks, length of blanks,
the blank for initials before an item),
and real differences.
"""
import re, sys, unicodedata
def items(p):
    return [m.group(1) for m in re.finditer(r'^- Text: "(.*)"\s*$', open(p, encoding='utf-8').read(), re.M)]
def norm(s):
    s = unicodedata.normalize('NFKC', s).replace('`', '')
    s = re.sub(r'[‐-―−]', '-', s)
    s = s.replace('’', "'").replace('‘', "'")
    s = re.sub(r'_+', '____', s)
    s = re.sub(r'\s+', ' ', s).strip()
    return re.sub(r'^____ ', '', s)  # the blank for initials printed before every item
a, b = items(sys.argv[1]), items(sys.argv[2])
print(f'items: {len(a)} and {len(b)}')
exact = typo = diff = 0
for i, (x, y) in enumerate(zip(a, b), 1):
    if x.strip('`') == y: exact += 1
    elif norm(x) == norm(y): typo += 1
    else:
        diff += 1
        print(f'DIFFERENT item {i}:\n  first : {x}\n  second: {y}')
print(f'exact: {exact}, same after normalising typography: {typo}, different: {diff}')
sys.exit(1 if diff or len(a) != len(b) else 0)
