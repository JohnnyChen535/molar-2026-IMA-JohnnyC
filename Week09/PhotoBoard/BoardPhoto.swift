import Foundation

struct BoardPhoto: Identifiable {
    let id: String
    let ownerID: String
    let ownerName: String
    let imageURL: String
    var x: Double
    var y: Double
}
