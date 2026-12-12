# Pnömatik Gaz Tankı Kontrolü: Rapor ve Sunum Kaynak Dosyası

Bu dosya, pnömatik bir gaz tankının durum uzayı (state-space) modellemesi ve kontrolcü tasarımı sürecini belgelemek amacıyla hazırlanmıştır. Her bölüm; rapora doğrudan aktarılabilecek doğal Türkçe açıklamaları, matematiksel denklemleri, MATLAB kodlarını, ilgili ekran görüntüsü bağlantılarını ve sunum slaytları için kısa özetleri içerir.

**Tasarım Hedefleri:**

* **Maksimum Aşım ($M_p$):** $\le \%2$
* **Yerleşme Süresi ($t_s$):** $\approx 6\text{ saniye}$
* **Kalıcı Durum Hatası ($e_{ss}$):** $0$

---

## 1. Sistemin Fiziksel Tanımı ve Durum Uzayı Modeli

### Amaç ve Yapılanlar

Çalışmanın ilk adımında, pnömatik gaz tankının fiziksel dinamiklerini temsil eden 4. dereceden durum uzayı modeli MATLAB ortamına aktarıldı. Sistem başlangıçta 2 girişli (giriş basıncı $P_i$ ve çıkış vanası açıklığı $x_o$) ve 2 çıkışlı (tank basıncı $P_o$ ve sıcaklık $T$) çok girişli-çok çıkışlı (MIMO) bir yapı olarak tanımlandı.

### Matematiksel Gösterim

Durum uzayı denklemleri $\dot{x} = Ax + Bu$ ve $y = Cx + Du$ formunda olup matrisler şu şekildedir:

$$A = \begin{bmatrix} 0 & 1 & 0 & 0 \\ -7200 & -88 & 0 & 0 \\ 10^6 & 0 & 0 & 0 \\ 0 & 0 & 8.3489 \times 10^{-4} & -0.2856 \end{bmatrix}, \quad B = \begin{bmatrix} 0 & 0 \\ 2 \times 10^{-3} & 0 \\ 0 & -8 \\ 0 & 0 \end{bmatrix}$$

$$C = \begin{bmatrix} 0 & 0 & 1 & 0 \\ 0 & 0 & 0 & 1 \end{bmatrix}, \quad D = \begin{bmatrix} 0 & 0 \\ 0 & 0 \end{bmatrix}$$

### MATLAB Kodu

```matlab
clear; clc;

A = [0 1 0 0; -7200 -88 0 0; 1e6 0 0 0; 0 0 8.3489e-4 -0.2856];
B = [0 0; 2e-3 0; 0 -8; 0 0];
C = [0 0 1 0; 0 0 0 1];
D = [0 0; 0 0];

sys = ss(A, B, C, D);
```

### Ekran Görüntüleri

![MATLAB Matris Tanımlama](<Ekran Görüntüleri/1.png>)
*Şekil 1.1: Durum uzayı matrislerinin ($A, B, C, D$) ve sistemin MATLAB Command Window üzerinde tanımlanması (`Ekran Görüntüleri/1.png`).*

### Slayt İçin Özet

* Sistem, 2 giriş ($P_i, x_o$) ve 2 çıkıştan ($P_o, T$) oluşan 4. dereceden bir MIMO durum uzayı modeli olarak kuruldu.

---

## 2. Açık Çevrim (Open-Loop) Analizi

### Amaç ve Yapılanlar

Herhangi bir kontrolcü tasarlamadan önce sistemin kendi haline bırakıldığında nasıl davrandığını görmek için açık çevrim kutupları (`eig(A)`) ve basamak tepkisi (`step(sys)`) incelendi. Özdeğerler hesaplandığında sistemin tam orijinde ($s = 0$) bir kutbunun olduğu görüldü. Bu kutup nedeniyle giriş vanası açıldığında basınç ve sıcaklık sabit bir değere oturmak yerine sürekli artmakta, çıkış vanası açıldığında ise sürekli düşmektedir. Bu analiz, sistemin tek başına kararlı bir dengeye oturamayacağını ve mutlaka kapalı çevrim kontrolcüye ihtiyaç duyduğunu kanıtladı.

### Matematiksel Gösterim

