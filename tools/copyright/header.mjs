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

export const COPYRIGHT_LINES = [
    "Copyright 2026 Welberth Marques",
    "github.com/welbhen/alderwish",
    "SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary",
];

const lineHeader = (prefix) => COPYRIGHT_LINES.map((line) => `${prefix} ${line}`).join("\n");

const blockHeader = `/*\n${COPYRIGHT_LINES.map((line) => ` * ${line}`).join("\n")}\n */`;
const gdscriptHeader = lineHeader("#");
const shaderHeader = lineHeader("//");

export const HEADER_BY_EXTENSION = new Map([
    [".gd", gdscriptHeader],
    [".gdshader", shaderHeader],
    [".gdshaderinc", shaderHeader],
    [".cs", blockHeader],
    [".csx", blockHeader],
    [".js", blockHeader],
    [".mjs", blockHeader],
    [".cjs", blockHeader],
]);

export const EXCLUDED_PATH_SEGMENTS = new Set([
    ".git",
    ".godot",
    ".import",
    "addons",
    "build",
    "dist",
    "exports",
    "node_modules",
    "third_party",
    "vendor",
]);

const EXCLUDED_SUFFIXES = [".generated.gd", ".gen.gd", ".import"];

export function isEligibleFile(filePath) {
    const normalizedPath = filePath.replaceAll("\\", "/");
    const segments = normalizedPath.split("/");
    const fileName = segments.at(-1) ?? "";

    if (segments.some((segment) => EXCLUDED_PATH_SEGMENTS.has(segment))) {
        return false;
    }

    if (EXCLUDED_SUFFIXES.some((suffix) => fileName.endsWith(suffix))) {
        return false;
    }

    const extensionIndex = fileName.lastIndexOf(".");
    if (extensionIndex < 0) {
        return false;
    }

    return HEADER_BY_EXTENSION.has(fileName.slice(extensionIndex).toLowerCase());
}

export function getHeaderForFile(filePath) {
    const extensionIndex = filePath.lastIndexOf(".");
    const extension = filePath.slice(extensionIndex).toLowerCase();
    return HEADER_BY_EXTENSION.get(extension);
}

export function insertHeader(content, header) {
    if (hasHeader(content, header)) return content;

    const hasBom = content.startsWith("\uFEFF");
    const withoutBom = hasBom ? content.slice(1) : content;
    const lineEnding = withoutBom.includes("\r\n") ? "\r\n" : "\n";
    const formattedHeader = header.replaceAll("\n", lineEnding);
    const shebangMatch = withoutBom.match(/^#![^\r\n]*(?:\r\n|\n|\r|$)/);

    if (shebangMatch) {
        const shebang = shebangMatch[0];
        const remainder = withoutBom.slice(shebang.length);
        const normalizedShebang = /[\r\n]$/.test(shebang) ? shebang : `${shebang}${lineEnding}`;
        return `${hasBom ? "\uFEFF" : ""}${normalizedShebang}${formattedHeader}${lineEnding}${lineEnding}${remainder}`;
    }

    return `${hasBom ? "\uFEFF" : ""}${formattedHeader}${lineEnding}${lineEnding}${withoutBom}`;
}

export function hasHeader(content, header) {
    const withoutBom = content.startsWith("\uFEFF") ? content.slice(1) : content;
    const lineEnding = withoutBom.includes("\r\n") ? "\r\n" : "\n";
    const formattedHeader = header.replaceAll("\n", lineEnding);
    const shebangMatch = withoutBom.match(/^#![^\r\n]*(?:\r\n|\n|\r|$)/);
    const source = shebangMatch ? withoutBom.slice(shebangMatch[0].length) : withoutBom;
    return source.startsWith(formattedHeader);
}
