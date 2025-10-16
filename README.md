# noviindus_machine_task

Flutter app implementing Noviindus machine task:

- Login with `otp_verified` (country_code + phone) and store `access` token
- Home: show categories (category_list) and feeds (home) with in-feed video player
- Only one video plays at a time; controls include play/pause, seekbar, durations, fullscreen
- Add Feed: pick MP4 video (<= 5 minutes), pick image, enter description, select multiple categories; upload with progress
- My Feeds: authenticated list with pagination; reachable from profile icon in Home app bar

Tech: Flutter, Provider, http, video_player, image_picker, shared_preferences. Clean-ish feature-first structure under `lib/src`.

## Run

1) Flutter 3.19+ recommended
2) Install deps: `flutter pub get`
3) Run: `flutter run`

## Build APK

`flutter build apk --release`

## Notes

- Base URL: `https://frijo.noviindus.in/api/`
- Endpoints used: `otp_verified` (POST), `category_list` (GET), `home` (GET), `my_feed` (GET/POST)
- Token is stored in SharedPreferences. The Login screen defaults to `+91` / `8129466718` per brief.
- Upload progress is tracked in real-time without extra packages using a custom MultipartRequest.

# video_player
