import yyjson

/// A JSON value that stays valid while `BananaJSON.with` or a `BananaDecodable` initializer is running.
@dynamicMemberLookup public struct BananaJSON {
    let pointer: UnsafeMutablePointer<yyjson_val>?

    @inlinable public subscript(dynamicMember member: String) -> Self {
        self[member]
    }

    public subscript(key: String) -> Self {
        var key = key

        let value = key.withUTF8 { buffer -> UnsafeMutablePointer<yyjson_val>? in
            guard let baseAddress = buffer.baseAddress else {
                return yyjson_obj_getn(pointer, "", 0)
            }

            let bound = UnsafeRawBufferPointer(
                start: baseAddress,
                count: buffer.count
            )
            .bindMemory(to: CChar.self)

            return yyjson_obj_getn(pointer, bound.baseAddress, bound.count)
        }

        return .init(pointer: value)
    }

    public subscript(index: Int) -> Self {
        guard index >= 0 else {
            return .init(pointer: nil)
        }

        return .init(pointer: yyjson_arr_get(pointer, index))
    }
}

extension BananaJSON {
    public func rawBool() -> Bool? {
        guard yyjson_is_bool(pointer) else {
            return nil
        }

        return yyjson_get_bool(pointer)
    }

    public func rawInt() -> Int? {
        if yyjson_is_uint(pointer) {
            return Int(exactly: yyjson_get_uint(pointer))
        }

        if yyjson_is_sint(pointer) {
            return Int(exactly: yyjson_get_sint(pointer))
        }

        return nil
    }

    public func rawDouble() -> Double? {
        guard yyjson_is_num(pointer) else {
            return nil
        }

        return yyjson_get_num(pointer)
    }

    public func rawString() -> String? {
        Self.string(from: pointer)
    }
}

extension BananaJSON {
    public func dictionary() -> [String: Self] {
        let count = yyjson_obj_size(pointer)

        guard count > 0 else {
            return [:]
        }

        var result: [String: Self] = [:]
        result.reserveCapacity(count)

        var iter = yyjson_obj_iter()
        yyjson_obj_iter_init(pointer, &iter)

        while let keyPointer = yyjson_obj_iter_next(&iter) {
            guard let valuePointer = yyjson_obj_iter_get_val(keyPointer),
                  let key = Self.string(from: keyPointer)
            else {
                continue
            }

            result[key] = .init(pointer: valuePointer)
        }

        return result
    }

    public func array() -> [Self] {
        let count = yyjson_arr_size(pointer)

        guard count > 0 else {
            return []
        }

        var result: [Self] = []
        result.reserveCapacity(count)

        var iter = yyjson_arr_iter()
        yyjson_arr_iter_init(pointer, &iter)

        while let valuePointer = yyjson_arr_iter_next(&iter) {
            result.append(.init(pointer: valuePointer))
        }

        return result
    }
}

extension BananaJSON {
    @inlinable public func decode<T: BananaDecodable>(_ type: T.Type = T.self) -> T {
        type.init(from: self)
    }

    @inlinable public func map<T>(_ transform: (Self) -> T) -> T {
        transform(self)
    }
}

extension Array: BananaDecodable where Element: BananaDecodable {
    public init(from json: BananaJSON) {
        let count = yyjson_arr_size(json.pointer)

        guard count > 0 else {
            self = []
            return
        }

        var result: [Element] = []
        result.reserveCapacity(count)

        var iter = yyjson_arr_iter()
        yyjson_arr_iter_init(json.pointer, &iter)

        while let valuePointer = yyjson_arr_iter_next(&iter) {
            result.append(.init(from: .init(pointer: valuePointer)))
        }

        self = result
    }
}

extension Dictionary: BananaDecodable where Key == String, Value: BananaDecodable {
    public init(from json: BananaJSON) {
        let count = yyjson_obj_size(json.pointer)

        guard count > 0 else {
            self = [:]
            return
        }

        var result: [String: Value] = [:]
        result.reserveCapacity(count)

        var iter = yyjson_obj_iter()
        yyjson_obj_iter_init(json.pointer, &iter)

        while let keyPointer = yyjson_obj_iter_next(&iter) {
            guard let valuePointer = yyjson_obj_iter_get_val(keyPointer),
                  let key = BananaJSON.string(from: keyPointer)
            else {
                continue
            }

            result[key] = .init(from: .init(pointer: valuePointer))
        }

        self = result
    }
}

extension BananaJSON {
    /// yyjson strings can contain interior NUL bytes. `String(cString:)` would stop at the first one.
    fileprivate static func string(from value: UnsafeMutablePointer<yyjson_val>?) -> String? {
        guard let value, yyjson_is_str(value),
              let base = yyjson_get_str(value)
        else {
            return nil
        }

        let count = yyjson_get_len(value)

        guard count > 0 else {
            return ""
        }

        return .init(
            decoding: UnsafeRawBufferPointer(start: base, count: count),
            as: UTF8.self
        )
    }
}
