// Upload and listener references: class MoGallery and MoLobby.
// https://github.com/molab-itp/98-MoGallery-Private

import FirebaseFirestore
import FirebaseStorage
import Observation
import UIKit

@MainActor
@Observable
class BoardModel {
    var photos: [BoardPhoto] = []
    var message = ""
    var isUploading = false
    var isLoading = false

    @ObservationIgnored private var listener: ListenerRegistration?
    @ObservationIgnored private var userID = ""
    @ObservationIgnored private var sessionID = UUID()
    @ObservationIgnored private var moveVersions: [String: Int] = [:]

    deinit {
        listener?.remove()
    }

    private var collection: CollectionReference {
        Firestore.firestore()
            .collection("gstore")
            .document("johnny-photo-board")
            .collection("photos")
    }

    // Firestore listener example:
    // https://firebase.google.com/docs/firestore/query-data/listen
    func start(userID: String) {
        stop()
        guard !userID.isEmpty else { return }
        self.userID = userID
        isLoading = true
        let currentSession = sessionID

        listener = collection.order(by: "createdAt").addSnapshotListener { [weak self] snapshot, error in
            Task { @MainActor [weak self] in
                guard let self, self.sessionID == currentSession else { return }
                self.isLoading = false

                if let error {
                    self.message = "Could not load the board: \(error.localizedDescription)"
                    return
                }
                guard let snapshot else { return }

                self.photos = snapshot.documents.compactMap { document in
                    let data = document.data()
                    guard let ownerID = data["ownerID"] as? String,
                          !ownerID.isEmpty,
                          let imageURL = data["imageURL"] as? String,
                          URL(string: imageURL)?.scheme == "https",
                          let x = data["x"] as? Double, x.isFinite,
                          let y = data["y"] as? Double, y.isFinite else {
                        return nil
                    }

                    return BoardPhoto(
                        id: document.documentID,
                        ownerID: ownerID,
                        ownerName: data["ownerName"] as? String ?? "",
                        imageURL: imageURL,
                        x: min(max(x, 0), 1),
                        y: min(max(y, 0), 1)
                    )
                }
            }
        }
    }

    func stop() {
        listener?.remove()
        listener = nil
        sessionID = UUID()
        userID = ""
        photos = []
        moveVersions = [:]
        message = ""
        isUploading = false
        isLoading = false
    }

    // Upload and download URL example:
    // https://firebase.google.com/docs/storage/ios/upload-files
    func upload(data: Data, userID: String, userName: String) async {
        guard self.userID == userID, !userID.isEmpty, !isUploading else { return }
        let currentSession = sessionID
        isUploading = true
        message = ""
        defer {
            if sessionID == currentSession {
                isUploading = false
            }
        }

        guard let imageData = resizedJPEG(data) else {
            message = "Could not read this photo."
            return
        }

        let id = UUID().uuidString
        let imageRef = Storage.storage()
            .reference(withPath: "-mo/johnny-photo-board/\(userID)/\(id).jpeg")
        let metadata = StorageMetadata()
        metadata.contentType = "image/jpeg"

        do {
            _ = try await imageRef.putDataAsync(imageData, metadata: metadata)
            guard sessionID == currentSession else { return }
            let url = try await imageRef.downloadURL()
            guard sessionID == currentSession else { return }

            let values: [String: Any] = [
                "ownerID": userID,
                "ownerName": userName,
                "imageURL": url.absoluteString,
                "x": Double.random(in: 0...1),
                "y": Double.random(in: 0...1),
                "createdAt": FieldValue.serverTimestamp()
            ]
            try await collection.document(id).setData(values)
            guard sessionID == currentSession else { return }
            message = "Photo added."
        } catch {
            guard sessionID == currentSession else { return }
            message = "Could not add the photo: \(error.localizedDescription)"
        }
    }

    func move(photo: BoardPhoto, x: Double, y: Double, userID: String) {
        guard self.userID == userID, !userID.isEmpty,
              photo.ownerID == userID, x.isFinite, y.isFinite,
              let index = photos.firstIndex(where: { $0.id == photo.id }),
              photos[index].ownerID == userID else { return }

        let x = min(max(x, 0), 1)
        let y = min(max(y, 0), 1)
        photos[index].x = x
        photos[index].y = y
        message = ""
        let currentSession = sessionID
        let version = (moveVersions[photo.id] ?? 0) + 1
        moveVersions[photo.id] = version

        // Save once when the finger leaves the screen.
        collection.document(photo.id).updateData(["x": x, "y": y]) { [weak self] error in
            Task { @MainActor [weak self] in
                guard let self, self.sessionID == currentSession,
                      self.moveVersions[photo.id] == version else { return }
                if let error {
                    // The listener also receives the position restored by Firestore.
                    self.message = "Could not save the position: \(error.localizedDescription)"
                }
            }
        }
    }

    private func resizedJPEG(_ data: Data) -> Data? {
        guard let image = UIImage(data: data),
              image.size.width > 0, image.size.height > 0 else { return nil }

        let scale = min(1, 1024 / max(image.size.width, image.size.height))
        let size = CGSize(width: max(1, floor(image.size.width * scale)),
                          height: max(1, floor(image.size.height * scale)))
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        let resized = renderer.image { context in
            UIColor.white.setFill()
            context.fill(CGRect(origin: .zero, size: size))
            image.draw(in: CGRect(origin: .zero, size: size))
        }
        return resized.jpegData(compressionQuality: 0.8)
    }
}
