;; extends

(method_invocation
  object: (_)? @call.name
  name: (identifier) @call.name)

(if_statement
  condition: (parenthesized_expression (_) @conditional.condition))

(ternary_expression
  condition: (_) @conditional.condition) @conditional.outer
