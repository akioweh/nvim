;; extends

(call
  function: (_) @call.name)

(if_statement
  condition: (_) @conditional.condition)

(elif_clause
  condition: (_) @conditional.condition) @conditional.outer

(conditional_expression
  "if"
  (_) @conditional.condition
  "else") @conditional.outer
