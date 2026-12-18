# Qolqanat image asset audit

Scanned all 39 files in `assets/images/icon/`. The collection consists of
Urban Company style, isolated product/service illustrations rather than
professional service or interior photography. Most PNGs use transparent
backgrounds; JPG files are opaque. Originals were not changed, moved, or
renamed. `pubspec.yaml` explicitly includes `assets/images/icon/`.

## File inventory

| Source image | Size | Identified subject / intended use |
|---|---:|---|
| `Ac Cleaning & Repair.jpg` | 288×216 | Wall air conditioner; AC service category/service artwork |
| `Air Cooler Service & Repair.png` | 288×216 | Evaporative air cooler; appliance repair |
| `Bundles.jpg` | 288×216 | Cleaning supplies bundle; cleaning promotion or bundle tile |
| `Cleaning & Pest Control.png` | 288×216 | Vacuum cleaner; cleaning and pest-control category artwork |
| `Cleaning.png` | 288×216 | Cleaning bucket and cloth; cleaning category artwork |
| `Cockroach, Ant & Bed Bugs.png` | 288×216 | Pest-control symbol; pest-control service |
| `Daily Cleaning.png` | 168×168 | Mop and bucket; routine cleaning service |
| `door set.png` | 1543×1157 | Drill at a wooden door; door installation/repair |
| `Electrician, Plumber & Carpenter.png` | 288×216 | Wrench and screwdriver; multi-trade repair illustration |
| `Electrician.png` | 288×216 | Electrical outlet and screwdriver; electrician category/service |
| `Festival Lights Installation.png` | 288×216 | Decorative lights on a railing; light installation |
| `Full Home Deep Cleaning.jpg` | 288×216 | House exterior; home-cleaning category/banner artwork (not a cleaning photo) |
| `Furniture Assembly.png` | 1543×1157 | Shelving unit; furniture assembly category/service |
| `Furniture Deep Cleaning.png` | 288×216 | Armchair; upholstery/furniture cleaning |
| `Geyser Service & Repair.png` | 1543×1157 | Water heater; water-heater repair |
| `Hair Salon For Women.jpg` | 288×216 | Hair dryer; salon service, unrelated to home maintenance |
| `Handyman.png` | 288×216 | Toolbox and wrench; general handyman category |
| `Inverter.jpg` | 224×224 | Power inverter; electrical/appliance service |
| `Kitchen Cleaning.png` | 1543×1157 | Kitchen extractor hood; kitchen cleaning |
| `Laptop Repair.png` | 1543×1157 | Laptop; electronics repair |
| `Lashes & Nail Extensions.jpg` | 288×216 | Facial spa treatment; salon service, unrelated to home maintenance |
| `Makeup, Saree & Styling.png` | 1543×1157 | Lipstick; salon/styling service, unrelated to home maintenance |
| `Massage.png` | 288×216 | Massage table; massage service, unrelated to home maintenance |
| `Men's Salon & Massage.png` | 288×216 | Men's facial treatment; salon service, unrelated to home maintenance |
| `Microwave Repair.png` | 288×216 | Microwave oven; appliance repair |
| `Native Smart Lock.png` | 288×216 | Electronic door lock; smart-lock installation |
| `Painters.png` | 288×216 | Paint roller; painting category/service |
| `Plumber.png` | 288×216 | Toilet and plunger; plumbing category/service |
| `Refrigerator Repair.png` | 1543×1157 | Refrigerator; appliance repair |
| `Salon For Men.jpg` | 288×216 | Men's facial treatment; salon service, unrelated to home maintenance |
| `Stove Service & Repair.png` | 1543×1157 | Gas cooktop; appliance repair |
| `Talk To Expert.png` | 288×288 | Phone with expert/contact symbol; contact/help tile |
| `Television Repair.png` | 288×216 | Television; electronics repair or TV installation |
| `Wall Panels.png` | 288×216 | Decorative wall panel samples; interior finishing |
| `Washing Machine Repair.png` | 288×216 | Washing machine; appliance repair |
| `Water Purifier Service & Installation.png` | 288×216 | Water dispenser/purifier; purifier installation/repair |
| `Weekly biweekly.png` | 262×197 | Recurring calendar; repeat cleaning schedule |
| `women.jpg` | 288×216 | Woman service professional portrait illustration; salon/professional tile |
| `Women's Salon & Spa.png` | 1543×1157 | Women's facial treatment; salon service, unrelated to home maintenance |

## Integration

- Home category artwork is selected from actual category name, slug, and icon
  returned by the API. Known matches include cleaning, electrician, plumbing,
  furniture, appliances, painting, AC, and handyman categories.
- Catalog service artwork is selected only when the service name/slug matches a
  specific supplied illustration. Unknown services keep a neutral reserved
  image area; unrelated salon assets are not used in home-service categories.
- Illustrations use `BoxFit.contain` in fixed, clipped aspect areas so their
  transparent edges and proportions remain stable across screen sizes.
- No large photographic banner or provider photography exists in this folder;
  it should not be presented as photography.

## Verification

- `test/service_artwork_test.dart` checks catalog/service mapping, unknown
  service fallback, query-key value equality, and that referenced files load
  from the Flutter asset bundle.
- The production `/api/categories/` endpoint returned HTTP 200 with an empty
  result set during this audit. The UI therefore shows an honest empty state;
  image-backed category tiles will display when production categories exist.
- Android debug APK built and was installed on `emulator-5554`. The customer
  home screen was inspected; no asset-load, fatal, or layout-overflow errors
  appeared in the captured log. With the live catalog empty, an image-backed
  category tile could not be inspected on-device.
