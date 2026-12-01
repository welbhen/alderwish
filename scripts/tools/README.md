# Developer Tools

## Developer Console

The reusable developer console is implemented in `developer_console.gd` and mounted by `scenes/main/main.tscn`.

See [Developer Console Commands](../../docs/development/DEVELOPER_CONSOLE_COMMANDS.md) for the complete command reference, and [Developer Console Architecture](../../docs/architecture/DEVELOPER_CONSOLE_SPEC.md) for ownership boundaries and limitations.

The console is visible on startup while `GameSettings.developer_console_enabled` is true. The panel is anchored to the top-left. Press backtick/tilde to toggle it. Use Up/Down to navigate command history. While its text input is focused, gameplay keyboard actions and movement are suppressed.

Commands that depend on inventory, item definitions, player progression, or skill systems return an explicit unavailable-system response until those systems are implemented. Do not add gameplay state to the console itself.
