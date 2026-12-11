import OrderedCollections
import SwiftSyntax

extension PropertyVariableTreeNode {
    /// The `AllowedCodingKeys` literal for the keys decoded at the node.
    ///
    /// Includes the nested keys of the nodes that are only decoded from
    /// nested containers. Nodes that also decode a value directly aren't
    /// validated, since the keys inside the value are decoded by its type.
    var allowedKeys: ExprSyntax { allowedKeysLiteral }

    /// The `AllowedCodingKeys` literal for the nested keys of this node.
    private var allowedKeysLiteral: ExprSyntax {
        var entries = OrderedDictionary<String, ExprSyntax>()
        for (key, child) in children {
            entries[key.description] =
                child.variables.isEmpty && !child.children.isEmpty
                ? child.allowedKeysLiteral : "nil"
        }
        for alias in children.values.flatMap({
            $0.variables.flatMap(\.additionalDecodingKeys)
        }) {
            entries[alias] = "nil"
        }
        guard !entries.isEmpty else { return "[:]" }
        let elements = DictionaryElementListSyntax {
            for (key, value) in entries {
                DictionaryElementSyntax(
                    key: "\(literal: key)" as ExprSyntax, value: value
                )
            }
        }
        return ExprSyntax(DictionaryExprSyntax(content: .elements(elements)))
    }
}
