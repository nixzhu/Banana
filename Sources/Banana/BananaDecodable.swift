public import Foundation
import yyjson

public protocol BananaDecodable {
    init(from json: BananaJSON)
}

extension BananaDecodable {
    public static func decode(
        from data: Data,
        at path: [BananaPath] = [],
        allowingJSON5: Bool = false
    ) -> Self {
        BananaJSON.with(data, at: path, allowingJSON5: allowingJSON5) {
            .init(from: $0)
        }
    }

    public static func decode(
        from string: String,
        at path: [BananaPath] = [],
        allowingJSON5: Bool = false
    ) -> Self {
        BananaJSON.with(string, at: path, allowingJSON5: allowingJSON5) {
            .init(from: $0)
        }
    }
}

extension BananaJSON {
    public static func with<T>(
        _ data: Data,
        at path: [BananaPath] = [],
        allowingJSON5: Bool = false,
        _ body: (BananaJSON) -> T
    ) -> T {
        data.withUnsafeBytes { buffer in
            readJSON(buffer, at: path, allowingJSON5: allowingJSON5, body)
        } ?? body(.init(pointer: nil))
    }

    public static func with<T>(
        _ string: String,
        at path: [BananaPath] = [],
        allowingJSON5: Bool = false,
        _ body: (BananaJSON) -> T
    ) -> T {
        var string = string

        return string.withUTF8 { buffer in
            readJSON(
                UnsafeRawBufferPointer(buffer),
                at: path,
                allowingJSON5: allowingJSON5,
                body
            )
        } ?? body(.init(pointer: nil))
    }
}

private func readJSON<T>(
    _ bytes: UnsafeRawBufferPointer,
    at path: [BananaPath],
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
    fileprivate func at(_ path: [BananaPath]) -> Self {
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
