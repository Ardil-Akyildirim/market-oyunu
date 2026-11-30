@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo ==========================================
echo   Market Oyunu - GitHub Push Araci
echo ==========================================
echo.

echo [1/3] Degisiklikler kontrol ediliyor ve ekleniyor...
git add .
git commit -m "Oyunun son hali ve guncellemeler" 2>nul

echo.
echo [2/3] pixel-style-update dalina gonderiliyor...
git push origin pixel-style-update

if %errorlevel% equ 0 (
    echo.
    echo [BASARILI] Tum dosyalar basariyla GitHub'a gonderildi!
    echo Repository: https://github.com/Ardil-Akyildirim/market-oyunu
) else (
    echo.
    echo [HATA] GitHub'a baglanirken bir sorun olustu. Internet baglantinizi kontrol edin.
)

echo.
pause
