import SwiftSyntax

/// Attribute type for `RejectUnknownKeys` macro-attribute.
///
/// This type can validate`RejectUnknownKeys` macro-attribute
/// usage and extract data for `Codable` macro to generate implementation.
///
/// Attaching this macro to type declaration indicates decoding
/// of the type fails if the data source contains keys that
/// the type doesn't recognize.
package struct RejectUnknownKeys: PeerAttribute {
    /// The node syntax provided
    /// during initialization.
    let node: AttributeSyntax

    /// Creates a new instance with the provided node
    ///
    /// The initializer fails to create new instance if the name
    /// of the provided node is different than this attribute.
    ///
    /// - Parameter node: The attribute syntax to create with.
    /// - Returns: Newly created attribute instance.
    init?(from node: AttributeSyntax) {
        guard
            node.attributeName.as(IdentifierTypeSyntax.self)!
                .name.text == Self.name
        else { return nil }
        self.node = node
    }

    /// Builds diagnoser that can validate this macro
    /// attached declaration.
    ///
    /// The following conditions are checked by the
    /// built diagnoser:
    /// * Macro usage is not duplicated for the same declaration.
    /// * This attribute must be combined with `Codable` or
    ///   `ConformDecodable` attribute.
    /// * This attribute mustn't be combined with `Inherits` attribute.
    /// * Attached declaration is a struct, class or actor declaration.
    ///
    /// - Returns: The built diagnoser instance.
    func diagnoser() -> DiagnosticProducer {
        AggregatedDiagnosticProducer {
            shouldNotDuplicate()
            mustBeCombined(with: Codable.self, or: ConformDecodable.self)
            cantBeCombined(with: Inherits.self)
            expect(
                syntaxes: StructDeclSyntax.self, ClassDeclSyntax.self,
                ActorDeclSyntax.self
            )
        }
    }
}
