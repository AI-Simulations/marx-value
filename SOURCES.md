# Sources

Reference text: Karl Marx, *Capital* — Samuel Moore and Edward Aveling's translation, edited by
Frederick Engels (first English edition 1887; text in the public domain).

Anna's Archive record `md5:23c35f28c495e67fb31527c69e0df5f2` ("The Capital: All 3 Volumes",
e-artnow 2018, same Moore-Aveling text) and Mobilism's forum both return 403 to non-browser
clients, so the identical translation is fetched from the Marxists Internet Archive instead:

| File | URL | SHA-256 |
|---|---|---|
| `sources/capital-v1.epub` (Volume I, 1867) | https://www.marxists.org/archive/marx/works/download/epub/capital-v1.epub | `4e66772a11620e7db6579855ebe8744f1f15d601e271102b9b04879760746b5b` |
| `sources/capital-v3.epub` (Volume III, 1894) | https://www.marxists.org/archive/marx/works/download/epub/capital-v3.epub | `72143083af90fa38c81db5d40eca9a3f3b49db7ea46cf32794546a9177a50dd2` |

Fetch or refresh with `python tools/fetch.py` (writes `sources/SHA256SUMS.txt`). The EPUBs are
git-ignored; only this manifest and the chapter references below are kept.

## Chapter map (what each Lean module formalises)

| Lean module | Capital chapters | Claims taken from the text |
|---|---|---|
| `MarxValue/Value.lean` | Volume One, Chapter 1 §§1-3 | Magnitude of value is socially necessary labour time; value varies inversely with productiveness of labour (power-looms passage); exchange at values equates embodied labour ("20 yards of linen = 1 coat") |
| `MarxValue/Surplus.lean` | Volume One, Chapters 5, 6, 7, 9, 10, 12 | Surplus cannot arise from exchanging equivalents (Ch. 5); value of labour-power is necessary labour (Ch. 6); product value `c + v + s`, spinner's six hours embodied in three shillings, working day split necessary/surplus (Ch. 7); rate `s / v` (Ch. 9); lengthening the day (Ch. 10) and productivity cheapening wage goods (Ch. 12) raise the rate |
| `MarxValue/Transformation.lean` | Volume Three, Chapter 9 | General rate of profit = total surplus value / total capital; price of production = cost price + average profit; Marx's five-sector table (80c+20v … 95c+5v, values 120/130/140/115/105, capitals 100 each, rate 22%, prices of production 122 each) |

Unformalised, deliberately: the value-form derivation and fetishism (Volume One, Chapter 1
§§3-4, Chapter 3), accumulation and reproduction schemes (Volumes One-II), rent, interest and
the falling rate of profit (Volume Three, Chapters 13-15), and the simultaneous transformation
of inputs into prices of production (Bortkiewicz's problem; Chapter 9 takes cost prices at
values). See README.md "Limits".
