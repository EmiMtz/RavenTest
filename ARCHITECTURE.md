# Architecture

I approached this project with the intention of keeping the solution small, readable, and easy to reason about, while still treating it like a real application instead of a quick demo. The exercise is centered on API integration, state management, error handling, persistence, and code quality, so the architecture needed to support those concerns directly without introducing unnecessary ceremony.

The app is organized around three layers: presentation, domain, and data.

In the presentation layer, SwiftUI is responsible for composition and navigation, while the view model owns the state of the screen. That includes the selected filters, the loading lifecycle, refresh behavior, empty states, banner messaging, and the distinction between fresh content and cached content. Keeping those decisions in the view model allows the views to remain declarative and focused on rendering.

The domain layer defines the application model independently from the API payload. `Article`, `ArticlesQuery`, and `ArticlesLoadResult` represent the language of the app rather than the language of the network response. This helps avoid leaking transport details into the rest of the codebase and makes the behavior easier to test.

The data layer is intentionally split into small, focused responsibilities. The API service handles request construction, network execution, response validation, and decoding. The repository acts as the entry point for the rest of the app and coordinates the relationship between the remote source and the local cache. The cache store persists the latest successful payload to disk so the app can continue to provide useful content when connectivity is lost.

I chose this structure because the core complexity of the exercise is not the UI itself, but the interaction between remote data, local persistence, and screen state. A repository boundary keeps that coordination in one place. Without it, the view model would end up owning networking decisions, fallback logic, and persistence behavior at the same time, which would make the code harder to evolve and harder to verify with tests.

I also chose not to use a heavier persistence solution. For this use case, the data is read-only, there is no editing flow, there are no relationships to model, and the offline requirement can be satisfied by storing snapshots of successful responses. A JSON cache in `Application Support` is enough to meet the requirement cleanly and keeps the implementation straightforward to explain, debug, and maintain.

The same pragmatic reasoning applies to the rest of the stack. SwiftUI and Foundation are sufficient for this scope, so I preferred relying on native tools instead of introducing third-party dependencies. That keeps the project smaller, reduces moving parts, and makes the design decisions easier to defend.

From a requirements perspective, the implementation covers authenticated access to the Most Popular API, support for the requested popular-article paths, a list and detail experience, robust error handling, local persistence for offline access, and unit testing. It also leaves a clear path for future growth. If the product needed to evolve beyond the scope of this exercise, the next natural steps would be cache expiration policies, environment-based configuration, richer persistence rules, and UI-level testing for navigation and state presentation.

Overall, the intent behind the architecture was to keep the project disciplined without making it heavier than the problem requires. It is simple enough to move quickly, but structured enough to reflect the engineering standards I would expect in production code.