Açık çevrim kutupları karakteristik denklemin kökleridir:

$$\det(sI - A) = 0 \implies s = \{0, \; -0.2856, \; -44 \pm 72.5534j\}$$

### MATLAB Kodu

```matlab
eig(A)
step(sys)
```

### Ekran Görüntüleri

![Açık Çevrim Özdeğerleri](<Ekran Görüntüleri/2.png>)
*Şekil 2.1: `eig(A)` komutu ile açık çevrim kutuplarının hesaplanması ve $s = 0$ kutbunun tespiti (`Ekran Görüntüleri/2.png`).*

![Açık Çevrim Basamak Tepkisi](<Ekran Görüntüleri/3.png>)
*Şekil 2.2: 4'lü Açık Çevrim Basamak Tepkisi (`step(sys)`). Eğriler sabit bir değere oturmayıp rampa şeklinde sonsuza gitmektedir (`Ekran Görüntüleri/3.png`).*

### Slayt İçin Özet

* Açık çevrim sistemde $s = 0$ kutbu bulunduğu için basınç ve sıcaklık kendi haline bırakıldığında kontrolsüzce artmakta veya azalmaktadır; bu nedenle kapalı çevrim kontrol şarttır.

---

## 3. Kontrol Edilebilirlik ve Kutup Yerleştirme (Pole Placement)

### Amaç ve Yapılanlar

Sisteme kutup yerleştirme uygulayabilmek için önce kontrol edilebilirlik matrisinin rankı kontrol edildi ve sistemin tam kontrol edilebilir (`rank = 4`) olduğu doğrulandı. Ardından tasarım şartları olan $M_p = \%2$ aşım ve $t_s = 6\text{ sn}$ yerleşme süresini sağlayacak 2 baskın kutup hesaplandı. Sistem 4. dereceden olduğu için kalan 2 kutup, baskın dinamikleri bozmaması amacıyla 5–10 kat kuralına göre daha sola (hızlı bölgeye: $-5$ ve $-6$) yerleştirildi.

Kutup yerleştirme sonucunda sistem artık sonsuza kaçmamakta ve 6 saniye civarında kararlı hale gelmektedir; ancak referans değer olan `1` yerine farklı bir değere oturarak kalıcı durum hatası bırakmaktadır.

### Matematiksel Gösterim

İstenen performans kriterlerinden baskın kutupların hesabı:

$$\zeta = \frac{-\ln(0.02)}{\sqrt{\pi^2 + (\ln 0.02)^2}} \approx 0.78$$

$$\sigma = \frac{4}{t_s} = \frac{4}{6} \approx 0.667, \quad \omega_d = \sigma \frac{\sqrt{1-\zeta^2}}{\zeta} \approx 0.535$$

$$s_{1,2} = -0.667 \pm 0.535j, \quad s_3 = -5, \quad s_4 = -6$$

Durum geri beslemesi kontrol kuralı:

$$u = -Kx \implies A_{\text{yeni}} = A - BK$$

### MATLAB Kodu

```matlab
% Kontrol edilebilirlik testi
rank(ctrb(A, B))

% Hedef kutuplar
p = [-0.667+0.535i, -0.667-0.535i, -5, -6];

% MIMO Kapali Cevrim
K = place(A, B, p);
A_yeni = A - B*K;
sys_cl = ss(A_yeni, B, C, D);
step(sys_cl)
```

### Ekran Görüntüleri

![Kontrol Edilebilirlik ve Kutup Yerleştirme Kodu](<Ekran Görüntüleri/4.png>)
*Şekil 3.1: `rank(ctrb(A, B)) = 4` doğrulaması ve `place` komutu ile kapalı çevrim kurulumu (`Ekran Görüntüleri/4.png`).*

![MIMO Kapalı Çevrim Basamak Tepkisi](<Ekran Görüntüleri/5.png>)
*Şekil 3.2: Kapalı Çevrim Basamak Tepkisi (`step(sys_cl)`). Sistem 6–7 saniyede kararlı hale geliyor ancak kalıcı durum hatası mevcut (`Ekran Görüntüleri/5.png`).*

