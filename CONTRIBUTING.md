# Contributing

Thanks for taking an interest in TFBots Refined.

## Before changing behavior

- Keep features isolated and independently configurable.
- Do not change human-player input.
- Prefer supported SourceMod APIs over offsets or signatures.
- Check entity validity and property availability before reading optional properties.
- Rate-limit expensive scans. Avoid doing a full entity search on every command tick.
- Do not spam `FakeClientCommand` or issue gameplay commands every frame.
- Preserve the native TF2 bot's objective and class behavior wherever possible.

## SourcePawn conventions

- Use `#pragma newdecls required`.
- Use descriptive `tfbr_` names for public ConVars and commands.
- Keep reusable feature code in include files.
- Document experimental features and keep them disabled by default until tested.
- Target SourceMod 1.12 or newer, as listed in the README.

## Testing checklist

For behavior changes, record:

- TF2 build and SourceMod version.
- Map and game mode.
- Bot classes and approximate bot count.
- ConVar values.
- Reproduction steps and observed result.
- Relevant server log output.
- Whether disabling the new feature restores baseline behavior.

Do not describe a feature as stable solely because it compiles.
