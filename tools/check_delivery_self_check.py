"""Structural review-record validation; cannot establish scientific correctness."""
REQUIRED = {
    'algorithm': ('C01', 'C02', 'C03', 'A01', 'A02', 'A03', 'A04'),
    'preprocessing': ('C01', 'C02', 'C03', 'P01', 'P02', 'P03', 'P04'),
    'matlab': ('C01', 'C02', 'C03', 'M01', 'M02', 'M03', 'M04'),
    'summary': ('X01', 'X02', 'L01', 'L02', 'L03', 'L04', 'L05', 'V01', 'V02'),
}
SEVERITY = {cid: ('Warning' if cid in {'C01', 'A04', 'P04', 'M04'} else 'Blocker')
            for ids in REQUIRED.values() for cid in ids}
CROSS_KEYS = ('energy_term_inventory_consistent', 'algorithm_inventory_consistent',
              'parameters_units_consistent')


UNRESOLVED = {'fail', 'pending', 'blocked', 'stale'}
STATUSES = UNRESOLVED | {'pass', 'n/a'}
NON_NA = {'C01', 'C02', 'C03', 'A01', 'A03', 'M01', 'M02', 'M03',
          'X01', 'X02', 'L01', 'V01'}


def text_present(value):
    return isinstance(value, str) and bool(value.strip())


