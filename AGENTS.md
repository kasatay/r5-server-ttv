# R5Reloaded Server Scripts (platform)

- Engine/Language: R5Reloaded / Respawn Squirrel (.nut, .gnut), script manifests (.rson), configs (.cfg, .txt, .kv), UI (.res, .menu).
- Large file rule: Some server .nut files are ~1M characters long. NEVER read huge .nut files in full. Always locate target functions, globals, structs, and callbacks first using rg/grep across scripts/, then inspect only the relevant line ranges (+/- 50-100 lines).
- Cross-references: Check scripts/vscripts/scripts.rson and related .nut/.gnut/.txt files before changing signatures, globals, or load order.
- Editing style: Make minimal, surgical edits preserving Respawn Squirrel syntax. Do not touch backup files.