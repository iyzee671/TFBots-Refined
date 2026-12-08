# Building

## Requirements

- SourceMod 1.12 (stable branch) or newer.
- The SourcePawn compiler (`spcomp`) from the matching SourceMod distribution.

## Windows

Open PowerShell or Command Prompt and run the compiler from the SourceMod scripting directory:

```powershell
cd path\to\sourcemod\addons\sourcemod\scripting
.\spcomp.exe -i path\to\TFBots-Refined\sourcemod\addons\scripting\include path\to\TFBots-Refined\sourcemod\addons\scripting\tfbots_refined.sp -o tfbots_refined.smx
```

## Linux

Run the compiler supplied with your SourceMod distribution:

```sh
cd path/to/sourcemod/addons/sourcemod/scripting
./spcomp -i /path/to/TFBots-Refined/sourcemod/addons/scripting/include /path/to/TFBots-Refined/sourcemod/addons/scripting/tfbots_refined.sp -o tfbots_refined.smx
```

The generated `tfbots_refined.smx` belongs in the server's `tf/addons/sourcemod/plugins/` directory.

## Continuous integration

GitHub Actions compiles the main plugin against the SourceMod 1.12 stable branch when relevant source files change. Successful builds upload `tfbots_refined.smx` as a workflow artifact; generated binaries are not committed to the repository.