def validate(record, root):
    """Return (record errors, structurally ready for review), never scientific PASS."""
    import hashlib
    from pathlib import Path

    errors = []
    root = Path(root).resolve()
    if not isinstance(record, dict):
        return ['record must be an object'], False
    if record.get('schema_version') != '1.0':
        errors.append('unsupported schema_version')
    if not isinstance(record.get('profile'), str) or record['profile'] not in {'force-field', 'integrator', 'coupling', 'mixed'}:
        errors.append('profile must select an algorithm type')
    if not text_present(record.get('requirement')):
        errors.append('missing original requirement')
    deliveries = record.get('deliverables', [])
    if not isinstance(deliveries, list):
        errors.append('deliverables must be an array')
        deliveries = []
    groups = {}
    for group in deliveries:
        if not isinstance(group, dict):
            errors.append('deliverable must be an object')
            continue
        kind = group.get('deliverable')
        if not isinstance(kind, str) or kind not in {'algorithm', 'preprocessing', 'matlab'} or kind in groups:
            errors.append('unknown or duplicate deliverable: ' + str(kind))
            continue
        if not text_present(group.get('requirement')):
            errors.append(kind + ': missing requirement')
        groups[kind] = group
    for kind in ('algorithm', 'preprocessing', 'matlab'):
        if kind not in groups:
            errors.append('missing deliverable: ' + kind)
    if isinstance(record.get('summary'), dict):
        groups['summary'] = record['summary']
    else:
        errors.append('missing summary')

    counts = {}
    verdicts = {}
    for kind, group in groups.items():
        checks = group.get('checks', [])
        if not isinstance(checks, list):
            errors.append(kind + ': checks must be an array')
            checks = []
        found = set()
        blockers = warnings = 0
        for check in checks:
            prefix = kind + '/' + str(check.get('id')) if isinstance(check, dict) else kind
            if not isinstance(check, dict):
                errors.append(prefix + ': check must be an object')
                continue
            cid = check.get('id')
            if not isinstance(cid, str) or not cid or cid in found:
                errors.append(prefix + ': missing/duplicate id')
                continue
            found.add(cid)
            for key in ('item', 'category', 'severity', 'status', 'fix'):
                if not isinstance(check.get(key), str) or (key != 'fix' and not check[key].strip()):
                    errors.append(prefix + ': missing/invalid ' + key)
            status, severity = check.get('status'), check.get('severity')
            if not isinstance(status, str) or status not in STATUSES:
                errors.append(prefix + ': invalid status')
                status = None
            if not isinstance(severity, str) or severity not in {'Blocker', 'Warning', 'Info'}:
                errors.append(prefix + ': invalid severity')
                severity = None
            if SEVERITY.get(cid) == 'Blocker' and severity != 'Blocker':
                errors.append(prefix + ': required Blocker cannot be downgraded')
            if status == 'n/a' and not text_present(check.get('reason')):
                errors.append(prefix + ': n/a needs a scope reason')
            if status == 'n/a' and cid in NON_NA:
                errors.append(prefix + ': required fundamental check cannot be waived')
            if status in UNRESOLVED and not text_present(check.get('fix')):
                errors.append(prefix + ': unresolved check needs fix/next action')
            if status in UNRESOLVED:
                blockers += severity == 'Blocker'
                warnings += severity == 'Warning'
            evidence = check.get('evidence', [])
            if not isinstance(evidence, list):
                errors.append(prefix + ': evidence must be an array')
                evidence = []
            if status == 'pass' and not evidence:
                errors.append(prefix + ': pass needs actual evidence')
            for item in evidence:
                if not isinstance(item, dict) or not isinstance(item.get('path'), str):
                    errors.append(prefix + ': evidence needs a path')
                    continue
                rel = Path(item['path'])
                target = (root / rel).resolve()
                if rel.is_absolute() or not target.is_relative_to(root):
                    errors.append(prefix + ': evidence path escapes project root')
                    continue
                if not target.is_file() or not text_present(item.get('locator')):
                    errors.append(prefix + ': evidence file/locator missing: ' + str(rel))
                    continue
                digest = item.get('sha256')
                if digest is not None and digest != hashlib.sha256(target.read_bytes()).hexdigest():
                    errors.append(prefix + ': evidence hash mismatch: ' + str(rel))
        for missing in sorted(set(REQUIRED[kind]) - found):
            errors.append(kind + ': missing required check ' + missing)
        counts[kind] = (blockers, warnings)
        verdicts[kind] = 'FAIL' if blockers else 'WARN' if warnings else 'PASS'
        if not text_present(group.get('summary')):
            errors.append(kind + ': missing summary text')

    if 'summary' in groups:
        group = groups['summary']
        cross = group.get('cross_consistency', {})
        if not isinstance(cross, dict):
            errors.append('cross_consistency must be an object')
            cross = {}
        cross_ok = all(cross.get(key) is True for key in CROSS_KEYS)
        for key in CROSS_KEYS:
            if key not in cross or (cross[key] is not None and type(cross[key]) is not bool):
                errors.append('invalid cross_consistency field: ' + key)
        if not cross_ok:
            raw_checks = group.get('checks', [])
            summary_checks = raw_checks if isinstance(raw_checks, list) else []
            unresolved_cross = {c.get('id') for c in summary_checks
                if isinstance(c, dict) and isinstance(c.get('status'), str)
                and c['status'] in UNRESOLVED}
            for field in CROSS_KEYS:
                corresponding = 'X02' if field == 'parameters_units_consistent' else 'X01'
                if cross.get(field) is not True and corresponding not in unresolved_cross:
                    errors.append('unchecked/inconsistent cross inventory must remain unresolved: ' + field)
        total_b = sum(value[0] for value in counts.values())
        total_w = sum(value[1] for value in counts.values())
        # Summary counts include unresolved issues from all three deliverables.
        counts['summary'] = (total_b, total_w)
        verdicts['summary'] = 'FAIL' if total_b or not cross_ok else 'WARN' if total_w else 'PASS'
    for kind, group in groups.items():
        for key, expected in zip(('blocker_count', 'warning_count'), counts[kind]):
            if type(group.get(key)) is not int or group[key] != expected:
                errors.append(kind + ': ' + key + ' does not match unresolved checks')
        if group.get('overall_verdict') != verdicts[kind]:
            errors.append(kind + ': overall_verdict does not match checks')
    ready = not errors and verdicts.get('summary') in {'PASS', 'WARN'}
    return errors, ready


def main():
    import argparse
    import json
    from pathlib import Path

    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('record', type=Path)
    parser.add_argument('--root', type=Path, default=Path(__file__).resolve().parents[1])
    args = parser.parse_args()
    try:
        record = json.loads(args.record.read_text())
        errors, ready = validate(record, args.root)
    except (OSError, ValueError) as exc:
        errors, ready = [str(exc)], False
    print(json.dumps({'record_errors': errors,
        'review_status': 'READY_FOR_REVIEW' if ready else 'NOT_READY',
        'scientific_acceptance': 'NOT_EVALUATED'}, ensure_ascii=False, indent=2))
    return 1 if errors else 0 if ready else 2


if __name__ == '__main__':
    raise SystemExit(main())
