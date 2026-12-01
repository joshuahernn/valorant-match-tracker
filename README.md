<p align="center">
  <img src="docs/assets/readme-banner.svg" alt="VALORANT Match Tracker" width="100%" />
</p>

<p align="center">
  <strong>A native iOS scoreboard for weekend results from the Americas region of the VALORANT Champions Tour (VCT).</strong>
</p>

<p align="center">
  <a href="#screenshots">Screenshots</a> ·
  <a href="#architecture">Architecture</a> ·
  <a href="#week-selection-and-data-coverage">Data coverage</a> ·
  <a href="#run-locally">Run locally</a>
</p>

## Architecture

The Swift client reads the tournament week from each event label. The UIKit scoreboard groups completed matches by local date and shows how many maps each team won.

| Source | Responsibility |
| --- | --- |
| [MatchController](valorantMatchTracker/MatchController.swift) and [response models](valorantMatchTracker/ValorantMatch.swift) | Requests pages 1–8 in sequence with `URLSession` and decodes each response into Swift structs with `JSONDecoder`. Filters for completed VCT Americas matches played Friday through Sunday, then sorts the selected week by date. |
| [ViewController](valorantMatchTracker/ViewController.swift) and [storyboard](valorantMatchTracker/Base.lproj/Main.storyboard) | Disables the week buttons during a fetch. On the main queue, the controller updates the `UITableView` only when the request’s generation number matches the current load. |
| [MatchCell](valorantMatchTracker/MatchCell.swift) | Uses self-sizing rows so team names can wrap at larger Dynamic Type sizes. Score labels resist compression, and VoiceOver reads both teams, their scores, and the match status as one item. |

### Week selection and data coverage

The starting week is the highest `Week N` number in the filtered results. **Last Week** and **Next Week** adjust an offset from that number and reload the feed. Available history depends on the eight pages requested. If a page fails to load or decode, processing continues with the others, so the selected week can be incomplete or empty. [Results endpoint](https://vlr.orlandomm.net/api/v1/results?page=1)

The client parses the ISO 8601 `utc` field when present. If it cannot read a timestamp, it estimates the date from a relative `ago` value such as `2h 15m`. The table groups the sorted results by local date and shows up to two series per day, earliest first.

## Screenshots

These browser-rendered previews use archived results from the first two weeks of VCT Americas 2025 Stage 1. The KRÜ–LOUD series in Week 1 started at 00:25 UTC on March 22. On a device set to Los Angeles time, it belongs under **Friday, March 21**. [Match record](https://www.vlr.gg/459518/)

<p>
  <img src="docs/screenshots/week-1.png" alt="Week 1 results grouped by day, with KRÜ Esports versus LOUD under Friday, March 21." width="250" />
  <img src="docs/screenshots/week-2.png" alt="Week 2 results for March 28–30, with the winning team and its series score in bold." width="250" />
</p>

## Run locally

The project targets **iOS 26.2**, uses Swift 5 language mode, and depends only on Apple frameworks. Xcode 26.3 includes the matching SDK. [Xcode compatibility](https://developer.apple.com/xcode/system-requirements)

1. On a Mac, clone this repository and open `valorantMatchTracker.xcodeproj` in Xcode.
2. Select the **valorantMatchTracker** scheme and an iPhone simulator running iOS 26.2 or later.
3. Press **⌘R** to build and run. The app fetches results over the internet without an API key.

For a physical iPhone, select your development team and a unique bundle identifier under **Signing & Capabilities**.
