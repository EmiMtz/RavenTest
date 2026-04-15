# Raven iOS Technical Test

This project integrates the Most Popular Articles API from The New York Times in a SwiftUI application focused on clarity, reliability, and maintainability. The goal was to solve the exercise with current iOS practices, keeping the implementation intentionally simple while still reflecting the standards I would apply in a production codebase.

## Overview

The app loads the most popular articles from The New York Times, supports the `viewed`, `emailed`, and `shared` categories, and lets the user switch between the available time windows of 1, 7, and 30 days. Each article can be opened into a detail screen that highlights the title, author, publication date, summary, and a link to the original article.

Beyond the happy path, the implementation also covers two areas that were especially important in the exercise: resilient error handling and offline access. When the network request fails, the app falls back to the most recent cached response available for the selected query, so the user can still browse previously loaded content without connectivity.

## Architecture

I structured the app around a lightweight MVVM approach with a repository boundary between presentation and data access.

- SwiftUI handles composition, navigation, and rendering.
- The view model owns the state of the screen, including loading, filters, refresh, empty states, and error messaging.
- The repository coordinates remote data and local persistence behind a single interface.
- The API service is responsible for networking, request construction, response validation, and mapping transport errors into app-level failures.
- A small file-based cache persists the last successful response for each query combination.

This structure keeps the UI free of infrastructure concerns and makes the behavior easy to validate with unit tests.

## Implementation Notes

I deliberately kept the persistence layer lightweight. Since the exercise only requires storing and recovering a read-only feed, a JSON cache in `Application Support` provides a good trade-off between simplicity and usefulness. It satisfies the offline requirement without introducing the extra complexity of a database-backed solution such as Core Data or SwiftData.

The same principle guided the rest of the implementation. Foundation and SwiftUI are enough for the scope of the exercise, so I avoided external dependencies and focused instead on clear boundaries, predictable flow, and testability.

## Coverage

The project addresses the exercise in the following areas:

- authenticated requests using the provided API key
- support for `viewed`, `emailed`, and `shared`
- article list and article detail flows
- robust network and decoding error handling
- offline fallback using locally persisted data
- unit tests using the `Testing` framework
- a documented architectural approach and rationale

Additional notes on design decisions and trade-offs are documented in [ARCHITECTURE.md](ARCHITECTURE.md).

## Running the Project

1. Open `ravenTest.xcodeproj`.
2. Select the `ravenTest` scheme.
3. Run the app on an iOS Simulator.

The API key is exposed through the generated `Info.plist` using the `NYTAPIKey` entry and also has a fallback to the value provided in the exercise, which keeps the project runnable without extra setup.

## Tests

The unit test suite covers request construction, error mapping, DTO-to-domain mapping, cache persistence, repository behavior, and view model state transitions.