![Açık ve Kapalı Çevrim Karşılaştırması](<Ekran Görüntüleri/6.png>)
*Şekil 3.3: Açık Çevrim (`step(sys)`) ve Kapalı Çevrim (`step(sys_cl)`) tepkilerinin ölçek karşılaştırması (`Ekran Görüntüleri/6.png`).*

### Slayt İçin Özet

* $M_p = \%2$ ve $t_s = 6\text{ sn}$ şartlarına göre baskın kutuplar $-0.667 \pm 0.535j$ olarak belirlendi.
* Durum geri beslemesi sistemi kararlı hale getirdi ancak kalıcı durum hatasını sıfırlayamadı.

---

## 4. Kalıcı Durum Hatasını Giderme: $\bar{N}$ (Ön Kazanç) Yöntemi

### Amaç ve Yapılanlar

Sadece durum geri beslemesi ($u = -Kx$) uygulandığında ortaya çıkan kalıcı durum hatasını gidermek için ilk yöntem olarak $\bar{N}$ (ön kazanç / ölçekleme) uygulandı. Sıcaklık durumuna doğrudan etki eden bir giriş olmadığı için, basınç kontrolüne odaklanılarak tek giriş (`B1`) ve tek çıkış (`C1`) seçildi (SISO). Referans girişi $\bar{N}$ katsayısı ile ölçeklendiğinde sistemin tam olarak hedef değer olan `1`'e oturduğu görüldü. Ancak bu yöntem model belirsizliklerine ve dış bozuculara karşı hassas olduğu için bir sonraki adımda integral etkiye geçildi.

### Matematiksel Gösterim

Ön kazançlı kontrol kuralı ve $\bar{N}$ formülü:

$$u = -K_1 x + \bar{N}r$$

$$\bar{N} = \frac{-1}{C_1 (A - B_1 K_1)^{-1} B_1}$$

### MATLAB Kodu

```matlab
% SISO (Giris: P_i, Cikis: P_o) ayrimi
B1 = B(:, 1);
C1 = [0 0 1 0];
D1 = 0;

K1 = place(A, B1, p);
A_yeni1 = A - B1*K1;

% Nbar hesabi
Nbar = -1 / (C1 * inv(A_yeni1) * B1);

sys_cl1 = ss(A_yeni1, B1, C1, D1);
sys_nbar = ss(A_yeni1, B1*Nbar, C1, D1);

step(sys_cl1, sys_nbar)
legend('Nbar Olmadan', 'Nbar ile')
```

### Ekran Görüntüleri

![SISO ve Nbar Hesabı Kodu](<Ekran Görüntüleri/7.png>)
*Şekil 4.1: SISO basınç modelinin ayrılması ve $\bar{N}$ ön kazancının MATLAB üzerinde hesaplanması (`Ekran Görüntüleri/7.png`).*

![Nbar Öncesi ve Sonrası Kıyaslama](<Ekran Görüntüleri/8.png>)
*Şekil 4.2: Kıyaslamalı Grafik 1 — $\bar{N}$ Öncesi vs. Sonrası (`step(sys_cl1, sys_nbar)`). Mavi eğri ~26'ya oturarak büyük kalıcı durum hatası bırakırken, turuncu $\bar{N}$ eğrisi tam `1` hedefine oturmaktadır (`Ekran Görüntüleri/8.png`).*

### Slayt İçin Özet

* SISO basınç modelinde $\bar{N}$ ölçeklemesi ile kalıcı durum hatası sıfırlandı ve çıkış tam `1` değerine oturtuldu.

---

## 5. İntegral Etki (Genişletilmiş $5\times 5$ Sistem)

### Amaç ve Yapılanlar

Dış bozuculara (örneğin tank kaçağı) ve model hatalarına karşı kalıcı durum hatasını kesin olarak sıfırlamak için sisteme integral etki eklendi. Hatanın integrali ($\dot{x}_i = r - y$) sisteme 5. bir durum değişkeni olarak dahil edildi ve matrisler $5\times 5$ boyutuna genişletildi (`A_aug`, `B_aug`). Yeni sistemin kontrol edilebilirliği (`rank = 5`) doğrulandıktan sonra 5 kutup yerleştirildi.

Sonuç grafiği incelendiğinde sistemin tam `1`'e oturduğu görüldü; ancak kutupları $\%2$ aşım için seçmemize rağmen **yaklaşık $\%68$ aşım (`1.68`)** oluştuğu fark edildi.

