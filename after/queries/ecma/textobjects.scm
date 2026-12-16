;; extends

(call_expression
  function: (_) @call.name)

(if_statement
  condition: (parenthesized_expression (_) @conditional.condition))

(ternary_expression
  condition: (_) @conditional.condition) @conditional.outer
