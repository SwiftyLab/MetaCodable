import Foundation
import MetaCodable
import Testing

@testable import PluginCore

struct RejectUnknownKeysTests {
    @Codable
    @RejectUnknownKeys
    struct Settings {
        @Default(8080)
        let port: Int
        @Default("localhost")
        let host: String
    }

    @Codable
    @RejectUnknownKeys
    struct Nested {
        @CodedIn("server")
        let host: String
        @CodedIn("server", "tls")
        @Default(false)
        let enabled: Bool
        @CodedAs("name", "title")
        let label: String
    }

    @Codable
    @RejectUnknownKeys
    struct Inner {
        let value: Int
    }

    @Codable
    @RejectUnknownKeys
    struct Outer {
        let inner: RejectUnknownKeysTests.Inner
        let items: [RejectUnknownKeysTests.Inner]
    }

    @Codable
    @RejectUnknownKeys
    struct DefaultedIfMissing {
        @Default(ifMissing: RejectUnknownKeysTests.Inner(value: 0))
        let inner: RejectUnknownKeysTests.Inner
    }

    @Codable
    @RejectUnknownKeys
    struct StrictComposed {
        let name: String
        @CodedAt
        let inner: RejectUnknownKeysTests.Inner
    }

    @Codable
    @RejectUnknownKeys
    struct OptionalComposed {
        @CodedAt
        let inner: RejectUnknownKeysTests.Inner?
    }

    @Codable
    @RejectUnknownKeys
    struct DeeplyComposed {
        let top: Int
        @CodedAt
        let composed: RejectUnknownKeysTests.StrictComposed
    }

    @Codable
    @RejectUnknownKeys
    struct OptionalComposedWithSibling {
        let name: String
        @CodedAt
        let inner: RejectUnknownKeysTests.Inner?
    }

    @Codable
    @RejectUnknownKeys
    struct NestedServer {
        @CodedIn("server")
        let host: String
    }

    @Codable
    @RejectUnknownKeys
    struct ServerLeaf {
        let server: [String: String]
    }

    @Codable
    @RejectUnknownKeys
    struct SharedKey {
        @CodedAt
        let nested: RejectUnknownKeysTests.NestedServer
        @CodedAt
        let leaf: RejectUnknownKeysTests.ServerLeaf
    }

    @Codable
    @RejectUnknownKeys
    struct OptionalDateComposed {
        let name: String
        @CodedAt
        let date: Date?
    }

    @Codable
    @RejectUnknownKeys
    struct RecoveredComposed {
        let name: String
        @CodedAt
        @Default(RejectUnknownKeysTests.Inner?.none)
        let inner: RejectUnknownKeysTests.Inner?
    }

    @Codable
    @RejectUnknownKeys
    class StrictBase {
        let id: Int
    }

    @Codable
    @RejectUnknownKeys
    @Inherits(decodable: true, encodable: true)
    class StrictChild: RejectUnknownKeysTests.StrictBase {
        let name: String
    }

    @Codable
    @RejectUnknownKeys
    @Inherits(decodable: true, encodable: true)
    class StrictGrandChild: RejectUnknownKeysTests.StrictChild {
        @CodedIn("details")
        let extra: Int
    }

    @Codable
    class LenientBase {
        let id: Int
    }

    @Codable
    @RejectUnknownKeys
    @Inherits(decodable: true, encodable: true)
    class ChildOfLenient: RejectUnknownKeysTests.LenientBase {
        let name: String
    }

    @Codable
    @RejectUnknownKeys
    struct WrapsChildOfLenient {
        @CodedAt
        let child: RejectUnknownKeysTests.ChildOfLenient
    }

    @Codable
    @RejectUnknownKeys
    @Inherits(decodable: true, encodable: true)
    class ChildWithLenientComposed: RejectUnknownKeysTests.StrictBase {
        @CodedAt
        let lenient: RejectUnknownKeysTests.Lenient
    }

    @Codable
    @Inherits(decodable: true, encodable: true)
    class LenientMiddle: RejectUnknownKeysTests.StrictBase {
        let middle: Int
    }

    @Codable
    @RejectUnknownKeys
    @Inherits(decodable: true, encodable: true)
    class ChildOfLenientMiddle: RejectUnknownKeysTests.LenientMiddle {
        let name: String
    }

    @Codable
    class LenientWithStrictProperty {
        @CodedAt
        let inner: RejectUnknownKeysTests.Inner
    }

    @Codable
    @RejectUnknownKeys
    @Inherits(decodable: true, encodable: true)
    class ChildOfLenientWithStrictProperty:
        RejectUnknownKeysTests.LenientWithStrictProperty
    {
        let name: String
    }

    @Codable
    @RejectUnknownKeys
    struct DefaultedStrictChild {
        @CodedAt
        @Default(RejectUnknownKeysTests.StrictChild?.none)
        let child: RejectUnknownKeysTests.StrictChild?
    }

