"""Behavioral checks of delivery review records, not MD scientific tests."""
import copy
import importlib.util
import tempfile
import unittest
from pathlib import Path

SPEC = importlib.util.spec_from_file_location(
    'delivery_check', Path(__file__).resolve().parents[2] / 'tools/check_delivery_self_check.py')
checker = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(checker)


class DeliveryReviewTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name)
        (self.root / 'evidence.txt').write_text('independent reviewer must read real evidence\n')
        self.record = {'schema_version': '1.0', 'profile': 'integrator',
                       'requirement': 'Brownian dynamics integration', 'deliverables': []}
        for kind in ('algorithm', 'preprocessing', 'matlab', 'summary'):
            group = {'overall_verdict': 'PASS', 'summary': 'Fixture only',
                     'checks': [], 'blocker_count': 0, 'warning_count': 0}
            for cid in checker.REQUIRED[kind]:
                group['checks'].append({'id': cid, 'item': cid, 'category': 'fixture',
                    'severity': checker.SEVERITY[cid], 'status': 'pass',
                    'evidence': [{'path': 'evidence.txt', 'locator': 'line 1'}], 'fix': ''})
            if kind == 'summary':
                group['cross_consistency'] = {key: True for key in checker.CROSS_KEYS}
                self.record[kind] = group
            else:
                group.update(deliverable=kind, requirement='fixture requirement')
                self.record['deliverables'].append(group)

    def tearDown(self):
        self.temp.cleanup()

    def check_record(self, record=None):
        return checker.validate(self.record if record is None else record, self.root)

    def test_evidence_backed_complete_record_is_structurally_reviewable(self):
        self.assertEqual(self.check_record(), ([], True))

    def test_missing_required_control_coverage_is_rejected(self):
        self.record['summary']['checks'] = [c for c in self.record['summary']['checks'] if c['id'] != 'L03']
        self.assertTrue(self.check_record()[0])

    def test_key_checks_cannot_be_downgraded_to_warning(self):
        self.record['deliverables'][2]['checks'][3]['severity'] = 'Warning'
        self.assertTrue(self.check_record()[0])

    def test_nonexistent_evidence_cannot_back_pass(self):
        (self.root / 'evidence.txt').unlink()
        self.assertTrue(self.check_record()[0])

    def test_evidence_hash_detects_changed_file(self):
        self.record['summary']['checks'][0]['evidence'][0]['sha256'] = '0' * 64
        self.assertTrue(self.check_record()[0])

    def test_unsupported_na_is_rejected(self):
        check = self.record['summary']['checks'][-1]
        check.update(status='n/a', evidence=[])
        self.assertTrue(self.check_record()[0])

    def test_reasoned_na_does_not_require_fictional_execution(self):
        check = self.record['summary']['checks'][-1]
        check.update(status='n/a', evidence=[], reason='No performance claim required in fixture scope')
        self.assertEqual(self.check_record(), ([], True))

    def test_unresolved_blocker_recorded_as_fail_is_valid_but_not_review_ready(self):
        group = self.record['deliverables'][2]
        group['checks'][3].update(status='blocked', evidence=[], fix='Execute actual source')
        group.update(overall_verdict='FAIL', blocker_count=1)
        self.record['summary'].update(overall_verdict='FAIL', blocker_count=1)
        self.assertEqual(self.check_record(), ([], False))

    def test_false_or_unchecked_cross_consistency_cannot_pass(self):
        for value in (False, None):
            record = copy.deepcopy(self.record)
            record['summary']['cross_consistency'][checker.CROSS_KEYS[0]] = value
            self.assertTrue(self.check_record(record)[0])

    def test_empty_template_never_passes(self):
        self.record['deliverables'][0]['checks'] = []
        self.assertTrue(self.check_record()[0])

    def test_path_escape_is_rejected(self):
        self.record['summary']['checks'][0]['evidence'][0]['path'] = '../outside.txt'
        self.assertTrue(self.check_record()[0])

    def test_duplicate_deliverable_is_rejected(self):
        self.record['deliverables'].append(copy.deepcopy(self.record['deliverables'][0]))
        self.assertTrue(self.check_record()[0])

    def test_malformed_json_fields_return_errors_instead_of_crashing(self):
        for group_key, value in (('checks', None), ('cross_consistency', [])):
            record = copy.deepcopy(self.record)
            record['summary'][group_key] = value
            record['summary']['cross_consistency'] = None
            with self.subTest(group_key=group_key):
                self.assertTrue(self.check_record(record)[0])

    def test_wrong_types_are_rejected_without_exception(self):
        variants = []
        for key in ('profile',):
            record = copy.deepcopy(self.record)
            record[key] = []
            variants.append(record)
        for key in ('deliverable', 'requirement'):
            record = copy.deepcopy(self.record)
            record['deliverables'][0][key] = [] if key == 'deliverable' else 1
            variants.append(record)
        for key in ('status', 'severity'):
            record = copy.deepcopy(self.record)
            record['summary']['checks'][0][key] = []
            variants.append(record)
        for record in variants:
            with self.subTest(record=record):
                self.assertTrue(self.check_record(record)[0])

    def test_na_requires_text_reason_and_runtime_cannot_be_waived(self):
        for reason in ([], False, 'No runtime provided'):
            record = copy.deepcopy(self.record)
            record['deliverables'][2]['checks'][3].update(
                status='n/a', evidence=[], reason=reason)
            self.assertTrue(self.check_record(record)[0])

    def test_evidence_locator_must_be_text(self):
        self.record['summary']['checks'][0]['evidence'][0]['locator'] = {'false': 'locator'}
        self.assertTrue(self.check_record()[0])


if __name__ == '__main__':
    unittest.main()
