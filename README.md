# T3 Code // system24

The look of the [system24](https://github.com/refact0r/system24) Discord theme for [T3 Code](https://t3.codes): square frames with small labels, near-black greys and one accent color that you choose.

![A T3 Code chat with the theme. Thin frames labeled threads, thread, chat, details and input, with purple headings and links.](docs/system24.png)

[Install](#install) · [Accent color](#change-the-accent-color) · [T3 Code versions](#t3-code-versions) · [Remove](#remove) · [Troubleshooting](#troubleshooting) · [Edit the theme](#edit-the-theme)

## Install

T3 Code can stay open. The command asks for an accent color, adds the theme and switches T3 Code to it.

**Windows**, in PowerShell:

```powershell
irm https://raw.githubusercontent.com/ShadowGrey000/T3-Code-system24-Theme/main/install.ps1 | iex
```

**macOS and Linux**, in a terminal:

```sh
curl -fsSL https://raw.githubusercontent.com/ShadowGrey000/T3-Code-system24-Theme/main/install.sh | sh
```

If T3 Code runs on another computer or a server, run the command there. The web app of that server uses the theme. A desktop app that connects from elsewhere needs the theme on its own computer.

### Without a command

1. Download [`system24-import.json`](https://raw.githubusercontent.com/ShadowGrey000/T3-Code-system24-Theme/main/system24-import.json) (right-click, **Save link as**).
2. In T3 Code, open **Settings → Appearance → Add theme → Choose files** and pick the file.
3. Click **Add theme**.

## Change the accent color

![The same chat with a blue, a green and an amber accent](docs/accents.png)

**With the command.** Run it again and enter `purple`, `blue`, `cyan`, `green`, `amber`, `red`, `pink` or any color as `#rrggbb`. Press Enter to keep the current one.

**In T3 Code.** Open **Settings → Appearance** and find the **system24** card.

- Installed with the command: click the copy icon, pick an **Accent**, then **Create theme**. Your copy gets a pencil icon for later changes. It is separate, so running the command again does not update it.
- Added from the file: click the pencil icon, pick an **Accent**, then **Save changes**.

**Background** works the same way. Leave **Advanced** off, so all other colors follow these two.

![T3 Code's theme editor beside the system24 card, with one Background and one Accent color](docs/editor.png)

## T3 Code versions

| Your T3 Code | You get |
| --- | --- |
| 0.1.10 and newer, stable or Nightly | The whole theme |
| 0.0.37 to 0.1.9 | Only the colors, tinted with your accent. These versions have no custom CSS. Update T3 Code for the rest |
| Older than 0.0.37 | Not supported |
| Phone and tablet apps | No frames or labels. T3 Code uses custom CSS only on the web and desktop |

Checked in the web app of 0.0.37, 0.1.10, 0.1.17 and Nightly `0.1.18-nightly.20261223.6701`. The theme is dark only.

T3 Code updates do not remove the theme. A future version can rename parts of its interface. The theme can then lose a frame or a label until it is updated.

## Update

Run the install command again. It keeps your accent color. For a theme added from the file, download and add the file again and choose **Update existing**. That brings back the purple accent.

## Remove

Windows:

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/ShadowGrey000/T3-Code-system24-Theme/main/install.ps1))) -Uninstall
```

macOS and Linux:

```sh
curl -fsSL https://raw.githubusercontent.com/ShadowGrey000/T3-Code-system24-Theme/main/install.sh | sh -s -- --uninstall
```

T3 Code goes back to its own look. Delete themes you copied or added from a file with the trash icon in **Settings → Appearance**. To only switch, pick another theme there.

## Options

| PowerShell | Shell | Effect |
| --- | --- | --- |
| `-Accent green` | `--accent green` | Use this color and skip the question. Also takes `'#7fc8a9'` |
| `-Yes` | `--yes` | Ask nothing. Keeps the current accent, or purple |
| `-Uninstall` | `--uninstall` | Remove the theme |

Options go at the end, as in the commands under [Remove](#remove). The scripts use `T3CODE_HOME` if you moved T3 Code's data.

## What the command changes

It adds `system24.json` to `~/.t3/userdata/themes` and makes it the default theme with T3 Code's own command, `t3 theme set`. If it cannot find that command, it only adds the file and tells you to turn the theme on in **Settings → Appearance**. T3 Code's program files are not touched. The theme is only colors and CSS, and loads nothing from the internet.

## Troubleshooting

| You see | Do this |
| --- | --- |
| “T3 Code has not been set up” | Open T3 Code once, then run the command again |
| “Turn it on in T3 Code” | Open **Settings → Appearance** and click **system24** |
| Colors change, but there are no frames | T3 Code is older than 0.1.10. Update it |
| The card is there, but nothing changes | Click **system24** in **Settings → Appearance**, or restart T3 Code |
| A new accent does not show | You are using a copy. Change the accent of that copy, or click the original card |
| Something looks wrong after a T3 Code update | Update the theme. If that does not help, [open an issue](https://github.com/ShadowGrey000/T3-Code-system24-Theme/issues) with your T3 Code version and a screenshot |

## Edit the theme

| File | Purpose |
| --- | --- |
| [`system24.css`](system24.css) | The theme. Edit this one |
| [`build.mjs`](build.mjs) | Packs the CSS into the two JSON files. Run `node build.mjs` |
| `system24.json` | What the command installs |
| `system24-import.json` | The same theme for **Add theme** |
| `install.ps1`, `install.sh` | The installers. From a checkout they use the files beside them |
| [`test.sh`](test.sh) | Installs, recolors and removes the theme with a real T3 Code in a temporary folder |

GitHub Actions runs `test.sh` with three T3 Code versions on Windows, macOS and Linux after every change.

## Credits

Design after [system24](https://github.com/refact0r/system24) by refact0r (MIT). This is separate CSS written for T3 Code. It is not affiliated with refact0r, T3 Code or Discord.

[Personal use terms](LICENSE)
