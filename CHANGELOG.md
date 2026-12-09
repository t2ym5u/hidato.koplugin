# Changelog

All notable changes to this project will be documented in this file.

## [1.8.2] - 2026-12-09

### Changed
- Picks up game-common 1.26.0: countdowns and timers measure fractions of a
  second (a round ends on time), and in the board zoom several short drags
  add up.

## [1.8.1] - 2026-12-09

### Changed
- Picks up game-common 1.25.0: thick lines from the Display setting reach
  more boards, the board zoom keeps clue bands on every side, and board
  refreshes go through the screen.

## [1.8.0] - 2026-12-09

### Added
- Records (menu → Records): puzzles solved per size and level, and the streak
  of days with a puzzle solved. A puzzle solved with a hint or with the
  solution shown does not count. A Daily Challenge solved is reported to the
  Dashboard, which marks it done on the solve rather than on launch.

### Changed
- Picks up game-common 1.24.0: the shared Display setting (larger text,
  thicker grid lines, landscape controls on the left), Records and Daily
  Challenge solves, board zoom where cells are small.


## [1.7.2] - 2026-12-09

### Changed
- Picks up game-common 1.23.0: timers and play time stop while the reader
  sleeps, and a saved game that can no longer be read offers to start a new
  one instead of keeping the game from opening.

## [1.7.1] - 2026-12-09

### Changed
- Picks up game-common 1.22.1: the category table knows the games released
  on 2026-11-30. No change to this game.

## [1.7.0] - 2026-11-30

### Added
- Board menu: hexagons. Consecutive numbers share a side (six neighbours
  instead of eight). Same guarantees as the square grid: one solution,
  solved by logic alone, fewer clues from Easy to Hard.
- Daily Challenge: the board of the day is the same for everyone, one of
  the menu's boards after the other from day to day (size and difficulty
  stay yours); on a day that falls on the classic board, the grid is the
  one it always was.
- Needs game-common 1.22.0 (grid_topology, hex_grid, hex_widget_base,
  DailySeed.pick).

### Changed
- The square grid is dealt exactly as before (checked on 48 puzzles), so
  the Daily Challenge is unchanged.

## [1.6.5] - 2026-11-24

### Changed
- Picks up game-common 1.20.0: a deferred action no longer runs once the
  game is closed or a new game has started, and the game is saved a few
  seconds after a move instead of after every one, and at once on close,
  suspend or power-off.

## [1.6.4] - 2026-11-24

### Changed
- Picks up game-common 1.19.0: with the Dashboard installed, the title bar's
  close icon becomes a house that goes back to it.

## [1.6.3] - 2026-11-24

### Changed
- Picks up game-common 1.18.0: a status line cut off with "…" opens in full
  when tapped, so a long hint can be read.

## [1.6.2] - 2026-11-18

### Changed
- Picks up game-common 1.17.0 (a board redraw fix used by chess, binairo and
  tatami; no change in this game).

## [1.6.1] - 2026-11-12

### Changed
- Picks up game-common 1.16.0: games for two readers (new Two readers
  category) and the shared Start / Join dialog.

## [1.6.0] - 2026-11-05

### Changed
- Every puzzle can now be solved by logic alone, with no guessing. A number
  is only hidden if the grid can still be filled step by step: how far a
  number can be from its placed neighbours, a number with only one possible
  cell, a cell only one number can reach, numbers that need a free
  neighbour for the one before and after, and the few routes a short gap
  between two placed numbers can take. Before, many Medium and Hard grids
  (and some Easy ones) had a single solution that could only be found by
  trial and error.
- The three levels are really different now. Easy needs only the simple
  steps and shows a few more numbers than before. Medium needs the
  neighbour step. Hard shows fewer numbers than Medium and often needs the
  short-gap step. Before, Medium and Hard gave the very same grid.
- Grids are built faster: at most about 0.03 s on a desktop (under 1 s on
  a Kobo).
- The Daily Challenge grid for the day of the update changes once.
  Games in progress are kept.

## [1.5.2] - 2026-11-04

### Fixed
- A game no longer crashes when an outdated plugin is installed alongside:
  shared modules left behind by an older plugin are replaced by this
  plugin's own copy instead of being used as they are.

## [1.5.1] - 2026-11-04

### Changed
- Uses less memory: the game loads when you open it, not when KOReader
  starts, so it no longer takes memory or startup time while unplayed.

