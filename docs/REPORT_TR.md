# EurocodeFunctions_V05 → C# dönüşüm ve doğrulama raporu

Tarih: 26 Ağustos 2026

## Sonuç

Kaynak ilişkisi doğrulandı ve `EurocodeFunctions_V05/V02` dalındaki mevcut `Main.py` yürütme yolu bağımsız bir C# uygulamasına taşındı.

- Eski proje gerçekten kendi içine kopyalanmış pyCUFSM kodunu çağırıyor.
- pyCUFSM, kendi README’sinde MATLAB CUFSM’nin Python portu olduğunu açıkça belirtiyor.
- C# uygulaması Python, MATLAB, pyCUFSM veya üç kaynak depodan hiçbirini çalışma anında çağırmıyor.
- 47 kesit düğümü, 13 kesit özelliği, 94 düğüm-gerilme değeri, 148 imza-eğrisi noktası ve 1.480 özdeğer otomatik olarak karşılaştırıldı.
- Test sonucu `PASS`; dördü de aynı kritik dalga boylarında bulunan modlar mühendislik hassasiyetinde örtüşüyor.

Bit düzeyinde aynı kayan nokta sayıları elde edilmedi. En büyük bağıl fark, ilk 10 modun tamamında **5.029×10⁻⁵ = %0.005029** oldu. Bunun nedeni, Python/SciPy ile C#/Math.NET’in farklı genelleştirilmiş özdeğer yolları ve özellikle 300 inç civarında kötü koşullu hale gelen matrislerdir. Fark %0.01 doğrulama toleransının yarısıdır; eğriler görsel olarak üst üste gelir ve kritik mod sınıflandırmasını/dalga boyunu değiştirmez.

## 1. Kaynak ve bağımlılık zinciri

İncelenen kopyalar:

