import Foundation
import Testing
@testable import Banana

private struct Field: BananaDecodable {
    let id: Int
    let name: String

    init(from json: BananaJSON) {
        id = json.id.int()
        name = json.name.string()
    }
}

private struct RootValue: BananaDecodable {
    let int: Int?
    let double: Double?
    let string: String?

    init(from json: BananaJSON) {
        int = json.rawInt()
        double = json.rawDouble()
        string = json.rawString()
    }
}

@Test func invalidJSONFallsBack() {
    let model = Field.decode(from: "{")
    #expect(model.id == 0)
    #expect(model.name == "")

    let items = [Field].decode(from: "{")
    #expect(items.isEmpty)

    let info = [String: Field].decode(from: "{")
    #expect(info.isEmpty)
}

@Test func missingPathFallsBack() {
    let json = #"{"id": 1, "name": "nix"}"#

    let model = Field.decode(from: json, at: ["missing"])
    #expect(model.id == 0)
    #expect(model.name == "")

    let items = [Field].decode(from: json, at: ["missing"])
    #expect(items.isEmpty)

    let info = [String: Field].decode(from: json, at: ["missing"])
    #expect(info.isEmpty)
}

@Test func json5RequiresTheFlag() {
    let json5 = "{id:1,name:'nix',}"

    let rejected = Field.decode(from: json5)
    #expect(rejected.id == 0)
    #expect(rejected.name == "")

    let accepted = Field.decode(from: json5, allowingJSON5: true)
    #expect(accepted.id == 1)
    #expect(accepted.name == "nix")
}

@Test func utf8StringMatchesData() {
    let json = #"{"id": 1, "name": "苹果"}"#
    let fromString = Field.decode(from: json)
    let fromData = Field.decode(from: Data(json.utf8))

    #expect(fromString.id == fromData.id)
    #expect(fromString.name == fromData.name)
    #expect(fromString.name == "苹果")
}

@Test func invalidJSONStillEntersWith() {
    let missing = BananaJSON.with("{") { json in
        json.rawInt()
    }
    #expect(missing == nil)

    let model = BananaJSON.with("{") { json in
        Field(from: json)
    }
    #expect(model.id == 0)
    #expect(model.name == "")

    let fromData = BananaJSON.with(Data("{".utf8), at: ["missing"]) { json in
        Field(from: json)
    }
    #expect(fromData.id == 0)
    #expect(fromData.name == "")
}

@Test func withReadsABranch() {
    let json = #"{"user":{"id":3,"name":"nix"}}"#
    let model = BananaJSON.with(json, at: ["user"]) { json in
        Field(from: json)
    }
    #expect(model.id == 3)
    #expect(model.name == "nix")

    let fromData = BananaJSON.with(Data(json.utf8), at: ["user"]) { json in
        json.decode(Field.self)
    }
    #expect(fromData.id == model.id)
    #expect(fromData.name == model.name)
}

@Test func nestedModels() {
    struct Item: BananaDecodable {
        let id: Int
        let name: String

        init(from json: BananaJSON) {
            id = json.id.int()
            name = json.name.string()
        }
    }

    struct Box: BananaDecodable {
        let item: Item
        let items: [Item]
        let info: [String: Item]

        init(from json: BananaJSON) {
            item = json.item.decode()
            items = json.items.decode()
            info = json.info.decode()
        }
    }

    let box = Box.decode(from: """
    {
        "item": {"id": 1, "name": "nix"},
        "items": [{"id": 2, "name": "zhu"}],
        "info": {"a": {"id": 3, "name": "banana"}}
    }
    """)
    #expect(box.item.id == 1)
    #expect(box.item.name == "nix")
    #expect(box.items.map(\.id) == [2])
    #expect(box.items[0].name == "zhu")
    #expect(box.info["a"]?.id == 3)
    #expect(box.info["a"]?.name == "banana")

    let wrongShape = Box.decode(from: #"{"item":1,"items":{},"info":[]}"#)
    #expect(wrongShape.item.id == 0)
    #expect(wrongShape.item.name == "")
    #expect(wrongShape.items.isEmpty)
    #expect(wrongShape.info.isEmpty)
}

@Test func emptyContainers() {
    struct Model: BananaDecodable {
        let object: [String: BananaJSON]
        let list: [BananaJSON]

        init(from json: BananaJSON) {
            object = json.object.dictionary()
            list = json.list.array()
        }
    }

    let model = Model.decode(from: #"{"object":{},"list":[]}"#)
    #expect(model.object.isEmpty)
    #expect(model.list.isEmpty)

    let info = [String: Field].decode(from: "{}")
    #expect(info.isEmpty)

    let items = [Field].decode(from: "[]")
    #expect(items.isEmpty)
}

@Test func emptyObjectKey() {
    struct Model: BananaDecodable {
        let value: Int

        init(from json: BananaJSON) {
            value = json[""].rawInt() ?? -1
        }
    }

    let model = Model.decode(from: #"{"": 4}"#)
    #expect(model.value == 4)
}

@Test func stringKeepsEmbeddedNull() {
    let root = RootValue.decode(from: #""a\u0000b""#)
    #expect(root.string == "a\u{0}b")
    #expect(root.string?.utf8.count == 3)

    struct Model: BananaDecodable {
        let bySubscript: Int
        let byDictionary: Int

        init(from json: BananaJSON) {
            bySubscript = json["a\u{0}b"].rawInt() ?? -1
            byDictionary = json.dictionary()["a\u{0}b"]?.rawInt() ?? -1
        }
    }

    let model = Model.decode(from: #"{"a\u0000b": 3}"#)
    #expect(model.bySubscript == 3)
    #expect(model.byDictionary == 3)
}

@Test func intRange() {
    let max = RootValue.decode(from: "9223372036854775807")
    #expect(max.int == .max)

    let negative = RootValue.decode(from: "-9223372036854775808")
    #expect(negative.int == .min)

    let overflow = RootValue.decode(from: "9223372036854775808")
    #expect(overflow.int == nil)
    #expect(overflow.double != nil)

    let uintMax = RootValue.decode(from: "18446744073709551615")
    #expect(uintMax.int == nil)
    #expect(uintMax.double != nil)
}

@Test func negativeIndexIsMissing() {
    struct Model: BananaDecodable {
        let missing: Int?

        init(from json: BananaJSON) {
            missing = json[-1].rawInt()
        }
    }

    let model = Model.decode(from: "[1, 2, 3]")
    #expect(model.missing == nil)
}

@Test func nonObjectAndNonArrayAreEmpty() {
    let info = [String: Field].decode(from: "[1, 2]")
    #expect(info.isEmpty)

    let items = [Field].decode(from: #"{"id":1}"#)
    #expect(items.isEmpty)
}
