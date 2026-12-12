# MEE423 Project

Pnömatik gaz tankının durum uzayı modeli ve kontrolcü tasarımı: kutup yerleştirme, Nbar ön kazancı, integral etki ve kutup–sıfır iptali.

## Dosyalar

- `index.html` — 3B simülatör. Tarayıcıda açılır: [brk4lp.github.io/MEE423-Project](https://brk4lp.github.io/MEE423-Project/)
- `pn_matik_tank_kontrol.m` — MATLAB kodunun tamamı, tek dosya. Rapor sırasıyla yedi bölüm.
- `pn_matik_tank_kontrol_rapor_ve_sunum_kaynak_dosyas.md` — rapor ve sunumun yazısı: denklemler, kod, şekil altyazıları, slayt özetleri.
- `Ekran Görüntüleri/` — rapordaki 14 ekran görüntüsü.

## Çalıştırma

- Simülatör: yukarıdaki bağlantıyı aç ya da `index.html`'i tarayıcıya sürükle. Three.js internetten yüklendiği için bağlantı gerekiyor.
- MATLAB: `pn_matik_tank_kontrol.m`'i çalıştır. Komut penceresine özdeğerleri, rankları ve `stepinfo` değerlerini yazar, yedi grafik penceresi açar.

## Düzenlerken

- Model ve kontrolcü iki yerde duruyor: `.m` dosyasında ve `index.html` içindeki `model-code` bloğunda. Matris ya da kutup değişirse ikisini birlikte değiştir.
- Simülatörün üç modu var: açık çevrim, durum geri beslemesi + Nbar (%68 aşım), integral etki (raporun nihai tasarımı, %1,93 aşım). Standart integral tasarımı ayrı bir mod olarak yok.
- Rapor yazısı md dosyasında. Yeni ekran görüntüsünü `Ekran Görüntüleri/` içine koy ve bağlantıyı şöyle yaz: `![açıklama](<Ekran Görüntüleri/14.png>)`. Klasör adında boşluk olduğu için `< >` şart, olmadan GitHub görseli göstermez.