    @Codable
    @RejectUnknownKeys
    enum ExternalCommand {
        case load(key: String)
        case item(RejectUnknownKeysTests.Inner)
        case reset
    }

    @Codable
    @CodedAt("type")
    @RejectUnknownKeys
    enum InternalCommand {
        case load(key: String)
        case item(RejectUnknownKeysTests.Inner)
        case lenient(RejectUnknownKeysTests.Lenient)
        case reset
    }

    @Codable
    @CodedAt("type")
    @ContentAt("content")
    @RejectUnknownKeys
    enum AdjacentCommand {
        case load(key: String)
        case reset
    }

    @Codable
    @UnTagged
    @RejectUnknownKeys
    enum UntaggedValue {
        case first(x: Int)
        case second(y: Int)
    }

    @Codable(rejectUnknownKeys: true)
    struct ParameterStrict {
        let id: Int
    }

    @Codable(commonStrategies: [], rejectUnknownKeys: false)
    struct ParameterLenient {
        let id: Int
    }

    @ConformDecodable(rejectUnknownKeys: true)
    struct DecodableParameterStrict {
        let id: Int
    }

    @Codable
    @RejectUnknownKeys
    enum LabelClash {
        case load(strictDecoder: String)
    }

    @Codable
    @CodedAt("type")
    @RejectUnknownKeys
    enum RawStatus: String {
        case ready
    }

    @Codable
    @RejectUnknownKeys
    enum PartialCommand {
        case load(key: String)
        @IgnoreDecoding
        case reset
    }

    @Codable
    @UnTagged
    @RejectUnknownKeys
    enum MixedUntagged {
        case item(RejectUnknownKeysTests.Inner, key: String)
        case other(flag: Bool)
    }

    @Codable
    @RejectUnknownKeys
    struct DefaultedEnumChild {
        @CodedAt
        @Default(RejectUnknownKeysTests.ExternalCommand?.none)
        let command: RejectUnknownKeysTests.ExternalCommand?
    }

    @Codable
    @RejectUnknownKeys
    struct ParentOfAdjacentStatus {
        @CodedAt
        let status: RejectUnknownKeysTests.AdjacentStatus
    }

    @Codable
    @RejectUnknownKeys
    struct ParentOfUntagged {
        @CodedAt
        let value: RejectUnknownKeysTests.UntaggedValue
    }

    @Codable
    @RejectUnknownKeys
    enum EscapedLabelClash {
        case load(`strictDecoder`: String)
    }

    @Codable
    @CodedAt("type")
    @ContentAt("content")
    @RejectUnknownKeys
    enum AdjacentStatus: String {
        case ready
    }

    @Codable
    @CodedAt("content", "type")
    @ContentAt("content")
    @RejectUnknownKeys
    enum NestedTagCommand {
        case load(key: String)
    }

    @Codable
    struct Lenient {
        let value: Int
    }

    @Codable
    @RejectUnknownKeys
    struct Composed {
        let id: Int
        @CodedAt
        let lenient: RejectUnknownKeysTests.Lenient
    }

    @ConformDecodable
    @RejectUnknownKeys
    struct DecodeOnly {
        let id: Int
    }

    @Codable
    @RejectUnknownKeys
    class Reference {
        let id: Int
        init(id: Int) { self.id = id }
    }

    @Codable
    @RejectUnknownKeys
    struct AliasedPath {
        @CodedAt("payload", "id")
        let id: Int
        @CodedAs("payload")
        let content: [String: Int]
    }

    #if swift(<6)
    @Codable
    @RejectUnknownKeys
    actor Isolated {
        let id: Int
        @CodedIn("nested")
        let value: Int
    }
    #endif

    func decode<T: Decodable>(_ type: T.Type, _ json: String) throws -> T {
        try JSONDecoder().decode(type, from: Data(json.utf8))
    }

    func unsupportedKeys<T: Decodable>(
        _ type: T.Type, _ json: String
    ) throws -> (path: [String], keys: String) {
        do {
            _ = try decode(type, json)
        } catch DecodingError.dataCorrupted(let context) {
            let message = context.debugDescription
            let keys = try #require(message.split(separator: ": ").last)
            return (context.codingPath.map(\.stringValue), String(keys))
        }
        throw DecodingError.dataCorrupted(
            .init(codingPath: [], debugDescription: "no error"))
    }

    func unsupportedKeysError<T: Decodable>(
        _ type: T.Type, _ json: String
    ) throws -> String {
        do {
            _ = try decode(type, json)
        } catch DecodingError.dataCorrupted(let context) {
            return context.debugDescription
        }
        return ""
    }

