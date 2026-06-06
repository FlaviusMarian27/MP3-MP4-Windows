import yt_dlp
import os
import re
import sys

# --- Configurare FFmpeg local (pentru Windows portabil) ---
# Detectează folderul unde se află acest script
base_dir = os.path.dirname(os.path.abspath(__file__))

# Dacă ffmpeg.exe este fix în același folder, îl adăugăm temporar în PATH-ul aplicației.
# Astfel, yt-dlp îl va folosi automat, fără ca utilizatorul să instaleze nimic manual.
local_ffmpeg = os.path.join(base_dir, "ffmpeg.exe")
if os.path.exists(local_ffmpeg):
    os.environ["PATH"] += os.pathsep + base_dir

# Folder implicit = ~/Downloads (funcționează perfect și pe Windows)
DEFAULT_FOLDER = os.path.expanduser("~/Downloads")

def is_valid_youtube_url(link: str) -> bool:
    """Returnează True dacă link-ul pare un URL YouTube valid."""
    pattern = (
        r"(https?://)?(www\.|m\.)?"
        r"(youtube\.com/(watch\?.*v=|shorts/|playlist\?.*list=)|youtu\.be/)"
        r"[\w\-]+"
    )
    return bool(re.search(pattern, link.strip()))

def download_mp3(link: str, destination_folder: str = None, progress_hook=None):
    """Descarcă clipul de pe YouTube în format audio (MP3)."""
    if not link or not link.strip():
        return False, "Link-ul este gol."
    if not is_valid_youtube_url(link):
        return False, "Link invalid."

    if not destination_folder:
        destination_folder = DEFAULT_FOLDER
    os.makedirs(destination_folder, exist_ok=True)

    optiuni = {
        "format": "bestaudio/best",
        "postprocessors": [{
            "key": "FFmpegExtractAudio",
            "preferredcodec": "mp3",
            "preferredquality": "192",
        }],
        "outtmpl": os.path.join(destination_folder, "%(title)s.%(ext)s"),
        "quiet": False,
        "no_warnings": True,
    }

    if progress_hook:
        optiuni["progress_hooks"] = [progress_hook]

    try:
        with yt_dlp.YoutubeDL(optiuni) as ydl:
            ydl.download([link.strip()])
        return True, "Succes! Melodia a fost salvată."
    except Exception as e:
        return False, f"Eroare: {str(e)}"

def download_mp4(link: str, destination_folder: str = None, progress_hook=None):
    """Descarcă clipul de pe YouTube în format video (MP4)."""
    if not link or not link.strip():
        return False, "Link-ul este gol."
    if not is_valid_youtube_url(link):
        return False, "Link invalid."

    if not destination_folder:
        destination_folder = DEFAULT_FOLDER
    os.makedirs(destination_folder, exist_ok=True)

    optiuni = {
        "format": "bestvideo[ext=mp4]+bestaudio[ext=m4a]/best[ext=mp4]",
        "merge_output_format": "mp4",
        "outtmpl": os.path.join(destination_folder, "%(title)s.%(ext)s"),
        "quiet": False,
        "no_warnings": True,
    }

    if progress_hook:
        optiuni["progress_hooks"] = [progress_hook]

    try:
        with yt_dlp.YoutubeDL(optiuni) as ydl:
            ydl.download([link.strip()])
        return True, "Succes! Video-ul a fost salvat."
    except Exception as e:
        return False, f"Eroare: {str(e)}"

# ─── Rulare de test directă ───────────────────────────────────────────────────
if __name__ == "__main__":
    print("=== Testare modul procesare.py ===")
    link = input("Introdu un link de YouTube: ")
    succes, mesaj = download_mp3(link)
    print(mesaj)