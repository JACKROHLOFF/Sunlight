# Sunlight

An iPhone app that shows the UV index where you are, hour by hour, with a tanning timer and a guide to sunscreen filters.

**Developer preview.** Built with SwiftUI.

## Run it

Needs Xcode 26, iOS 26.2 and your own [OpenWeather](https://openweathermap.org/api) key with One Call API 3.0 access.

1. Create `Sunlight/OpenWeatherKey.txt` and paste in only the key. Git ignores this file.
2. Open `Sunlight.xcodeproj`, choose your own team and change the bundle identifier.
3. Run the `Sunlight` scheme.

The key is copied into the app you build, so anyone with that build could read it. Don't share a build with your key inside. Each refresh makes about 25 requests, so watch your OpenWeather limit.

## Privacy

The app sends your location to OpenWeather to get the UV index and keeps recent results on the phone.

## Not medical advice

Exposure times are rough estimates from the UV index, skin type and SPF. They can be wrong for you. No tan is risk-free, so don't use them to decide how long it is safe to stay in the sun.
