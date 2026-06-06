# MP3-MP4-Windows 🎵

A simple and ad-free Python GUI application to download YouTube videos as MP3/MP4 for Windows.

## ✨ Features
* **User-Friendly Interface:** Modern dark-mode GUI built with PySide6.
* **Two Formats:** Download as audio (MP3) or video (MP4).
* **Portable Setup:** Uses a local FFmpeg binary to avoid complex system PATH configurations.
* **Auto-Setup:** Automatically installs dependencies and creates a clean Desktop shortcut.

## ⚙️ Prerequisites
Before running the application, ensure you have the following:

1. **Python 3:** Download it from the [Microsoft Store](https://apps.microsoft.com/detail/9pjpw5ldxlz5) or [python.org](https://www.python.org/downloads/). Make sure to check "Add Python to PATH" during installation if using the official installer.
2. **FFmpeg (Crucial for MP3 conversion):** * Download the latest FFmpeg build for Windows (e.g., from [gyan.dev](https://www.gyan.dev/ffmpeg/builds/)).
   * Extract the archive, locate the `ffmpeg.exe` file inside the `bin` folder.
   * Place **`ffmpeg.exe` directly into this project's folder** (next to `app.py`).

## 🚀 Installation & First Run
1. Download and extract this entire project folder to your PC.
2. Double-click the **`pornire.bat`** file.
3. A command prompt will open and automatically install the required Python libraries (`yt-dlp` and `PySide6`). 
   > **Note:** The PySide6 installation can take up to 2-5 minutes depending on your internet speed. The screen might look frozen, but it is downloading in the background. Please be patient.
4. Once the setup is complete, the script will generate an icon, place a shortcut on your Desktop, and launch the application.

## 🎓 Mini-Tutorial: How to Use the App
Using the YTMP3 Downloader is incredibly simple! Here is your step-by-step guide:

1. **Find your video:** Go to YouTube, find the song or video you want, and copy its link (URL) from the top address bar.
2. **Open the app:** Double-click the purple "YTMP3 Downloader" shortcut on your Desktop.
3. **Paste the link:** Click the "📋 Paste" button inside the app to insert your YouTube link.
4. **Choose format:** Select **MP3** if you only want the audio (music/podcasts) or **MP4** if you want the full video.
5. **Choose destination:** By default, files go to your `Downloads` folder. You can click "Schimbă" (Change) to save them somewhere else.
6. **Download:** Click the big "Descarcă ➔" button. A progress bar will show you the status, and you'll get a green success message when it's done!

## 📁 Project Structure
* `app.py` - The graphical user interface (GUI) logic.
* `procesare.py` - The core download engine powered by `yt-dlp`.
* `pornire.bat` - The automated Windows setup and launch script.
* `icon.svg` - The vector icon generated automatically during setup.