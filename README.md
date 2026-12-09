# Biologie leerdoelen

Statische website (GitHub Pages) waarop leerlingen per leerdoel aangeven of ze het beheersen en of ze het willen uitleggen, en hun leerdoelen checken met spellen.

- `index.html` – startpagina met de thema's
- `genetica-vwo4/index.html` – leerlingenpagina genetica vwo 4
- `genetica-vwo4/docent.html` – docentoverzicht (opent met de docentcode)
- `genetica-vwo4/leerdoelen.js` – de leerdoelen
- `genetica-vwo4/config.js` – koppeling met de database
- `genetica-vwo4/supabase-setup.sql` – database-instellingen

## Database instellen (Supabase, gratis)

1. Maak een account op https://supabase.com en maak een nieuw project aan (kies regio *Central EU (Frankfurt)*).
2. Open **SQL Editor > New query**, plak de inhoud van `genetica-vwo4/supabase-setup.sql`, vervang `KIES-HIER-EEN-LANGE-DOCENTCODE` door een eigen lange code en klik **Run**.
3. Ga naar **Project Settings > API Keys** en kopieer de **Project URL** en de **publishable key** (begint met `sb_publishable_`). Gebruik nooit de secret key.
4. Vul die twee in `genetica-vwo4/config.js` in.

Zonder database werkt de site ook: leerlingen bewaren hun voortgang dan alleen in hun eigen browser en het docentoverzicht toont voorbeeldgegevens.

## Privacy

De database bewaart alleen naam, klas, de keuzes per leerdoel en spelscores. Alleen wie de docentcode kent, kan het overzicht openen. Overleg met de privacyfunctionaris van je school of hiervoor een verwerkersovereenkomst met Supabase nodig is.
