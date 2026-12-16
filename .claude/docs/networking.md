# Networking: URLSession

**Not built yet.** The app uses dummy data for now. This is the agreed shape for when the API exists. The code below was type-checked for iOS 26 in Swift 6 mode.

Decisions: URLSession with async/await, no third-party client, one `APIClient`, one typed `Endpoint` per request, decoding always off the main thread.

```swift
nonisolated enum HTTPMethod: String, Sendable {
    case get = "GET", post = "POST", put = "PUT", patch = "PATCH", delete = "DELETE"
}

nonisolated struct Endpoint<Response: Decodable & Sendable>: Sendable {
    var method: HTTPMethod = .get
    var path: String
    var query: [URLQueryItem] = []
    var body: (any Encodable & Sendable)?
}

nonisolated enum APIError: Error {
    case unauthorized
    case server(status: Int)
    case invalidResponse
}

protocol TokenProviding: Sendable {
    func accessToken() async throws -> String?
}

nonisolated struct APIClient: Sendable {
    let baseURL: URL
    let tokens: any TokenProviding
    var session: URLSession = .shared

    /// `@concurrent` moves the whole call off the main actor: encoding, waiting and decoding.
    @concurrent
    func send<Response>(_ endpoint: Endpoint<Response>) async throws -> Response {
        var request = URLRequest(url: baseURL.appending(path: endpoint.path).appending(queryItems: endpoint.query))
        request.httpMethod = endpoint.method.rawValue
        if let body = endpoint.body {
            request.httpBody = try JSONEncoder.api.encode(body)
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        if let token = try await tokens.accessToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
        switch http.statusCode {
        case 200..<300: return try JSONDecoder.api.decode(Response.self, from: data)
        case 401: throw APIError.unauthorized
        default: throw APIError.server(status: http.statusCode)
        }
    }
}

extension JSONDecoder {
    nonisolated static var api: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}
// JSONEncoder.api mirrors it with .convertToSnakeCase and .iso8601
```

## Using it

```swift
nonisolated struct AdviceDTO: Decodable, Sendable { let id: String; let text: String; let dueBy: Date }

extension Endpoint where Response == [AdviceDTO] {
    static var openAdvice: Self { Endpoint(path: "advice", query: [URLQueryItem(name: "status", value: "open")]) }
}

func load() async {                                  // in a view model, main actor
    do { items = try await api.send(.openAdvice) }   // decoded in the background, assigned on main
    catch is CancellationError { }
    catch { failed = true }
}
```

## Rules

- **Tokens** live in the Keychain, behind an `actor`. On a 401 that actor refreshes once and the request is retried once. Parallel 401s wait for the same refresh.
- **DTOs are not models.** Map a DTO to a model in the service, so an API change stays out of the UI.
- **Retries:** only `GET`, and only for connection errors. Never retry a `POST` automatically.
- **Logs:** never log tokens, passwords, emails or response bodies in release builds.
- **Dates** are sent in UTC and shown in the user's time zone. `.iso8601` rejects fractional seconds, so agree on the format with the backend first.
- **Tests** use a `URLProtocol` stub in a `URLSessionConfiguration`, not a protocol around URLSession.
- **Every screen that loads** has loading, empty and error states, and the error state has a retry button.
