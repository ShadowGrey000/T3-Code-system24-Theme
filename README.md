# T3 Code // system24

Two themes for [T3 Code](https://t3.codes) with one accent color that you choose, after the [system24](https://github.com/refact0r/system24) Discord theme. One command installs them, and one removes them.

### system24

Square frames with small labels and near-black greys.

![A T3 Code chat with the system24 theme. Thin frames labeled threads, thread, chat, details and input, with purple headings and links.](docs/system24.png)

### SHADOW

The look of [shadowgrey000.vercel.app](https://shadowgrey000.vercel.app/): darker, in Cascadia Mono, with labels in brackets and a grid with slow lights behind the chat.

![The same chat with the SHADOW theme. A cyan accent, a grid with frame pieces behind the chat, and labels in brackets.](docs/shadow.png)

[Install](#install) · [Choose what to install](#choose-what-to-install) · [Accent color](#change-the-accent-color) · [T3 Code versions](#t3-code-versions) · [Uninstall](#uninstall) · [Troubleshooting](#troubleshooting) · [Edit the themes](#edit-the-themes)

## Install

T3 Code can stay open. The command asks which theme and accent color you want, adds the theme and switches T3 Code to it. Run it again for the other theme. You can have both and pick one in **Settings → Appearance**.

**Windows**, in PowerShell:

```powershell
irm https://raw.githubusercontent.com/ShadowGrey000/T3-Code-system24-Theme/main/install.ps1 | iex
```

**macOS and Linux**, in a terminal:

```sh
curl -fsSL https://raw.githubusercontent.com/ShadowGrey000/T3-Code-system24-Theme/main/install.sh | sh
```

### Choose what to install

On Windows the command first asks which of these you want. Move with the arrow keys, select with Space and install with Enter. Enter alone installs the theme.

| | What you get | Preview |
| --- | --- | --- |
| **1. T3 Model Router** | [An app and extension](https://github.com/ShadowGrey000/T3-Model-Router) that pick the account, model and effort of your requests | [![The General page of T3 Model Router, with a map from one prompt to three tasks](https://raw.githubusercontent.com/ShadowGrey000/T3-Model-Router/main/docs/screenshots/general.png)](https://raw.githubusercontent.com/ShadowGrey000/T3-Model-Router/main/docs/screenshots/general.png) |
| **2. T3 Code system24** | This theme. It asks for the look, system24 or SHADOW, and the accent color | [![A T3 Code chat with the system24 theme](docs/system24.png)](docs/system24.png) [![The same chat with the SHADOW theme](docs/shadow.png)](docs/shadow.png) |
| **3. Account usage** | The limits of all your Codex, Claude and Antigravity accounts in Thread Details. The extension of 1 includes it | [![Usage cards of three providers, ordered by limit and by account](https://raw.githubusercontent.com/ShadowGrey000/T3-Model-Router/main/docs/screenshots/account-usage.png)](https://raw.githubusercontent.com/ShadowGrey000/T3-Model-Router/main/docs/screenshots/account-usage.png) |

1 and 3 come from the installer of T3 Model Router. T3 Code must be closed for them. The macOS and Linux command installs only the theme.

### Without questions

To get SHADOW, on Windows:

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/ShadowGrey000/T3-Code-system24-Theme/main/install.ps1))) -Theme shadow -Yes
```

On macOS and Linux:

```sh
curl -fsSL https://raw.githubusercontent.com/ShadowGrey000/T3-Code-system24-Theme/main/install.sh | sh -s -- --theme shadow --yes
```

If T3 Code runs on another computer or a server, run the command there. The web app of that server uses the theme. A desktop app that connects from elsewhere needs the theme on its own computer.

### Without a command

1. Download [`system24-import.json`](https://raw.githubusercontent.com/ShadowGrey000/T3-Code-system24-Theme/main/system24-import.json) or [`shadow-import.json`](https://raw.githubusercontent.com/ShadowGrey000/T3-Code-system24-Theme/main/shadow-import.json) (right-click, **Save link as**).
2. In T3 Code, open **Settings → Appearance → Add theme → Choose files** and pick the file.
3. Click **Add theme**.

## Change the accent color

![The same chat with a blue, a green and an amber accent](docs/accents.png)

**With the command.** Run it again and enter `purple`, `blue`, `cyan`, `green`, `amber`, `red`, `pink` or any color as `#rrggbb`. Press Enter to keep the current one.

**In T3 Code.** Open **Settings → Appearance** and find the card of the theme.

- Installed with the command: click the copy icon, pick an **Accent**, then **Create theme**. Your copy gets a pencil icon for later changes. It is separate, so running the command again does not update it.
- Added from the file: click the pencil icon, pick an **Accent**, then **Save changes**.

**Background** works the same way. Leave **Advanced** off, so all other colors follow these two.

![T3 Code's theme editor beside the system24 card, with one Background and one Accent color](docs/editor.png)

**The moving lights of SHADOW** stay still if your system asks for reduced motion. To always stop them, add `:root { --hud-motion: paused; }` to the **Custom CSS** of your copy.

## T3 Code versions

| Your T3 Code | You get |
| --- | --- |
| 0.1.10 and newer, stable or Nightly | Everything |
| 0.0.37 to 0.1.9 | Only the colors, tinted with your accent. These versions have no custom CSS. Update T3 Code for the rest |
| Older than 0.0.37 | Not supported |
| Phone and tablet apps | No frames or labels. T3 Code uses custom CSS only on the web and desktop |

Checked in the web app of 0.1.10, 0.1.17 and Nightly `0.1.18-nightly.20261223.6701`, and system24 also in 0.0.37. Both themes are dark only.

T3 Code updates do not remove the themes. A future version can rename parts of its interface. A theme can then lose a frame or a label until it is updated.

## Update

Run the install command again and choose the same theme. It keeps your accent color. For a theme added from the file, download and add the file again and choose **Update existing**. That brings back its first accent.

<a id="remove"></a>

## Uninstall

This removes both themes and returns T3 Code to its own look.

**Windows**, in PowerShell:

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/ShadowGrey000/T3-Code-system24-Theme/main/install.ps1))) -Uninstall
```

**macOS and Linux**, in a terminal:

```sh
curl -fsSL https://raw.githubusercontent.com/ShadowGrey000/T3-Code-system24-Theme/main/install.sh | sh -s -- --uninstall
```

To remove only one, add its name: `-Uninstall -Theme shadow` or `--uninstall --theme shadow`.

Delete themes you copied or added from a file with the trash icon in **Settings → Appearance**. To only switch, pick another theme there.

## Options

| PowerShell | Shell | Effect |
| --- | --- | --- |
| `-Theme shadow` | `--theme shadow` | Use `system24` or `shadow` and skip the questions about the theme and what to install |
| `-Accent green` | `--accent green` | Use this color and skip the same questions. Also takes `'#7fc8a9'` |
| `-Yes` | `--yes` | Ask nothing. Installs system24, or updates SHADOW if you have only that one, and keeps the current accent |
| `-Uninstall` | `--uninstall` | Remove both themes, or the one you name |

Options go at the end, as in the commands under [Uninstall](#uninstall). The scripts use `T3CODE_HOME` if you moved T3 Code's data.

## What the command changes

It adds `system24.json` or `shadow.json` to `~/.t3/userdata/themes` and makes it the default theme with T3 Code's own command, `t3 theme set`. If it cannot find that command, it only adds the file and tells you to turn the theme on in **Settings → Appearance**. T3 Code's program files are not touched. The themes are only colors and CSS, and load nothing from the internet.

## Troubleshooting

| You see | Do this |
| --- | --- |
| “T3 Code has not been set up” | Open T3 Code once, then run the command again |
| “Turn it on in T3 Code” | Open **Settings → Appearance** and click the theme |
| Colors change, but there are no frames | T3 Code is older than 0.1.10. Update it |
| The card is there, but nothing changes | Click the theme in **Settings → Appearance**, or restart T3 Code |
| A new accent does not show | You are using a copy. Change the accent of that copy, or click the original card |
| Something looks wrong after a T3 Code update | Update the theme. If that does not help, [open an issue](https://github.com/ShadowGrey000/T3-Code-system24-Theme/issues) with your T3 Code version and a screenshot |

## Edit the themes

| File | Purpose |
| --- | --- |
| [`system24.css`](system24.css) | The system24 theme. SHADOW builds on it |
| [`shadow.css`](shadow.css) | What SHADOW adds to it |
| [`build.mjs`](build.mjs) | Packs the CSS into the JSON files. Run `node build.mjs` |
| `system24.json`, `shadow.json` | What the command installs |
| `system24-import.json`, `shadow-import.json` | The same themes for **Add theme** |
| `install.ps1`, `install.sh` | The installers. From a checkout they use the files beside them |
| [`test.sh`](test.sh) | Installs, recolors and removes both themes with a real T3 Code in a temporary folder |

GitHub Actions runs `test.sh` with three T3 Code versions on Windows, macOS and Linux after every change.

## Credits and license

Design after [system24](https://github.com/refact0r/system24) by refact0r (MIT). This is separate CSS written for T3 Code. It is not affiliated with refact0r, T3 Code or Discord.

Copyright © 2026 ShadowGrey000. All Rights Reserved. Free for personal, non-commercial use. See [LICENSE](LICENSE) for details.
