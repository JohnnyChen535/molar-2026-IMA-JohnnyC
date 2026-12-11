import Foundation

struct Museum: Identifiable, Hashable {
    let id: String
    let name: String
    let neighborhood: String
    let latitude: Double
    let longitude: Double
    let guideURL: String
}

// A route gallery with an introduction and one artwork.
struct ExhibitionArea: Identifiable {
    let id: String
    let museumID: String
    let number: String
    let name: String
    let introduction: String
    let artwork: String
    // A short introduction to the artwork.
    let about: String
    // A detail to look for in person.
    let observation: String
    let artist: String
    let date: String
    let artworkSource: String

    // "Gallery 501", or the hall's name when it has no number.
    var label: String {
        if number == "" {
            return name
        }
        return "Gallery \(number)"
    }

    // The natural history museum shows specimens and models, not artworks.
    var cardTitle: String {
        if museumID == "amnh" {
            return "Exhibit"
        }
        return "Artwork"
    }
}

enum MuseumData {
    // Approximate city pins. Official maps open in the browser.
    static let museums = [
        Museum(id: "met", name: "The Met", neighborhood: "Upper East Side",
               latitude: 40.7794, longitude: -73.9632, guideURL: "https://maps.metmuseum.org/"),
        Museum(id: "moma", name: "MoMA", neighborhood: "Midtown",
               latitude: 40.7614, longitude: -73.9776, guideURL: "https://www.moma.org/visit/guide/map"),
        Museum(id: "guggenheim", name: "Guggenheim", neighborhood: "Upper East Side",
               latitude: 40.7830, longitude: -73.9590, guideURL: "https://www.guggenheim.org/plan-your-visit"),
        Museum(id: "amnh", name: "Natural History", neighborhood: "Upper West Side",
               latitude: 40.7813, longitude: -73.9740, guideURL: "https://www.amnh.org/plan-your-visit/museum-map")
    ]

    // A place for showing the arrival prompt in class. It has no indoor map
    // and does not count as a museum stamp.
    static let demoPlace = Museum(id: "370jay", name: "370 Jay Street", neighborhood: "Downtown Brooklyn",
                                  latitude: 40.6926, longitude: -73.9875, guideURL: "")

    // Everything shown on the city map: the museums and the demo place.
    static let places = museums + [demoPlace]

