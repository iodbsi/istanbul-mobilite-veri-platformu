# 0001 Mimari: batch, streaming ve tablo formatı

Durum: Önerildi
Tarih: 23 Kasım 2026

## Bağlam

Aylık rapor ve güncel durak yoğunluğu raporu gerekiyor.
<!-- Kararı gerektiren durum: kaynaklar, tüketiciler, gecikme ihtiyaçları ve kısıtlar. -->

## Karar
Aylık raporu batch, durak verisini streaming işleyeceğiz. Verileri Iceberg de tutacağız.
<!-- Seçilen yol, tek cümleyle: batch ve streaming bileşenleri, tablo formatı ve katalog. -->

## Gerekçe

<!-- Ölçülebilir ihtiyaçlar ve elenen seçenekler. -->
Durak raporu en fazla 5 dakika gecikmeli olmalı. aylık rapor için batch yeterlidir.
## Sonuçlar

<!-- Kararın getirdiği iş, maliyet ve risk. -->
Rapor güncel olur ve veriyi sürekli takip etmemiz gerekir.