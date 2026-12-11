import SwiftSyntax
import SwiftSyntaxMacros

/// A type representing data associated with a tagged enum variable switch case.
///
/// This type informs how this variable needs to be initialized,
/// decoded/encoded in the macro expansion phase.
///
/// This type also provides default method for switch expression generation
/// based on tagging for both decoding and encoding.
protocol TaggedEnumSwitcherVariable: EnumSwitcherVariable {}

extension EnumCaseVariable {
    /// The name of the decoder tracking the keys of the case.
    ///
    /// The name doesn't conflict with the names of associated variables.
    var strictDecoderName: TokenSyntax {
        var name = "strictDecoder"
        while variables.contains(where: {
            $0.name.text.filter { $0 != "`" } == name
        }) {
            name += "_"
        }
        return .identifier(name)
    }
}

extension EnumSwitcherLocation {
    /// The name of the decoder registering the keys identifying the case.
    ///
    /// The name doesn't conflict with the names of associated variables.
    var strictRootDecoderName: TokenSyntax {
        var name = "strictRootDecoder"
        while cases.contains(where: { `case`, _ in
            `case`.variables.contains {
                $0.name.text.filter { $0 != "`" } == name
            }
        }) {
            name += "_"
        }
        return .identifier(name)
    }
}

extension TaggedEnumSwitcherVariable {
    /// Provides the switch expression for decoding.
    ///
    /// Based on enum-cases the each case for switch expression is generated.
    /// Final expression generated combining all cases with provided parameters.
    ///
    /// - Parameters:
    ///   - header: The switch header cases are compared to.
    ///   - location: The decoding location.
    ///   - coder: The decoder for cases.
    ///   - context: The context in which to perform the macro expansion.
    ///   - default: Whether default case is needed.
    ///   - forceDecodingReturn: Whether to force explicit `return` statements in each
    ///     switch case. When `true`, adds a `return` statement after the case assignment
    ///     for early exit. Defaults to `false` for backward compatibility.
    ///   - additionalKeys: The `AllowedCodingKeys` literal of keys decoded
    ///     from the same decoder as the cases, along with case keys.
    ///   - rootDecoder: The decoder deferring the registration of the keys
    ///     identifying the case, finished once the case is decoded.
    ///   - preSyntax: The callback to generate case variation data.
    ///
    /// - Returns: The generated switch expression.
    func decodeSwitchExpression(
        over header: EnumVariable.CaseValue.Expr,
        at location: EnumSwitcherLocation,
        from coder: TokenSyntax,
        in context: some MacroExpansionContext,
        withDefaultCase default: Bool,
        forceDecodingReturn: Bool = false,
        additionalKeys: ExprSyntax? = nil,
        rootDecoder: TokenSyntax? = nil,
        preSyntax: (TokenSyntax) -> CodeBlockItemListSyntax
    ) -> SwitchExprSyntax? {
        var switchable = false
        let switchExpr = SwitchExprSyntax(subject: header.syntax) {
            for (`case`, value) in location.cases where `case`.decode ?? true {
                let values = value.decodeExprs
                    .filter { $0.type == header.type }
                    .map(\.syntax)
                // Only generate decoding syntax for cases that match the
                // current type being considered. Doing so for non-matching
                // cases is not only wasteful but also mutates shared per-case
                // node state (e.g. the cached container name), which would
                // suppress container generation for the type that actually
                // matches, leading to values being decoded from the wrong
                // container.
                if !values.isEmpty {
                    let keys =
                        location.rejectsUnknownKeys
                        ? `case`.allowedDecodingKeys : nil
                    let strictCoder = `case`.strictDecoderName
                    let cLocation = EnumCaseCodingLocation(
                        coder: keys == nil ? coder : strictCoder, values: values
                    )
                    let generated = `case`.decoding(
                        in: context, from: cLocation
                    )
                    let _ = { switchable = true }()
                    SwitchCaseSyntax(label: .case(generated.label)) {
                        preSyntax("\(values.first!)")
                        if let keys {
                            let literal: ExprSyntax =
                                "(\(keys.literal) as AllowedCodingKeys)"
                            let allowed: ExprSyntax =
                                if let additionalKeys {
                                    "\(literal).adding(\(additionalKeys))"
                                } else {
                                    literal
                                }
                            "let \(strictCoder) = \(allowed).scoped(for: \(coder), expecting: \(literal: keys.directCount))"
                        }
                        generated.code.combined()
                        if keys != nil {
                            "try AllowedCodingKeys.finish(\(strictCoder), type: Self.self)"
                        }
                        if location.rejectsUnknownKeys, let rootDecoder {
                            "try AllowedCodingKeys.finish(\(rootDecoder), type: Self.self)"
                        }
                        "\(location.codeExpr(`case`.name, `case`.variables))"
                        if forceDecodingReturn {
                            "return"
                        }
                    }
                }
            }

            if `default` {
                SwitchCaseSyntax(label: .default(.init())) {
                    "break"
                }
            }
        }
        return switchable ? switchExpr : nil
    }

