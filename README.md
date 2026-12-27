# Clean themes for Thunderbird

Nine themes for Thunderbird and Betterbird that take out the boxes, borders and extra shades of gray. What is left is your mail, on two calm surfaces.

![Clean Light](screenshots/clean-light.webp)

| Theme | |
|---|---|
| **Clean Light** | White for mail, a soft gray for the frame, tabs and folder pane |
| **Clean Dark** | Near-black for mail, a lifted dark gray around it |
| **Clean Mono Light** | The soft gray header and spaces bar of Clean Light; below them white everywhere, and spacing alone separates the folders from the list |
| **Clean Mono Dark** | The header and spaces bar of Clean Dark; below them one dark surface |
| **Clean Mono Extreme Light** | White from edge to edge, header included |
| **Clean Mono Extreme Dark** | One dark surface from edge to edge, header included |
| **Clean Auto** | Clean Light or Clean Dark, following your system's light or dark setting |
| **Clean Mono Auto** | Clean Mono Light or Clean Mono Dark, following your system's setting |
| **Clean Mono Extreme Auto** | Clean Mono Extreme Light or Clean Mono Extreme Dark, following your system's setting |

All nine use the accent colour chosen in Thunderbird under Settings > Appearance, which follows your system's accent colour by default.

Screenshots, a before-and-after comparison and more details of the original themes: **https://celest-watches.com/clean-themes/**

This is a fork of [Clean themes](https://github.com/bakatamas/thunderbird-clean-themes) by Tamás Baka, with further changes by bdietermann. The fork's themes have their own ids, so they install alongside the original ones rather than replacing them; disable or remove the originals to avoid confusion.

## Install

1. Download a theme's `.xpi` file from [Releases](https://github.com/bdietermann/thunderbird-clean-themes/releases). If your browser offers to install it, choose to save it.
2. In Thunderbird, open the menu and choose **Add-ons and Themes**.
3. Click the gear icon, choose **Install Add-on From File**, and pick the file.
4. Under **Themes**, enable it. You can install all nine and switch between them there.

To go back, enable one of Thunderbird's built-in themes in the same list.

Installed themes update themselves from this repository's releases like any other add-on. Thunderbird checks once a day, or right away with **Check for Updates** in the gear menu.

Requires Thunderbird or Betterbird 153 or later. This fork is made and tested with Thunderbird 162 on Windows; Linux and macOS are untested. (The original themes were made with Betterbird 153 on Linux.) The themes restyle parts of Thunderbird that can change between releases, so a future update may undo some of the look.

## Thunderbird Conversations

If you use the [Thunderbird Conversations](https://addons.thunderbird.net/thunderbird/addon/gmail-conversation-view/) add-on, a theme cannot reach its reader. The optional stylesheet in [`conversations/`](conversations/) does that part; [its README](conversations/README.md) explains how to install it on Windows, macOS and Linux.

## Screenshots

| | |
|---|---|
| ![Thunderbird's default theme](screenshots/default-light.webp) | ![Clean Light](screenshots/clean-light.webp) |
| Thunderbird's default | Clean Light |
| ![Clean Dark](screenshots/clean-dark.webp) | ![Clean Mono Dark](screenshots/clean-mono-dark.webp) |
| Clean Dark | Clean Mono Dark |

The screenshots use a demo mailbox; every person, company and address in them is made up.

## Building

The themes share one stylesheet:

- `src/theme.css` is used by all nine themes
- `src/mono.css` is appended to it for the three Mono and the three Mono Extreme themes
- `src/mono-extreme.css` is appended after that for the three Mono Extreme themes
- `src/manifest.json` holds what all nine manifests share: version, author, Thunderbird version, update address
- `src/themes.json` holds the rest: the frame and toolbar colours (`palettes`) and, for each theme, its key, id, name, description, colour scheme, palette, any colours of its own, and the stylesheets it is made of

`./build.sh` assembles the nine `.xpi` files, copies the Conversations stylesheet, makes one zip of everything and writes `updates.json`, the update manifest Thunderbird reads from the latest GitHub release, all into `dist/`. It needs `sh`, `jq`, `sed` and `zip`. The built themes update themselves from this repository's releases; `./build.sh update=false` builds them without updates.

Every push to `main` that changes the themes builds them on GitHub and publishes a release with version `<major>.<minor>.<patch>`, so installed themes update. `src/manifest.json` holds `<major>.<minor>`; the patch counts the releases of that minor version (2.0.1, 2.0.2, …). Local builds are `<major>.<minor>.0`, so any release replaces them.

For a notable set of changes, raise the minor (or major) version in `src/manifest.json` and add an entry to [CHANGELOG.md](CHANGELOG.md), and run the build.

## Contributing

Issues and pull requests are welcome. Please make stylesheet changes in `src/`, not in the built files.

## Credits

Thanks to [u/KenzieDamage](https://www.reddit.com/user/KenzieDamage/) for the system accent colour, the status bar fix and the tab fix.

## Licence

[Mozilla Public License 2.0](LICENSE). You may use, change and share these files. If you share changed versions of them, keep them under the same licence.

Not affiliated with or endorsed by the Thunderbird or Betterbird projects. Thunderbird is a trademark of the Mozilla Foundation.

Originally made by Tamás Baka ([upstream](https://github.com/bakatamas/thunderbird-clean-themes)). Fork maintained by [bdietermann](https://github.com/bdietermann).
