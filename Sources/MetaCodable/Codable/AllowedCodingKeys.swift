/// A tree of coding keys that a decoded type recognizes.
///
/// Used by the code ``RejectUnknownKeys()`` generates to fail decoding
/// when the data source contains keys the type doesn't recognize. Each key
/// maps to either `nil`, when nothing nested is validated at that key, or
/// to the keys allowed in the nested container at that key:
/// ```swift
/// let allowed: AllowedCodingKeys = [
///     "id": nil,
///     "address": ["street": nil, "city": nil],
/// ]
/// let decoder = allowed.scoped(for: decoder, expecting: 0)
/// // decode the type from the decoder
/// try AllowedCodingKeys.finish(decoder, type: Person.self)
/// ```
///
/// Types decoded directly from the decoder of another type, i.e. composed
/// types, add their keys to the keys of the type decoding them. The keys are
/// validated by the outermost type once all of them are known.
public struct AllowedCodingKeys: ExpressibleByDictionaryLiteral {
    /// The allowed keys and the nested keys allowed at each of them.
    private var keys: [String: AllowedCodingKeys?]

    /// Creates allowed keys from the provided dictionary literal elements.
    ///
    /// - Parameter elements: The allowed keys with their nested allowed keys.
    public init(dictionaryLiteral elements: (String, AllowedCodingKeys?)...) {
        self.keys = Dictionary(elements) { _, last in last }
    }

    /// Provides the decoder to decode the type with.
    ///
    /// The decoder tracks the keys of the type and the types decoded directly
    /// from it. If the type itself is decoded directly from the decoder of
    /// another type, the keys are added to the keys of that type instead.
    ///
    /// - Parameters:
    ///   - decoder: The decoder of the type.
    ///   - count: The number of types decoded directly from the decoder.
    ///
    /// - Returns: The decoder to decode the type with.
    public func scoped(
        for decoder: any Decoder, expecting count: Int
    ) -> any Decoder {
        guard let parent = decoder as? ScopedDecoder else {
            return ScopedDecoder(
                base: decoder, scope: .init(keys: self, expected: count)
            )
        }
        parent.scope.attempts += 1
        return ScopedDecoder(
            base: parent.base,
            scope: .init(keys: self, expected: count, parent: parent.scope)
        )
    }

    /// Throws if the decoded data has unsupported keys.
    ///
    /// Validates the keys once all the types decoded directly from the decoder
    /// provided the keys they recognize. Keys aren't validated if types not
    /// providing their keys were decoded.
    ///
    /// Nested containers are checked as well for keys that have nested allowed
    /// keys. Values that aren't keyed containers are left to the regular
    /// decoding to handle, i.e. to report or to use default values for.
    ///
    /// The keys of types composed under another type are only included in the
    /// keys of that type if decoding of the type finishes successfully.
    ///
    /// - Parameters:
    ///   - decoder: The decoder returned by `scoped(for:expecting:)`.
    ///   - type: The type being decoded.
    ///
    /// - Throws: `DecodingError.dataCorrupted` listing the unsupported keys.
    public static func finish(
        _ decoder: any Decoder, type: Any.Type
    ) throws {
        guard let scoped = decoder as? ScopedDecoder else { return }
        let scope = scoped.scope
        guard scope.parent == nil else {
            scope.parent?.include(scope)
            return
        }
        guard scope.registered == scope.expected else { return }
        guard
            let container = try? scoped.base.container(
                keyedBy: AnyCodingKey.self)
        else { return }
        var unsupported: [String] = []
        scope.keys.collectUnsupportedKeys(
            in: container, path: [], into: &unsupported
        )
        guard !unsupported.isEmpty else { return }
        let list = unsupported.sorted().joined(separator: ", ")
        throw DecodingError.dataCorrupted(
            .init(
                codingPath: decoder.codingPath,
                debugDescription: "Unsupported keys for \(type): \(list)."
            )
        )
    }

    /// Collects the paths of the unsupported keys in the container.
    ///
    /// - Parameters:
    ///   - container: The container to check.
    ///   - path: The path of the container relative to the decoded type.
    ///   - result: The collected unsupported key paths.
    private func collectUnsupportedKeys(
        in container: KeyedDecodingContainer<AnyCodingKey>,
        path: [String], into result: inout [String]
    ) {
        for key in container.allKeys.map(\.stringValue) where keys[key] == nil {
            result.append((path + [key]).joined(separator: "."))
        }
        for case (let key, let nested?) in keys {
            guard
                let codingKey = AnyCodingKey(stringValue: key),
                container.contains(codingKey),
                let nestedContainer = try? container.nestedContainer(
                    keyedBy: AnyCodingKey.self, forKey: codingKey
                )
            else { continue }
            nested.collectUnsupportedKeys(
                in: nestedContainer, path: path + [key], into: &result
            )
        }
    }

    /// Combines the allowed keys with the provided keys.
    ///
    /// - Parameter other: The keys to include.
    /// - Returns: The combined keys, nested keys are unknown (`nil`) if
    ///   unknown in either of them.
    fileprivate func combined(
        with other: AllowedCodingKeys
    ) -> AllowedCodingKeys {
        var result = self
        for (key, nested) in other.keys {
            guard let existing = result.keys[key] else {
                result.keys[key] = nested
                continue
            }
            let combined = existing.flatMap { existing in
                nested.map { existing.combined(with: $0) }
            }
            result.keys.updateValue(combined, forKey: key)
        }
        return result
    }
}

/// The keys of a type and the types decoded directly from its decoder.
private final class KeyScope {
    /// The keys recognized by the type and the types registered.
    var keys: AllowedCodingKeys
    /// The number of types expected to register their keys.
    var expected: Int
    /// The number of types that registered their keys.
    var registered = 0
    /// The number of types that started registering their keys.
    var attempts = 0
    /// The scope of the type decoding this type directly, if any.
    let parent: KeyScope?

