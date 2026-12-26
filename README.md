# Sunlight

An iPhone app that shows how strong the sun is where you are, hour by hour, and explains what is in your sunscreen.

<!-- Screenshot: the UV tab on an iPhone with the hourly chart loaded. Hide the location if it shows your home. Save it as docs/uv.png and replace this comment with <img src="docs/uv.png" width="300" alt="Hourly UV chart"> -->

## What it does

- Shows the current UV index and a chart of the day.
- Runs a timer for time in the sun, based on the UV index, your skin type and your SPF.
- Reminds you to put on more sunscreen after two hours.
- Explains sunscreen labels: SPF, PA ratings and the filters behind them.

## How it works

SwiftUI, with no third-party packages. Forecasts come from the OpenWeather One Call API.

| Path | Contents |
| --- | --- |
| `Sunlight/Services` | Location, OpenWeather requests, saved results and notifications |
| `Sunlight/Models` | UV data, skin types and the exposure estimate |
| `Sunlight/ViewModels` | State shared by the screens |
| `Sunlight/Views` | The UV, Tanning and Sunscreen tabs |

- **Results are saved on the phone**, so the last forecast is there without a new request.
- **The sunscreen guide is built in** and works without a connection.

## Run locally

You need Xcode 26, iOS 26.2 and your own [OpenWeather](https://openweathermap.org/api) key with One Call API 3.0 access.

1. Create `Sunlight/OpenWeatherKey.txt` and paste in only the key. Git ignores this file.
2. Open `Sunlight.xcodeproj`, choose your team under Signing & Capabilities, and change the bundle identifier.
3. Run the `Sunlight` scheme.

The key is copied into the app you build, and anyone with that build can read it. Don't share a build made with your key. Each refresh makes about 25 requests, so watch your OpenWeather limit.

## Contributing

- Sunscreen filters and label guides are plain data in `Sunlight/Views/SunscreenData.swift`.
- The exposure estimate is in `Sunlight/Models/UserSkinProfile.swift`.
- There are no automated tests yet. Build and check all three tabs before opening a pull request.

---

Not medical advice. Exposure times are rough estimates that can be wrong for you, and no tan is risk-free. The app sends your location to OpenWeather to get the forecast. Not affiliated with OpenWeather. No license has been chosen yet.
