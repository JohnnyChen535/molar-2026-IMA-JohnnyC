# Museum map sources

Maps were checked on November 13, 2026. They are saved editions of official visitor resources, not live indoor navigation. Museum access and exhibition locations can change.

## The Met

- Official map: https://maps.metmuseum.org/
- Public map style: https://map-api.prod.livingmap.com/v1/maps/the_met/styles/styles.json
- Geometry source used by that style: https://prod.cdn.livingmap.com/tiles/the_met/{z}/{x}/{y}.pbf?lang=en-GB
- Attribution: Living Map / The Metropolitan Museum of Art.

The app contains seven map levels: G, 1, 1M, 2, 3, 4, and 5. Room polygons come from the official map's public `indoor` layer. Adjacent tile fragments were merged, and the coordinates were rotated to the official map's orientation. `Met-Geometry.json` stores these merged, rotated boundaries. No room was replaced with a hand-drawn rectangle.

`build_met_map.py` turns `Met-Geometry.json` into the Met part of `MuseumMaps.json`:

- Every numbered gallery (440 in total) becomes a room that can be tapped and checked in. Three galleries without a number in the source are left out.
- Floors, corridors, staff areas, and facilities become gray background shapes.
- Points are turned back into latitude and longitude. `Met-Geometry.json` stores zoom-17 vector tile units with tile (38606, 49248) as the origin, turned 61 degrees to match the official map (the map's `bearing` is -61). The script undoes the turn and the offset, then uses the standard Web Mercator formula. Interior holes are preserved.

The app draws these shapes with MapKit's `MapPolygon`, on top of the real city map. A check against MapKit's own building outline lines up: the floor plans sit on the Met's footprint on Fifth Avenue, and the entrance fountains match. Colors and labels are the app's own; they are not a screenshot of the website.

The route includes Galleries 131, 371, 700, 760, and 771. It is an app-specific five-gallery route, not an official museum tour. These five have introductions and count toward the Met stamp. The other galleries can be checked in but have no introduction.

## MoMA

- Official map: https://www.moma.org/visit/guide/map
- Original drawings: https://www.moma.org/dist/sprites/map_floors/map--floor-1.svg through map--floor-6.svg
- Attribution: The Museum of Modern Art.

`MoMA-Floor-1.svg` through `MoMA-Floor-6.svg` are the original floor assets exported from the official visitor map. The bundled PNGs render those SVGs at their original aspect ratios, preserving their room shapes and labels. Floors 1–6 are available for browsing. Lower levels and MoMA check-in checkpoints are not included yet.

## Guggenheim

- Official visit page: https://www.guggenheim.org/plan-your-visit
- Guide linked there: https://www.guggenheim.org/wp-content/uploads/2026/09/260918_VE_VisitorGuide_v02.pdf
- Guide dates: September 18, 2026–January 10, 2027.
- Attribution: The Solomon R. Guggenheim Foundation.

The app renders page 3 of this guide without changing the drawing. This is a building section showing gallery levels, not separate overhead floor plans. The guide's exhibition text belongs to its stated edition. No invented overhead room boundaries or check-in locations have been added.

## Artwork records

These three collection records supplied artwork titles, artist/date information, and gallery numbers. Observation prompts were written for this app. Artwork photographs have not been copied.

- Gallery 131: [Sphinx of Hatshepsut](https://www.metmuseum.org/art/collection/search/544442).
- Gallery 760: [Washington Crossing the Delaware](https://www.metmuseum.org/art/collection/search/11417).
- Gallery 771: [Madame X](https://www.metmuseum.org/art/collection/search/12127).

The JSON endpoint is https://collectionapi.metmuseum.org/public/collection/v1/objects/{objectID}. No API credentials are included in the project.
