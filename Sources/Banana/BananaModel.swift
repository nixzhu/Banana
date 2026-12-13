public import Foundation
import yyjson

public protocol BananaModel {
    init(json: BananaJSON)
}

extension BananaModel {
    public static func decode(
        from data: Data,
        at path: [BananaPathItem] = [],
        allowingJSON5: Bool = false
    ) -> Self {
        data.withUnsafeBytes { buffer in
            readJSON(buffer, at: path, allowingJSON5: allowingJSON5) {
                .init(json: $0)
            }
        } ?? .init(json: .init(pointer: nil))
    }

    public static func decode(
        from string: String,
        at path: [BananaPathItem] = [],
        allowingJSON5: Bool = false,
        using encoding: String.Encoding = .utf8
    ) -> Self {
        readJSON(
            from: string,
            at: path,
            allowingJSON5: allowingJSON5,
            using: encoding,
            fallback: .init(json: .init(pointer: nil))
        ) {
            .init(json: $0)
        }
    }
}

extension Dictionary where Key == String, Value: BananaModel {
    public static func decode(
        from data: Data,
        at path: [BananaPathItem] = [],
        allowingJSON5: Bool = false
    ) -> Self {
        data.withUnsafeBytes { buffer in
            readJSON(buffer, at: path, allowingJSON5: allowingJSON5) { json in
                json.dictionary().mapValues { .init(json: $0) }
            }
        } ?? [:]
    }

    public static func decode(
        from string: String,
        at path: [BananaPathItem] = [],
        allowingJSON5: Bool = false,
        using encoding: String.Encoding = .utf8
    ) -> Self {
        readJSON(
            from: string,
            at: path,
            allowingJSON5: allowingJSON5,
            using: encoding,
            fallback: [:]
        ) { json in
            json.dictionary().mapValues { .init(json: $0) }
        }
    }
}

extension Array where Element: BananaModel {
    public static func decode(
        from data: Data,
        at path: [BananaPathItem] = [],
        allowingJSON5: Bool = false
    ) -> Self {
        data.withUnsafeBytes { buffer in
            readJSON(buffer, at: path, allowingJSON5: allowingJSON5) { json in
                json.array().map { .init(json: $0) }
            }
        } ?? []
    }

    public static func decode(
        from string: String,
        at path: [BananaPathItem] = [],
        allowingJSON5: Bool = false,
        using encoding: String.Encoding = .utf8
    ) -> Self {
        readJSON(
            from: string,
            at: path,
            allowingJSON5: allowingJSON5,
            using: encoding,
            fallback: []
        ) { json in
            json.array().map { .init(json: $0) }
        }
    }
}

private func readJSON<T>(
    from string: String,
    at path: [BananaPathItem],
    allowingJSON5: Bool,
    using encoding: String.Encoding,
    fallback: @autoclosure () -> T,
    _ body: (BananaJSON) -> T
) -> T {
    if encoding == .utf8 {
        var string = string

        return string.withUTF8 { buffer in
            readJSON(UnsafeRawBufferPointer(buffer), at: path, allowingJSON5: allowingJSON5, body)
        } ?? fallback()
    }

    guard let data = string.data(using: encoding) else {
        return fallback()
    }

    return data.withUnsafeBytes { buffer in
        readJSON(buffer, at: path, allowingJSON5: allowingJSON5, body)
    } ?? fallback()
}

private func readJSON<T>(
    _ bytes: UnsafeRawBufferPointer,
    at path: [BananaPathItem],
    allowingJSON5: Bool,
    _ body: (BananaJSON) -> T
) -> T? {
    let bound = bytes.bindMemory(to: CChar.self)

    guard let doc = yyjson_read(
        bound.baseAddress,
        bound.count,
        allowingJSON5 ? YYJSON_READ_JSON5 : YYJSON_READ_NOFLAG
    )
    else { return nil }

    defer {
        yyjson_doc_free(doc)
    }

    return body(BananaJSON(pointer: yyjson_doc_get_root(doc)).at(path))
}

extension BananaJSON {
    fileprivate func at(_ path: [BananaPathItem]) -> Self {
        var json = self

        for item in path {
            switch item {
            case .key(let key):
                json = json[key]
            case .index(let index):
                json = json[index]
            }
        }

        return json
    }
}
