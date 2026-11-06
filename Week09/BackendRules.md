# Photo Board rules for the course administrator

Status: these snippets have not been deployed. The student's school account currently has no project access in the Firebase console.

Please merge these rules into the existing course rules. **Do not replace the entire course ruleset with this file.** Keep the other class namespaces working. The snippets assume rules version 2.

Review every existing broad `allow` that also matches these paths. Exclude `johnny-photo-board` from those broad permissions before adding these rules. Firebase allows a request when any matching rule allows it; a stricter match or `if false` cannot override another matching `allow`. See [Firestore overlapping rules](https://firebase.google.com/docs/firestore/security/rules-structure#overlapping_match_statements) and [Storage overlapping rules](https://firebase.google.com/docs/storage/security/core-syntax#overlapping_match_statements).

## Firestore

Add this match inside the existing `service cloud.firestore` / `match /databases/{database}/documents` block. It applies only to this board's photo documents.

```text
match /gstore/johnny-photo-board/photos/{photoID} {
  function validPosition() {
    let data = request.resource.data;
    return data.x is number && data.y is number
      && data.x >= 0 && data.x <= 1
      && data.y >= 0 && data.y <= 1;
  }

  function validNewPhoto() {
    let data = request.resource.data;
    let fields = ['ownerID', 'ownerName', 'imageURL', 'x', 'y', 'createdAt'];
    return data.keys().hasAll(fields)
      && data.keys().hasOnly(fields)
      && data.ownerID is string
      && data.ownerName is string
      && data.imageURL is string
      && data.imageURL.matches('https://.*')
      && data.createdAt is timestamp
      && data.createdAt == request.time
      && validPosition();
  }

  allow read: if request.auth != null;

  allow create: if request.auth != null
    && request.resource.data.ownerID == request.auth.uid
    && validNewPhoto();

  allow update: if request.auth != null
    && resource.data.ownerID == request.auth.uid
    && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['x', 'y'])
    && validPosition();

  allow delete: if false;
}
```

The app writes `createdAt` using `FieldValue.serverTimestamp()`. Updates can change only `x` and `y`, so the owner, name, image URL, and creation time remain unchanged. Reference: [Firestore field validation](https://firebase.google.com/docs/firestore/security/rules-fields).

## Storage

Add this match inside the existing `service firebase.storage` / `match /b/{bucket}/o` block. It matches the app's `-mo/johnny-photo-board/{uid}/{UUID}.jpeg` uploads.

```text
match /-mo/johnny-photo-board/{uid}/{fileName} {
  allow read: if request.auth != null;

  allow create: if request.auth != null
    && request.auth.uid == uid
    && resource == null
    && fileName.matches('.*[.]jpeg')
    && request.resource.contentType == 'image/jpeg'
    && request.resource.size > 0
    && request.resource.size <= 5 * 1024 * 1024;

  allow update, delete: if false;
}
```

Storage `create` covers uploading file contents; `update` covers metadata changes. The `resource == null` check is needed to reject overwriting an existing file. See [Storage operations](https://firebase.google.com/docs/storage/security/core-syntax#granular_operations) and [Storage resource reference](https://firebase.google.com/docs/reference/security/storage#resource).

The app uses Firebase download URLs to display images. Treat those URLs as shareable links: a person holding a token download URL may retrieve its image without signing into this app.

## Checks before deployment

In an isolated test environment, verify that a signed-in user can upload a JPEG and create a photo with their own `ownerID`; a second user can read it but cannot move it. Verify that the owner can change only `x` and `y` within `0...1`. Reject unsigned requests, forged ownership, extra fields, changes to the image URL, deletion, non-JPEG uploads, files over 5 MiB, and a second upload to an existing filename. No deployment or cloud test has been performed from this file.
