import SwiftSyntax
import SwiftSyntaxMacros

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
    /// * Attached declaration is a struct, class, actor or enum declaration.
    ///
    /// - Returns: The built diagnoser instance.
    func diagnoser() -> DiagnosticProducer {
        AggregatedDiagnosticProducer {
            shouldNotDuplicate()
            mustBeCombined(with: Codable.self, or: ConformDecodable.self)
            expect(
                syntaxes: StructDeclSyntax.self, ClassDeclSyntax.self,
                ActorDeclSyntax.self, EnumDeclSyntax.self
            )
        }
    }
}

extension RejectUnknownKeys {
    /// The `rejectUnknownKeys` argument of `Codable`/`ConformDecodable`
    /// attribute attached to the declaration.
    ///
    /// - Parameter decl: The declaration to check.
    /// - Returns: The argument, if provided.
    fileprivate static func argument(
        of decl: some AttributableDeclSyntax
    ) -> LabeledExprSyntax? {
        for case .attribute(let attribute) in decl.attributes {
            guard
                let name = attribute.attributeName.as(
                    IdentifierTypeSyntax.self)?
                    .name.text,
                name == Codable.name || name == ConformDecodable.name,
                let argument = attribute.arguments?
                    .as(LabeledExprListSyntax.self)?
                    .first(where: { $0.label?.text == "rejectUnknownKeys" })
            else { continue }
            return argument
        }
        return nil
    }

    /// Whether decoding of the declaration rejects unsupported keys.
    ///
    /// Either this attribute is attached, or `Codable`/`ConformDecodable`
    /// attribute is attached with `rejectUnknownKeys: true`.
    ///
    /// - Parameter decl: The declaration to check.
    /// - Returns: Whether unsupported keys are rejected.
    static func isEnabled(for decl: some AttributableDeclSyntax) -> Bool {
        let literal = argument(of: decl)?.expression
            .as(BooleanLiteralExprSyntax.self)
        return literal?.literal.tokenKind == .keyword(.true)
            || RejectUnknownKeys(from: decl) != nil
    }
}

/// Validates `rejectUnknownKeys` argument is a Boolean literal.
///
/// The argument is read from the attribute syntax, so values that can't be
/// read are reported instead of being ignored.
struct BooleanLiteralRejectUnknownKeys<Attr: Attribute>: DiagnosticProducer {
    /// The attribute with the argument.
    let attr: Attr

    /// Produces error diagnostic if the argument isn't a Boolean literal.
    ///
    /// - Parameters:
    ///   - syntax: The syntax to validate and produce diagnostics for.
    ///   - context: The macro expansion context diagnostics produced in.
    ///
    /// - Returns: `True` if syntax fails validation, `false` otherwise.
    @discardableResult
    func produce(
        for syntax: some SyntaxProtocol,
        in context: some MacroExpansionContext
    ) -> Bool {
        guard
            let argument = attr.node.arguments?
                .as(LabeledExprListSyntax.self)?
                .first(where: { $0.label?.text == "rejectUnknownKeys" }),
            !argument.expression.is(BooleanLiteralExprSyntax.self)
        else { return false }
        let message = MetaCodableMessage(
            macro: attr.node,
            message: "rejectUnknownKeys must be a true or false literal",
            messageID: Attr.messageID("invalid-reject-unknown-keys"),
            severity: .error
        )
        context.diagnose(.init(node: argument, message: message))
        return true
    }
}
