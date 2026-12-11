/// Indicates decoding of the attached type fails if the data source contains
/// keys the type doesn't recognize.
///
/// By default, decoding silently ignores keys the type doesn't use. Attach this
/// macro to catch misspelled keys, i.e. in configuration files with
/// default values:
/// ```swift
/// @Codable
/// @RejectUnknownKeys
/// struct Settings {
///     @Default(8080)
///     let port: Int
///     @Default("localhost")
///     let host: String
/// }
/// ```
/// Decoding `{"prot": 80}` throws a `DecodingError.dataCorrupted` error
/// listing `prot`, instead of silently using the default port.
///
/// Keys are checked at the top level of the type and in any nested containers
/// created with ``CodedIn(_:)`` and ``CodedAt(_:)`` key paths. Keys given
/// with ``CodedAs(_:)`` are recognized as well. Properties of other types are
/// decoded by those types, so they need this macro for their own keys to be
/// checked.
///
/// - Important: ``Default(_:)`` also substitutes the default value when
///   decoding a property fails, which includes a property type rejecting its
///   own unknown keys. Use ``Default(ifMissing:)`` for properties of types
///   attached with this macro to have unsupported keys reported.
///
/// - Note: This macro on its own only validates the attached declaration.
///   ``Codable(commonStrategies:)`` and ``ConformDecodable(commonStrategies:)``
///   macros use this macro when performing expansion.
///
/// For enums, the keys of the matched case are checked along with the keys
/// that identify the case, for all kinds of tagging. For ``UnTagged()`` enums,
/// cases with unsupported keys are skipped as unmatched, unless the enum is
/// decoded directly from the decoder of another type, where the first case
/// that can be decoded is used. A tag nested in a container, i.e. with
/// ``CodedAt(_:)`` key path `"meta", "type"`, is not recognized by a case
/// payload type decoding that same container, i.e. `meta`, as its own type
/// using this macro, which rejects the tag key.
///
/// - Important: This macro can be attached to `struct`s, `class`es, `actor`s
///   and `enum`s. Types decoded directly from the decoder, i.e. with `@CodedAt`
///   without arguments, and super classes are checked along with the type if
///   they use this macro as well. Otherwise, unsupported keys aren't rejected
///   for the type, which is also the case if decoding of such a type fails and
///   the failure is recovered, i.e. with ``Default(_:)``. Decoding fails for
///   a class whose super class doesn't use this macro. Types composing types
///   using this macro, including the ones in between, and subclasses of
///   classes using this macro need this macro as well, as the other types
///   otherwise reject their keys.
@attached(peer)
@available(swift 5.9)
public macro RejectUnknownKeys() =
    #externalMacro(module: "MacroPlugin", type: "RejectUnknownKeys")
