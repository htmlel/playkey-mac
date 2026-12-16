<img src="docs/icon.png" width="128" alt="PlayKey icon">

# PlayKey for Mac

Makes the keyboard's play/pause key open the music app you actually use
(TIDAL, Spotify or Apple Music) instead of Apple Music.

## Why

macOS already sends the play key to whatever is playing, TIDAL included.
But when nothing is playing, pressing it launches Apple Music. Apps like
Reflex fix this only for the players built into them, and TIDAL isn't one
of them.

PlayKey handles just that case: when Apple Music starts up because of the
play key, PlayKey closes it and opens the app you picked instead. It
doesn't intercept any keys and needs no permissions.

## Features

- Menu bar menu: **Play key opens** TIDAL, Spotify or Apple Music.
- Launch at Login switch.

## What you need

- macOS Tahoe (26) or later.
  - Tested on a MacBook Air (13-inch, M4, 2025) with macOS Tahoe 26.6.2
    and TIDAL.

## Setup

1. Get `PlayKey.zip` from the Releases page, unzip it and drag PlayKey into
   Applications.
2. The app isn't notarized by Apple, so macOS may say it can't be opened or
   is damaged. To allow it, run this once in Terminal:

       xattr -dr com.apple.quarantine /Applications/PlayKey.app

3. Open PlayKey, click its icon in the menu bar and pick your music app.
4. If you use Reflex or a similar app, quit it and remove it from your
   login items: it grabs the play key first.

## Good to know

- Apple Music may appear for a moment before PlayKey closes it.
- If you really want to open Apple Music, choose it in PlayKey's menu.

## Building from source

Needs Apple's Command Line Tools:

    xcode-select --install
    ./build.sh

`build.sh` compiles `main.swift`, draws the icon from `icon.swift`, signs
the app and runs a self-test. The app is in `build/PlayKey.app`.

## License

MIT
