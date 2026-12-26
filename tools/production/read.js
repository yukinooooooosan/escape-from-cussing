// Codex の連携環境で使用。metadata は最新のスプレッドシート情報、baseline は前版の managed.json。
async function readProductionSheet(metadata, baseline) {
    if (metadata.spreadsheetUrl !== baseline.links.sheet) throw Error("管理表が違います");
    const data = [];
    for (const {properties: tab} of metadata.sheets) {
        const table = baseline.tables[tab.title];
        if (!table) continue;
        const last = String.fromCharCode(64 + table.headers.length);
        const response = await tools.mcp__codex_apps__google_drive_get_spreadsheet_cells({
            spreadsheet_id: metadata.spreadsheetId,
            ranges: ["'" + tab.title + "'!A1:" + last + tab.gridProperties.rowCount],
            cell_fields: "userEnteredValue,hyperlink,chipRuns"
        });
        if (!response.structuredContent?.sheets?.length) throw Error(tab.title);
        data.push(response.structuredContent);
    }
    if (data.length !== Object.keys(baseline.tables).length) throw Error("タブ数を確認してください");
    return data;
}