    // The Met route. Gallery names and numbers follow the official Met map.
    // Artwork titles, dates, and gallery numbers come from the Met Collection API,
    // checked on December 3, 2026. The introductions and observation prompts are my own.
    // https://metmuseum.github.io/
    static let metAreas = [
        ExhibitionArea(id: "met-131", museumID: "met", number: "131", name: "The Temple of Dendur",
                       introduction: "Gallery 131 in the Egyptian Art galleries.",
                       artwork: "Sphinx of Hatshepsut",
                       about: "A granite sphinx with the face of Hatshepsut, a woman who ruled Egypt as pharaoh.",
                       observation: "Look at how the human face and lion’s body are joined.",
                       artist: "Ancient Egyptian", date: "ca. 1473–1458 BCE",
                       artworkSource: "https://www.metmuseum.org/art/collection/search/544442"),
        ExhibitionArea(id: "met-111", museumID: "met", number: "111", name: "The Middle Kingdom",
                       introduction: "Gallery 111 in the Egyptian Art galleries.",
                       artwork: "Hippopotamus (“William”)",
                       about: "A small blue faience hippopotamus found in a tomb at Meir. He is known as the Met’s unofficial mascot.",
                       observation: "Find the river plants painted on his body. Why would they be there?",
                       artist: "Ancient Egyptian", date: "ca. 1961–1878 B.C.",
                       artworkSource: "https://www.metmuseum.org/art/collection/search/544227"),
        ExhibitionArea(id: "met-154", museumID: "met", number: "154", name: "Greek Art: Sixth Century B.C.",
                       introduction: "Gallery 154 in the Greek and Roman Art galleries.",
                       artwork: "Marble statue of a kouros (youth)",
                       about: "One of the earliest marble statues of a human figure carved in Attica. It marked the grave of a young Athenian.",
                       observation: "Compare his straight pose with the Egyptian statues you saw earlier.",
                       artist: "Greek, Attic", date: "ca. 590–580 BCE",
                       artworkSource: "https://www.metmuseum.org/art/collection/search/253370"),
        ExhibitionArea(id: "met-371", museumID: "met", number: "371", name: "European Armor for Field and Tournament",
                       introduction: "Gallery 371. Compare armor made for movement and armor made for protection.",
                       artwork: "Armor",
                       about: "A suit of steel armor made in northern Germany in the 1560s.",
                       observation: "Look at the joints. How could a person bend an arm or a knee in this?",
                       artist: "Northern German", date: "ca. 1560–65",
                       artworkSource: "https://www.metmuseum.org/art/collection/search/22270"),
        ExhibitionArea(id: "met-700", museumID: "met", number: "700", name: "The Charles Engelhard Court",
                       introduction: "Gallery 700 in the American Wing. Look at how the building frames the sculpture.",
                       artwork: "Diana",
                       about: "The goddess Diana as an archer. A larger version once stood on top of Madison Square Garden as a weather vane.",
                       observation: "Walk around her. From which side does the bow look most balanced?",
                       artist: "Augustus Saint-Gaudens", date: "1892–93, cast 1928",
                       artworkSource: "https://www.metmuseum.org/art/collection/search/11998"),
        ExhibitionArea(id: "met-614", museumID: "met", number: "614", name: "Look Again: European Paintings 1300–1800",
                       introduction: "Gallery 614 in the European Paintings galleries.",
                       artwork: "Young Woman with a Water Pitcher",
                       about: "A quiet moment of a woman opening a window. Only about three dozen paintings by Vermeer are known.",
                       observation: "Follow the light from the window. Which things does it touch first?",
                       artist: "Johannes Vermeer", date: "ca. 1662",
                       artworkSource: "https://www.metmuseum.org/art/collection/search/437881"),
        ExhibitionArea(id: "met-616", museumID: "met", number: "616", name: "Look Again: European Paintings 1300–1800",
                       introduction: "Gallery 616 in the European Paintings galleries.",
                       artwork: "Aristotle with a Bust of Homer",
                       about: "The philosopher Aristotle rests his hand on a bust of the poet Homer.",
                       observation: "Look at his hands. One rests on the bust, the other on a gold chain.",
                       artist: "Rembrandt", date: "1653",
                       artworkSource: "https://www.metmuseum.org/art/collection/search/437394"),
        ExhibitionArea(id: "met-638", museumID: "met", number: "638", name: "Ecologies of Painting",
                       introduction: "Gallery 638 in the European Paintings galleries.",
                       artwork: "The Harvesters",
                       about: "One of a series of paintings about the times of the year. This one shows late summer.",
                       observation: "Count how many different things people are doing in the field.",
                       artist: "Pieter Bruegel the Elder", date: "1565",
                       artworkSource: "https://www.metmuseum.org/art/collection/search/435809"),
        ExhibitionArea(id: "met-760", museumID: "met", number: "760", name: "Exploration and Excavation",
                       introduction: "Gallery 760 in the American Wing.",
                       artwork: "Washington Crossing the Delaware",
                       about: "George Washington crosses the icy Delaware River on the night of December 25, 1776, before a surprise attack.",
                       observation: "Follow the diagonal lines. Where do they lead your eye?",
                       artist: "Emanuel Leutze", date: "1851",
                       artworkSource: "https://www.metmuseum.org/art/collection/search/11417"),
        ExhibitionArea(id: "met-771", museumID: "met", number: "771", name: "Gilded Age Portraiture",
                       introduction: "Gallery 771 in the American Wing. Portraits use pose and clothing to shape a public image.",
                       artwork: "Madame X (Virginie Amélie Avegno Gautreau)",
                       about: "A portrait of Virginie Gautreau, a Paris socialite. It caused a scandal when it was first shown in 1884.",
                       observation: "Look at the silhouette and the angle of the head.",
                       artist: "John Singer Sargent", date: "1883–84",
                       artworkSource: "https://www.metmuseum.org/art/collection/search/12127"),
        ExhibitionArea(id: "met-819", museumID: "met", number: "819", name: "Monet Mid-to-Late Career",
                       introduction: "Gallery 819 in the European Paintings galleries.",
                       artwork: "Bridge over a Pond of Water Lilies",
                       about: "Monet painted the Japanese-style footbridge in his own garden at Giverny.",
                       observation: "Step back, then step close. When does the bridge turn into brushstrokes?",
                       artist: "Claude Monet", date: "1899",
                       artworkSource: "https://www.metmuseum.org/art/collection/search/437127"),
        ExhibitionArea(id: "met-822", museumID: "met", number: "822", name: "The Annenberg Collection",
                       introduction: "Gallery 822 in the European Paintings galleries.",
                       artwork: "Wheat Field with Cypresses",
                       about: "Painted while Van Gogh was staying at the asylum in Saint-Rémy, in the south of France.",
                       observation: "Trace the swirls in the sky with your eyes. Where does the wind blow?",
                       artist: "Vincent van Gogh", date: "1889",
                       artworkSource: "https://www.metmuseum.org/art/collection/search/436535")
    ]

