"""Compare a new build with the last build and Google Sheets. No network writes."""
import argparse
import json
from pathlib import Path


def decode(cell):
    value = cell.get('userEnteredValue', {})
    if cell.get('chipRuns') or 'formulaValue' in value:
        return ('保護', cell)
    return (next(iter(value.values()), ''), cell.get('hyperlink'))


def expected(table, row, col):
    index, link = table.get('urls', {}).get(row[0], (None, None))
    return (row[col], link if col == index else None)


def edit(sheet, i, j, new, old):
    value, url = new
    key = 'numberValue' if isinstance(value, (int, float)) else 'stringValue'
    fields = 'userEnteredValue'
    cell = {'userEnteredValue': {key: value}} if value != '' else {}
    if url or old[1]:
        fields += ',userEnteredFormat.textFormat.link'
        cell['userEnteredFormat'] = {'textFormat': {'link': {'uri': url}} if url else {}}
    return {'updateCells': {'start': {'sheetId': sheet, 'rowIndex': i, 'columnIndex': j},
                            'rows': [{'values': [cell]}], 'fields': fields}}


def plan(base, target, live):
    if base['links']['sheet'] != target['links']['sheet']:
        raise ValueError('管理表が異なります')
    if base['tables'].keys() != target['tables'].keys():
        raise ValueError('タブ構成が変わりました')
    sheets = {}
    for response in live:
        if response['spreadsheetUrl'] != base['links']['sheet']:
            raise ValueError('読み取った管理表が異なります')
        for sheet in response['sheets']:
            name = sheet['properties']['title']
            if name in sheets:
                raise ValueError('同じシートが重複しています')
            sheets[name] = sheet
    conflicts, requests, additions, retired = [], [], {}, {}
    for name, table in target['tables'].items():
        previous = base['tables'][name]
        sheet = sheets[name]
        props = sheet['properties']
        grid, = sheet['data']
        rows = list(grid['rowData'])
        header = table['headers']
        if (header != previous['headers'] or grid.get('startRow', 0) or grid.get('startColumn', 0)
                or [decode(c)[0] for c in rows[0]['values']] != header):
            raise ValueError(name + ' の列を確認してください')
        if name == '改善リスト':
            continue
        ids = {}
        for i, row in enumerate(rows[1:], 1):
            vals = row.get('values', [])
            if all(decode(c) == ('', None) for c in vals):
                continue
            k = decode(vals[0])[0]
            if not isinstance(k, str) or k in ('', '保護') or k in ids:
                raise ValueError(f'{name} A{i+1} のIDを確認してください')
            ids[k] = i
        before = {r[0]: r for r in previous['rows']}
        after = {r[0]: r for r in table['rows']}
        history = name == '更新履歴'
        if not history:
            missing = sorted(before.keys() - after.keys())
            if missing:
                retired[name] = missing
        tail = max(ids.values(), default=0)
        width = len(header) if name == 'はじめに' or history else len(header) - table['manual']
        for k, row in after.items():
            if history and k in ids:
                if k not in before and any(expected(table, row, j) != decode(c)
                        for j, c in enumerate((rows[ids[k]]['values'] + [{}]*width)[:width])):
                    conflicts.append([name, k, '同じ版の履歴が存在します'])
                continue
            if k not in ids:
                if k in before:
                    conflicts.append([name, k, '表にIDがありません'])
                    continue
                tail += 1
                if tail >= props['gridProperties']['rowCount']:
                    raise ValueError(name + ' の行を追加してください')
                ids[k] = tail
                additions.setdefault(name, []).append(tail + 1)
            i = ids[k]
            vals = rows[i].get('values', []) if i < len(rows) else []
            for j in range(width):
                current = decode(vals[j]) if j < len(vals) else ('', None)
                new = expected(table, row, j)
                old = expected(previous, before[k], j) if k in before else ('', None)
                if new == current:
                    continue
                if current != old:
                    conflicts.append([name, k, header[j], old, current, new])
                elif new != old:
                    requests.append(edit(props['sheetId'], i, j, new, old))
    if requests and target['version'] == base['version']:
        conflicts.append(['版を更新してください'])
    return dict(conflicts=conflicts, retained=retired, addedRows=additions,
                requests=[] if conflicts else requests)


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    for arg in ['base', 'next', 'live', 'out']:
        parser.add_argument('--' + arg, required=True, type=Path)
    args = parser.parse_args()
    result = plan(*(json.loads(p.read_text()) for p in (args.base, args.next, args.live)))
    args.out.write_text(json.dumps(result, ensure_ascii=False, indent=2) + '\n')
    print({k:len(v) for k,v in result.items()})
    if result['conflicts']:
        raise SystemExit(1)
