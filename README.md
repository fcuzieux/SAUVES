# Carte des acheminements — France & DOM-TOM

Application React (Vite + Leaflet) qui affiche les lignes de la base (Région, Département,
Bénéficiaire, Acheminement, Statut(s) + année, Note, Pièces jointes, Historique) sur une carte
de France avec encarts DOM-TOM (Guyane, Antilles, La Réunion, Mayotte).

## Fonctionnalités

- **Un point par ligne** au centroïde du département : icône(s) = type(s) d'acheminement
  (🧪 💊 🩺 🩸 🍼 🚁 ⚡ 🫘), taille ∝ nombre de sites du bénéficiaire, bordure = statut
  (plein = Routine, double anneau = Expédition en cours, tirets = Projet, pointillés + ⭐ =
  Démo faisabilité). Plusieurs statuts par ligne possibles (ex. Gironde : expédition 2026 +
  démo 2015-2017).
- **Fiche au survol, épinglable au clic** : survol = aperçu ; clic sur le point = la fiche reste ouverte et interactive (boutons ✏️/🗑 cliquables) jusqu'au prochain clic sur le point, ailleurs sur la carte, ou Échap. Toutes les infos + historique + pièces jointes + boutons ✏️ Modifier /
  🗑 Supprimer.
- **Formulaire d'ajout / édition** : région → département dépendant, multi-acheminements,
  liste dynamique de statuts + années, note, pièces jointes (≤ 800 kB embarquées en data URL).
- **Filtres et recherche** : texte (département/région/bénéficiaire), région, acheminement,
  statut, année.
- **Styles de carte** : Basic (OSM), Positron, Dark Matter (CARTO) via le sélecteur en haut à
  droite de la carte. **Mode sombre** 🌙 pour toute l'interface. **🖨️ Impression** de la carte.
- **Carte améliorée** : contours des départements chargés en GeoJSON (cliquer = filtrer sur le
  département), regroupement des points en clusters au zoom arrière (leaflet.markercluster,
  désactivable via le bouton 🧲 Clusters), vue 🌍 Monde incluant les DOM-TOM.
- **Export / import** : CSV (séparateur `;`, compatible Excel) et JSON ; import de fichier
  `.csv`/`.json` (les lignes sont ajoutées à la base).
- **Fichier de données** : les points sont chargés **au démarrage** depuis `public/data/points.json`
  (42 lignes initiales) — édite ce fichier pour modifier la base sans toucher au code ; le bouton
  « Réinitialiser » recharge ce fichier. Repli sur le seed embarqué si le fichier est illisible.
  Les modifications faites dans l'UI sont en plus persistées en `localStorage`.
- **Position manuelle** : chaque ligne peut avoir `lat`/`lng` (champs optionnels du formulaire,
  aussi dans le JSON/CSV, ou via le bouton 🗺️ « Pointer sur la carte » + double-clic) — si
  renseignés, le point est placé exactement là (prioritaire sur le centroïde du département).
- **Reverse geocoding** : dès que lat/lng est valide, le département contenant le point est trouvé
  dans le GeoJSON des départements (métropole + DOM-TOM) et les champs **Région / Département sont
  automatiquement remplis et verrouillés** (point hors France/DOM-TOM = erreur). Sans lat/lng,
  l'utilisateur choisit Région puis Département (centroïde automatique).
- **Collectivités d'outre-mer (COM)** : Saint-Pierre-et-Miquelon, Saint-Martin, Saint-Barthélemy,
  Wallis-et-Futuna, Polynésie française, Nouvelle-Calédonie ajoutées en bas de la liste
  « Région/Collectivité ». En choisissant une COM, le champ Département est grisé et forcé à
  **COM** (écrit tel quel dans le JSON/CSV) ; le point est placé sur le territoire (encarts
  SPM et Pacifique en plus des DOM-TOM, vue 🌍 Monde incluse). En COM, le reverse geocoding
  n'est pas requis (le territoire est déjà choisi).

## Clef API CARTO (styles Positron / Dark Matter)

Depuis septembre 2026, CARTO exige une clef API pour ses dalles raster
(`basemaps.cartocdn.com`) : sans clef, les tuiles affichent un filigrane « API KEY REQUIRED ».
Le style **Basic (OSM) n'a pas besoin de clef**.

1. Demandez une clef gratuite (sans compte) : https://carto.com/basemaps/apikey/
   (gratuit jusqu'à 5 M requêtes/mois en non-commercial, 1 M en commercial).
2. Copiez `.env.example` en `.env` à la racine du projet (`.env` est gitignoré, ne le committez jamais) :

   ```bash
   cp .env.example .env
   # puis éditez .env :
   VITE_CARTO_API_KEY=votre_clef_ici
   ```

3. Redémarrez `npm run dev`. La clef est ajoutée automatiquement en `?key=...` sur les URLs
   des styles Positron et Dark Matter (`src/components/MapView.jsx`).

> La clef est embarquée dans le bundle client (inévitable pour des tuiles servies au navigateur) :
> protégez-la côté dashboard CARTO (restriction par référent HTTP) si besoin.

## Lancement

```bash
npm install
npm run dev
```

## Déploiement avec Docker Compose

```bash
# Optionnel : clef CARTO dans un .env à la racine (compose la lit automatiquement)
# VITE_CARTO_API_KEY=...
docker compose up --build -d
# l'app est servie sur http://localhost:3107
```

- `Dockerfile` multi-stage : build Vite (Node 22) puis image nginx:alpine qui sert `dist/`
  (avec fallback SPA et cache sur `/assets/`).
- `public/data/points.json` est embarqué dans l'image (servi sur `/data/points.json`) :
  pour changer les données en production, modifiez le fichier puis `docker compose up --build -d`.
- La clef CARTO est injectée au **build** via l'argument `VITE_CARTO_API_KEY`
  (variable d'environnement ou `.env` lu par compose).
- La CI construit aussi l'image Docker à chaque push (job `docker`).

Build : `npm run build`, aperçu : `npm run preview`. CI GitHub Actions : `npm ci && npm run build`.

## Structure

- `src/data/france.js` — régions, 101 départements (code, nom, lat/lng, zone), `resolveCoords()`, `findCode()`
- `src/data/acheminements.js` — types d'acheminement (icône/couleur) et statuts (style de bordure)
- `src/data/seed.js` — les 42 lignes du tableau initial
- `src/utils/io.js` — export/import CSV/JSON, normalisation des lignes
- `src/utils/markers.js` — icônes Leaflet (`divIcon`) et HTML de la fiche au survol
- `src/utils/history.js` — historique des actions par ligne
- `src/components/MapView.jsx` — carte, styles, clusters, contours GeoJSON, encarts DOM-TOM
- `src/components/RowForm.jsx` — formulaire ajout/édition
- `src/components/EditModal.jsx`, `FilterBar.jsx`
- `src/App.jsx` — état global, filtres, persistance, délégation des clics des tooltips

Pour brancher une vraie base (API/Supabase/...), remplacer `loadRows` et le `useEffect`
`localStorage` dans `App.jsx` par des appels réseau.

Les contours des départements proviennent de
[france-geojson](https://github.com/gregoiredavid/france-geojson) (avec repli sur
click_that_hood) ; si aucune source n'est joignable, la carte fonctionne sans les contours.