### Matematiksel Gösterim

Genişletilmiş (augmented) sistem matrisleri:

$$A_{\text{aug}} = \begin{bmatrix} A & \mathbf{0}_{4\times 1} \\ -C_1 & 0 \end{bmatrix}, \quad B_{\text{aug}} = \begin{bmatrix} B_1 \\ 0 \end{bmatrix}, \quad B_{\text{ref}} = \begin{bmatrix} \mathbf{0}_{4\times 1} \\ 1 \end{bmatrix}$$

### MATLAB Kodu

```matlab
A_aug = [A, zeros(4,1); -C1, 0];
B_aug = [B1; 0];
rank(ctrb(A_aug, B_aug))

p_aug = [-0.667+0.535i, -0.667-0.535i, -5, -6, -7];
K_aug = place(A_aug, B_aug, p_aug);

A_int = A_aug - B_aug * K_aug;
B_ref = [zeros(4,1); 1];
C_int = [C1, 0];

sys_int = ss(A_int, B_ref, C_int, D1);
step(sys_nbar, sys_int)
legend('Nbar', 'Integral Etki')
```

### Ekran Görüntüleri

![Genişletilmiş Sistem ve İntegral Etki Kodu](<Ekran Görüntüleri/9.png>)
*Şekil 5.1: Genişletilmiş $5\times 5$ sistemin kurulması, kontrol edilebilirlik testi (`rank = 5`) ve `K_aug` hesabı (`Ekran Görüntüleri/9.png`).*

![Nbar ve İntegral Etki Kıyaslaması](<Ekran Görüntüleri/10.png>)
*Şekil 5.2: Kıyaslamalı Grafik 2 — $\bar{N}$ vs. İntegral Etki (`step(sys_nbar, sys_int)`). Her iki sistem de `1`'e oturuyor ancak ~%68 gibi yüksek bir aşım gözlemleniyor (`Ekran Görüntüleri/10.png`).*

### Slayt İçin Özet

* Sisteme 5. durum olarak hata integrali eklenerek bozuculara dayanıklı sıfır kalıcı durum hatası sağlandı.
* Ancak beklenen %2 aşım yerine ~%68 aşım gözlemlendi.

---

## 6. Aşım Problemi ve Kutup-Sıfır İptali (Pole-Zero Cancellation)

### Amaç ve Yapılanlar

Beklenen $\%2$ aşım yerine $\%68$ aşım çıkmasının sebebi araştırıldığında, sistemin sıcaklık dinamiğinden kaynaklanan **$s = -0.2856$ noktasında bir sıfıra (zero)** sahip olduğu tespit edildi. Durum geri beslemesi sadece kutupları taşıyıp sıfırlara dokunamadığı için, orijine baskın kutuplardan daha yakın olan bu sıfır sisteme yüksek bir başlangıç ivmesi vererek aşımı büyütmektedir.

Bu sıfır sol yarı düzlemde (kararlı bölgede) olduğu için, çözüm olarak **Kutup-Sıfır İptali** uygulandı. Genişletilmiş sistemdeki 5. kutup (`-7`) yerine tam sıfırın bulunduğu `-0.2856` noktasına bir kutup yerleştirildi. Böylece transfer fonksiyonunun pay ve paydasındaki $(s + 0.2856)$ terimleri birbirini götürdü ve sistem doğrudan hedeflediğimiz **$\%1.93$ aşım ve $4.62\text{ sn}$ yerleşme süresi** değerlerine ulaşarak tüm tasarım şartlarını sağladı.

### Matematiksel Gösterim

Sıfırın tespiti ve iptal stratejisi:

$$z_1 = -0.2856 \implies p_{\text{iptal}} = \{-0.667 \pm 0.535j, \; \mathbf{-0.2856}, \; -5, \; -6\}$$

### MATLAB Kodu

```matlab
% Sistemin sifirini dogrulama
tzero(sys_int)

% Kutup-Sifir iptali ile yeni kutup yerlestirme
p_iptal = [-0.667+0.535i, -0.667-0.535i, -0.2856, -5, -6];
K_iptal = place(A_aug, B_aug, p_iptal);

A_int2 = A_aug - B_aug * K_iptal;
sys_int2 = ss(A_int2, B_ref, C_int, D1);

step(sys_int, sys_int2)
legend('Eski (%68 Asim)', 'Kutup-Sifir Iptali (%2 Asim)')

% Sayisal performans dogrulamasi
stepinfo(sys_int2)
```

