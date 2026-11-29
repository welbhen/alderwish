/*
 * Copyright 2026 Welberth Marques
 * github.com/welbhen/alderwish
 * SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary
 */

/**
 * Copyright 2026 Welberth Marques
 * github.com/welbhen/alderwish
 * SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary
 */

import { readFile, writeFile } from "node:fs/promises";
import { projectFiles } from "./get-files.mjs";
import { getHeaderForFile, hasHeader, insertHeader } from "./header.mjs";

const dryRun = process.argv.includes("--dry-run");

async function main() {
    let updated = 0;
    let skipped = 0;

    for (const filePath of projectFiles) {
        const content = await readFile(filePath, "utf8");
        const header = getHeaderForFile(filePath);

        if (hasHeader(content, header)) {
            skipped++;
            continue;
        }

        if (dryRun) {
            console.log(`[DRY RUN] Would add header: ${filePath}`);
            updated++;
            continue;
        }

        await writeFile(filePath, insertHeader(content, header), "utf8");
        console.log(`Added header: ${filePath}`);
        updated++;
    }

    console.log(`\nCopyright header scan complete. Updated: ${updated}. Already compliant: ${skipped}.`);
    if (dryRun) console.log("Dry-run mode: no files were modified.");
}

main().catch((error) => {
    console.error("Failed to add copyright headers:", error);
    process.exitCode = 1;
});