    // The MoMA route. Names are the section labels on MoMA's floor maps.
    // Artwork titles, artists, and gallery numbers come from
    // MoMA's open collection data, updated December 1, 2026.
    // https://github.com/MuseumofModernArt/collection
    static let momaAreas = [
        ExhibitionArea(id: "moma-501", museumID: "moma", number: "501", name: "Collection 1880s–1940s",
                       introduction: "Gallery 501 on Floor 5.",
                       artwork: "The Starry Night",
                       about: "Van Gogh painted this night sky from memory and imagination while staying at the asylum in Saint-Rémy.",
                       observation: "Compare the still village with the moving sky. Which part feels louder?",
                       artist: "Vincent van Gogh", date: "1889",
                       artworkSource: "https://www.moma.org/collection/works/79802"),
        ExhibitionArea(id: "moma-502", museumID: "moma", number: "502", name: "Collection 1880s–1940s",
                       introduction: "Gallery 502 on Floor 5.",
                       artwork: "Les Demoiselles d’Avignon",
                       about: "Five figures built from sharp, flat shapes. It is often called a starting point of Cubism.",
                       observation: "Look at the faces. How many different ways are they drawn?",
                       artist: "Pablo Picasso", date: "1907",
                       artworkSource: "https://www.moma.org/collection/works/79766"),
        ExhibitionArea(id: "moma-503", museumID: "moma", number: "503", name: "Collection 1880s–1940s",
                       introduction: "Gallery 503 on Floor 5.",
                       artwork: "I and the Village",
                       about: "Chagall’s memories of the village where he grew up, painted after he moved to Paris.",
                       observation: "Find the small scenes hidden inside the big faces.",
                       artist: "Marc Chagall", date: "1911",
                       artworkSource: "https://www.moma.org/collection/works/78984"),
        ExhibitionArea(id: "moma-506", museumID: "moma", number: "506", name: "Collection 1880s–1940s",
                       introduction: "Gallery 506 on Floor 5.",
                       artwork: "Dance (I)",
                       about: "A study for a larger painting that a Russian collector ordered for his home in Moscow.",
                       observation: "Follow the circle of hands. Where is it broken?",
                       artist: "Henri Matisse", date: "1909",
                       artworkSource: "https://www.moma.org/collection/works/79124"),
        ExhibitionArea(id: "moma-513", museumID: "moma", number: "513", name: "Collection 1880s–1940s",
                       introduction: "Gallery 513 on Floor 5.",
                       artwork: "Self-Portrait with Cropped Hair",
                       about: "Kahlo painted herself in a man’s suit, with her cut hair around her, soon after her divorce from Diego Rivera.",
                       observation: "Look at what lies on the floor around her. What story does it tell?",
                       artist: "Frida Kahlo", date: "1940",
                       artworkSource: "https://www.moma.org/collection/works/78333"),
        ExhibitionArea(id: "moma-515", museumID: "moma", number: "515", name: "Collection 1880s–1940s",
                       introduction: "Gallery 515 on Floor 5.",
                       artwork: "Water Lilies",
                       about: "In his last years Monet painted the pond in his garden on very large canvases.",
                       observation: "Stand close, then far away. Where does the water end and the sky begin?",
                       artist: "Claude Monet", date: "1914–26",
                       artworkSource: "https://www.moma.org/collection/works/80220"),
        ExhibitionArea(id: "moma-517", museumID: "moma", number: "517", name: "Collection 1880s–1940s",
                       introduction: "Gallery 517 on Floor 5.",
                       artwork: "The Persistence of Memory",
                       about: "Soft, melting watches in a dreamlike landscape. It is one of the best-known Surrealist paintings.",
                       observation: "The painting is small. How does its size change how you look at it?",
                       artist: "Salvador Dalí", date: "1931",
                       artworkSource: "https://www.moma.org/collection/works/79018"),
        ExhibitionArea(id: "moma-521", museumID: "moma", number: "521", name: "Collection 1880s–1940s",
                       introduction: "Gallery 521 on Floor 5.",
                       artwork: "Christina’s World",
                       about: "A woman in a field looks toward a farmhouse in Maine. She is based on the artist’s neighbor, Anna Christina Olson.",
                       observation: "Follow the line from her hand to the house. How far does it feel?",
                       artist: "Andrew Wyeth", date: "1948",
                       artworkSource: "https://www.moma.org/collection/works/78455"),
        ExhibitionArea(id: "moma-402", museumID: "moma", number: "402", name: "Collection 1950s–1970s",
                       introduction: "Gallery 402 on Floor 4.",
                       artwork: "Vir Heroicus Sublimis",
                       about: "A red canvas almost 18 feet wide, crossed by thin vertical lines that Newman called zips.",
                       observation: "Stand close, as the artist wanted. How do the thin lines divide the red?",
                       artist: "Barnett Newman", date: "1950–51",
                       artworkSource: "https://www.moma.org/collection/works/79250"),
        ExhibitionArea(id: "moma-408", museumID: "moma", number: "408", name: "Collection 1950s–1970s",
                       introduction: "Gallery 408 on Floor 4.",
                       artwork: "Flag",
                       about: "Johns made the American flag from hot wax paint, oil paint, and newspaper on fabric.",
                       observation: "Look at the surface. Can you find the newspaper under the paint?",
                       artist: "Jasper Johns", date: "1954–55",
                       artworkSource: "https://www.moma.org/collection/works/78805"),
        ExhibitionArea(id: "moma-412", museumID: "moma", number: "412", name: "Collection 1950s–1970s",
                       introduction: "Gallery 412 on Floor 4.",
                       artwork: "Campbell’s Soup Cans",
                       about: "Thirty-two canvases, one for each soup flavor that Campbell’s sold at the time.",
                       observation: "Find the differences between the cans. Are any two the same?",
                       artist: "Andy Warhol", date: "1962",
                       artworkSource: "https://www.moma.org/collection/works/79809"),
        ExhibitionArea(id: "moma-420", museumID: "moma", number: "420", name: "Collection 1950s–1970s",
                       introduction: "Gallery 420 on Floor 4.",
                       artwork: "Gold Marilyn Monroe",
                       about: "Warhol made this in 1962, the year Marilyn Monroe died, from a publicity photo of her.",
                       observation: "Notice how small the face is in all that gold. Why leave so much space?",
                       artist: "Andy Warhol", date: "1962",
                       artworkSource: "https://www.moma.org/collection/works/79737")
    ]

