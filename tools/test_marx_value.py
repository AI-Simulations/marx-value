"""Offline checks for the Marx value formalisation: every promised theorem is present in the
Lean sources, no statement escapes the kernel (sorry / axiom / native_decide), and the source
document (SOURCES.md and the module headers) records which chapters of Capital each module
formalises. No network, no Lean: `python -B -m unittest -q test_marx_value` from tools/.
The Lean build itself is checked by tools/check.py, run manually (it needs lake)."""
import pathlib
import re
import unittest

ROOT = pathlib.Path(__file__).resolve().parent.parent

EXPECTED_THEOREMS = {
    'MarxValue/Value.lean': [
        'magnitude_eq_snlt', 'exchangesEqually_symm',
        'exchange_quantity_unique_up_to_scale',
        'unit_value_falls_as_output_rises', 'power_looms_halve_unit_value',
        'linen_coat_example'],
    'MarxValue/Surplus.lean': [
        'surplus_pos_iff', 'product_value_eq_capital_plus_day',
        'valorisation_excess_eq_surplus', 'lengthening_day_raises_exploitation',
        'relative_surplus_value_raises_exploitation',
        'equal_exchange_creates_no_surplus', 'unequal_exchange_shifts_value',
        'marx_six_hours_example'],
    'MarxValue/Transformation.lean': [
        'total_profit_eq_total_surplus', 'total_price_eq_total_value',
        'price_eq_value_iff_surplus_eq_general_rate_profit', 'aggregate_equalities',
        'marx_example_sector_deviations_cancel'],
}
EXPECTED_COUNT = 19


def strip_comments(text):
    text = re.sub(r'(?s)/-.*?-/', '', text)
    return re.sub(r'--.*', '', text)


def lean_files():
    return sorted((ROOT / 'MarxValue').rglob('*.lean')) + [ROOT / 'MarxValue.lean']


class TestMarxValue(unittest.TestCase):

    def test_no_unproved_statements(self):
        pattern = r'\b(?:sorry|native_decide|axiom|unsafe|implemented_by|opaque|skipKernelTC|ofReduceBool)\b|\+native'
        for p in lean_files():
            bad = sorted(set(re.findall(pattern, strip_comments(p.read_text(encoding='utf-8')))))
            self.assertEqual(bad, [], f'{p}: {bad}')

    def test_expected_theorems_present(self):
        for rel, names in EXPECTED_THEOREMS.items():
            body = strip_comments((ROOT / rel).read_text(encoding='utf-8'))
            for name in names:
                self.assertRegex(body, rf'\btheorem\s+{re.escape(name)}\b', f'{rel}: {name}')

    def test_theorem_count_enforced(self):
        self.assertEqual(sum(len(v) for v in EXPECTED_THEOREMS.values()), EXPECTED_COUNT)

    def test_relative_surplus_value_states_positivity(self):
        body = strip_comments((ROOT / 'MarxValue/Surplus.lean').read_text(encoding='utf-8'))
        self.assertRegex(body, r"theorem relative_surplus_value_raises_exploitation[^/]*?0 < necessary'",
                         'rate-raises reading needs 0 < necessary\' in the hypotheses')

    def test_headers_cite_capital(self):
        want = {'MarxValue/Value.lean': ['Chapter 1'],
                'MarxValue/Surplus.lean': ['Chapter 6', 'Chapter 7'],
                'MarxValue/Transformation.lean': ['Chapter 9']}
        for rel, chapters in want.items():
            text = (ROOT / rel).read_text(encoding='utf-8')
            for ch in chapters:
                self.assertIn(ch, text, f'{rel}: missing {ch}')
            self.assertIn('Volume', text, f'{rel}: volume not cited')

    def test_sources_documented(self):
        sources = (ROOT / 'SOURCES.md').read_text(encoding='utf-8')
        for needle in ('marxists.org', 'Chapter 1', 'Chapter 9', 'SHA-256'):
            self.assertIn(needle, sources, f'SOURCES.md: missing {needle}')

    def test_root_imports_all_modules(self):
        root = (ROOT / 'MarxValue.lean').read_text(encoding='utf-8')
        for mod in ('MarxValue.Value', 'MarxValue.Surplus', 'MarxValue.Transformation'):
            self.assertIn(mod, root)


if __name__ == '__main__':
    unittest.main()