| Kaynak | Dal / commit |
|---|---|
| [CagatayAlica/EurocodeFunctions_V05](https://github.com/CagatayAlica/EurocodeFunctions_V05) | `V02`, `b045bdb` |
| [brookshsmith/pyCUFSM](https://github.com/brookshsmith/pyCUFSM) | `master`, `955fcc9` |
| [thinwalled/cufsm-git](https://github.com/thinwalled/cufsm-git) | `main`, `d16e281` |

Gerçek çağrı yolu:

```text
Main.py
  → FSA/Program/Runner.py
  → FSA/Program/Organizer.py
  → FSA/Program/BucklingAnalysis.py
  → FSA/pycufsm/fsm.py::strip
  → FSA/pycufsm/analysis_p.py
```

`BucklingAnalysis.py`, `strip` ve `stress_gen` fonksiyonlarını doğrudan `FSA.pycufsm` paketinden içe aktarıyor. Gömülü `_version.py` kendisini `0.1.3` olarak tanımlıyor; ancak bu klasör temiz bir pyCUFSM `v0.1.3` etiketi değil. Paket öneki normalleştirildiğinde 11 gömülü modülün her biri pyCUFSM geçmişindeki gerçek commitlerle birebir eşleşiyor; eşleşmeler 2023–2024 tarihleri arasında ve bazıları `v0.1.3` sonrasına ait. Dolayısıyla doğru tanım, “yerel içe-aktarım adları değiştirilmiş, sürüm dosyası güncellenmemiş pyCUFSM tarihsel anlık görüntüsü”dür.

Python–MATLAB karşılığı da hem kaynak yorumları hem fonksiyon yapısı üzerinden doğrulandı:

| Python | MATLAB CUFSM |
|---|---|
| `fsm.strip` | `analysis/stripmain.m` |
| `analysis_p.k_kg_local` | `analysis/klocal.m` + `analysis/kglocal.m` |
| `analysis_p.trans` | `analysis/trans.m` |
| `analysis_p.assemble` | `analysis/assemble.m` |
| `analysis_p.elem_prop` | `analysis/elemprop.m` |
| `preprocess.stress_gen` | `analysis/stresgen.m` |
| `analysis_p.bc_i1_5` | `analysis/BC_I1_5.m` |

Makine tarafından üretilen köken kanıtı `artifacts/comparison/provenance_check.json` dosyasındadır.

## 2. Python referansının yeniden üretilmesi

`Main.py` önce değiştirilmeden çalıştırıldı. Yeni NumPy 2.5.2 ile gömülü eski kod şu hatada durdu:

```text
TypeError: only 0-dimensional arrays can be converted to Python scalars
```

Sebep `analysis_p.py` içindeki eski `int(np_array.reshape(1))` kullanımının NumPy 2.x’te kaldırılmasıdır. Kaynak kodu yamamak yerine tarihsel davranışı korumak için izole ortam şu sürümlere sabitlendi:

- Python 3.12.13
- NumPy 1.26.4
- SciPy 1.11.4
- Matplotlib 3.8.4
- mplcursors 0.5.3

Bu ortamda özgün `Main.py` başarıyla çalıştı. Ardından `validation/export_python_reference.py`, aynı sınıfları ve aynı çözüm yolunu kullanarak tam eğrileri, ilk 10 modu, düğüm gerilmelerini, CSV/JSON verisini ve iki grafiği kaydetti.

## 3. C# uygulamasının kapsamı ve yapısı

Taşınan güncel `Main.py` davranışı:

- 47 düğümlü, dört kıvrımlı C-kesit geometrisi,
- brüt alan, ağırlık merkezi, atalet, burulma, çarpılma ve kayma merkezi özellikleri,
- saf eksenel basınç ve güçlü eksen bükülmesi için düğüm gerilmeleri,
- S–S sınır koşulu ve tek boyuna terim (`m=1`),
- 74 yarım dalga boyu,
- elastik ve geometrik rijitlik matrislerinin kurulması,
- her boyda ilk 10 pozitif özdeğer,
- yerel/distorsiyonel minimum bulma sezgisi,
- JSON, CSV ve bağımsız SVG grafik çıktıları.

Ana dosyalar:

| Dosya | Görev |
|---|---|
| `src/Cufsm.Core/CSectionFactory.cs` | Kesit geometrisi ve brüt özellikler |
| `src/Cufsm.Core/FiniteStripModelBuilder.cs` | Birim dönüşümü ve gerilme üretimi |
| `src/Cufsm.Core/FiniteStripSolver.cs` | CUFSM sonlu şerit matrisleri |
| `src/Cufsm.Core/GeneralizedEigenSolver.cs` | Dengelenmiş özdeğer çözümü |
| `src/Cufsm.Core/CurveFeatures.cs` | Minimum/maksimum seçimi |
| `src/Cufsm.Cli` | Parametreli çalıştırma, JSON/CSV/SVG üretimi |
| `tests/Cufsm.Tests` | Python referansına karşı regresyon testi |

Çalışma zamanı bağımlılığı yalnızca MIT lisanslı Math.NET Numerics 5.0.0’dır; tek dosyalı yayına gömülür. Sonlu şerit denklemleri MIT lisanslı MATLAB CUFSM kaynağından uygulanmıştır. LGPL-3.0 pyCUFSM yalnızca doğrulama referansı üretmek için kullanılır ve C# uygulamasına bağlanmaz.

## 4. Sayısal karşılaştırma

Girdi, özgün `Main.py` ile aynıdır:

- S350, `fy = 350 MPa`, `fu = 420 MPa`,
- C 140×45×10×1.2 mm,
- iç yarıçap 2.5 mm,
- 270° yönelim,
- CUFSM çözümünde özgün kodla aynı `E = 29,500 ksi`, `ν = 0.3`.

Toplu sonuç:

| Kontrol | Adet | En büyük fark | Sonuç |
|---|---:|---:|:---:|
| Kesit koordinatı | 94 sayı | 2.842×10⁻¹⁴ mm | PASS |
| Kesit özelliği | 13 | 5.960×10⁻⁸ mutlak (Cw’de 2.32×10⁻¹⁶ bağıl) | PASS |
| Eksenel düğüm gerilmesi | 47 | 8.922×10⁻¹⁵ bağıl | PASS |
| Bükülme düğüm gerilmesi | 47 | 8.922×10⁻¹⁵ bağıl | PASS |
| Eksenel imza eğrisi | 74 | 3.377×10⁻⁵ bağıl (%0.003377) | PASS |
| Bükülme imza eğrisi | 74 | 4.147×10⁻⁵ bağıl (%0.004147) | PASS |
| Her boydaki ilk 10 mod | 1.480 | 5.029×10⁻⁵ bağıl (%0.005029) | PASS |
| Kritik mod adı ve dalga boyu | 4 | aynı ayrık nokta | PASS |

Kritik değerler:

| Yükleme | Mod | Dalga boyu | Python faktör | C# faktör | C# kritik gerilme |
|---|---|---:|---:|---:|---:|
| Eksenel | Yerel | 107.950 mm | 0.225352617121 | 0.225352617135 | 78.873416 MPa |
| Eksenel | Distorsiyonel | 317.500 mm | 0.357701298608 | 0.357701298523 | 125.195454 MPa |
| Bükülme | Yerel | 38.100 mm | 4.517565774688 | 4.517565774728 | 1581.148021 MPa |
| Bükülme | Distorsiyonel | 355.600 mm | 1.313058049828 | 1.313058054214 | 459.570319 MPa |

Python ve C# eğrilerinin üst üste bindirilmiş grafikleri `artifacts/comparison/comparison_axial.png` ve `comparison_bending.png` dosyalarındadır. Nokta bazlı farklar `curve_point_comparison.csv`, toplu ölçüler `comparison_summary.json` içindedir.

## 5. Bağımsız çalışma kanıtı

`scripts/publish.sh`, macOS arm64 için kendinden bağımsız tek dosya üretir:

```text
publish/osx-arm64/Cufsm.Cli
```

Yayınlanan dosya geçici, boş bir klasöre kopyalanarak kaynak depoların dışında çalıştırılmış ve aynı dört kritik sonucu üretmiştir. Bu koşulda Python, MATLAB, pyCUFSM ve üç Git deposu erişilebilir çalışma girdisi değildir.

Doğrulanan çalıştırılabilir dosyanın SHA-256 özeti:

```text
88595cfdd142e47711c30f015f1ba33eb1260603005a2119ffd6316900a9f420  Cufsm.Cli
52b29c000e50595c297b5b52d3c7ff4bca08d5fda26cb643a3b384ec17dffc9c  CufsmSharp-v1.0.0-osx-arm64.zip
```

ZIP paketi uygulamaya ek olarak İngilizce/Türkçe README dosyalarını, proje MIT lisansını, üçüncü taraf bildirimlerini ve CUFSM/Math.NET lisans metinlerini içerir.

## 6. Sınırlar

Bu teslim, V02 dalındaki güncel `Main.py` tarafından gerçekten yürütülen yolu taşır. Depoda bulunan ancak bu ana akışta çağrılmayan aşağıdaki özellikler henüz C# kapsamında değildir:

- Eurocode etkin kesit ve direnç raporları,
- U ve Omega kesit üreticileri,
- yaylar ve kullanıcı kısıtları,
- S–S dışındaki genel sınır koşulları,
- cFSM modal kısıtlama/sınıflandırma tabanları,
- mod şekli görselleştirmesi.

Sonuçlar elastik burkulma hesabıdır. Üretim tasarımında kullanılmadan önce bağımsız mühendislik kontrolü ve ilgili standarda göre tasarım doğrulaması yapılmalıdır.