    /// Generates error handling syntax for unmatched enum cases during decoding.
    ///
    /// Creates a `DecodingError.typeMismatch` with appropriate context information
    /// when no enum cases match the decoded value. This provides meaningful error
    /// messages that include the coding path and a descriptive message indicating
    /// that no cases could be matched.
    ///
    /// - Parameter coder: The decoder token used to access the coding path for
    ///   error context.
    ///
    /// - Returns: Code block syntax that throws a type mismatch decoding error
    ///   with contextual information.
    func unmatchedErrorSyntax(
        from coder: TokenSyntax
    ) -> CodeBlockItemListSyntax {
        CodeBlockItemListSyntax {
            """
            let context = DecodingError.Context(
                codingPath: \(coder).codingPath,
                debugDescription: "Couldn't match any cases."
            )
            """
            "throw DecodingError.typeMismatch(Self.self, context)"
        }
    }
}

extension EnumSwitcherVariable {
    /// Provides the switch expression for encoding.
    ///
    /// Based on enum-cases the each case for switch expression is generated.
    /// Final expression generated combining all cases with provided parameters.
    ///
    /// - Parameters:
    ///   - header: The switch header cases are compared to.
    ///   - location: The encoding location.
    ///   - coder: The encoder for cases.
    ///   - context: The context in which to perform the macro expansion.
    ///   - default: Whether default case is needed.
    ///   - preSyntax: The callback to generate case variation data.
    ///
    /// - Returns: The generated switch expression.
    func encodeSwitchExpression(
        over header: ExprSyntax,
        at location: EnumSwitcherLocation,
        from coder: TokenSyntax,
        in context: some MacroExpansionContext,
        withDefaultCase default: Bool,
        preSyntax: ((TokenSyntax, hasContent: Bool)) -> CodeBlockItemListSyntax
    ) -> SwitchExprSyntax? {
        let cases = location.cases
        let allEncodable = cases.allSatisfy { $0.variable.encode ?? true }
        var anyEncodeCondition = false
        var switchable = false
        let switchExpr = SwitchExprSyntax(subject: header) {
            for (`case`, value) in cases where `case`.encode ?? true {
                let _ = { switchable = true }()
                let values = value.encodeExprs.map(\.syntax)
                let cLocation = EnumCaseCodingLocation(
                    coder: coder, values: values
                )

                let generated = `case`.encoding(in: context, to: cLocation)
                let expr = location.codeExpr(`case`.name, `case`.variables)
                let pattern = ExpressionPatternSyntax(expression: expr)
                let whereClause = generated.label.caseItems.first { item in
                    anyEncodeCondition = item.whereClause != nil
                    return anyEncodeCondition
                }?.whereClause
                let label = SwitchCaseLabelSyntax {
                    .init(pattern: pattern, whereClause: whereClause)
                }

                let generatedCode = generated.code.combined()
                SwitchCaseSyntax(label: .case(label)) {
                    let preSyntax = preSyntax(
                        ("\(values.first!)", !generatedCode.isEmpty))
                    preSyntax
                    if !generatedCode.isEmpty {
                        generatedCode
                    }
                    if preSyntax.isEmpty && generatedCode.isEmpty {
                        "break"
                    }
                }
            }

            if `default` || !allEncodable || anyEncodeCondition {
                SwitchCaseSyntax(label: .default(.init())) { "break" }
            }
        }
        return switchable ? switchExpr : nil
    }
}
