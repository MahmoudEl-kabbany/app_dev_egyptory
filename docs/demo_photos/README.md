# Snap and Listen demo photos

Free photos from Wikimedia Commons (1280 px previews), for testing Snap and Listen at Karnak on the emulator. The app downscales them to 768 px before sending them to Gemini.

| File | What it shows | Expected result at Karnak | Source, author, license |
|---|---|---|---|
| `karnak_hypostyle_hall.jpg` | Columns of the Great Hypostyle Hall | Match: Great Hypostyle Hall, chip "Great Hypostyle Hall? NN%" | [Luxor, Egypt, Karnak, Great Hypostyle Hall](https://commons.wikimedia.org/wiki/File:Luxor,_Egypt,_Karnak,_Great_Hypostyle_Hall.jpg), Vyacheslav Argenberg, CC BY 4.0 |
| `karnak_sacred_lake.jpg` | The Sacred Lake with pylons behind | Match: Sacred Lake | [Karnak Sacred Lake & New Excavations](https://commons.wikimedia.org/wiki/File:Karnak_Sacred_Lake_%26_New_Excavations_(9794681344).jpg), Gary Todd, CC0 |
| `karnak_obelisk_hatshepsut.jpg` | Hatshepsut's obelisk (Thutmose I's further back) | Match: Obelisk of Hatshepsut | [Karnak Temple Obelisk of Hatshepsut 2014](https://commons.wikimedia.org/wiki/File:Karnak_Temple_Obelisk_of_Hatshepsut_2014.jpg), Tsyganov Sergey, CC0 |
| `karnak_single_column.jpg` | One lit column close up, at night | Ambiguous: below 60% shows "IS THIS...?" with the chips; tap one to listen | [Illuminated Column at Karnak Temple, Luxor](https://commons.wikimedia.org/wiki/File:Illuminated_Column_at_Karnak_Temple,_Luxor.jpg), Menna Hosny, CC BY-SA 4.0 |
| `cat.jpg` | A ginger cat | "none": "IS THIS...?" with every Karnak chip, nothing gold | [Cat03](https://commons.wikimedia.org/wiki/File:Cat03.jpg), Fir0002, GFDL 1.2 |

The model gives the confidence, so "NN%" varies from run to run. A clear photo can still come back below 60% and ask "IS THIS...?".

### Other places

On the location map, search the place in the "Stand at" column, tap it, then **Use this spot**.

| File | What it shows | Stand at | Expected result | Source, author, license |
|---|---|---|---|---|
| `cairo_muhammad_ali_mosque.jpg` | Courtyard of the Muhammad Ali Mosque with its ablution fountain and clock tower | Citadel of Saladin | Match: Mosque of Muhammad Ali | [Muhammad Ali Mosque, Citadel, Cairo, Egypt3](https://commons.wikimedia.org/wiki/File:Muhammad_Ali_Mosque,_Citadel,_Cairo,_Egypt3.jpg), Diego Delso, CC BY-SA 3.0 |
| `cairo_al_azhar_courtyard.jpg` | The marble courtyard of Al-Azhar with a minaret behind | Al-Azhar Mosque | Match: Fatimid Courtyard (Sahn) | [AlAzhar Mosque](https://commons.wikimedia.org/wiki/File:AlAzhar_Mosque.jpg), Mohamed Ouda, CC BY-SA 3.0 |
| `cairo_bab_al_futuh.jpg` | Bab al-Futuh, the gate with two round towers | Al-Muizz Street | Match: Bab al-Futuh (Gate of Conquests) | [Cairo - Bab al-Futuh 02](https://commons.wikimedia.org/wiki/File:Cairo_-_Bab_al-Futuh_02.jpg), Djehouty, CC BY-SA 4.0 |
| `giza_great_sphinx.jpg` | The Great Sphinx from the side, a pyramid behind | Pyramids of Giza | Match: Great Sphinx of Giza | [Great Sphinx of Giza (2)](https://commons.wikimedia.org/wiki/File:Great_Sphinx_of_Giza_(2).jpg), Hamerani, CC BY-SA 4.0 |
| `giza_khafre_pyramid.jpg` | Khafre's pyramid with casing stones left at the top | Pyramids of Giza | Match: Pyramid of Khafre (or "IS THIS...?" with the pyramids) | [Khafre Pyramid Giza](https://commons.wikimedia.org/wiki/File:Khafre_Pyramid_Giza.JPG), Daaaveee, CC BY-SA 3.0 |
| `saqqara_step_pyramid.jpg` | The Step Pyramid of Djoser | Saqqara (Step Pyramid of Djoser) | Match: Step Pyramid of Djoser | [Saqqara, Pyramid of Djoser, Ancient Egypt](https://commons.wikimedia.org/wiki/File:Saqqara,_Pyramid_of_Djoser,_Ancient_Egypt.jpg), Vyacheslav Argenberg, CC BY 4.0 |
| `luxor_temple_pylon_obelisk.jpg` | Luxor Temple's first pylon, the obelisk and the seated colossi | Luxor Temple | Match: First Pylon and Obelisk of Ramesses II | [Pylons and obelisk Luxor temple](https://commons.wikimedia.org/wiki/File:Pylons_and_obelisk_Luxor_temple.JPG), Ad Meskens, CC BY-SA 3.0 |
| `luxor_avenue_of_sphinxes.jpg` | Sphinxes on their pedestals among palms | Luxor Temple | Match: Avenue of Sphinxes | [Luxor Dromos R03](https://commons.wikimedia.org/wiki/File:Luxor_Dromos_R03.jpg), Marc Ryckaert (MJJR), CC BY 3.0 |

**Wrong place:** choose a photo while standing somewhere else, for example the Sphinx at Karnak. The model should say it's a monument without notes here, and show that place's chips.

## Put the photos on the emulator

They were pushed to `emulator-5554` on 2026-12-07 (the Cairo, Giza and Luxor Temple ones later that day). For another emulator (Android SDK `platform-tools` on the PATH):

```powershell
cd C:\Users\Rana\Desktop\Egyptory_1\app_dev_egyptory\docs\demo_photos
Get-ChildItem *.jpg | ForEach-Object { adb push $_.Name /sdcard/Pictures/$($_.Name) }
adb shell content call --method scan_volume --uri content://media --arg external_primary
```

Then in Snap and Listen tap **Choose from gallery**. The photos are in Pictures.

## Stand at Karnak

**In the app (recommended):** tap the GPS pill on Snap (or open the location map), search "Karnak", tap the result, then **Use this spot**. You can also tap **Walk to Karnak Temple** and watch the card flip to found when the pin crosses 400 m.

**On the emulator itself (the manual way):** in the emulator toolbar open **⋯ (Extended controls) > Location**, search or type latitude `25.7188`, longitude `32.6573`, click **Set location**. Then on the location map tap **Use my real location** so the app follows the emulator's GPS again.
