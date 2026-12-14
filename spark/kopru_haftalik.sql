-- Oturum 6 | Ödev: bir hafta önceyle karşılaştırma
-- Bu dosyayı siz dolduruyorsunuz. Çalıştırma, terminalde depo kökünden:
--   bash oturumlar/06/spark.sh -f spark/kopru_haftalik.sql
-- Dosya kendi başına çalışır: ikinci kez çalıştığında aynı tabloyu verir.

-- Adım 1. lake.gold.kopru_haftalik tablosu
-- Kaynak: lake.gold.kopru_saatlik. Her köprü, gün ve saat için bir satır. Kolonlar:
--   kopru, tarih, saat, ort_arac  kaynak tablodaki gibi
--   gecen_hafta                   aynı köprüde, 7 gün önce, aynı saatteki ort_arac
--   fark                          ort_arac - gecen_hafta, bir ondalıkla
-- 7 gün önceki satırı olmayan satırlar tabloya girmez.

CREATE OR REPLACE TABLE lake.gold.kopru_haftalik
USING iceberg
AS
SELECT b.kopru, b.tarih, b.saat, b.ort_arac,
       g.ort_arac AS gecen_hafta,
       round(b.ort_arac - g.ort_arac, 1) AS fark
FROM lake.gold.kopru_saatlik b
JOIN lake.gold.kopru_saatlik g
  ON b.kopru = g.kopru
 AND b.saat = g.saat
 AND g.tarih = date_sub(b.tarih, 7);

-- Adım 2. Bakım ekibinin sorusu: gece 03.00'te trafiği haftadan haftaya en çok oynayan köprü
-- Her köprü için saat 3 satırlarında fark'ın mutlak değerinin ortalaması (abs), büyükten küçüğe.

SELECT kopru, round(avg(abs(fark)), 1) AS ort_oynama
FROM lake.gold.kopru_haftalik
WHERE saat = 3
GROUP BY kopru
ORDER BY ort_oynama DESC;

-- Performans notu. Her sorunun altındaki Cevap satırını doldurun; satırlar -- ile başlar.
-- 1. Spark Adım 1'deki join için hangi stratejiyi seçti? Planın hangi satırında gördünüz, neden bu stratejiyi seçti?
-- Cevap: Broadcast join. EXPLAIN planında "BroadcastHashJoin [kopru, saat, date_sub(tarih, 7)], [kopru, saat, tarih], Inner, BuildRight"
-- ve altında "BroadcastExchange" satırı var. Join'in iki tarafı da lake.gold.kopru_saatlik; tablo tek dosya, 206,7 KB.
-- Bu boyut Spark'ın broadcast eşiğinin (spark.sql.autoBroadcastJoinThreshold, varsayılan 10 MB) çok altında olduğu için
-- Spark sağ tarafı (g) her göreve kopyaladı; iki tarafı shuffle edip sıralayan sort-merge join'e gerek kalmadı.
-- 2. lake.gold.kopru_haftalik kaç dosyadan oluşuyor? Bu tabloya partition ekler miydiniz? Neden?
-- Cevap: 1 dosya, 259,9 KB (37.226 satır). Partition eklemezdim. Partition her parçada yüzlerce MB veri olduğunda kazandırır;
-- Iceberg bir dosyayı 512 MB'a kadar doldurur. Uygulama 4'te 207 KB'lık kopru_saatlik tablosunu tarihe göre bölmek
-- 343 küçük dosya (ortalama 3 KB) üretti ve yıllık sorguyu 0,5 sn'den 1,8 sn'ye yavaşlattı. Bu tablo da tek dosyaya sığıyor;
-- partition yalnızca küçük dosya sorunu yaratır.
-- 3. Adım 2'nin sonucuna göre bakım ekibi geçen haftanın gece trafiğine hangi köprüde en az güvenebilir?
-- Cevap: Yavuz Sultan Selim Köprüsü. Gece 03.00'te trafiği haftadan haftaya ortalama 13,1 araç oynuyor; ikinci sıradaki
-- Haliç Köprüsü'nün (7,2) neredeyse iki katı. En kararlı köprü Galata (4,5); geçen haftanın gece trafiğine en çok orada güvenilebilir.
