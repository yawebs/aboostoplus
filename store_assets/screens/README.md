# Real app screens

Drop the raw phone screenshots here as `01.png` … `08.png` (PNG or rename
JPGs to .png). See the table in `../listing.md` for which screen goes where.

Tips for good captures:
- Use a phone with a tall screen (1080 × 2340 or similar). The mockup crops
  from the top, so anything important should be in the top 85%.
  Frames 5 and 7 crop from the bottom instead.
- Log in with a demo account that has real-looking listings, photos and a
  verified agent. Avoid showing real people's phone numbers.
- Turn on "Demo mode" in Android developer options (or just tidy up): full
  battery, no notifications in the status bar.
- Light mode reads best inside the dark frames; either works.

Then run from the project folder:

    powershell -File store_assets\render.ps1

The finished PNGs land in `store_assets/out/`.
