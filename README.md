# BookReserve iOS

BookReserve iOS is the SwiftUI mobile client for the BookReserve library reservation platform.

## Stack

- Swift
- SwiftUI
- Xcode project
- Keychain-based JWT storage
- REST API integration with the NestJS backend

## Backend

The app currently targets the local backend URL:

```text
http://localhost:3000
```

When testing on a simulator or device, update the API base URL if needed in:

```text
bookreserve/APIClient.swift
```

## Run

1. Open `bookreserve.xcodeproj` in Xcode.
2. Select an iPhone simulator.
3. Run the app.

