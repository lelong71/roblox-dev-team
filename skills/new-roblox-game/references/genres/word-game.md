# Genre playbook: Word game

## Core systems
- **Word validation**: dictionary lookup, case/diacritic normalization, language support.
- **Game modes**: daily puzzle, endless/arcade, versus/multiplayer rounds, co-op, timed challenges.
- **Scoring**: letter values, length bonuses, streaks, combos, time bonuses.
- **Puzzle generation**: letter grids/racks, seeded daily puzzles, difficulty tuning, solvability checks.
- **Meta**: hints, power-ups, streaks, leaderboards, cosmetics, progression through levels or ranks.

## Common patterns on Roblox
- Logic is light, so the **server validates every submission**: word legality, whether letters were available, timing, and score. The client never reports its own score.
- Ship the dictionary as a compact structure (set/trie in ModuleScripts, possibly sharded) loaded once on the server. Mind memory and load time; test on low-end devices.
- Deterministic seeded generation for daily puzzles so every player gets the same puzzle and results are reproducible and checkable.
- UI-centric: large tap targets, on-screen keyboard or letter tiles designed for touch, clear feedback animations. Most of the player experience is UI polish.
- Keep game rules in pure modules (scoring, validation, generation) and unit test them outside Studio.

## Pitfalls and exploit risks
- **Player-typed text must go through Roblox text filtering** (`TextService`/`Chat` filter APIs) whenever shown to other players, including names, custom words, and chat. This is a policy requirement.
- Client-side dictionary copies enable cheating and solver tools; keep authoritative validation on the server and expect external solvers anyway. Design anti-cheat around timing and statistical plausibility, and favor modes where solving help matters less.
- Leaderboard tampering: only the server writes scores, with sanity limits.
- Dictionary quality: offensive words, regional spelling variants, obscure words that frustrate players. Maintain allow/block lists and source licensing for word lists.
- Daily puzzle fairness across time zones; define the rollover time explicitly (UTC).
- Memory spikes from loading large word lists naively.

## Data and architecture implications
- Player profile: streaks, stats, unlocked cosmetics, daily completion state, currency, schema version.
- Services: Dictionary, PuzzleGenerator, Scoring, Rounds/Matchmaking, Leaderboards, Persistence.
- Leaderboards via OrderedDataStore or a similar structure; respect request budgets and cache reads.
- Localization is hard to retrofit: decide supported languages early (alphabets, dictionaries, input).

## Balance and pacing norms
- Rounds should be short (30 seconds to 3 minutes) with a quick "one more round" loop.
- Difficulty ramps gradually; guarantee solvability and a minimum number of findable words.
- Streaks and daily rewards drive retention; avoid punishing missed days too harshly.

## Needs human playtest
Touch input and tile layout on small phones, animation feel, round pacing, difficulty tuning, readability of letters and colors (including color-blind options), dictionary frustration (words that "should" count).

## Policy / moderation notes
Text filtering for any user-visible player text, content standards for the word list, age-appropriate presentation. Check current policy before paid random rewards.

## Reference games to study
Have `game-researcher` find current successful word and puzzle games on Roblox and analyze retention loops and monetization.
