import SwiftUI
import PhotosUI
import FirebaseAuth
import GoogleSignInSwift

@MainActor
struct ContentView: View {
    @State private var login = LoginModel()
    @State private var board = BoardModel()
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var isReadingPhoto = false
    @State private var photoMessage = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                if let user = login.user {
                    GeometryReader { geometry in
                        ZStack(alignment: .topLeading) {
                            Rectangle().stroke(.secondary, lineWidth: 1)

                            if board.isLoading {
                                ProgressView()
                                    .frame(width: geometry.size.width, height: geometry.size.height)
                            } else if board.photos.isEmpty {
                                Text("Add a photo to start.")
                                    .frame(width: geometry.size.width, height: geometry.size.height)
                            }

                            ForEach(board.photos) { photo in
                                PhotoCardView(photo: photo, boardSize: geometry.size,
                                              currentUserID: user.uid) { x, y in
                                    board.move(photo: photo, x: x, y: y, userID: user.uid)
                                }
                                .zIndex(photo.ownerID == user.uid ? 1 : 0)
                            }
                        }
                        .clipped()
                    }
                    .aspectRatio(1, contentMode: .fit)

                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        Text("Add Photo")
                    }
                    .disabled(board.isUploading || isReadingPhoto)

                    if board.isUploading || isReadingPhoto {
                        ProgressView("Uploading…")
                    }

                    Text("Drag your photos to move them.")
                    if !board.message.isEmpty {
                        Text(board.message)
                    }
                } else {
                    Spacer()
                    GoogleSignInButton {
                        Task { await login.signIn() }
                    }
                    .frame(width: 230)
                    .disabled(login.isSigningIn)
                    if login.isSigningIn {
                        ProgressView()
                    }
                }

                if !login.message.isEmpty {
                    Text(login.message)
                }
                if !photoMessage.isEmpty {
                    Text(photoMessage)
                }
                Spacer()
            }
            .padding()
            .navigationTitle("Photo Board")
            .toolbar {
                if login.user != nil {
                    Button("Sign Out") { login.signOut() }
                        .disabled(board.isUploading || isReadingPhoto)
                }
            }
            .task(id: login.user?.uid) {
                photoMessage = ""
                if let user = login.user {
                    board.start(userID: user.uid)
                } else {
                    board.stop()
                }
            }
            .onChange(of: selectedPhoto) { _, item in
                guard let item, let user = login.user else { return }
                isReadingPhoto = true
                photoMessage = ""
                Task {
                    do {
                        if let data = try await item.loadTransferable(type: Data.self) {
                            await board.upload(data: data, userID: user.uid,
                                               userName: user.displayName ?? "User")
                        } else {
                            photoMessage = "Could not read this photo. Try another one."
                        }
                    } catch {
                        photoMessage = "Could not read this photo. Please try again."
                    }
                    isReadingPhoto = false
                    selectedPhoto = nil
                }
            }
        }
    }
}
