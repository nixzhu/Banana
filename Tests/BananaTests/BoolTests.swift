import Testing
@testable import Banana

@Test func boolIfPresent_normal() {
    let jsonString = """
    {
        "a": true,
        "b": false,
        "c": 0,
        "d": 1,
        "e": -2,
        "f": 99.9,
        "g": "true",
        "h": "false",
        "i": "apple",
        "j": "0",
        "k": "1",
        "l": ""
    }
    """

    struct Model: BananaDecodable {
        let a: Bool?
        let b: Bool?
        let c: Bool?
        let d: Bool?
        let e: Bool?
        let f: Bool?
        let g: Bool?
        let h: Bool?
        let i: Bool?
        let j: Bool?
        let k: Bool?
        let l: Bool?

        init(from json: BananaJSON) {
            a = json.a.bool()
            b = json.b.bool()
            c = json.c.bool()
            d = json.d.bool()
            e = json.e.bool()
            f = json.f.bool()
            g = json.g.bool()
            h = json.h.bool()
            i = json.i.bool()
            j = json.j.bool()
            k = json.k.bool()
            l = json.l.bool()
        }
    }

    let m = Model.decode(from: jsonString)
    #expect(m.a == true)
    #expect(m.b == false)
    #expect(m.c == nil)
    #expect(m.d == nil)
    #expect(m.e == nil)
    #expect(m.f == nil)
    #expect(m.g == nil)
    #expect(m.h == nil)
    #expect(m.i == nil)
    #expect(m.j == nil)
    #expect(m.k == nil)
    #expect(m.l == nil)
}

@Test func bool_normal() {
    let jsonString = """
    {
        "a": true,
        "b": false,
        "c": 0,
        "d": 1,
        "e": -2,
        "f": 99.9,
        "g": "true",
        "h": "false",
        "i": "apple",
        "j": "0",
        "k": "1",
        "l": ""
    }
    """

    struct Model: BananaDecodable {
        let a: Bool
        let b: Bool
        let c: Bool
        let d: Bool
        let e: Bool
        let f: Bool
        let g: Bool
        let h: Bool
        let i: Bool
        let j: Bool
        let k: Bool
        let l: Bool

        init(from json: BananaJSON) {
            a = json.a.bool()
            b = json.b.bool()
            c = json.c.bool()
            d = json.d.bool()
            e = json.e.bool()
            f = json.f.bool()
            g = json.g.bool()
            h = json.h.bool()
            i = json.i.bool()
            j = json.j.bool()
            k = json.k.bool()
            l = json.l.bool(fallback: true)
        }
    }

    let m = Model.decode(from: jsonString)
    #expect(m.a == true)
    #expect(m.b == false)
    #expect(m.c == false)
    #expect(m.d == false)
    #expect(m.e == false)
    #expect(m.f == false)
    #expect(m.g == false)
    #expect(m.h == false)
    #expect(m.i == false)
    #expect(m.j == false)
    #expect(m.k == false)
    #expect(m.l == true)
}

@Test func boolIfPresent_custom() {
    let jsonString = """
    {
        "a": true,
        "b": false,
        "c": 0,
        "d": 1,
        "e": -2,
        "f": 99.9,
        "g": "true",
        "h": "false",
        "i": "apple",
        "j": "0",
        "k": "1",
        "l": "2",
        "m": ""
    }
    """
    struct Model: BananaDecodable {
        let a: Bool?
        let b: Bool?
        let c: Bool?
        let d: Bool?
        let e: Bool?
        let f: Bool?
        let g: Bool?
        let h: Bool?
        let i: Bool?
        let j: Bool?
        let k: Bool?
        let l: Bool?
        let m: Bool?

        init(from json: BananaJSON) {
            a = json.a.map(customBool)
            b = json.b.map(customBool)
            c = json.c.map(customBool)
            d = json.d.map(customBool)
            e = json.e.map(customBool)
            f = json.f.map(customBool)
            g = json.g.map(customBool)
            h = json.h.map(customBool)
            i = json.i.map(customBool)
            j = json.j.map(customBool)
            k = json.k.map(customBool)
            l = json.l.map(customBool)
            m = json.m.map(customBool)
        }
    }

    let m = Model.decode(from: jsonString)
    #expect(m.a == true)
    #expect(m.b == false)
    #expect(m.c == false)
    #expect(m.d == true)
    #expect(m.e == nil)
    #expect(m.f == nil)
    #expect(m.g == true)
    #expect(m.h == false)
    #expect(m.i == nil)
    #expect(m.j == false)
    #expect(m.k == true)
    #expect(m.l == nil)
    #expect(m.m == nil)
}

@Test func bool_custom() {
    let jsonString = """
    {
        "a": true,
        "b": false,
        "c": 0,
        "d": 1,
        "e": -2,
        "f": 99.9,
        "g": "true",
        "h": "false",
        "i": "apple",
        "j": "0",
        "k": "1",
        "l": "2",
        "m": ""
    }
    """

    struct Model: BananaDecodable {
        let a: Bool
        let b: Bool
        let c: Bool
        let d: Bool
        let e: Bool
        let f: Bool
        let g: Bool
        let h: Bool
        let i: Bool
        let j: Bool
        let k: Bool
        let l: Bool
        let m: Bool

        init(from json: BananaJSON) {
            a = json.a.map(customBool) ?? false
            b = json.b.map(customBool) ?? false
            c = json.c.map(customBool) ?? false
            d = json.d.map(customBool) ?? false
            e = json.e.map(customBool) ?? false
            f = json.f.map(customBool) ?? false
            g = json.g.map(customBool) ?? false
            h = json.h.map(customBool) ?? false
            i = json.i.map(customBool) ?? false
            j = json.j.map(customBool) ?? false
            k = json.k.map(customBool) ?? false
            l = json.l.map(customBool) ?? false
            m = json.m.map(customBool) ?? true
        }
    }

    let m = Model.decode(from: jsonString)
    #expect(m.a == true)
    #expect(m.b == false)
    #expect(m.c == false)
    #expect(m.d == true)
    #expect(m.e == false)
    #expect(m.f == false)
    #expect(m.g == true)
    #expect(m.h == false)
    #expect(m.i == false)
    #expect(m.j == false)
    #expect(m.k == true)
    #expect(m.l == false)
    #expect(m.m == true)
}

private func customBool(_ json: BananaJSON) -> Bool? {
    if let bool = json.rawBool() {
        return bool
    }

    if let int = json.rawInt() {
        switch int {
        case 0:
            return false
        case 1:
            return true
        default:
            break
        }
    }

    if let value = json.rawString() {
        switch value {
        case "true", "1":
            return true
        case "false", "0":
            return false
        default:
            break
        }
    }

    return nil
}