    // The American Museum of Natural History route. Hall names follow the museum's
    // printable map, and the halls have no numbers. Facts come from the museum's
    // exhibit pages, read on December 11, 2026. The observation prompts are my own.
    // Here "artist" says what the object is, because nobody signed a meteorite.
    static let amnhAreas = [
        ExhibitionArea(id: "amnh-ocean-life", museumID: "amnh", number: "", name: "Ocean Life",
                       introduction: "The Milstein Family Hall of Ocean Life has models of more than 750 sea creatures, from coral reefs to the deep sea.",
                       artwork: "Blue Whale",
                       about: "This 94-foot model weighs 21,000 pounds and hangs from the ceiling on a single steel pipe. It has been here since the hall opened in 1969.",
                       observation: "Find the belly button, about four-fifths of the way down the body. It was added in a later renovation.",
                       artist: "Foam and fiberglass model", date: "1969",
                       artworkSource: "https://www.amnh.org/exhibitions/permanent/ocean-life/blue-whale"),
        ExhibitionArea(id: "amnh-meteorites", museumID: "amnh", number: "", name: "Meteorites",
                       introduction: "The Arthur Ross Hall of Meteorites shows more than 130 meteorites, with Moon rocks from the Apollo missions and rare pieces of Mars.",
                       artwork: "Ahnighito",
                       about: "This 34-ton piece of iron is part of the Cape York meteorite, which landed in Greenland thousands of years ago. It is the largest meteorite on display in any museum.",
                       observation: "Look at the posts under it. They go through the floor to the bedrock under the building.",
                       artist: "Iron meteorite", date: "about 4.5 billion years old",
                       artworkSource: "https://www.amnh.org/exhibitions/permanent/meteorites/meteorites/ahnighito"),
        ExhibitionArea(id: "amnh-gems-minerals", museumID: "amnh", number: "", name: "Gems and Minerals",
                       introduction: "The Mignone Halls of Gems and Minerals show more than 5,000 specimens from 98 countries, and how minerals form and are used.",
                       artwork: "Star of India",
                       about: "At just over 563 carats, this is the largest gem-quality star sapphire known. It is about 2 billion years old.",
                       observation: "Look for the star on its surface. It comes from tiny traces of another mineral inside the stone.",
                       artist: "Star sapphire", date: "about 2 billion years old",
                       artworkSource: "https://www.amnh.org/exhibitions/permanent/gems-minerals/star-of-india2"),
        ExhibitionArea(id: "amnh-african-mammals", museumID: "amnh", number: "", name: "African Mammals",
                       introduction: "The Akeley Hall of African Mammals has 28 habitat dioramas around a group of elephants. Carl Akeley first planned the hall in 1909.",
                       artwork: "African Elephants",
                       about: "Eight elephants stand together in the middle of the hall. The African elephant is the largest living land mammal.",
                       observation: "Walk around the group. Both male and female African elephants have tusks. How many can you count?",
                       artist: "Freestanding group of eight", date: "hall first planned in 1909",
                       artworkSource: "https://www.amnh.org/exhibitions/permanent/african-mammals/african-elephant"),
        ExhibitionArea(id: "amnh-rotunda", museumID: "amnh", number: "", name: "Rotunda",
                       introduction: "The Theodore Roosevelt Rotunda is the grand hall behind the Central Park West entrance.",
                       artwork: "Barosaurus and Allosaurus",
                       about: "A Barosaurus rears up 50 feet in front of a stalking Allosaurus. It is the world's tallest freestanding dinosaur mount, built from casts because the real fossils are too heavy.",
                       observation: "Walk on the path between the two dinosaurs and look up. Can you find the young Barosaurus?",
                       artist: "Skeleton casts", date: "on view since the 1990s",
                       artworkSource: "https://www.amnh.org/exhibitions/permanent/theodore-roosevelt-memorial/roosevelt-rotunda/barosaurus-and-allosaurus"),
        ExhibitionArea(id: "amnh-pacific-peoples", museumID: "amnh", number: "", name: "Pacific Peoples",
                       introduction: "The Margaret Mead Hall of Pacific Peoples shows cultures of the South Pacific islands, with dance masks from New Ireland and shadow puppets from Java.",
                       artwork: "Rapa Nui (Easter Island) Moai Cast",
                       about: "The moai of Rapa Nui are towering figures of ancestors, carved from volcanic rock. This plaster cast comes from a mold made on a museum expedition in 1934–1935.",
                       observation: "Compare the size of the head with the rest of the figure. There are 887 moai on the island.",
                       artist: "Plaster cast", date: "mold made 1934–1935",
                       artworkSource: "https://www.amnh.org/exhibitions/permanent/pacific-peoples/easter-island-moai-cast"),
        ExhibitionArea(id: "amnh-saurischian", museumID: "amnh", number: "", name: "Saurischian Dinosaurs",
                       introduction: "This hall shows one of the two major groups of dinosaurs. Saurischians have grasping hands, with the thumb set apart from the other fingers.",
                       artwork: "Tyrannosaurus rex",
                       about: "Barnum Brown found this skeleton at Big Dry Creek, Montana, in 1908. The mount is about 45 percent real fossil and stands in a stalking pose, with its head low and tail out.",
                       observation: "Look at the 4-foot jaw and the 6-inch teeth. Then find the tiny arms.",
                       artist: "Fossil skeleton", date: "found in 1908",
                       artworkSource: "https://www.amnh.org/exhibitions/permanent/saurischian-dinosaurs/tyrannosaurus-rex"),
        ExhibitionArea(id: "amnh-ornithischian", museumID: "amnh", number: "", name: "Ornithischian Dinosaurs",
                       introduction: "This hall shows the other major group of dinosaurs. Ornithischians have a hip bone that points backward, which may have helped hold a big stomach for digesting plants.",
                       artwork: "Triceratops",
                       about: "This Triceratops is 65 million years old. It has a large frill at the back of its skull, two long horns over its eyes, and a smaller horn on its nose.",
                       observation: "Look at the side of the skull for a partly healed injury, maybe from a fight with another Triceratops.",
                       artist: "Fossil skeleton", date: "65 million years old",
                       artworkSource: "https://www.amnh.org/exhibitions/permanent/ornithischian-dinosaurs/triceratops")
    ]

    static let areas = metAreas + momaAreas + amnhAreas

    static func areas(for museumID: String) -> [ExhibitionArea] {
        var result: [ExhibitionArea] = []
        for area in areas {
            if area.museumID == museumID {
                result.append(area)
            }
        }
        return result
    }

    static func area(_ id: String) -> ExhibitionArea? {
        for area in areas {
            if area.id == id {
                return area
            }
        }
        return nil
    }

    static func museumName(_ id: String) -> String {
        for museum in places {
            if museum.id == id {
                return museum.name
            }
        }
        return "Unknown place"
    }

    // Name for a check-in: "MoMA · Gallery 501" for a gallery, or just the museum name.
    static func placeName(_ id: String) -> String {
        if let room = FloorMapData.shared.room(id) {
            if room.number == "" {
                return "\(museumName(room.museumID)) · \(room.name)"
            }
            return "\(museumName(room.museumID)) · Gallery \(room.number)"
        }
        return museumName(id)
    }
}
