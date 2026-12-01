# Developer Tools

## Developer Console

The reusable developer console is implemented in `developer_console.gd` and mounted by `scenes/main/main.tscn`.

See [Developer Console Architecture](../../docs/architecture/DEVELOPER_CONSOLE_SPEC.md) for command contracts, supported IDs, limitations, and ownership boundaries.

The console is visible on startup while `GameSettings.developer_console_enabled` is true. Press backtick/tilde to toggle it. Use Up/Down to navigate command history.

Commands that depend on inventory, item definitions, player progression, or skill systems return an explicit unavailable-system response until those systems are implemented. Do not add gameplay state to the console itself.
