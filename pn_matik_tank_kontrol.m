%% Pnomatik Gaz Tanki Kontrolu
% Durum uzayi modeli, acik cevrim analizi, kutup yerlestirme, Nbar (on kazanc),
% integral etki ve kutup-sifir iptali. Rapor ve sunum kaynak dosyasi:
% pn_matik_tank_kontrol_rapor_ve_sunum_kaynak_dosyas.md

%% 1. Sistemin Fiziksel Tanimi ve Durum Uzayi Modeli
clear; clc;

A = [0 1 0 0; -7200 -88 0 0; 1e6 0 0 0; 0 0 8.3489e-4 -0.2856];
B = [0 0; 2e-3 0; 0 -8; 0 0];
C = [0 0 1 0; 0 0 0 1];
D = [0 0; 0 0];

sys = ss(A, B, C, D);

%% 2. Acik Cevrim (Open-Loop) Analizi
eig(A)
figure;
step(sys)

%% 3. Kontrol Edilebilirlik ve Kutup Yerlestirme (Pole Placement)
% Kontrol edilebilirlik testi
rank(ctrb(A, B))

% Hedef kutuplar
p = [-0.667+0.535i, -0.667-0.535i, -5, -6];

% MIMO Kapali Cevrim
K = place(A, B, p);
A_yeni = A - B*K;
sys_cl = ss(A_yeni, B, C, D);
figure;
step(sys_cl)

% Acik ve kapali cevrim olcek karsilastirmasi
figure;
step(sys, sys_cl)

%% 4. Kalici Durum Hatasini Giderme: Nbar (On Kazanc) Yontemi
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

figure;
step(sys_cl1, sys_nbar)
legend('Nbar Olmadan', 'Nbar ile')

%% 5. Integral Etki (Genisletilmis 5x5 Sistem)
A_aug = [A, zeros(4,1); -C1, 0];
B_aug = [B1; 0];
rank(ctrb(A_aug, B_aug))

p_aug = [-0.667+0.535i, -0.667-0.535i, -5, -6, -7];
K_aug = place(A_aug, B_aug, p_aug);

A_int = A_aug - B_aug * K_aug;
B_ref = [zeros(4,1); 1];
C_int = [C1, 0];

sys_int = ss(A_int, B_ref, C_int, D1);
figure;
step(sys_nbar, sys_int)
legend('Nbar', 'Integral Etki')

%% 6. Asim Problemi ve Kutup-Sifir Iptali (Pole-Zero Cancellation)
% Sistemin sifirini dogrulama
tzero(sys_int)

% Kutup-Sifir iptali ile yeni kutup yerlestirme
p_iptal = [-0.667+0.535i, -0.667-0.535i, -0.2856, -5, -6];
K_iptal = place(A_aug, B_aug, p_iptal);

A_int2 = A_aug - B_aug * K_iptal;
sys_int2 = ss(A_int2, B_ref, C_int, D1);

figure;
step(sys_int, sys_int2)
legend('Eski (%68 Asim)', 'Kutup-Sifir Iptali (%2 Asim)')

% Sayisal performans dogrulamasi
stepinfo(sys_int2)

%% 7. Genel Karsilastirma ve Final Ozeti
% Uc asamayi tek grafikte kiyaslama
figure;
step(sys_nbar, sys_int, sys_int2)
grid on
title('Kontrolcu Tasarim Asamalarinin Karsilastirmasi')
legend('Nbar (On Kazanc)', 'Standart Integral Etki', 'Kutup-Sifir Iptalli Integral (Final)')