### Ekran Görüntüleri

![Sıfır Tespiti ve Kutup-Sıfır İptali Kodu](<Ekran Görüntüleri/11.png>)
*Şekil 6.1: `tzero(sys_int)` ile $-0.2856$ sıfırının doğrulanması ve kutup-sıfır iptali kodları (`Ekran Görüntüleri/11.png`).*

![Final Sistem stepinfo Çıktısı](<Ekran Görüntüleri/12Extra.png>)
*Şekil 6.2: `stepinfo(sys_int2)` sayısal doğrulama çıktısı — Aşım: %1.93, Yerleşme Süresi: 4.62 sn, Yükselme Süresi: 2.87 sn (`Ekran Görüntüleri/12Extra.png`).*

![İptal Öncesi ve Sonrası Kıyaslama](<Ekran Görüntüleri/12.png>)
*Şekil 6.3: Kıyaslamalı Grafik 3 — İptal Öncesi vs. Sonrası (`step(sys_int, sys_int2)`). Aşım %68'den %1.93'e inmiştir (`Ekran Görüntüleri/12.png`).*

### Slayt İçin Özet

* Yüksek aşımın nedeni olan $s = -0.2856$ sıfırı, aynı noktaya kutup yerleştirilerek (kutup-sıfır iptali) elimine edildi.
* Tasarım hedefleri olan $M_p \le \%2$ (**%1.93**), $t_s \approx 6\text{ sn}$ (**4.62 sn**) ve $e_{ss} = 0$ kriterlerinin tamamı sağlandı.

---

## 7. Genel Karşılaştırma ve Final Özeti

### Amaç ve Yapılanlar

Raporun sonuç bölümü ve sunumun kapanış slaytı için, SISO basınç kontrolünde uygulanan üç temel aşamanın ($\bar{N}$ ölçeklemesi, standart İntegral Etki ve Kutup-Sıfır İptalli İntegral Etki) tek bir grafik ve özet tablo üzerinde kıyaslanması sağlandı. Bu görsel, tasarım sürecindeki iyileşmeyi tek bakışta göstermektedir.

### MATLAB Kodu

```matlab
% Uc asamayi tek grafikte kiyaslama
figure;
step(sys_nbar, sys_int, sys_int2)
grid on
title('Kontrolcu Tasarim Asamalarinin Karsilastirmasi')
legend('Nbar (On Kazanc)', 'Standart Integral Etki', 'Kutup-Sifir Iptalli Integral (Final)')
```

### Ekran Görüntüleri

![Final Karşılaştırma Grafiği](<Ekran Görüntüleri/13.png>)
*Şekil 7.1: Final Kıyaslamalı Grafik — $\bar{N}$, Standart İntegral Etki ve Kutup-Sıfır İptalli Final İntegral Kontrolcü tepkilerinin karşılaştırılması (`Ekran Görüntüleri/13.png`).*

### Performans Karşılaştırma Tablosu (Rapor ve Slayt İçin)

| Kontrol Yöntemi | Maksimum Aşım ($M_p$) | Yerleşme Süresi ($t_s$) | Kalıcı Durum Hatası ($e_{ss}$) | Hedef Sağlandı mı? |
| :--- | :---: | :---: | :---: | :---: |
| **Açık Çevrim (Open-Loop)** | $\infty$ (Kararsız) | $\infty$ | $\infty$ | Hayır |
| **Sadece Kutup Yerleştirme (`sys_cl1`)** | ~%68 | ~6 sn | Yüksek (~25) | Hayır |
| **$\bar{N}$ (Ön Kazanç)** | ~%68 | ~6 sn | $0$ | Kısmen (Aşım yüksek) |
| **Standart İntegral Etki** | ~%68 | ~6 sn | $0$ | Kısmen (Aşım yüksek) |
| **Kutup-Sıfır İptalli İntegral (Final)** | **%1.93** | **4.62 sn** | **$0$** | **Evet** |