## [1.5.0] - 2026-11-04

### Changed
- Much faster 6×6 Medium and Hard: up to 1.2 s on a desktop (about 30 s
  on a Kobo) down to under 0.08 s. The solution check skips paths that can
  no longer reach the next given number, leave a cell with no way in and
  out, or leave cells no gap between givens can use, and remembers
  positions it has already counted. Same puzzles, except for the rare grid
  where the old check gave up early and kept a number it could have hidden.
- Opening the game no longer builds a puzzle it then throws away, and New
  game builds one puzzle instead of two.
- A "Generating puzzle…" progress bar shows when a puzzle takes more than a
  moment. Needs game-common 1.12.0.

## [1.4.3] - 2026-11-03

### Changed
- Picks up game-common 1.11.0: the shared on-screen keyboard (where used)
  gives every key the same letter size, and the no-repeat history helper.

## [1.4.2] - 2026-11-02

### Changed
- Picks up game-common 1.10.0: the shared Tools → Games menu also lists
  the games' new "· multiplayer" entries under Party & quiz.

## [1.4.1] - 2026-11-02

### Changed
- Listed under **Tools → Games**, grouped by category, instead of its own
  entry in the Tools menu (game-common 1.9.1).

## [1.4.0] - 2026-10-30

### Added
- "Daily Challenge" in the menu, right after "New game": today's puzzle at
  your size and difficulty, the same grid for everyone playing it today.
  Needs game-common 1.7.0.

## [1.3.0] - 2026-10-30

### Added
- "New game" once the puzzle is solved: the action bar shows it in place of
  Erase, Check and Hint, so the next puzzle no longer needs the menu.
- The rules now explain how to enter a number: two digits on the keypad, 0
  then 7 for 7.

### Changed
- Redesigned play screen, in line with the other games: a full-width action
  bar, the unified number pad (two even rows of five), a larger board that
  fills the available room, and one thick frame around it. The status line
  reads "size · difficulty · Empty: n" and wraps in landscape instead of
  being cut off.
- Title-bar menu shows "Difficulty: …" in full (was "Diff: …").
- New README screenshot.

### Fixed
- Using Hint wiped the saved game: the board was saved as nothing, so
  reopening the game after a hint started a new puzzle. And when a hint
  fills the last cell, the status now shows the win message.
- The board's closing grid line was drawn just past its edge.

## [1.2.2] - 2026-10-07

### Fixed
- The Tools menu entry is translated again. `main.lua` took `_` from
  KOReader's `gettext`, which knows nothing of this plugin's strings, so the
  menu label stayed English while the game's own screen, which goes through
  `i18n`, was translated. `_` now comes from `i18n` here too.
- `i18n_fr.lua` shipped to the device but was never loaded: nothing called
  `i18n.extend()` on it, so the whole table was dead weight. main.lua now
  merges it in before the menu entry is built.


## [1.2.1] - 2026-10-01

### Fixed
- Picks up game-common v1.5.0. Play statistics were recorded under a key no
  tool could match: `ReaderUI`/`FileManager:registerModule()` rewrite a plugin
  instance's `name` to `reader<id>` / `filemanager<id>` right after it is
  built, so this game's sessions were split across two rows and neither
  carried its plugin id. Rows written under the old keys are merged back on
  first read. The same release brings the `stopPlugin()` /
  `deletePluginSettings()` hooks KOReader 2026.07 calls when a plugin is
  deleted from the device (PR #15240).

  No change to this plugin's own code -- it inherits all of it from the
  shared library.

## [1.2.0] - 2026-09-30

### Added
- **Hint** button. Two taps, not one: the first says which cell is about to
  give, the second acts on it -- a player who is told where to look usually
  finds the rest themselves, and only pays for the full reveal if they want
  it. A cell that contradicts the solution is always reported before a fresh
  one is revealed, and on a mistake the hint empties the cell rather than
  solving it.

## [1.1.8] - 2026-07-29

### Fixed
- Generated puzzles had no uniqueness verification — clues were revealed
  as a random fraction of the solved path with no check that the
  remaining givens still pinned down a single Hamiltonian path, so some
  puzzles admitted more than one valid solution even though only one
  was recognized as correct. Generation now digs clues one at a time
  and keeps a cell hidden only after proving with a bounded backtracking
  search that exactly one solution remains, guaranteeing every puzzle
  has a unique solution.