    @Test
    func acceptsKnownAndMissingKeys() throws {
        #expect(try decode(Settings.self, "{}").port == 8080)
        let settings = try decode(Settings.self, #"{"port":1,"host":"h"}"#)
        #expect(settings.port == 1)
        #expect(settings.host == "h")
    }

    @Test
    func leavesNonKeyedInputToRegularDecoding() throws {
        #expect(try decode(Settings.self, "[]").port == 8080)
        #expect(throws: DecodingError.self) {
            try decode(Reference.self, "[]")
        }
    }

    @Test
    func treatsAliasOfNestedPathAsUnvalidated() throws {
        let value = try decode(
            AliasedPath.self, #"{"payload":{"id":1,"extra":2}}"#
        )
        #expect(value.id == 1)
        #expect(value.content["extra"] == 2)
    }

    @Test
    func rejectsMisspelledKeyWithDefault() throws {
        let error = try unsupportedKeys(Settings.self, #"{"prot":80}"#)
        #expect(error.path.isEmpty)
        #expect(error.keys == "prot.")
    }

    @Test
    func reportsAllUnsupportedKeysSorted() throws {
        let error = try unsupportedKeys(
            Settings.self, #"{"port":1,"zeta":1,"alpha":2}"#
        )
        #expect(error.keys == "alpha, zeta.")
    }

    @Test
    func validatesNestedContainersAndAliases() throws {
        let json = #"{"server":{"host":"h","tls":{"enabled":true}},"#
        let nested = try decode(Nested.self, json + #""title":"t"}"#)
        #expect(nested.label == "t")
        #expect(nested.enabled)

        let error = try unsupportedKeys(
            Nested.self,
            #"{"server":{"host":"h","tls":{"enbled":true}},"name":"n"}"#
        )
        #expect(error.keys == "server.tls.enbled.")
        let both = try unsupportedKeys(
            Nested.self, #"{"bad":1,"server":{"host":"h","x":1},"name":"n"}"#
        )
        #expect(both.keys == "bad, server.x.")
    }

    @Test
    func leavesWrongNestedValuesToRegularDecoding() {
        #expect(throws: DecodingError.self) {
            try decode(Nested.self, #"{"server":"text","name":"n"}"#)
        }
    }

    @Test
    func validatesPropertyTypesWithTheirOwnOption() throws {
        let valid = try decode(
            Outer.self,
            #"{"inner":{"value":1},"items":[{"value":2}]}"#
        )
        #expect(valid.items.first?.value == 2)
        let error = try unsupportedKeys(
            Outer.self, #"{"inner":{"value":1},"items":[{"value":2,"x":1}]}"#
        )
        #expect(error.path.first == "items")
    }

    @Test
    func reportsNestedKeysWithDefaultIfMissing() throws {
        #expect(try decode(DefaultedIfMissing.self, "{}").inner.value == 0)
        let error = try unsupportedKeys(
            DefaultedIfMissing.self, #"{"inner":{"value":1,"x":1}}"#
        )
        #expect(error.path == ["inner"])
    }

    @Test
    func includesKeysOfComposedStrictTypes() throws {
        let json = #"{"name":"n","value":1"#
        #expect(try decode(StrictComposed.self, json + "}").inner.value == 1)
        let error = try unsupportedKeys(StrictComposed.self, json + #","x":2}"#)
        #expect(error.keys == "x.")
        let optional = try decode(OptionalComposed.self, #"{"value":1}"#)
        #expect(optional.inner?.value == 1)
        #expect(
            try unsupportedKeys(OptionalComposed.self, #"{"value":1,"x":2}"#)
                .keys == "x."
        )
        let deep = #"{"top":1,"name":"n","value":1"#
        #expect(try decode(DeeplyComposed.self, deep + "}").top == 1)
        #expect(
            try unsupportedKeys(DeeplyComposed.self, deep + #","x":2}"#)
                .keys == "x."
        )
    }

    @Test
    func keepsKeysOfOptionalComposedTypesWithSiblings() throws {
        let json = #"{"name":"n","value":1"#
        let value = try decode(OptionalComposedWithSibling.self, json + "}")
        #expect(value.inner?.value == 1)
        #expect(
            try unsupportedKeys(
                OptionalComposedWithSibling.self, json + #","x":2}"#
            ).keys == "x."
        )
    }

    @Test
    func preservesDecoderStrategiesForComposedValues() throws {
        enum Seconds: String, CodingKey { case seconds }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.container(keyedBy: Seconds.self)
            let seconds = try container.decode(Double.self, forKey: .seconds)
            return Date(timeIntervalSince1970: seconds)
        }
        let json = Data(#"{"name":"n","seconds":123}"#.utf8)
        let value = try decoder.decode(OptionalDateComposed.self, from: json)
        #expect(value.date?.timeIntervalSince1970 == 123)
    }

    @Test
    func discardsKeysOfComposedTypesFailingToDecode() throws {
        let valid = #"{"name":"n","value":1}"#
        #expect(try decode(RecoveredComposed.self, valid).inner?.value == 1)
        let failed = try decode(
            RecoveredComposed.self, #"{"name":"n","value":"x","y":1}"#
        )
        #expect(failed.inner == nil)
    }

    @Test
    func keepsSharedKeysWithUnvalidatedValues() throws {
        let json = #"{"server":{"host":"h","other":"o"}}"#
        _ = try decode(SharedKey.self, json)
    }

    @Test
    func skipsTypesDecodedDirectlyFromDecoder() throws {
        let composed = try decode(Composed.self, #"{"id":1,"value":2,"x":3}"#)
        #expect(composed.lenient.value == 2)
    }

    @Test
    func supportsDecodeOnlyAndClasses() throws {
        #expect(try decode(DecodeOnly.self, #"{"id":1}"#).id == 1)
        #expect(
            try unsupportedKeys(DecodeOnly.self, #"{"id":1,"x":1}"#).keys
                == "x.")
        #expect(try decode(Reference.self, #"{"id":1}"#).id == 1)
        #expect(
            try unsupportedKeys(Reference.self, #"{"id":1,"x":1}"#).keys == "x."
        )
    }

    #if swift(<6)
    @Test
    func supportsActors() throws {
        let json = #"{"id":1,"nested":{"value":2}"#
        _ = try decode(Isolated.self, json + "}")
        let top = try unsupportedKeys(Isolated.self, json + #","x":1}"#)
        #expect(top.keys == "x.")
        let nested = try unsupportedKeys(
            Isolated.self, #"{"id":1,"nested":{"value":2,"y":1}}"#
        )
        #expect(nested.path.isEmpty)
        #expect(nested.keys == "nested.y.")
    }
    #endif

    @Test
    func includesKeysOfStrictSuperClasses() throws {
        #expect(try decode(StrictBase.self, #"{"id":1}"#).id == 1)
        #expect(
            try unsupportedKeys(StrictBase.self, #"{"id":1,"name":"n"}"#)
                .keys == "name."
        )
        let child = try decode(StrictChild.self, #"{"id":1,"name":"n"}"#)
        #expect(child.name == "n")
        #expect(
            try unsupportedKeys(StrictChild.self, #"{"id":1,"name":"n","x":2}"#)
                .keys == "x."
        )
        let json = #"{"id":1,"name":"n","details":{"extra":3}"#
        #expect(try decode(StrictGrandChild.self, json + "}").extra == 3)
        #expect(
            try unsupportedKeys(StrictGrandChild.self, json + #","x":2}"#)
                .keys == "x."
        )
    }

    @Test
    func requiresSuperClassesToRejectUnknownKeys() throws {
        let error = try unsupportedKeysError(
            ChildOfLenient.self, #"{"id":1,"name":"n"}"#
        )
        #expect(error.contains("don't reject unknown keys"))
    }

    @Test
    func requiresImmediateSuperClassToRejectUnknownKeys() throws {
        let ancestor = try unsupportedKeysError(
            ChildOfLenientMiddle.self,
            #"{"id":1,"middle":2,"name":"n","x":1}"#
        )
        #expect(ancestor.contains("don't reject unknown keys"))
        let property = try unsupportedKeysError(
            ChildOfLenientWithStrictProperty.self,
            #"{"value":1,"name":"n","x":1}"#
        )
        #expect(property.contains("don't reject unknown keys"))
    }

    @Test
    func recoversFromFailedComposedSubClasses() throws {
        #expect(try decode(DefaultedStrictChild.self, "{}").child == nil)
        #expect(
            try decode(DefaultedStrictChild.self, #"{"id":1}"#).child == nil
        )
    }

    @Test
    func discardsKeysOfComposedEnumsFailingToDecode() throws {
        let value = try decode(
            DefaultedEnumChild.self, #"{"item":{},"extra":1}"#
        )
        #expect(value.command == nil)
    }

    @Test
    func requiresSuperClassesWhenComposed() throws {
        let error = try unsupportedKeysError(
            WrapsChildOfLenient.self, #"{"id":1,"name":"n"}"#
        )
        #expect(error.contains("don't reject unknown keys"))
    }

    @Test
    func skipsValidationForLenientComposedTypesInSubClasses() throws {
        let json = #"{"id":1,"value":2,"x":3}"#
        #expect(try decode(ChildWithLenientComposed.self, json).id == 1)
    }

    @Test
    func rejectsUnknownKeysInExternallyTaggedEnums() throws {
        let json = #"{"load":{"key":"k"}"#
        guard case .load(let key) = try decode(ExternalCommand.self, json + "}")
        else {
            Issue.record("Expected load case")
            return
        }
        #expect(key == "k")
        #expect(
            try unsupportedKeys(ExternalCommand.self, json + #","x":1}"#)
                .keys == "x."
        )
        #expect(
            try unsupportedKeys(
                ExternalCommand.self, #"{"load":{"key":"k","y":1}}"#
            ).keys == "y."
        )
        _ = try decode(ExternalCommand.self, #"{"reset":{}}"#)
        #expect(
            try unsupportedKeys(
                ExternalCommand.self, #"{"item":{"value":1,"z":1}}"#
            ).keys == "z."
        )
    }

    @Test
    func rejectsUnknownKeysInInternallyTaggedEnums() throws {
        let load = #"{"type":"load","key":"k""#
        _ = try decode(InternalCommand.self, load + "}")
        #expect(
            try unsupportedKeys(InternalCommand.self, load + #","x":1}"#)
                .keys == "x."
        )
        let item = #"{"type":"item","value":1"#
        _ = try decode(InternalCommand.self, item + "}")
        #expect(
            try unsupportedKeys(InternalCommand.self, item + #","x":1}"#)
                .keys == "x."
        )
        _ = try decode(InternalCommand.self, #"{"type":"reset"}"#)
        #expect(
            try unsupportedKeys(
                InternalCommand.self, #"{"type":"reset","x":1}"#
            ).keys == "x."
        )
        let lenient = #"{"type":"lenient","value":1,"x":1}"#
        _ = try decode(InternalCommand.self, lenient)
    }

    @Test
    func rejectsUnknownKeysInAdjacentlyTaggedEnums() throws {
        let valid = #"{"type":"load","content":{"key":"k"}}"#
        _ = try decode(AdjacentCommand.self, valid)
        #expect(
            try unsupportedKeys(
                AdjacentCommand.self,
                #"{"type":"load","content":{"key":"k","x":1}}"#
            ).keys == "x."
        )
        #expect(
            try unsupportedKeys(
                AdjacentCommand.self,
                #"{"type":"reset","content":{},"y":1}"#
            ).keys == "y."
        )
    }

    @Test
    func allowsTagsNestedInAdjacentContent() throws {
        let json = #"{"content":{"type":"load","key":"k""#
        _ = try decode(NestedTagCommand.self, json + "}}")
        #expect(
            try unsupportedKeys(NestedTagCommand.self, json + #","x":1}}"#)
                .keys == "x."
        )
    }

    @Test
    func rejectsUnknownKeysInUntaggedEnums() throws {
        _ = try decode(UntaggedValue.self, #"{"x":1}"#)
        _ = try decode(UntaggedValue.self, #"{"y":1}"#)
        #expect(throws: DecodingError.self) {
            try decode(UntaggedValue.self, #"{"x":1,"z":1}"#)
        }
    }

    @Test
    func avoidsConflictsWithAssociatedValueNames() throws {
        _ = try decode(LabelClash.self, #"{"load":{"strictDecoder":"x"}}"#)
    }

    @Test
    func avoidsConflictsWithEscapedAssociatedValueNames() throws {
        _ = try decode(
            EscapedLabelClash.self, #"{"load":{"strictDecoder":"x"}}"#)
    }

    @Test
    func rejectsUnknownKeysInAdjacentlyTaggedRawValueEnums() throws {
        _ = try decode(AdjacentStatus.self, #"{"type":"ready"}"#)
        #expect(
            try unsupportedKeys(
                AdjacentStatus.self, #"{"type":"ready","content":{"x":1}}"#
            ).keys == "x."
        )
    }

    @Test
    func rejectsUnknownKeysAroundComposedRawValueEnums() throws {
        _ = try decode(ParentOfAdjacentStatus.self, #"{"type":"ready"}"#)
        #expect(
            try unsupportedKeysError(
                ParentOfAdjacentStatus.self, #"{"type":"ready","x":1}"#
            ).contains("x")
        )
    }

    @Test
    func rejectsUnknownKeysInRawValueEnums() throws {
        _ = try decode(RawStatus.self, #"{"type":"ready"}"#)
        #expect(
            try unsupportedKeys(RawStatus.self, #"{"type":"ready","x":1}"#)
                .keys == "x."
        )
    }

    @Test
    func ignoresKeysOfCasesNotDecoded() throws {
        #expect(
            try unsupportedKeys(
                PartialCommand.self, #"{"load":{"key":"k"},"reset":{}}"#
            ).keys == "reset."
        )
    }

    @Test
    func scopesUntaggedCasesWithDirectValues() throws {
        _ = try decode(MixedUntagged.self, #"{"value":1,"key":"k"}"#)
        #expect(throws: DecodingError.self) {
            try decode(MixedUntagged.self, #"{"value":1,"key":"k","x":1}"#)
        }
    }

    @Test
    func commitsOnlySuccessfulUntaggedAttempts() throws {
        _ = try decode(ParentOfUntagged.self, #"{"y":1}"#)
        #expect(
            try unsupportedKeys(ParentOfUntagged.self, #"{"y":1,"z":1}"#)
                .keys == "z."
        )
    }

    @Test
    func supportsParameterForm() throws {
        #expect(try decode(ParameterStrict.self, #"{"id":1}"#).id == 1)
        #expect(
            try unsupportedKeys(ParameterStrict.self, #"{"id":1,"x":1}"#)
                .keys == "x."
        )
        #expect(
            try decode(ParameterLenient.self, #"{"id":1,"x":1}"#).id == 1
        )
        #expect(
            try unsupportedKeys(
                DecodableParameterStrict.self, #"{"id":1,"x":1}"#
            ).keys == "x."
        )
    }

    @Test
    func leavesOtherTypesPermissive() throws {
        #expect(try decode(Lenient.self, #"{"value":1,"x":1}"#).value == 1)
    }

    @Test
    func misuse() {
        assertMacroExpansion(
            """
            @RejectUnknownKeys
            struct SomeCodable {
                var one: String
            }
            """,
            expandedSource:
                """
                struct SomeCodable {
                    var one: String
                }
                """,
            diagnostics: [
                .init(
                    id: RejectUnknownKeys.misuseID,
                    message:
                        "@RejectUnknownKeys must be used in combination with @Codable or @ConformDecodable",
                    line: 1, column: 1,
                    fixIts: [
                        .init(message: "Remove @RejectUnknownKeys attribute")
                    ]
                )
            ]
        )
    }

    @Test
    func invalidParameter() {
        assertMacroExpansion(
            """
            @Codable(rejectUnknownKeys: flag)
            struct SomeCodable {
                var one: String
            }
            """,
            expandedSource:
                """
                struct SomeCodable {
                    var one: String
                }
                """,
            diagnostics: [
                .init(
                    id: Codable.messageID("invalid-reject-unknown-keys"),
                    message:
                        "rejectUnknownKeys must be a true or false literal",
                    line: 1, column: 10
                )
            ]
        )
    }

    @Test
    func invalidParameterOnClass() {
        assertMacroExpansion(
            """
            @Codable(rejectUnknownKeys: flag)
            class SomeCodable {
                var one: String
            }
            """,
            expandedSource:
                """
                class SomeCodable {
                    var one: String

                    required init(from decoder: any Decoder) throws {
                        let container = try decoder.container(keyedBy: CodingKeys.self)
                        self.one = try container.decode(String.self, forKey: CodingKeys.one)
                    }

                    func encode(to encoder: any Encoder) throws {
                        var container = encoder.container(keyedBy: CodingKeys.self)
                        try container.encode(self.one, forKey: CodingKeys.one)
                    }

                    enum CodingKeys: String, CodingKey {
                        case one = "one"
                    }
                }
                """,
            diagnostics: [
                .init(
                    id: Codable.messageID("invalid-reject-unknown-keys"),
                    message:
                        "rejectUnknownKeys must be a true or false literal",
                    line: 1, column: 10
                )
            ]
        )
    }

    @Test
    func invalidParameterOnConformDecodable() {
        assertMacroExpansion(
            """
            @ConformDecodable(rejectUnknownKeys: flag)
            class SomeCodable {
                var one: String
            }
            """,
            expandedSource:
                """
                class SomeCodable {
                    var one: String

                    required init(from decoder: any Decoder) throws {
                        let container = try decoder.container(keyedBy: CodingKeys.self)
                        self.one = try container.decode(String.self, forKey: CodingKeys.one)
                    }

                    enum CodingKeys: String, CodingKey {
                        case one = "one"
                    }
                }
                """,
            diagnostics: [
                .init(
                    id: ConformDecodable.messageID(
                        "invalid-reject-unknown-keys"
                    ),
                    message:
                        "rejectUnknownKeys must be a true or false literal",
                    line: 1, column: 19
                )
            ]
        )
    }

    @Test
    func externallyTaggedExpansion() {
        assertMacroExpansion(
            """
            @Codable
            @RejectUnknownKeys
            enum SomeCodable {
                case one(key: String)
                case two
            }
            """,
            expandedSource:
                """
                enum SomeCodable {
                    case one(key: String)
                    case two
                }

                extension SomeCodable: Decodable {
                    init(from decoder: any Decoder) throws {
                        let strictRootDecoder = try ([DecodingKeys.one.stringValue: nil, DecodingKeys.two.stringValue: nil] as AllowedCodingKeys).rejecting(in: decoder, type: Self.self)
                        let container = try decoder.container(keyedBy: DecodingKeys.self)
                        guard container.allKeys.count == 1 else {
                            let context = DecodingError.Context(
                                codingPath: container.codingPath,
                                debugDescription: "Invalid number of keys found, expected one."
                            )
                            throw DecodingError.typeMismatch(Self.self, context)
                        }
                        let contentDecoder = try container.superDecoder(forKey: container.allKeys.first.unsafelyUnwrapped)
                        switch container.allKeys.first.unsafelyUnwrapped {
                        case DecodingKeys.one:
                            let strictDecoder = (["key": nil] as AllowedCodingKeys).scoped(for: contentDecoder, expecting: 0)
                            let key: String
                            let container = try strictDecoder.container(keyedBy: CodingKeys.self)
                            key = try container.decode(String.self, forKey: CodingKeys.key)
                            try AllowedCodingKeys.finish(strictDecoder, type: Self.self)
                            try AllowedCodingKeys.finish(strictRootDecoder, type: Self.self)
                            self = .one(key: key)
                        case DecodingKeys.two:
                            let strictDecoder = ([:] as AllowedCodingKeys).scoped(for: contentDecoder, expecting: 0)
                            try AllowedCodingKeys.finish(strictDecoder, type: Self.self)
                            try AllowedCodingKeys.finish(strictRootDecoder, type: Self.self)
                            self = .two
                        }
                    }
                }

                extension SomeCodable: Encodable {
                    func encode(to encoder: any Encoder) throws {
                        var container = encoder.container(keyedBy: CodingKeys.self)
                        switch self {
                        case .one(key: let key):
                            let contentEncoder = container.superEncoder(forKey: CodingKeys.one)
                            var container = contentEncoder.container(keyedBy: CodingKeys.self)
                            try container.encode(key, forKey: CodingKeys.key)
                        case .two:
                            let _ = container.superEncoder(forKey: CodingKeys.two)
                        }
                    }
                }

                extension SomeCodable {
                    enum CodingKeys: String, CodingKey {
                        case key = "key"
                        case one = "one"
                        case two = "two"
                    }
                    enum DecodingKeys: String, CodingKey {
                        case one = "one"
                        case two = "two"
                    }
                }
                """
        )
    }

    @Test
    func internallyTaggedExpansion() {
        assertMacroExpansion(
            """
            @Codable
            @CodedAt("type")
            @RejectUnknownKeys
            enum SomeCodable {
                case one(key: String)
                case two
            }
            """,
            expandedSource:
                """
                enum SomeCodable {
                    case one(key: String)
                    case two
                }

                extension SomeCodable: Decodable {
                    init(from decoder: any Decoder) throws {
                        var typeContainer: KeyedDecodingContainer<CodingKeys>?
                        let container = try? decoder.container(keyedBy: CodingKeys.self)
                        if let container = container {
                            typeContainer = container
                        } else {
                            typeContainer = nil
                        }
                        if let typeContainer = typeContainer, let container = container {
                            let typeString: String?
                            do {
                                typeString = try typeContainer.decodeIfPresent(String.self, forKey: CodingKeys.type) ?? nil
                            } catch {
                                typeString = nil
                            }
                            if let typeString = typeString {
                                switch typeString {
                                case "one":
                                    let strictDecoder = (["key": nil] as AllowedCodingKeys).adding(["type": nil]).scoped(for: decoder, expecting: 0)
                                    let key: String
                                    let container = try strictDecoder.container(keyedBy: CodingKeys.self)
                                    key = try container.decode(String.self, forKey: CodingKeys.key)
                                    try AllowedCodingKeys.finish(strictDecoder, type: Self.self)
                                    self = .one(key: key)
                                    return
                                case "two":
                                    let strictDecoder = ([:] as AllowedCodingKeys).adding(["type": nil]).scoped(for: decoder, expecting: 0)
                                    try AllowedCodingKeys.finish(strictDecoder, type: Self.self)
                                    self = .two
                                    return
                                default:
                                    break
                                }
                            }
                        }
                        let context = DecodingError.Context(
                            codingPath: decoder.codingPath,
                            debugDescription: "Couldn't match any cases."
                        )
                        throw DecodingError.typeMismatch(Self.self, context)
                    }
                }

                extension SomeCodable: Encodable {
                    func encode(to encoder: any Encoder) throws {
                        let container = encoder.container(keyedBy: CodingKeys.self)
                        var typeContainer = container
                        switch self {
                        case .one(key: let key):
                            try typeContainer.encode("one", forKey: CodingKeys.type)
                            var container = encoder.container(keyedBy: CodingKeys.self)
                            try container.encode(key, forKey: CodingKeys.key)
                        case .two:
                            try typeContainer.encode("two", forKey: CodingKeys.type)
                        }
                    }
                }

                extension SomeCodable {
                    enum CodingKeys: String, CodingKey {
                        case type = "type"
                        case key = "key"
                    }
                }
                """
        )
    }

    @Test
    func inheritanceExpansion() {
        assertMacroExpansion(
            """
            @Codable
            @RejectUnknownKeys
            @Inherits(decodable: true, encodable: true)
            class SomeCodable: Base {
                var one: String
            }
            """,
            expandedSource:
                """
                class SomeCodable: Base {
                    var one: String

                    required init(from decoder: any Decoder) throws {
                        let decoder = (["one": nil] as AllowedCodingKeys).scoped(for: decoder, expecting: 0, classType: SomeCodable.self)
                        let container = try decoder.container(keyedBy: CodingKeys.self)
                        self.one = try container.decode(String.self, forKey: CodingKeys.one)
                        let strictSuperDecoder = AllowedCodingKeys.forSuperClass(decoder, of: SomeCodable.self)
                        try super.init(from: strictSuperDecoder)
                        try AllowedCodingKeys.requireSuperClass(strictSuperDecoder, type: SomeCodable.self)
                        try AllowedCodingKeys.finish(decoder, type: Self.self)
                    }

                    override func encode(to encoder: any Encoder) throws {
                        var container = encoder.container(keyedBy: CodingKeys.self)
                        try container.encode(self.one, forKey: CodingKeys.one)
                        try super.encode(to: encoder)
                    }

                    enum CodingKeys: String, CodingKey {
                        case one = "one"
                    }
                }
                """,
            conformsTo: []
        )
    }

    @Test
    func actorExpansion() {
        #if swift(>=6)
        let decodablePrefix = "@preconcurrency "
        #else
        let decodablePrefix = ""
        #endif
        assertMacroExpansion(
            """
            @Codable
            @RejectUnknownKeys
            actor SomeCodable {
                let id: Int
                @CodedIn("nested")
                let value: Int
            }
            """,
            expandedSource:
                """
                actor SomeCodable {
                    let id: Int
                    let value: Int

                    init(from decoder: any Decoder) throws {
                        let decoder = (["id": nil, "nested": ["value": nil]] as AllowedCodingKeys).scoped(for: decoder, expecting: 0)
                        let container = try decoder.container(keyedBy: CodingKeys.self)
                        let nested_container = try container.nestedContainer(keyedBy: CodingKeys.self, forKey: CodingKeys.nested)
                        self.id = try container.decode(Int.self, forKey: CodingKeys.id)
                        self.value = try nested_container.decode(Int.self, forKey: CodingKeys.value)
                        try AllowedCodingKeys.finish(decoder, type: Self.self)
                    }

                    func encode(to encoder: any Encoder) throws {
                        var container = encoder.container(keyedBy: CodingKeys.self)
                        try container.encode(self.id, forKey: CodingKeys.id)
                        var nested_container = container.nestedContainer(keyedBy: CodingKeys.self, forKey: CodingKeys.nested)
                        try nested_container.encode(self.value, forKey: CodingKeys.value)
                    }

                    enum CodingKeys: String, CodingKey {
                        case id = "id"
                        case value = "value"
                        case nested = "nested"
                    }
                }

                extension SomeCodable: \(decodablePrefix)Decodable {
                }
                """
        )
    }

    @Test
    func expansion() {
        assertMacroExpansion(
            """
            @Codable
            @RejectUnknownKeys
            struct SomeCodable {
                @CodedIn("a")
                @CodedAs("alias")
                var one: String
                var two: String
            }
            """,
            expandedSource:
                """
                struct SomeCodable {
                    var one: String
                    var two: String
                }

                extension SomeCodable: Decodable {
                    init(from decoder: any Decoder) throws {
                        let decoder = (["a": ["one": nil, "alias": nil], "two": nil] as AllowedCodingKeys).scoped(for: decoder, expecting: 0)
                        let container = try decoder.container(keyedBy: CodingKeys.self)
                        let a_container = try container.nestedContainer(keyedBy: CodingKeys.self, forKey: CodingKeys.a)
                        self.two = try container.decode(String.self, forKey: CodingKeys.two)
                        let oneKeys = [CodingKeys.one, CodingKeys.alias].filter {
                            a_container.allKeys.contains($0)
                        }
                        guard oneKeys.count == 1 else {
                            let context = DecodingError.Context(
                                codingPath: a_container.codingPath,
                                debugDescription: "Invalid number of keys found, expected one."
                            )
                            throw DecodingError.typeMismatch(Self.self, context)
                        }
                        self.one = try a_container.decode(String.self, forKey: oneKeys[0])
                        try AllowedCodingKeys.finish(decoder, type: Self.self)
                    }
                }

                extension SomeCodable: Encodable {
                    func encode(to encoder: any Encoder) throws {
                        var container = encoder.container(keyedBy: CodingKeys.self)
                        var a_container = container.nestedContainer(keyedBy: CodingKeys.self, forKey: CodingKeys.a)
                        try a_container.encode(self.one, forKey: CodingKeys.one)
                        try container.encode(self.two, forKey: CodingKeys.two)
                    }
                }

                extension SomeCodable {
                    enum CodingKeys: String, CodingKey {
                        case alias = "alias"
                        case one = "one"
                        case a = "a"
                        case two = "two"
                    }
                }
                """
        )
    }
}
