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

import { readFile } from "node:fs/promises";
import { projectFiles } from "./get-files.mjs";
import { getHeaderForFile, hasHeader } from "./header.mjs";

async function main() {
    const missingHeaders = [];

    for (const filePath of projectFiles) {
        const content = await readFile(filePath, "utf8");
        if (!hasHeader(content, getHeaderForFile(filePath))) missingHeaders.push(filePath);
    }

    if (missingHeaders.length > 0) {
        console.error("Missing or invalid copyright headers:\n");
        for (const filePath of missingHeaders) console.error(`  - ${filePath}`);
        console.error("\nRun `node tools/copyright/add-headers.mjs` to add the required headers.");
        process.exitCode = 1;
        return;
    }

    console.log(`Copyright check passed. ${projectFiles.length} source files checked.`);
}

main().catch((error) => {
    console.error("Failed to check copyright headers:", error);
    process.exitCode = 1;
});
