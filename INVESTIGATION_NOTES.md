# Research boundary and design notes

## Source repository supplied by the user

The uploaded `awesome-reverse-engineer-anything` README describes itself as an unofficial catalogue of AI-assisted reverse-engineering and rebuild cases. It explicitly distinguishes:
- `REA`: case documentation says morluto/rea was used
- `AI-RE`: AI reverse engineering using other tools or no named tool
- `Rebuild`: clean-room rewrite without reverse-engineering evidence
- `Claim?`: not yet verified

The README says REA is an MCP server and CLI (`rea-agents`) that coordinates tools such as Hopper, Ghidra, IDA and JADX; it does not itself decompile. The catalogue is not a game generator and does not provide Temple Run 2 source code.

## Product scope

Jungle Escape is a clean-room prototype inspired by broad endless-runner genre conventions:
- forward movement
- three-lane navigation
- jump and slide actions
- hazards, collectibles, distance and score

The project uses original GDScript and generated primitive geometry. It does not use Temple Run 2 assets, code, names, characters, maps, audio, or extracted game data.

## Evidence discipline

Any future APK observations should be recorded separately from assumptions. Do not claim the target engine, source architecture, or exact algorithms unless supported by evidence. Only inspect software and device data where the user has the right to do so, and do not bypass DRM, anti-cheat, account controls, or other access protections.
