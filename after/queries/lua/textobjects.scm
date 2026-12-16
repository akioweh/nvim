;; extends

(function_call
  name: (_) @call.name)

(if_statement
  condition: (_) @conditional.condition)

(elseif_statement
  condition: (_) @conditional.condition) @conditional.outer
