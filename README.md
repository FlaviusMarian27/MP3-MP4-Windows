# 🎵 YTMP3 Downloader

Un utilitar simplu și eficient pentru descărcarea conținutului audio de pe YouTube, dezvoltat în **Python** folosind **PySide6** pentru interfața grafică.

---

## ✨ Funcționalități

* Interfață grafică modernă și ușor de utilizat
* Descărcare audio direct de pe YouTube
* Configurare complet automată
* Instalare automată a dependențelor necesare
* Configurare automată FFmpeg
* Creare automată a unei scurtături pe Desktop
* Lansare rapidă fără configurări suplimentare

---

## 🚀 Instalare și Utilizare

Proiectul este conceput pentru a funcționa complet automat, fără instalări manuale.

### 1. Descarcă proiectul

Asigură-te că ai descărcat întregul folder al aplicației.

### 2. Rulează aplicația

Dă dublu-click pe:

```bat
pornire.bat
```

### 3. Configurare automată

La prima rulare, scriptul va:

* Detecta și instala automat Python (dacă este necesar)
* Instala toate librăriile necesare:

  * PySide6
  * yt-dlp
* Descărca și configura FFmpeg
* Pregăti mediul de execuție
* Crea o scurtătură pe Desktop pentru acces rapid

După finalizarea procesului, aplicația este gata de utilizare.

---

## 🔄 Resetare și Depanare

Dacă întâmpini probleme sau dorești să refaci instalarea de la zero, poți utiliza scriptul de resetare.

Rulează:

```bat
reset.bat
```

Acesta va:

* Închide toate procesele Python active
* Șterge fișierul de configurare local
* Permite reinstalarea completă la următoarea pornire

După resetare, rulează din nou:

```bat
pornire.bat
```

pentru a recrea mediul de lucru.

---

## 📋 Cerințe de Sistem

### Sistem de operare

* Windows 10
* Windows 11

### Alte cerințe

* Conexiune la internet activă la prima rulare
* Permisiuni standard de utilizator

---

## ⚙️ Tehnologii Utilizate

* Python
* PySide6
* yt-dlp
* FFmpeg

---

## 💡 Note

* Aplicația rulează în fundal folosind `pythonw.exe`.
* Toate fișierele temporare generate în timpul instalării sunt eliminate automat.
* Configurarea inițială este necesară o singură dată.
* După instalare, aplicația poate fi lansată direct din scurtătura creată pe Desktop.

---

## 🛠 Conținut recomandat pentru `reset.bat`

```bat
@echo off
taskkill /F /IM python.exe /T >nul 2>&1
taskkill /F /IM pythonw.exe /T >nul 2>&1
del /q "%~dp0.setup_done" >nul 2>&1
echo Reset complet. Ruleaza pornire.bat pentru reinstalare.
pause
```

---

## 📄 Licență

Acest proiect este distribuit conform licenței specificate în repository.