    /// Creates a scope with the keys of a type.
    init(keys: AllowedCodingKeys, expected: Int, parent: KeyScope? = nil) {
        self.keys = keys
        self.expected = expected
        self.parent = parent
    }

    /// Includes the keys of a type decoded directly from the decoder.
    ///
    /// - Parameter scope: The scope of the type decoded successfully.
    func include(_ scope: KeyScope) {
        keys = keys.combined(with: scope.keys)
        expected += scope.expected
        registered += scope.registered + 1
    }
}

/// A decoder forwarding to another decoder, tracking the keys of types
/// decoded from it.
private struct ScopedDecoder: Decoder {
    /// The decoder forwarded to.
    let base: any Decoder
    /// The keys of the types decoded from this decoder.
    let scope: KeyScope
    /// The path of the decoded value.
    var codingPath: [any CodingKey] { base.codingPath }
    /// Any contextual information set by the user for decoding.
    var userInfo: [CodingUserInfoKey: Any] { base.userInfo }

    /// Provides the keyed container of the decoder forwarded to.
    ///
    /// - Parameter type: The key type of the container.
    /// - Returns: The keyed container.
    func container<Key: CodingKey>(
        keyedBy type: Key.Type
    ) throws -> KeyedDecodingContainer<Key> {
        try base.container(keyedBy: type)
    }

    /// Provides the unkeyed container of the decoder forwarded to.
    ///
    /// - Returns: The unkeyed container.
    func unkeyedContainer() throws -> any UnkeyedDecodingContainer {
        try base.unkeyedContainer()
    }

    /// Provides the single value container of the decoder forwarded to.
    ///
    /// - Returns: The single value container.
    func singleValueContainer() throws -> any SingleValueDecodingContainer {
        ScopedSingleValueContainer(
            base: try base.singleValueContainer(), decoder: self
        )
    }
}

/// A single value container forwarding to another container, decoding values
/// stored as keyed containers with the scoped decoder.
///
/// This keeps types decoded through optionals and other wrappers in the scope.
private struct ScopedSingleValueContainer: SingleValueDecodingContainer {
    /// The container forwarded to.
    let base: any SingleValueDecodingContainer
    /// The decoder to decode keyed values with.
    let decoder: ScopedDecoder
    /// The path of the decoded value.
    var codingPath: [any CodingKey] { base.codingPath }

    /// Decodes a value of provided type.
    ///
    /// Values stored as keyed containers are decoded with the scoped decoder,
    /// all other values are decoded by the container forwarded to.
    ///
    /// - Parameter type: The type to decode.
    /// - Returns: The decoded value.
    func decode<T: Decodable>(_ type: T.Type) throws -> T {
        guard (try? decoder.base.container(keyedBy: AnyCodingKey.self)) != nil
        else { return try base.decode(type) }
        let scope = decoder.scope
        let attempts = scope.attempts
        do {
            return try T(from: decoder)
        } catch {
            // types not registering their keys might rely on the decoder
            // specific decoding, i.e. decoding strategies
            guard scope.attempts == attempts else { throw error }
            return try base.decode(type)
        }
    }

    /// Decodes a null value.
    func decodeNil() -> Bool { base.decodeNil() }
    /// Decodes a boolean value.
    func decode(_ type: Bool.Type) throws -> Bool { try base.decode(type) }
    /// Decodes a string value.
    func decode(_ type: String.Type) throws -> String { try base.decode(type) }
    /// Decodes a double value.
    func decode(_ type: Double.Type) throws -> Double { try base.decode(type) }
    /// Decodes a float value.
    func decode(_ type: Float.Type) throws -> Float { try base.decode(type) }
    /// Decodes an integer value.
    func decode(_ type: Int.Type) throws -> Int { try base.decode(type) }
    /// Decodes an 8-bit integer value.
    func decode(_ type: Int8.Type) throws -> Int8 { try base.decode(type) }
    /// Decodes a 16-bit integer value.
    func decode(_ type: Int16.Type) throws -> Int16 { try base.decode(type) }
    /// Decodes a 32-bit integer value.
    func decode(_ type: Int32.Type) throws -> Int32 { try base.decode(type) }
    /// Decodes a 64-bit integer value.
    func decode(_ type: Int64.Type) throws -> Int64 { try base.decode(type) }
    /// Decodes an unsigned integer value.
    func decode(_ type: UInt.Type) throws -> UInt { try base.decode(type) }
    /// Decodes an unsigned 8-bit integer value.
    func decode(_ type: UInt8.Type) throws -> UInt8 { try base.decode(type) }
    /// Decodes an unsigned 16-bit integer value.
    func decode(_ type: UInt16.Type) throws -> UInt16 { try base.decode(type) }
    /// Decodes an unsigned 32-bit integer value.
    func decode(_ type: UInt32.Type) throws -> UInt32 { try base.decode(type) }
    /// Decodes an unsigned 64-bit integer value.
    func decode(_ type: UInt64.Type) throws -> UInt64 { try base.decode(type) }
}

/// A `CodingKey` that represents any string key.
private struct AnyCodingKey: CodingKey {
    /// The string value of the key.
    let stringValue: String
    /// Always `nil`, integer keys aren't supported.
    var intValue: Int? { nil }

    /// Creates a key with the provided string value.
    ///
    /// - Parameter stringValue: The key value.
    init?(stringValue: String) { self.stringValue = stringValue }

    /// Always fails, integer keys aren't supported.
    ///
    /// - Parameter intValue: The integer value.
    init?(intValue: Int) { nil }
}
