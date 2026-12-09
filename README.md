<p align="center">
  <img src="Branding/logo.svg" alt="Brew Spots logo" width="96">
</p>

<h1 align="center">Brew Spots</h1>

<p align="center">
  <b>A personal coffee journal for iPhone.</b><br>
  Pin the cafés you visit on a map, rate every cup, and remember which spots are worth going back to.
</p>

<p align="center">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <img alt="SwiftUI" src="https://img.shields.io/badge/SwiftUI-iOS%2017%2B-0A84FF?logo=apple&logoColor=white">
  <img alt="MapKit" src="https://img.shields.io/badge/MapKit-maps%20%26%20search-34C759">
  <img alt="Built on Linux with xtool" src="https://img.shields.io/badge/built%20on-Linux%20with%20xtool-F26A1B?logo=linux&logoColor=white">
</p>

<p align="center">
  <img src="docs/media/main.png" alt="Brew Spots screens: map, café details and visit form" width="100%">
</p>

---

## Demo

<table align="center">
  <tr>
    <td width="50%"><video src="https://github.com/user-attachments/assets/a3ecd9ec-f483-4365-ba80-594b9e1ea170" controls muted playsinline width="100%"></video></td>
    <td width="50%"><video src="https://github.com/user-attachments/assets/f79ead90-7d84-4db7-ac73-72bc57e0d8dc" controls muted playsinline width="100%"></video></td>
  </tr>
</table>

---

## Features

### 🗺️ Your coffee map
The home screen is a map of every café you've logged a visit at. Each pin shows the café's average score; tap one to see a summary card and jump into its details. A search bar finds your spots by name or address.

<p align="center">
  <img src="docs/media/main_1.png" alt="Home map with café pins" width="280">
  &nbsp;&nbsp;
  <img src="docs/media/main_2.png" alt="Café summary card on the map" width="280">
</p>

### 📍 Pick places on the map
No typing addresses. Search for a café or move the map under the pin, and the address fills in on its own. The map starts on your current location.

<p align="center"><img src="docs/media/search.png" alt="Map location picker" width="280"></p>

### ⭐ Log every visit
Rate the coffee, ambience, view and surroundings from 1 to 5 stars, note the price, add tags like _Good for working_ or _Date spot_ (or your own), and write what you ordered. Visits can be edited or deleted at any time.

<p align="center"><img src="docs/media/log.png" alt="Visit form with star ratings and tags" width="280"></p>

### ☕ Café history at a glance
Each café shows its average score, number of visits and average price, followed by every visit as a card with its ratings, tags and notes.

<p align="center"><img src="docs/media/history.png" alt="Café detail screen" width="280"></p>

### 📋 All your spots in a list
Prefer a list? Browse every café sorted by score, last visit, price (cheapest or most expensive first) or name.

<p align="center"><img src="docs/media/list.png" alt="List of cafés sorted by score" width="280"></p>

### 💾 Works offline, keeps your data
Everything is stored on the device. Close the app, come back later, and your journal is still there.

---

## Tech stack

| Area | What's used |
|---|---|
| UI | SwiftUI with a custom design system (colors, rounded type, cards, buttons) |
| State | Observation (`@Observable`) with a single shared store |
| Storage | `Codable` models saved as JSON in the app's Documents folder |
| Maps | MapKit for SwiftUI: annotations, camera control, local search, reverse geocoding |
| Location | Core Location (when-in-use permission) |
| Tooling | [xtool](https://github.com/xtool-org/xtool): build and install iOS apps from Linux, no Mac required |
