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
/// try allowed.reject(in: decoder, type: Person.self)
/// ```
public struct AllowedCodingKeys: ExpressibleByDictionaryLiteral {
    /// The allowed keys and the nested keys allowed at each of them.
    private let keys: [String: AllowedCodingKeys?]

    /// Creates allowed keys from the provided dictionary literal elements.
    ///
    /// - Parameter elements: The allowed keys with their nested allowed keys.
    public init(dictionaryLiteral elements: (String, AllowedCodingKeys?)...) {
        self.keys = Dictionary(elements) { _, last in last }
    }

    /// Throws if the decoder's keyed container has unsupported keys.
    ///
    /// Nested containers are checked as well for keys that have nested allowed
    /// keys. Values that aren't keyed containers are left to the regular
    /// decoding to handle, i.e. to report or to use default values for.
    ///
    /// - Parameters:
    ///   - decoder: The decoder to check.
    ///   - type: The type being decoded.
    ///
    /// - Throws: `DecodingError.dataCorrupted` listing the unsupported keys.
    public func reject(in decoder: any Decoder, type: Any.Type) throws {
        guard let container = try? decoder.container(keyedBy: AnyCodingKey.self)
        else { return }
        try reject(in: container, type: type)
    }

    /// Throws if the container has unsupported keys.
    ///
    /// - Parameters:
    ///   - container: The container to check.
    ///   - type: The type being decoded.
    ///
    /// - Throws: `DecodingError.dataCorrupted` listing the unsupported keys.
    private func reject(
        in container: KeyedDecodingContainer<AnyCodingKey>, type: Any.Type
    ) throws {
        let unsupported = container.allKeys.map(\.stringValue)
            .filter { keys[$0] == nil }.sorted()
        guard unsupported.isEmpty else {
            let list = unsupported.joined(separator: ", ")
            throw DecodingError.dataCorrupted(
                .init(
                    codingPath: container.codingPath,
                    debugDescription:
                        "Unsupported keys for \(type): \(list)."
                )
            )
        }
        for case (let key, let nested?) in keys {
            guard
                let key = AnyCodingKey(stringValue: key),
                container.contains(key),
                let nestedContainer = try? container.nestedContainer(
                    keyedBy: AnyCodingKey.self, forKey: key
                )
            else { continue }
            try nested.reject(in: nestedContainer, type: type)
        }
    }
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
