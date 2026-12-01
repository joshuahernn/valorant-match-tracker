# VALORANT Match Tracker

A small iOS app I built to follow VCT Americas results. Pick a week to see who played each day and the final score.

## Screenshots

<p>
  <img src="docs/screenshots/week-1.png" alt="Week 1 results, with Cloud9 beating NRG 2–1 on Friday" width="300">
  <img src="docs/screenshots/week-2.png" alt="Week 2 results, with NRG beating FURIA 2–1 on Friday" width="300">
</p>

These interface previews use archived results from the first two weeks of the [2025 Americas Stage 1 group stage](https://www.vlr.gg/event/matches/2347/?series_id=4541).

## Overview

VALORANT Match Tracker turns a paginated esports results feed into a weekly match display. Built as an individual course project, it focuses on completed **VCT Americas** matches and presents team names, country flags, final scores, and event information in a native iOS interface.

The project demonstrates asynchronous API requests, decoding JSON into Swift models, filtering and grouping data, and updating a table-based interface on the main thread.

## Features

| Feature | What it does |
| --- | --- |
| Weekly navigation | Browse event weeks using previous and next controls |
| Match results | Compare team names and final series scores |
| Daily sections | Group results by date in a `UITableView` |
| Team flags | Convert supported country codes into flag emoji |
| Event context | Display completion status and event information |
| Loading and empty states | Show feedback while fetching results or when a week has no matching data |

## Getting started

**Requirements:** a Mac with Xcode and an iOS SDK/simulator compatible with the project's **iOS 26.2 deployment target**. The project uses Swift 5 language mode and has no third-party package dependencies.

1. Download or clone this repository.
2. Open `valorantMatchTracker.xcodeproj` in Xcode.
3. Select the **valorantMatchTracker** scheme and a compatible iPhone simulator.
4. Press **⌘R** to build and run.

An internet connection is required to fetch results. The code sends requests without an API key. To run on a physical device, choose your own signing team and a unique bundle identifier under **Signing & Capabilities**.

## How it works

The app requests eight pages from a third-party results API using `URLSession`. `JSONDecoder` converts the responses into typed match and team models.

`MatchController` filters completed VCT Americas results to Friday–Sunday matches, extracts the week number from the event name, and sorts the selected week's matches by date. `ViewController` groups those results into daily sections and displays up to two matches per day.

| File | Responsibility |
| --- | --- |
| [`ViewController.swift`](valorantMatchTracker/ViewController.swift) | Weekly navigation, daily sections, and display formatting |
| [`MatchCell.swift`](valorantMatchTracker/MatchCell.swift) | Team names, flags, and right-aligned series scores |
| [`MatchController.swift`](valorantMatchTracker/MatchController.swift) | Paginated requests, filtering, week selection, and date parsing |
| [`ValorantMatch.swift`](valorantMatchTracker/ValorantMatch.swift) | `Decodable` response, match, event, and team models |
| [`Main.storyboard`](valorantMatchTracker/Base.lproj/Main.storyboard) | Screen layout and connected interface controls |
| [`URLHelper.swift`](valorantMatchTracker/URLHelper.swift) | Included query-string helper; not used by the current results requests |

## Project status

This is a **course-project prototype focused on completed results**. It does not provide live player statistics, comprehensive future schedules, or locally saved match history.

Match dates can be inaccurate when inferred from relative API values. When the feed supplies a UTC timestamp, the app shows the match time in the device’s time zone. API failures can also appear as empty results.

## Credits

Match data is requested from the third-party service at `vlr.orlandomm.net`. This is an independent student project and is not affiliated with Riot Games or VLR.gg.
