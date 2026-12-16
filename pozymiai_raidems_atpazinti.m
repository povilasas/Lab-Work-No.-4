function pozymiai = pozymiai_raidems_atpazinti(pavadinimas, pvz_eiluciu_sk)
%% pozymiai = pozymiai_raidems_atpazinti(pavadinimas, pvz_eiluciu_sk)
% Features = pozymiai_raidems_atpazinti(image_file_name, Number_of_symbol_lines)
% Pavyzdys: pozymiai = pozymiai_raidems_atpazinti('mokymui_skaiciai.png', 5);
% Grazina 35 pozymius (7x5 langeliu sviesumas) kiekvienam vaizdo simboliui.
% Pakeitimai, palyginus su sablonu: veikia ir su pilkais (ne RGB) vaizdais,
% aiskus klaidos pranesimas, jei objektu skaicius nesidalija is eiluciu skaiciaus.

V = imread(pavadinimas);
figure(12), imshow(V)

%% Segmentavimas | Segmentation
if size(V,3) == 3
    V_pustonis = rgb2gray(V);
else
    V_pustonis = V;                              % vaizdas jau pilkas
end
slenkstis = graythresh(V_pustonis);
V_dvejetainis = im2bw(V_pustonis, slenkstis);
figure(1), imshow(V_dvejetainis)

V_konturais = edge(uint8(V_dvejetainis));
figure(2), imshow(V_konturais)

se = strel('square', 7);                         % strukturinis elementas
V_uzpildyti = imdilate(V_konturais, se);
figure(3), imshow(V_uzpildyti)

V_vientisi = imfill(V_uzpildyti, 'holes');
figure(4), imshow(V_vientisi)

[O_suzymeti, Skaicius] = bwlabel(V_vientisi);
if mod(Skaicius, pvz_eiluciu_sk) ~= 0
    error(['Vaizde "%s" rasta %d objektu - tai nesidalija is %d eiluciu. ' ...
           'Patikrinkite figure(4): skaitmenys neturi liestis ir neturi skilti i dalis.'], ...
           pavadinimas, Skaicius, pvz_eiluciu_sk);
end

O_pozymiai = regionprops(O_suzymeti);
O_ribos = [O_pozymiai.BoundingBox];
O_ribos = reshape(O_ribos, [4 Skaicius]);
O_centras = [O_pozymiai.Centroid];
O_centras = reshape(O_centras, [2 Skaicius]);
O_centras = O_centras';
O_centras(:,3) = 1:Skaicius;
% rusiuojama pagal y koordinate (eilutes), po to kiekvienoje eiluteje pagal objekto nr. (is kaires i desine)
O_centras = sortrows(O_centras, 2);
raidziu_sk = Skaicius/pvz_eiluciu_sk;
for k = 1:pvz_eiluciu_sk
    O_centras((k-1)*raidziu_sk+1:k*raidziu_sk,:) = ...
        sortrows(O_centras((k-1)*raidziu_sk+1:k*raidziu_sk,:), 3);
end
for k = 1:Skaicius
    objektai{k} = imcrop(V_dvejetainis, O_ribos(:, O_centras(k,3)));
end
figure(5),
for k = 1:Skaicius
    subplot(pvz_eiluciu_sk, raidziu_sk, k), imshow(objektai{k})
end

%% Baltu krastu nukirpimas | Remove white borders
for k = 1:Skaicius
    V_fragmentas = objektai{k};
    [aukstis, plotis] = size(V_fragmentas);
    stulpeliu_sumos = sum(V_fragmentas, 1);
    V_fragmentas(:, stulpeliu_sumos == aukstis) = [];
    [aukstis, plotis] = size(V_fragmentas);
    eiluciu_sumos = sum(V_fragmentas, 2);
    V_fragmentas(eiluciu_sumos == plotis, :) = [];
    objektai{k} = V_fragmentas;
end
figure(6),
for k = 1:Skaicius
    subplot(pvz_eiluciu_sk, raidziu_sk, k), imshow(objektai{k})
end

%% 35 pozymiai: 70x50 vaizdas padalinamas i 7x5 langelius po 10x10
for k = 1:Skaicius
    V_fragmentas = objektai{k};
    V_fragmentas_7050 = imresize(V_fragmentas, [70, 50]);
    Vid_sviesumas = zeros(35, 1);
    for m = 1:7
        for n = 1:5
            langelis = V_fragmentas_7050((m*10-9:m*10), (n*10-9:n*10));
            Vid_sviesumas((m-1)*5+n) = sum(langelis(:));
        end
    end
    % 0 - baltas langelis, 1 - visiskai juodas langelis
    Vid_sviesumas = (100 - Vid_sviesumas)/100;
    pozymiai{k} = Vid_sviesumas;
end
