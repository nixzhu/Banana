[![](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fnixzhu%2FBanana%2Fbadge%3Ftype%3Dswift-versions)](https://swiftpackageindex.com/nixzhu/Banana)
[![](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fnixzhu%2FBanana%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/nixzhu/Banana)

# Banana

A lightweight, high-performance JSON decoder built on [yyjson](https://github.com/ibireme/yyjson). Your types conform to `BananaDecodable` and read each field from a `BananaJSON` value.

## Example

The sample reads this document:

```json
{
    "profile": {
        "nickname": "NIX",
        "username": "@nixzhu@mastodon.social",
        "avatar": {
            "url": "https://example.com/nixzhu.png",
            "width": 200,
            "height": 200
        }
    },
    "toots": [
        {
            "id": 1,
            "content": "Hello World!",
            "created_at": "2024-10-05T09:41:00.789Z"
        },
        {
            "id": 2,
            "content": "How do you do?",
            "created_at": "2025-04-29T22:23:24.567Z"
        }
    ]
}
```

`BananaJSON` reads a bool, number, or string with `rawBool()`, `rawInt()`, `rawDouble()`, and `rawString()`. You choose the Swift type and the fallback for a missing or invalid value. [`BananaJSON+API.swift`](Tests/BananaTests/BananaJSON+API.swift) also has optional readers and more conversions. These helpers cover the sample:

```swift
import Foundation
import Banana

extension BananaJSON {
    func int(fallback: Int = 0) -> Int {
        rawInt() ?? fallback
    }

    func double(fallback: Double = 0) -> Double {
        rawDouble() ?? fallback
    }
    
    func string(fallback: String = "") -> String {
        rawString() ?? fallback
    }

    func url(fallback: URL = .init(string: "/")!) -> URL {
        if let string = rawString(),
           let url = URL(string: string)
        {
            return url
        }

        return fallback
    }

    func iso8601Date(fallback: Date = .distantPast) -> Date {
        if let string = rawString(),
           let date = try? Date(string, strategy: .iso8601)
        {
            return date
        }

        return fallback
    }
}
```

A type conforms to `BananaDecodable` and copies values out in `init(from:)`. A key that is an identifier can be read as a property, such as `json.nickname` or `json.created_at`. Any key can be read with a subscript. `decode()` builds a nested value. Arrays and string-keyed dictionaries conform when their elements do, so the same call reads one value, an array, or an object.

```swift
import Foundation
import Banana

struct Mastodon: BananaDecodable {
    let profile: Profile
    let toots: [Toot]

    init(from json: BananaJSON) {
        profile = json.profile.decode()
        toots = json.toots.decode()
    }
}

extension Mastodon {
    struct Profile: BananaDecodable {
        let nickname: String
        let username: String
        let avatar: Avatar

        init(from json: BananaJSON) {
            nickname = json.nickname.string()
            username = json.username.string()
            avatar = json.avatar.decode()
        }
    }
}

extension Mastodon.Profile {
    struct Avatar: BananaDecodable {
        let url: URL
        let width: Double
        let height: Double

        init(from json: BananaJSON) {
            url = json["url"].url()
            width = json.width.double()
            height = json.height.double()
        }
    }
}

extension Mastodon {
    struct Toot: BananaDecodable {
        let id: Int
        let content: String
        let createdAt: Date

        init(from json: BananaJSON) {
            id = json.id.int()
            content = json.content.string()
            createdAt = json.created_at.iso8601Date()
        }
    }
}
```

`map` converts one value with a function when that conversion is not worth a new method:

```swift
let id = json.id.map { json -> Int in
    json.rawInt() ?? Int(json.rawString() ?? "") ?? 0
}
```

## Decoding

`decode(from:)` accepts a `String` or `Data`. It always returns a value. Invalid JSON, a missing path, or a value of the wrong shape becomes an empty value or an empty collection, and each field uses the fallback you defined.

```swift
let fromString = Mastodon.decode(from: jsonString)
let fromData = Mastodon.decode(from: jsonData)
```

`at` walks to a nested value. A path can mix keys and indexes:

```swift
let avatar = Mastodon.Profile.Avatar.decode(from: jsonData, at: ["profile", "avatar"])
let toots = [Mastodon.Toot].decode(from: jsonData, at: ["toots"])
let toot = Mastodon.Toot.decode(from: jsonData, at: ["toots", 0])
```

`[String: Mastodon.Toot].decode(from:at:)` reads a JSON object in the same way. Pass `allowingJSON5: true` to accept [JSON5](https://json5.org).

`BananaJSON.with` parses a document once and passes the value to a closure. The closure still runs when parsing fails, and the value it receives is empty. Read that value inside the closure or inside `init(from:)`. It does not stay valid after the call returns.

```swift
let avatar = BananaJSON.with(jsonData, at: ["profile", "avatar"]) { json in
    json.decode(Mastodon.Profile.Avatar.self)
}
```

## Installation

Add Banana to your package:

```swift
// Package.swift
dependencies: [
    .package(url: "https://github.com/nixzhu/Banana.git", from: "1.0.0"),
]
```

Depend on the `Banana` product from the target that uses it:

```swift
.product(name: "Banana", package: "Banana")
```
