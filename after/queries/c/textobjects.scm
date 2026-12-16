;; extends

(call_expression
  function: (_) @call.name)

; C wraps the test in a parenthesized_expression, C++ in a condition_clause.
(if_statement
  condition: (_ (_) @conditional.condition .))

(conditional_expression
  condition: (_) @conditional.condition) @conditional.outer
