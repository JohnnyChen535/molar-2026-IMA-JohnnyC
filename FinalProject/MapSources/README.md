# Museum map sources

Maps were checked on November 13, 2026. The Natural History map was added on December 11, 2026. They are saved editions of official visitor resources, not live indoor navigation. Museum access and exhibition locations can change.

## The Met

- Official map: https://maps.metmuseum.org/
- Public map style: https://map-api.prod.livingmap.com/v1/maps/the_met/styles/styles.json
- Geometry source used by that style: https://prod.cdn.livingmap.com/tiles/the_met/{z}/{x}/{y}.pbf?lang=en-GB
- Attribution: Living Map / The Metropolitan Museum of Art.

The app contains seven map levels: G, 1, 1M, 2, 3, 4, and 5. Room polygons come from the official map's public `indoor` layer. Adjacent tile fragments were merged, and the coordinates were rotated to the official map's orientation. `Met-Geometry.json` stores these merged, rotated boundaries. No room was replaced with a hand-drawn rectangle.

`build_met_map.py` turns `Met-Geometry.json` into the Met part of `MuseumMaps.json`:

- Every numbered gallery (440 in total) becomes a room that can be tapped and checked in. Three galleries without a number in the source are left out.
- Floors, corridors, staff areas, and facilities become gray background shapes. Each keeps its source category (toilet, cafe, restaurant, bar, shop, cloakroom, tickets), which the app uses to pick an icon.
- Each gallery also gets the length of its shorter side in meters. The app shows a gallery's number only when that side is big enough on screen.
- Points are turned back into latitude and longitude. `Met-Geometry.json` stores zoom-17 vector tile units with tile (38606, 49248) as the origin, turned 61 degrees to match the official map (the map's `bearing` is -61). The script undoes the turn and the offset, then uses the standard Web Mercator formula. Interior holes are preserved.

The app draws these shapes as `MKPolygon` overlays on an `MKMapView`, on top of the real city map. A check against MapKit's own building outline lines up: the floor plans sit on the Met's footprint on Fifth Avenue, and the entrance fountains match. Colors and labels are the app's own; they are not a screenshot of the website.

`Met-Gallery-Names.json` holds the official name of each gallery by number. The names come from the public feature list of the official map (https://map-api.prod.livingmap.com/v1/maps/the_met/features), saved on December 3, 2026. Only names are saved; the Met's gallery descriptions are not copied. Some names are seasonal and will change.

The route includes Galleries 111, 131, 154, 371, 700, 614, 616, 638, 760, 771, 819, and 822. It is an app-specific twelve-gallery route, not an official museum tour. These twelve have introductions and count toward the Met stamp. The other galleries can be checked in but have no introduction.

## MoMA

- Official map: https://www.moma.org/visit/guide/map
- Original drawings: https://www.moma.org/dist/sprites/map_floors/map--floor-1.svg through map--floor-6.svg
- Attribution: The Museum of Modern Art.

`MoMA-Floor-1.svg` through `MoMA-Floor-6.svg` are the original floor assets exported from the official visitor map. The bundled PNGs render those SVGs at their original aspect ratios, preserving their room shapes and labels. Lower levels are not included.

`build_moma_map.py` reads the gallery shapes from the same SVG files and adds them to `MuseumMaps.json`:

- Numbered galleries (201–216, 400–421, 500–523) come from the shapes with ids like `5_501`.
- Named gallery areas (1 North, 1 South, Sculpture Garden, Atrium, 2 South, 3 North, 3 South, 3 East, Studio, Floor 6 Galleries) come from their named shapes.
- 72 areas in total. Points are fractions of the 783 × 286 drawing, so they line up with the bundled pictures.

The MoMA route has twelve galleries. Its section names (Collection 1880s–1940s, Collection 1950s–1970s) are the labels printed on the floor maps. Artwork titles, artists, and gallery numbers come from MoMA's open collection data (https://github.com/MuseumofModernArt/collection, CC0), using the `OnView` field of the December 1, 2026 update. Works move, so the galleries may change. Observation prompts were written for this app. Artwork photographs have not been copied.

- Gallery 501: [The Starry Night](https://www.moma.org/collection/works/79802).
- Gallery 502: [Les Demoiselles d'Avignon](https://www.moma.org/collection/works/79766).
- Gallery 503: [I and the Village](https://www.moma.org/collection/works/78984).
- Gallery 506: [Dance (I)](https://www.moma.org/collection/works/79124).
- Gallery 513: [Self-Portrait with Cropped Hair](https://www.moma.org/collection/works/78333).
- Gallery 515: [Water Lilies](https://www.moma.org/collection/works/80220).
- Gallery 517: [The Persistence of Memory](https://www.moma.org/collection/works/79018).
- Gallery 521: [Christina's World](https://www.moma.org/collection/works/78455).
- Gallery 402: [Vir Heroicus Sublimis](https://www.moma.org/collection/works/79250).
- Gallery 408: [Flag](https://www.moma.org/collection/works/78805).
- Gallery 412: [Campbell's Soup Cans](https://www.moma.org/collection/works/79809).
- Gallery 420: [Gold Marilyn Monroe](https://www.moma.org/collection/works/79737).

## Guggenheim

- Official visit page: https://www.guggenheim.org/plan-your-visit
- Guide linked there: https://www.guggenheim.org/wp-content/uploads/2026/09/260918_VE_VisitorGuide_v02.pdf
- Guide dates: September 18, 2026–January 10, 2027.
- Attribution: The Solomon R. Guggenheim Foundation.

The app renders page 3 of this guide without changing the drawing. This is a building section showing gallery levels, not separate overhead floor plans. The guide's exhibition text belongs to its stated edition. No invented overhead room boundaries or check-in locations have been added.

## American Museum of Natural History

- Official map page: https://www.amnh.org/plan-your-visit/museum-map
- Printable map linked there: https://www.amnh.org/content/download/385996/5752508/file/english-map.pdf
- Downloaded on December 11, 2026 and saved as `AMNH-Map.pdf`. The file's own dates say it was made on August 28, 2026 and last changed on September 15, 2026.
- Attribution: © 2026 American Museum of Natural History.

`render_amnh_map.swift` draws the floor plans on pages 2–6 of this PDF as pictures for the Lower Level and Floors 1–4, without changing the drawing. The legend above each plan is left out, and so is the cover page:

```
swift MapSources/render_amnh_map.swift MapSources/AMNH-Map.pdf MuseumPassport/Maps
```

The printable map has no hall outlines that a program can read, so the eight route halls were traced by hand over the pictures, following the walls in the drawing. `build_amnh_map.py` holds those outlines and adds them to `MuseumMaps.json`:

```
python3 MapSources/build_amnh_map.py MuseumPassport/Maps/MuseumMaps.json
```

The Lower Level is shown but has no route halls. Only the eight route halls can be tapped; the other halls are part of the picture.

Hall names follow the printable map. Facts on the exhibit cards were read from these pages on December 11, 2026. Introductions and observation prompts were written for this app. No photographs have been copied.

- Ocean Life: [Blue Whale](https://www.amnh.org/exhibitions/permanent/ocean-life/blue-whale).
- Meteorites: [Ahnighito](https://www.amnh.org/exhibitions/permanent/meteorites/meteorites/ahnighito).
- Gems and Minerals: [Star of India](https://www.amnh.org/exhibitions/permanent/gems-minerals/star-of-india2).
- African Mammals: [African Elephant](https://www.amnh.org/exhibitions/permanent/african-mammals/african-elephant).
- Rotunda: [Barosaurus and Allosaurus](https://www.amnh.org/exhibitions/permanent/theodore-roosevelt-memorial/roosevelt-rotunda/barosaurus-and-allosaurus).
- Pacific Peoples: [Rapa Nui (Easter Island) Moai Cast](https://www.amnh.org/exhibitions/permanent/pacific-peoples/easter-island-moai-cast).
- Saurischian Dinosaurs: [Tyrannosaurus rex](https://www.amnh.org/exhibitions/permanent/saurischian-dinosaurs/tyrannosaurus-rex).
- Ornithischian Dinosaurs: [Triceratops](https://www.amnh.org/exhibitions/permanent/ornithischian-dinosaurs/triceratops).

## Artwork records

These collection records supplied artwork titles, artist or culture, dates, and gallery numbers. They were read from the Met Collection API on December 3, 2026. Observation prompts were written for this app. Artwork photographs have not been copied.

- Gallery 111: [Hippopotamus ("William")](https://www.metmuseum.org/art/collection/search/544227).
- Gallery 131: [Sphinx of Hatshepsut](https://www.metmuseum.org/art/collection/search/544442).
- Gallery 154: [Marble statue of a kouros (youth)](https://www.metmuseum.org/art/collection/search/253370).
- Gallery 371: [Armor](https://www.metmuseum.org/art/collection/search/22270).
- Gallery 700: [Diana](https://www.metmuseum.org/art/collection/search/11998).
- Gallery 614: [Young Woman with a Water Pitcher](https://www.metmuseum.org/art/collection/search/437881).
- Gallery 616: [Aristotle with a Bust of Homer](https://www.metmuseum.org/art/collection/search/437394).
- Gallery 638: [The Harvesters](https://www.metmuseum.org/art/collection/search/435809).
- Gallery 760: [Washington Crossing the Delaware](https://www.metmuseum.org/art/collection/search/11417).
- Gallery 771: [Madame X](https://www.metmuseum.org/art/collection/search/12127).
- Gallery 819: [Bridge over a Pond of Water Lilies](https://www.metmuseum.org/art/collection/search/437127).
- Gallery 822: [Wheat Field with Cypresses](https://www.metmuseum.org/art/collection/search/436535).

The JSON endpoint is https://collectionapi.metmuseum.org/public/collection/v1/objects/{objectID}. No API credentials are included in the project.

## Online ranking

The ranking is stored in a Firebase project made for this class project (Authentication with email and password, and Cloud Firestore). The app uses the REST interfaces described at https://firebase.google.com/docs/reference/rest/auth and https://firebase.google.com/docs/firestore/use-rest-api. No Firebase code is bundled.

The database rules:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read: if request.auth != null;
      allow create, update: if request.auth != null
        && request.auth.uid == userId
        && request.resource.data.name is string
        && request.resource.data.name.size() <= 30;
    }
  }
}
```
