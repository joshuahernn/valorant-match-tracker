<p align="center">
  <img src="docs/assets/readme-banner.svg" width="100%" alt="VALORANT Match Tracker for iOS. Featured result from VCT Americas Stage 1, Cloud9 2–1 NRG." />
</p>

<p align="center"><strong>A native iOS scoreboard for the VALORANT Champions Tour in the Americas.</strong></p>

<p align="center">
  <a href="#screenshots">Screenshots</a> ·
  <a href="#behind-the-score">Featured match</a> ·
  <a href="#how-it-works">How it works</a> ·
  <a href="#run-in-xcode">Run in Xcode</a>
</p>

---

## Screenshots

Look at NRG on the first Friday of each week. They lost **1–2 to Cloud9** in Week 1, then came back to beat **FURIA 2–1** in Week 2. I built this Swift course project to make results like those easy to find. Pick a week, find the match day, and read the series score beside each team.

<p align="center">
  <img src="docs/screenshots/week-1.png" width="285" alt="Week 1, March 21–23. Cloud9 beat NRG 2–1 on Friday." />
  <img src="docs/screenshots/week-2.png" width="285" alt="Week 2, March 28–30. NRG beat FURIA 2–1 the following Friday." />
</p>

The two static previews use archived results from the 2025 Stage 1 group stage. The winning team appears in bold. **Last Week** and **Next Week** move between tournament weeks in the app. [Stage 1 results on VLR.gg](https://www.vlr.gg/event/matches/2347/?series_id=4541)

## Behind the score

**Cloud9 2–1 NRG** · Friday, March 21, 2025

That **2–1** counts maps won. The match report fills in the story behind Friday’s first row. NRG took Lotus 13–6. Cloud9 answered on Fracture, then held NRG to nine rounds on Pearl to win the series. [Original match report](https://www.vlr.gg/459517/)

| Map | Cloud9 rounds | NRG rounds |
| --- | ---: | ---: |
| Lotus | 6 | **13** |
| Fracture | **13** | 5 |
| Pearl | **13** | 9 |

## How it works

```mermaid
flowchart TD
    A["Results feed · 8 pages"] -->|"URLSession + JSONDecoder"| B["Matches and teams"]
    B -->|"Filter by tournament, status and week"| C["Completed VCT Americas weekend matches"]
    C -->|"Sort by date"| D["UIKit table grouped by match day"]
```

The app opens on the highest week number in the returned weekend results. It shows up to two series per day, Friday through Sunday. A UTC timestamp gives the match time in the device’s time zone. When the feed supplies only a relative time, the app estimates the date. An empty week can also mean a request failed.

| In the project | What it handles |
| --- | --- |
| [MatchController.swift](valorantMatchTracker/MatchController.swift) | Requests each results page and picks the matches for the selected week. |
| [ViewController.swift](valorantMatchTracker/ViewController.swift) | Handles the week buttons, daily sections, and loading and empty states. |
| [MatchCell.swift](valorantMatchTracker/MatchCell.swift) | Pairs each team with its flag and score, scales the type, and gives VoiceOver a single result to read. |

## Run in Xcode

1. Clone the repository and open `valorantMatchTracker.xcodeproj`.
2. Select the **valorantMatchTracker** scheme and an iPhone simulator running **iOS 26.2 or later**.
3. Press **⌘R**. The app fetches completed matches over the internet with no API key or third-party packages.

For a physical iPhone, select your signing team and a unique bundle identifier in **Signing & Capabilities**.

*Independent student project. The app uses the third-party results feed at [vlr.orlandomm.net](https://vlr.orlandomm.net/api/v1/results?page=1). VALORANT is a trademark of Riot Games.*
