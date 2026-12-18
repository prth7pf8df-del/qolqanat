# Provider candidates (Kyzylorda) — public sources only

Status: **DRAFT / NOT VERIFIED / NOT IMPORTED TO PRODUCTION**.

Rules followed:
- No invented names/phones/addresses/coordinates/prices/ratings/reviews.
- No production DB inserts/updates.
- Only public sources recorded for manual verification.
- Every record must be verified by a human (identity, consent to be listed, service scope, address/coordinates, contact) before any import.

## Candidate sources (public)

| Direction | Public source | What was found (public) | Verification status | Import status |
|---|---|---|---|---|
| Plumbing / Сантехника | https://www.olx.kz/uslugi/remont-i-stroitelstvo/santehnika-kommunikatsii/kyzylorda | Public OLX category with Kyzylorda plumbing ads (individual listings; contacts visible only per ad) | Unverified contact | Not imported |
| Plumbing / Сантехника | https://2gis.ru/kyzylorda (category: plumbing/santehnika) | 2GIS local business/category directory (public listing source) | Unverified contact | Not imported |
| Electrical / Электрика | https://www.instagram.com/kyzylorda_electric | Public Instagram profile name: "Кызылорда Электрик" (profile states electrician services; phone shown in public profile bio on source) | Unverified contact / consent not confirmed | Not imported |
| Electrical / Электрика | https://2gis.ru/kyzylorda (category: electricians) | 2GIS local business/category directory (public listing source) | Unverified contact | Not imported |
| Cleaning / Уборка | https://kyzylorda.b2b.ivest.kz/uslugi/kliningovye-uslugi-himchistki | Public B2B directory listing cleaning/disinfection companies in Kyzylorda (company names/addresses/phones shown on source) | Unverified contact / consent not confirmed | Not imported |
| Cleaning / Уборка | https://2gis.ru/kyzylorda/firm/70000001100035808 (Luxury cleaning) | Public 2GIS listing (company card) | Unverified contact | Not imported |
| Appliance repair / Ремонт техники | https://2gis.ru/kyzylorda (category: appliance repair) | 2GIS local business/category directory (public listing source) | Unverified contact | Not imported |
| HVAC / Кондиционеры | https://2gis.ru/kyzylorda (category: air conditioner service) | 2GIS local business/category directory (public listing source) | Unverified contact | Not imported |
| Handyman / Мелкий ремонт | https://2gis.ru/kyzylorda (category: handyman/repair) | 2GIS local business/category directory (public listing source) | Unverified contact | Not imported |

## Required before any DB import (manual approval gate)
For each selected candidate, collect and confirm:
- Legal name / display name (as public)
- Service categories mapped to existing Qolqanat services
- Public contact (phone/website) and source URL
- Physical address/city (Kyzylorda) and coordinates only if verified
- Consent/status: `unverified_contact` / `pending_confirmation` / `confirmed` / `active` / `temporarily_unavailable`
- Portfolio only if owner-provided
- No ratings/reviews/prices/experience unless verified

## Suggested safe import flow (code, not production data)
1. Confirm approved candidate list (this file/review).
2. Add idempotent management command (e.g. `import_verified_providers --file ... --dry-run`) that:
   - creates/updates by stable external source key
   - never duplicates
   - sets default status `pending_confirmation`
   - stores `source_url`/`source_checked_at`
3. Run dry-run locally/staging.
4. Only after explicit approval: run on production (separately approved). 

## Notes
- Public directories may contain outdated contacts; do not treat as active Qolqanat executors.
- Some search results returned non-Kyzylorda pages (e.g. Kyzyl) and were excluded.