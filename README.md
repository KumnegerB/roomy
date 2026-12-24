<img src="icon/roomy.png" width="112" alt="">

# Roomy

See what uses your computer's disk and memory, and clean up what your tools can build again.
A native app for macOS and Windows, written in [Blood](https://github.com/anomalyco/blood), drawn with its `ui` library.

![Roomy filling up with what can be rebuilt, then moving three folders to the Trash](media/demo.gif)

[Watch it in full quality](media/demo.mp4). The projects in it are made up.

![The blocks growing into a 3D city that can be turned](media/3d.gif)

## What it does

- **Four views of the same thing.** Rings, blocks, bubbles and 3D, and every shape turns into the next.
- **3D.** The blocks grow into a city: bigger files are taller. Drag to turn it, scroll to zoom.
- **Liquid.** Orange liquid shows how much of each folder can be rebuilt, to scale.
- **Clean up.** Tick folders such as `node_modules` or `target`, review the full paths, then move them to the Trash.
- **Memory.** Every running app, refreshed every three seconds.

## Build and run

You need an Apple silicon Mac with macOS 15 or later, the Xcode Command Line Tools and Blood 0.0.19.

```sh
./build.sh
open Roomy.app
```

Or open one folder right away: `Roomy.app/Contents/MacOS/roomy ~/code`

| Key | |
| --- | --- |
| `1` `2` `3` `4` | Rings, blocks, bubbles, 3D |
| `c` | Start or stop cleaning up |
| `Esc` | Back |

## What counts as rebuildable

A name is never enough. `node_modules` needs a `package.json` next to it, and `target` needs a
`Cargo.toml` or `pom.xml`. Folders with their own Git repository, installed apps, and macOS's own
caches are never offered. The rules are in [cleanup.blood](cleanup.blood).

Roomy checks each folder again right before it moves, and never empties the Trash. Still, read the
paths in the review: rebuilding can take time and a connection, and a rule can be wrong about a folder.

## Development

```sh
blood check
blood test
```

`roomy --script FOLDER [STEP...]` runs off screen and saves pictures. The steps are listed at the top
of [main.blood](main.blood).

## Thanks

The idea of showing rebuildable folders as liquid and cleaning them up from there comes from
[Leech](https://github.com/cyriltovena/leech) by Cyril Tovena. Its folder rules were a helpful reference
too. The code here was written separately.
