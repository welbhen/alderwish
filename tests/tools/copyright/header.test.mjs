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

import test from "node:test";
import assert from "node:assert/strict";
import {
    getHeaderForFile,
    hasHeader,
    insertHeader,
    isEligibleFile,
} from "../../../tools/copyright/header.mjs";

test("selects the correct comment syntax for supported source files", () => {
    assert.match(getHeaderForFile("scripts/player/player_controller.gd"), /^#/);
    assert.match(getHeaderForFile("shaders/water.gdshader"), /^\/\//);
    assert.match(getHeaderForFile("scripts/bridge.cs"), /^\/\*/);
});

test("inserts a header and recognizes it without duplicating it", () => {
    const header = getHeaderForFile("example.gd");
    const updated = insertHeader("extends Node\n", header);

    assert.equal(hasHeader(updated, header), true);
    assert.equal(insertHeader(updated, header), updated);
    assert.match(updated, /^# Copyright 2026 Welberth Marques\n/);
});

test("preserves a shebang, UTF-8 BOM, and CRLF line endings", () => {
    const header = getHeaderForFile("example.cs");
    const source = "\uFEFF#!/usr/bin/env dotnet-script\r\nConsole.WriteLine(\"Alderwish\");\r\n";
    const updated = insertHeader(source, header);

    assert.ok(updated.startsWith("\uFEFF#!/usr/bin/env dotnet-script\r\n/*\r\n"));
    assert.equal(hasHeader(updated, header), true);
    assert.ok(updated.includes("*/\r\n\r\nConsole.WriteLine"));
});

test("limits enforcement to first-party source files", () => {
    assert.equal(isEligibleFile("scripts/player.gd"), true);
    assert.equal(isEligibleFile("shaders/water.gdshader"), true);
    assert.equal(isEligibleFile("addons/plugin/plugin.gd"), false);
    assert.equal(isEligibleFile(".godot/imported/generated.gd"), false);
    assert.equal(isEligibleFile("docs/README.md"), false);
    assert.equal(isEligibleFile("assets/branding/logo.png"), false);
});
