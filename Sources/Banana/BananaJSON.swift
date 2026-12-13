public import yyjson

@dynamicMemberLookup public struct BananaJSON {
    @usableFromInline let pointer: UnsafeMutablePointer<yyjson_val>?

    public init(pointer: UnsafeMutablePointer<yyjson_val>?) {
        self.pointer = pointer
    }

    @inlinable public subscript(dynamicMember member: String) -> Self {
        self[member]
    }

    @inlinable public subscript(key: String) -> Self {
        var key = key

        let value = key.withUTF8 { buffer -> UnsafeMutablePointer<yyjson_val>? in
            guard let baseAddress = buffer.baseAddress else {
                return yyjson_obj_getn(pointer, "", 0)
            }

            let keyPointer = UnsafeRawPointer(baseAddress).assumingMemoryBound(to: CChar.self)
            return yyjson_obj_getn(pointer, keyPointer, buffer.count)
        }

        return .init(pointer: value)
    }

    @inlinable public subscript(index: Int) -> Self {
        guard index >= 0 else {
            return .init(pointer: nil)
        }

        return .init(pointer: yyjson_arr_get(pointer, index))
    }
}

extension BananaJSON {
    @inlinable public func rawBool() -> Bool? {
        guard yyjson_is_bool(pointer) else {
            return nil
        }

        return yyjson_get_bool(pointer)
    }

    @inlinable public func rawInt() -> Int? {
        if yyjson_is_uint(pointer) {
            return Int(exactly: yyjson_get_uint(pointer))
        }

        if yyjson_is_sint(pointer) {
            return Int(exactly: yyjson_get_sint(pointer))
        }

        return nil
    }

    @inlinable public func rawDouble() -> Double? {
        guard yyjson_is_num(pointer) else {
            return nil
        }

        return yyjson_get_num(pointer)
    }

    @inlinable public func rawString() -> String? {
        Self.string(from: pointer)
    }
}

extension BananaJSON {
    @inlinable public func dictionary() -> [String: Self] {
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
}

extension BananaJSON {
    @inlinable public func array() -> [Self] {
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
    @inlinable public func parse<T>(_ action: (Self) -> T) -> T {
        action(self)
    }

    @inlinable public func parse<T>(_ action: (Self) -> T?) -> T? {
        action(self)
    }
}

extension BananaJSON {
    /// yyjson strings can contain interior NUL bytes. `String(cString:)` would stop at the first one.
    @inlinable static func string(from value: UnsafeMutablePointer<yyjson_val>?) -> String? {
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
