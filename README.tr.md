# CufsmSharp

[![CI](https://github.com/BizimGri/CufsmSharp/actions/workflows/ci.yml/badge.svg)](https://github.com/BizimGri/CufsmSharp/actions/workflows/ci.yml)
[![Lisans: MIT](https://img.shields.io/badge/Lisans-MIT-yellow.svg)](LICENSE)

[`EurocodeFunctions_V05/V02/Main.py`](https://github.com/CagatayAlica/EurocodeFunctions_V05) içindeki elastik sonlu şerit imza-eğrisi akışının bağımsız C# uygulamasıdır. Eski Python örneğindeki kıvrımlı C kesitini eksenel basınç ve güçlü eksen bükülmesi altında çözer; çalışma anında Python, MATLAB, pyCUFSM veya kaynak depolara ihtiyaç duymaz.

English documentation: [README.md](README.md).

> [!IMPORTANT]
> Bu proje CUFSM veya EurocodeFunctions'ın tamamının portu değildir; doğrulanmış, sınırlı bir tarihsel yürütme yolunu kapsar. Sonuçlar elastik burkulma sonuçlarıdır ve tasarım amacıyla kullanılmadan önce bağımsız mühendislik kontrolü gerektirir.

## Amaç ve kaynak ilişkisi

Eski Python projesi, [pyCUFSM](https://github.com/brookshsmith/pyCUFSM) kodunun tarihsel bir kopyasını kendi içine alır. pyCUFSM de MATLAB tabanlı [CUFSM](https://github.com/thinwalled/cufsm-git) projesinin Python portudur. CufsmSharp, eski `Main.py` hesabını dağıtılabilir ve yönetilen bir C# kod tabanında korur; ayrıca sonuçların ilan edilen tolerans içinde eşdeğer kaldığını makine tarafından okunabilir dosyalarla kanıtlar.

Varsayılan çalıştırma şunları üretir:

- S350 malzeme (`fy = 350 MPa`, `fu = 420 MPa`),
- 140 × 45 × 10 × 1.2 mm, iç yarıçapı 2.5 mm olan kıvrımlı C kesiti,
- eksenel basınç ve güçlü eksen bükülmesi imza eğrileri,
- 74 yarım dalga boyunun her birinde ilk 10 pozitif özdeğer,
- JSON, CSV, SVG ve metin çıktıları.

## Hızlı kullanım

[.NET 10 SDK](https://dotnet.microsoft.com/download/dotnet/10.0) kurulu olmalıdır:

```bash
dotnet run --project src/Cufsm.Cli/Cufsm.Cli.csproj -c Release -- \
  --output artifacts/csharp
```

Kesit parametrelerini değiştirme örneği:

```bash
dotnet run --project src/Cufsm.Cli/Cufsm.Cli.csproj -c Release -- \
  --web 140 --flange 45 --lip 10 --thickness 1.2 --radius 2.5 \
  --rotation 270 --fy 350 --fu 420 --output artifacts/custom
```

Tüm seçenekler için `--help` kullanılabilir. Üretilen temel dosyalar:

- `csharp_results.json`: tüm sayısal sonuçlar ve ilk 10 mod,
- `csharp_axial.csv`, `csharp_bending.csv`: imza eğrileri,
- `csharp_axial.svg`, `csharp_bending.svg`: bağımsız C# grafikleri,
- `summary.txt`: kritik mod özeti.

Hazır bağımsız uygulamalar [GitHub Releases](https://github.com/BizimGri/CufsmSharp/releases) sayfasındadır. macOS Apple Silicon için yerel paket üretmek üzere:

```bash
./scripts/publish.sh
./publish/osx-arm64/Cufsm.Cli --output ./standalone-results
```

## Doğrulama

Değiştirilmemiş tarihsel Python yürütme yolundan üretilen referansa karşı 47 kesit düğümü, 13 kesit özelliği, 94 düğüm gerilmesi, 148 imza-eğrisi noktası ve 1.480 özdeğer karşılaştırıldı.

| Kontrol | Karşılaştırılan değer | En büyük bağıl fark | Sonuç |
|---|---:|---:|:---:|
| Eksenel imza eğrisi | 74 | %0.003377 | PASS |
| Bükülme imza eğrisi | 74 | %0.004147 | PASS |
| Her boydaki ilk 10 mod | 1.480 | %0.005029 | PASS |
| Kritik mod ve yarım dalga boyu | 4 | aynı ayrık nokta | PASS |

SciPy ve Math.NET farklı genelleştirilmiş özdeğer yöntemleri kullandığı için bit düzeyinde eşitlik beklenmez. Regresyon toleransı %0.01, gözlenen en büyük fark bunun yaklaşık yarısıdır ve seçilen kritik dalga boylarının hiçbirini değiştirmez.

Kaydedilmiş referansa karşı C# regresyon testi:

```bash
dotnet run --project tests/Cufsm.Tests/Cufsm.Tests.csproj -c Release -- \
  artifacts/reference/python_reference.json
```

Üç kaynak deponun kardeş klasörlerde olduğu tam doğrulama zinciri:

```bash
./scripts/validate.sh
```

Tam inceleme için [ayrıntılı Türkçe rapora](docs/REPORT_TR.md), kısa İngilizce özet için [Validation](docs/VALIDATION.md) belgesine bakın.

## Kapsam ve sınırlar

Taşınan kapsam; kıvrımlı C kesiti, S–S mesnet, tek boyuna terim (`m = 1`), elastik imza eğrileri, eksenel basınç ve eski `Main.py` tarafından kullanılan güçlü eksen bükülmesidir.

Henüz kapsanmayanlar: Eurocode etkin kesit/direnç hesapları, U/Omega kesit üreticileri, yaylar, kullanıcı kısıtları, genel sınır koşulları, cFSM modal tabanları ve mod şekli görselleştirmesidir.

## Lisanslar

CufsmSharp [MIT Lisansı](LICENSE) ile yayımlanır. CUFSM ve Math.NET lisans metinleri ile pyCUFSM'nin yalnızca doğrulamadaki rolü [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) dosyasında açıklanmıştır.
