# Son Cin

[English](README-en.md)

Macromedia Director ile geliştirilmiş, Varta için yapılan platform oyunu [Varta Son Cin](https://archive.org/details/varta-son-cin)'in Haxe/OpenFL uyarlaması. Küçük kuzenlerim benim küçükken oynadığım oyunları oynayabilsin diye üzerinde çalıştığım bir proje. Yaklaşık 3-4 sene önce orjinal oyun dosyalarından çizimleri, sesleri, videoları ve Lingo kodunu elde etmenin yolunu bulmuştum ancak Lingo koduyla uğraşmak veya Windows XP sanal makinesinde Director ile çalışmak çok zahmetli olduğu için "ScummVM desteği gelince bakarız artık" diyordum. LLM'ler çocukluğumda oynadığım pek bilinmeyen oyunları tekrar oynanır hale getirmek için güzel bahane oldu.

Windows x64'te ve güncel web tarayıcılarında Director veya QuickTime gerektirmeden çalışır. Teknik olarak macOS ve Linux ile de çalışması lazım ancak test etmeye fırsatım olmadı.

NOT: Oyun (henüz) orjinali ile birebir aynı değil. Lingo kodundan Director'ün yaptığı her şeyi çıkarmak mümkün değil, dolayısıyla biraz playtest ile çözülecek bir durum. Vakit oldukça güncellemeye çalışacağım.

Eğer oyunun orjinal yapımcıları bu projeyi silmemi isterse sileceğim, iletişime geçseniz yeter. Kar elde amacıyla yapılan bir proje değil.

## Nasıl oynanır?

Adalar, Sarayburnu, Surlar, Galata, Çamlıca, Levent ve Taksim olmak üzere İstanbul'un yedi bölgesinde direkten direğe atlayarak ilerleyin. Uyarlama, özgün Türkçe menüleri, parkurları, müzikleri ve ara videoları içerir. Her iki zorluk seviyesi, kayıtlı oyuncu profilleri ve en iyi 10 skor listesi de oyunda yer alır.

Oyuna başlamak veya kaldığınız yerden devam etmek için **Başlat**, ardından **Oyna** seçeneğini seçin. **Yeni Oyun** etkin profilin ilerlemesini sıfırlar. Açılış videosunu yeniden izlemek için **Jenerik** seçeneğini seçin.

| Tuş | İşlev |
| --- | --- |
| ↑, ←, ↓ | Tuşu bırakınca zıplarsınız. Hamlenin ne zaman kabul edileceğini animasyon belirler. Adalar'da yanan oklar hangi yönlere zıplayabileceğinizi gösterir. |
| Boşluk | Kalkan kullanır. |
| P | Oyunu duraklatır. |
| S | Müziği açar veya kapatır. |
| Esc | Çıkış onayı penceresini açar. |

Açılış videosunu geçmek için ekrana tıklayın ya da **Esc** veya **Enter** tuşuna basın. **Uzman** seviyesinde kalan canlar bir sonraki bölgeye aktarılır. Taksim'i yeterli toplam puanla bitirirseniz en iyi 10 skor listesine girersiniz.

## Kodu derleme ve çalıştırma

Bunun için [İngilizce README-en.md](README-en.md) dosyasını okumanız gerek, kodu Lingo'dan Haxe'a LLM yardımı ile çevirdiğim için her şey zaten ingilizce.
